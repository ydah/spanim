# frozen_string_literal: true

require "fileutils"
require "optparse"
require "spanim_cli/version"
require "spanim_cli/builder"
require "spanim_cli/doctor"
require "spanim_cli/runner"
require "spanim_cli/template"
require "spanim_cli/test_runner"
require "spanim_cli/watcher"

module SpanimCLI
  class Command
    attr_reader :argv, :config

    def initialize(argv, config = Config.new)
      @argv = argv.dup
      @config = config
    end

    def run
      command = argv.shift
      return version if command == "--version" || command == "-v"
      return help if command.nil? || command == "help" || command == "--help" || command == "-h"

      case command
      when "build"
        build
      when "run"
        run_binary
      when "watch"
        watch
      when "render"
        render
      when "doctor"
        doctor
      when "test"
        test
      when "new"
        new_project
      else
        warn "unknown command: #{command}"
        help
        1
      end
    rescue SourceBundleError, SpinelCompileError, NativeDependencyError, NativeCompileError, LinkError, RuntimeExecutionError, OptionParser::ParseError => e
      report_error(e)
      1
    end

    private

    def version
      puts "spanim #{VERSION}"
      0
    end

    def help
      puts <<~TEXT
        spanim #{VERSION}

        Usage:
          ruby bin/spanim --version
          ruby bin/spanim help
          ruby bin/spanim doctor [--spinel PATH] [--backend headless|raylib]
          ruby bin/spanim build FILE.rb [options]
          ruby bin/spanim run FILE.rb [options]
          ruby bin/spanim watch FILE.rb [options]
          ruby bin/spanim render FILE.rb [options]
          ruby bin/spanim test [--backend headless] [--spinel PATH]
          ruby bin/spanim new NAME

        Build options:
          -o, --output PATH       Output executable path
              --backend NAME      headless or raylib (default: raylib)
              --spinel PATH       Spinel executable
              --spinel-dir PATH   Spinel repository directory for headers
              --workdir PATH      Build work directory
              --target NAME       native or web (default: native)
              --c-only            Stop after generating C
              --trace-cmd         Print external commands
      TEXT
      0
    end

    def build
      options = parse_build_options
      input = argv.shift
      raise SourceBundleError, "build requires FILE.rb" unless input

      result = Builder.new(config, options).build(input)
      puts(options[:c_only] ? "Wrote #{result}" : "Built #{result}")
      0
    end

    def run_binary
      options = parse_build_options
      input = argv.shift
      raise SourceBundleError, "run requires FILE.rb" unless input

      output = Builder.new(config, options).build(input)
      exec(output)
    end

    def watch
      options = parse_watch_options
      input = argv.shift
      raise SourceBundleError, "watch requires FILE.rb" unless input

      interval = options.delete(:interval)
      no_run = options.delete(:no_run)
      once = options.delete(:once)
      Watcher.new(
        config: config,
        input_path: input,
        options: options,
        interval: interval,
        run_after_build: !no_run,
        once: once
      ).run ? 0 : 1
    end

    def render
      options = parse_render_options
      input = argv.shift
      raise SourceBundleError, "render requires FILE.rb" unless input

      frames = options.delete(:frames)
      out_dir = File.expand_path(options.delete(:render_out))
      format = options.delete(:format)
      options[:backend] ||= "headless"
      binary = Builder.new(config, options).build(input)
      FileUtils.mkdir_p(out_dir)
      stdout, stderr = Runner.new(trace_cmd: options[:trace_cmd]).run(
        binary,
        env: {
          "SP2D_HEADLESS_FRAMES" => frames.to_s,
          "SP2D_RENDER_DIR" => out_dir,
          "SP2D_RENDER_EXT" => format
        }
      )
      print stdout
      warn stderr unless stderr.empty?
      puts "Rendered #{frames} frames to #{out_dir}"
      0
    end

    def doctor
      options = parse_common_options
      Doctor.new(config).run(spinel: options[:spinel], backend: options.fetch(:backend, "raylib")) ? 0 : 1
    end

    def test
      options = parse_common_options
      TestRunner.new(config).run(backend: options.fetch(:backend, "headless"), spinel: options[:spinel]) ? 0 : 1
    end

    def new_project
      name = argv.shift
      raise SourceBundleError, "new requires NAME" unless name

      root = File.expand_path(name)
      Template.new(root).write
      puts "Created #{root}"
      0
    end

    def parse_build_options
      options = {}
      parser = OptionParser.new do |opts|
        add_build_options(opts, options)
      end
      parser.permute!(argv)
      validate_build_options(options)
      options
    end

    def parse_watch_options
      options = {}
      parser = OptionParser.new do |opts|
        add_build_options(opts, options)
        opts.on("--interval SECONDS", Float) { |value| options[:interval] = value }
        opts.on("--no-run") { options[:no_run] = true }
        opts.on("--once") { options[:once] = true }
      end
      parser.permute!(argv)
      validate_build_options(options)
      options[:interval] ||= 1.0
      options
    end

    def parse_render_options
      options = {}
      parser = OptionParser.new do |opts|
        add_build_options(opts, options)
        opts.on("--frames N", Integer) { |value| options[:frames] = value }
        opts.on("--out DIR") { |value| options[:render_out] = value }
        opts.on("--format EXT") { |value| options[:format] = value }
      end
      parser.permute!(argv)
      validate_build_options(options)
      options[:frames] ||= 180
      options[:render_out] ||= File.join(config.root, "frames")
      options[:format] ||= "png"
      raise OptionParser::ParseError, "--frames must be positive" if options[:frames] <= 0

      options
    end

    def add_build_options(opts, options)
      opts.on("-o", "--output PATH") { |value| options[:output] = value }
      opts.on("--backend NAME") { |value| options[:backend] = value }
      opts.on("--spinel PATH") { |value| options[:spinel] = value }
      opts.on("--spinel-dir PATH") { |value| options[:spinel_dir] = value }
      opts.on("--workdir PATH") { |value| options[:workdir] = value }
      opts.on("--cc PATH") { |value| options[:cc] = value }
      opts.on("--target NAME") { |value| options[:target] = value }
      opts.on("--c-only") { options[:c_only] = true }
      opts.on("--trace-cmd") { options[:trace_cmd] = true }
    end

    def validate_build_options(options)
      validate_backend(options[:backend]) if options[:backend]
      validate_target(options[:target]) if options[:target]
    end

    def parse_common_options
      options = {}
      parser = OptionParser.new do |opts|
        opts.on("--backend NAME") { |value| options[:backend] = value }
        opts.on("--spinel PATH") { |value| options[:spinel] = value }
      end
      parser.parse!(argv)
      validate_backend(options[:backend]) if options[:backend]
      options
    end

    def validate_backend(backend)
      return if %w[headless raylib].include?(backend)

      raise OptionParser::ParseError, "backend must be headless or raylib"
    end

    def validate_target(target)
      return if %w[native web].include?(target)

      raise OptionParser::ParseError, "target must be native or web"
    end

    def report_error(error)
      warn "spanim: #{error.message}"
      if error.respond_to?(:command) && error.command
        warn "command: #{error.command.shelljoin}"
        warn error.stderr unless error.stderr.to_s.empty?
        warn error.stdout unless error.stdout.to_s.empty?
      end
    end

  end
end

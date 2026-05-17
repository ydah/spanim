# frozen_string_literal: true

require "fileutils"
require "optparse"
require "spanim_cli/version"
require "spanim_cli/builder"
require "spanim_cli/doctor"
require "spanim_cli/test_runner"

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
    rescue SourceBundleError, SpinelCompileError, NativeCompileError, LinkError, OptionParser::ParseError => e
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
          ruby bin/spanim test [--backend headless] [--spinel PATH]
          ruby bin/spanim new NAME

        Build options:
          -o, --output PATH       Output executable path
              --backend NAME      headless or raylib (default: raylib)
              --spinel PATH       Spinel executable
              --spinel-dir PATH   Spinel repository directory for headers
              --workdir PATH      Build work directory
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
      FileUtils.mkdir_p(File.join(root, "examples"))
      File.write(File.join(root, "examples", "main.rb"), new_project_example)
      puts "Created #{root}"
      0
    end

    def parse_build_options
      options = { backend: "raylib" }
      parser = OptionParser.new do |opts|
        opts.on("-o", "--output PATH") { |value| options[:output] = value }
        opts.on("--backend NAME") { |value| options[:backend] = value }
        opts.on("--spinel PATH") { |value| options[:spinel] = value }
        opts.on("--spinel-dir PATH") { |value| options[:spinel_dir] = value }
        opts.on("--workdir PATH") { |value| options[:workdir] = value }
        opts.on("--cc PATH") { |value| options[:cc] = value }
        opts.on("--c-only") { options[:c_only] = true }
        opts.on("--trace-cmd") { options[:trace_cmd] = true }
      end
      parser.permute!(argv)
      validate_backend(options[:backend])
      options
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

    def report_error(error)
      warn "spanim: #{error.message}"
      if error.respond_to?(:command)
        warn "command: #{error.command.shelljoin}"
        warn error.stderr unless error.stderr.to_s.empty?
        warn error.stdout unless error.stdout.to_s.empty?
      end
    end

    def new_project_example
      <<~RUBY
        class MainScene < Spanim::Scene
          def initialize
            @background = Spanim::Color.rgb(18, 18, 24)
            @ink = Spanim::Color.rgb(240, 240, 245)
          end

          def draw(canvas)
            canvas.clear(@background)
            canvas.text("spanim", 24.0, 24.0, 28, @ink)
          end
        end

        Spanim.run(MainScene.new, 800, 450, "spanim", 60)
      RUBY
    end
  end
end

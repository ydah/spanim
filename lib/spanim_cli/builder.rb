# frozen_string_literal: true

require "fileutils"
require "spanim_cli/config"
require "spanim_cli/source_bundle"
require "spanim_cli/compiler"
require "spanim_cli/linker"

module SpanimCLI
  class Builder
    attr_reader :config, :options

    def initialize(config = Config.new, options = {})
      @config = config
      @options = options
    end

    def build(input_path)
      with_build_lock do
        backend = options.fetch(:backend, "raylib")
        workdir = File.expand_path(options[:workdir] || config.default_workdir(input_path, backend: backend))
        output = File.expand_path(options.fetch(:output, default_output(input_path, backend)))
        spinel = config.find_spinel(options[:spinel])
        raise SourceBundleError, "spinel executable not found; pass --spinel PATH or set SPINEL" unless spinel

        cc = config.find_cc(options[:cc])
        raise NativeCompileError.new([options[:cc] || "cc"], "", "C compiler not found", fake_status) unless cc

        FileUtils.mkdir_p(workdir)
        concat_path = File.join(workdir, "app.concat.rb")
        c_path = File.join(workdir, "app.c")
        warnings = SourceBundle.new(config).write(input_path, concat_path)
        warnings.each { |warning| warn("warning: #{warning}") }

        Compiler.new(spinel: spinel, trace_cmd: options[:trace_cmd]).compile_to_c(concat_path, c_path)
        return c_path if options[:c_only]

        spinel_dir = options[:spinel_dir] || config.spinel_dir(spinel)
        Linker.new(
          config: config,
          cc: cc,
          spinel_dir: spinel_dir,
          backend: backend,
          trace_cmd: options[:trace_cmd]
        ).link(c_path, output, workdir)
        output
      end
    end

    private

    def with_build_lock
      lock_dir = File.join(config.root, ".spanim")
      FileUtils.mkdir_p(lock_dir)
      File.open(File.join(lock_dir, "build.lock"), File::RDWR | File::CREAT, 0o644) do |lock|
        lock.flock(File::LOCK_EX)
        yield
      ensure
        lock.flock(File::LOCK_UN)
      end
    end

    def default_output(input_path, backend)
      base = File.basename(input_path, ".rb")
      suffix = backend == "headless" ? "_headless" : ""
      File.join(config.root, "build", base + suffix)
    end

    def fake_status
      Struct.new(:exitstatus) do
        def success?
          false
        end
      end.new(127)
    end
  end
end

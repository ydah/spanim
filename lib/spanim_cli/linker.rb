# frozen_string_literal: true

require "open3"
require "shellwords"

module SpanimCLI
  class NativeCompileError < StandardError
    attr_reader :command, :stdout, :stderr, :status

    def initialize(command, stdout, stderr, status)
      super("native compile failed with exit status #{status.exitstatus}")
      @command = command
      @stdout = stdout
      @stderr = stderr
      @status = status
    end
  end

  class LinkError < StandardError
    attr_reader :command, :stdout, :stderr, :status

    def initialize(command, stdout, stderr, status)
      super("link failed with exit status #{status.exitstatus}")
      @command = command
      @stdout = stdout
      @stderr = stderr
      @status = status
    end
  end

  class Linker
    attr_reader :config, :cc, :spinel_dir, :backend, :trace_cmd

    def initialize(config:, cc:, spinel_dir:, backend:, trace_cmd: false)
      @config = config
      @cc = cc
      @spinel_dir = spinel_dir
      @backend = backend
      @trace_cmd = trace_cmd
    end

    def link(c_path, output_path, workdir)
      FileUtils.mkdir_p(File.dirname(output_path))
      object_path = File.join(workdir, "sp2d.o")
      compile_backend(object_path)
      link_binary(c_path, object_path, output_path)
      output_path
    end

    private

    def compile_backend(object_path)
      source = case backend
      when "headless"
        File.join(config.native_dir, "sp2d_headless.c")
      when "raylib"
        File.join(config.native_dir, "sp2d_raylib.c")
      else
        raise ArgumentError, "unknown backend: #{backend}"
      end

      command = [cc, "-O2", "-I", config.native_dir, "-c", source, "-o", object_path]
      command.concat(pkg_config("raylib", "--cflags")) if backend == "raylib"
      run_or_raise(command, NativeCompileError)
    end

    def link_binary(c_path, object_path, output_path)
      include_dir = File.join(spinel_dir, "lib")
      runtime_lib = File.join(spinel_dir, "lib", "libspinel_rt.a")
      command = [cc, "-O2", "-I", include_dir, c_path, object_path]
      command << runtime_lib if File.file?(runtime_lib)
      command.concat(pkg_config("raylib", "--libs")) if backend == "raylib"
      command.concat(["-lm", "-o", output_path])
      run_or_raise(command, LinkError)
    end

    def run_or_raise(command, error_class)
      warn("+ #{command.shelljoin}") if trace_cmd
      stdout, stderr, status = Open3.capture3(*command)
      raise error_class.new(command, stdout, stderr, status) unless status.success?
    end

    def pkg_config(package, flag)
      stdout, _stderr, status = Open3.capture3("pkg-config", flag, package)
      return [] unless status.success?

      Shellwords.split(stdout)
    end
  end
end

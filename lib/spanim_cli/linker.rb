# frozen_string_literal: true

require "fileutils"
require "open3"
require "shellwords"

module SpanimCLI
  class NativeDependencyError < StandardError
    attr_reader :command, :stdout, :stderr, :status

    def initialize(message, command: nil, stdout: "", stderr: "", status: nil)
      super(message)
      @command = command
      @stdout = stdout
      @stderr = stderr
      @status = status
    end
  end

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
    attr_reader :config, :cc, :spinel_dir, :backend, :target, :trace_cmd

    def initialize(config:, cc:, spinel_dir:, backend:, target: "native", trace_cmd: false)
      @config = config
      @cc = cc
      @spinel_dir = spinel_dir
      @backend = backend
      @target = target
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
      ensure_raylib_available if backend == "raylib" && target == "native"

      source = case backend
      when "headless"
        File.join(config.native_dir, "sp2d_headless.c")
      when "raylib"
        File.join(config.native_dir, "sp2d_raylib.c")
      else
        raise ArgumentError, "unknown backend: #{backend}"
      end

      command = [compiler, "-O2", "-I", config.native_dir, "-c", source, "-o", object_path]
      command.concat(pkg_config("raylib", "--cflags")) if backend == "raylib" && target == "native"
      command.concat(web_cflags) if target == "web"
      run_or_raise(command, NativeCompileError)
    end

    def link_binary(c_path, object_path, output_path)
      include_dir = File.join(spinel_dir, "lib")
      runtime_lib = File.join(spinel_dir, "lib", "libspinel_rt.a")
      command = [compiler, "-O2", "-I", include_dir, c_path, object_path]
      command << runtime_lib if File.file?(runtime_lib)
      command.concat(pkg_config("raylib", "--libs")) if backend == "raylib" && target == "native"
      command.concat(web_ldflags) if target == "web"
      command.concat(["-lm", "-o", output_path])
      run_or_raise(command, LinkError)
    end

    def compiler
      return cc if target == "native"

      emcc = ENV.fetch("EMCC", "emcc")
      return emcc if executable_on_path?(emcc) || emcc.include?(File::SEPARATOR)

      raise NativeDependencyError.new("web target requires emcc; install Emscripten or use --target native")
    end

    def run_or_raise(command, error_class)
      warn("+ #{command.shelljoin}") if trace_cmd
      stdout, stderr, status = Open3.capture3(*command)
      raise error_class.new(command, stdout, stderr, status) unless status.success?
    end

    def pkg_config(package, flag)
      stdout, stderr, status = Open3.capture3("pkg-config", flag, package)
      return Shellwords.split(stdout) if status.success?

      raise NativeDependencyError.new(
        "pkg-config failed for #{package} #{flag}",
        command: ["pkg-config", flag, package],
        stdout: stdout,
        stderr: stderr,
        status: status
      )
    rescue SystemCallError => e
      raise NativeDependencyError.new("pkg-config not found: #{e.message}", command: ["pkg-config", flag, package])
    end

    def ensure_raylib_available
      command = ["pkg-config", "--exists", "raylib"]
      _stdout, stderr, status = Open3.capture3(*command)
      return if status.success?

      raise NativeDependencyError.new(
        "raylib backend requires pkg-config raylib; install raylib or use --backend headless",
        command: command,
        stderr: stderr,
        status: status
      )
    rescue SystemCallError => e
      raise NativeDependencyError.new(
        "raylib backend requires pkg-config; install pkg-config and raylib or use --backend headless",
        command: command,
        stderr: e.message
      )
    end

    def web_cflags
      split_env("SPANIM_WEB_CFLAGS")
    end

    def web_ldflags
      split_env("SPANIM_WEB_LDFLAGS")
    end

    def split_env(name)
      value = ENV.fetch(name, "")
      return [] if value.empty?

      Shellwords.split(value)
    end

    def executable_on_path?(name)
      ENV.fetch("PATH", "").split(File::PATH_SEPARATOR).any? do |dir|
        path = File.join(dir, name)
        File.executable?(path) && !File.directory?(path)
      end
    end
  end
end

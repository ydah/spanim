# frozen_string_literal: true

require "open3"
require "shellwords"

module SpanimCLI
  class SpinelCompileError < StandardError
    attr_reader :command, :stdout, :stderr, :status

    def initialize(command, stdout, stderr, status)
      super("Spinel failed with exit status #{status.exitstatus}")
      @command = command
      @stdout = stdout
      @stderr = stderr
      @status = status
    end
  end

  class Compiler
    attr_reader :spinel, :trace_cmd

    def initialize(spinel:, trace_cmd: false)
      @spinel = spinel
      @trace_cmd = trace_cmd
    end

    def compile_to_c(source_path, output_path)
      command = [spinel, source_path, "-c", "-o", output_path]
      warn("+ #{command.shelljoin}") if trace_cmd
      stdout, stderr, status = Open3.capture3(*command)
      raise SpinelCompileError.new(command, stdout, stderr, status) unless status.success?

      output_path
    end
  end
end

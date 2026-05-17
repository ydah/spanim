# frozen_string_literal: true

require "open3"
require "shellwords"

module SpanimCLI
  class RuntimeExecutionError < StandardError
    attr_reader :command, :stdout, :stderr, :status

    def initialize(command, stdout, stderr, status)
      super("program failed with exit status #{status.exitstatus}")
      @command = command
      @stdout = stdout
      @stderr = stderr
      @status = status
    end
  end

  class Runner
    attr_reader :trace_cmd

    def initialize(trace_cmd: false)
      @trace_cmd = trace_cmd
    end

    def run(binary, env: {})
      command = [binary]
      warn("+ #{env_prefix(env)}#{command.shelljoin}") if trace_cmd
      stdout, stderr, status = Open3.capture3(env, *command)
      raise RuntimeExecutionError.new(command, stdout, stderr, status) unless status.success?

      [stdout, stderr]
    end

    private

    def env_prefix(env)
      return "" if env.empty?

      env.map { |key, value| "#{key}=#{Shellwords.escape(value.to_s)}" }.join(" ") + " "
    end
  end
end

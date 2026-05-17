# frozen_string_literal: true

module SpanimCLI
  class Watcher
    attr_reader :config, :input_path, :options, :interval, :run_after_build, :once

    def initialize(config:, input_path:, options:, interval: 1.0, run_after_build: true, once: false)
      @config = config
      @input_path = input_path
      @options = options
      @interval = interval
      @run_after_build = run_after_build
      @once = once
    end

    def run
      last_signature = nil
      child_pid = nil
      loop do
        signature = watch_signature
        if signature != last_signature
          child_pid = rebuild(child_pid)
          last_signature = signature
          return true if once
        end
        sleep interval
      end
    ensure
      stop_child(child_pid)
    end

    private

    def rebuild(child_pid)
      stop_child(child_pid)
      output = Builder.new(config, options).build(input_path)
      puts "Built #{output}"
      return nil unless run_after_build

      Process.spawn(output)
    end

    def stop_child(pid)
      return unless pid

      Process.kill("TERM", pid)
      Process.wait(pid)
    rescue Errno::ESRCH, Errno::ECHILD
      nil
    end

    def watch_signature
      watched_paths.map { |path| [path, File.mtime(path).to_f] }
    end

    def watched_paths
      ([input_path] + config.runtime_files + Dir[File.join(config.native_dir, "*")]).select { |path| File.file?(path) }
    end
  end
end

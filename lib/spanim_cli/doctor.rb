# frozen_string_literal: true

require "open3"
require "rbconfig"
require "spanim_cli/config"

module SpanimCLI
  class Doctor
    attr_reader :config

    def initialize(config = Config.new)
      @config = config
    end

    def run(spinel: nil, backend: "raylib")
      rows = []
      rows << ["ruby", "#{RbConfig.ruby} #{RUBY_VERSION}", true]
      cc = config.find_cc
      rows << ["cc", cc || "not found", !cc.nil?]
      spinel_path = config.find_spinel(spinel)
      rows << ["spinel", spinel_path || "not found", executable_works?(spinel_path)]
      rows << ["raylib", raylib_status(backend), backend == "headless" || raylib_available?]
      rows << ["backend", backend, backend == "headless" || raylib_available?]
      print_rows(rows)
      rows.all? { |_name, _value, ok| ok }
    end

    private

    def print_rows(rows)
      puts "spanim doctor"
      rows.each do |name, value, ok|
        puts format("  %-8s %s %s", "#{name}:", value, ok ? "OK" : "MISSING")
      end
    end

    def executable_works?(path)
      return false unless path && File.executable?(path)

      _stdout, _stderr, status = Open3.capture3(path)
      !status.success?
    rescue SystemCallError
      false
    end

    def raylib_status(backend)
      return "pkg-config raylib" if raylib_available?
      return "pkg-config raylib not found (optional for headless)" if backend == "headless"

      "pkg-config raylib not found"
    end

    def raylib_available?
      _stdout, _stderr, status = Open3.capture3("pkg-config", "--exists", "raylib")
      status.success?
    rescue SystemCallError
      false
    end
  end
end

# frozen_string_literal: true

require "open3"
require "rbconfig"
require "shellwords"

module SpanimCLI
  class TestRunner
    attr_reader :config

    def initialize(config = Config.new)
      @config = config
    end

    def run(backend: "headless", spinel: nil)
      tests = Dir[File.join(config.root, "test", "unit", "test_*.rb")].sort
      tests.concat(Dir[File.join(config.root, "test", "integration", "test_*.rb")].sort) if backend == "headless"
      env = {}
      env["SPINEL"] = spinel if spinel
      tests.each do |test|
        command = [RbConfig.ruby, test]
        puts "+ #{command.shelljoin}"
        stdout, stderr, status = Open3.capture3(env, *command)
        print stdout
        warn stderr unless stderr.empty?
        return false unless status.success?
      end
      true
    end
  end
end

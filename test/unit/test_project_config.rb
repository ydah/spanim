# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"

$LOAD_PATH.unshift(File.expand_path("../../lib", __dir__))
require "spanim_cli/project_config"

class TestProjectConfig < Minitest::Test
  def test_reads_build_options_from_spanim_yml
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "spanim.yml"), <<~YAML)
        build:
          backend: headless
          output: build/demo
          target: native
      YAML

      options = SpanimCLI::ProjectConfig.new(dir).build_options
      assert_equal "headless", options[:backend]
      assert_equal "build/demo", options[:output]
      assert_equal "native", options[:target]
    end
  end

  def test_missing_config_returns_empty_options
    Dir.mktmpdir do |dir|
      assert_empty SpanimCLI::ProjectConfig.new(dir).build_options
    end
  end
end

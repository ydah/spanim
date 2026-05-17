# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../../lib/spanim_cli/source_bundle"
require_relative "../../lib/spanim_cli/config"

class TestSourceBundle < Minitest::Test
  def test_bundle_contains_runtime_before_user_script
    config = SpanimCLI::Config.new(root: File.expand_path("../..", __dir__))
    bundle = SpanimCLI::SourceBundle.new(config).bundle(File.join(config.root, "examples", "bouncing_ball.rb"))

    assert_operator bundle.index("module SpanimNative"), :<, bundle.index("class BouncingBall")
    assert_operator bundle.index("module Spanim"), :<, bundle.index("class BouncingBall")
  end

  def test_write_creates_output
    config = SpanimCLI::Config.new(root: File.expand_path("../..", __dir__))
    Dir.mktmpdir do |dir|
      out = File.join(dir, "app.concat.rb")
      warnings = SpanimCLI::SourceBundle.new(config).write(File.join(config.root, "examples", "bouncing_ball.rb"), out)
      assert_empty warnings
      assert_includes File.read(out), "class BouncingBall"
    end
  end
end

# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "support"

class TestWatchOnce < Minitest::Test
  include SpanimIntegration

  def test_watch_once_builds_without_running
    require_spinel!

    binary = File.join(ROOT, ".spanim", "test", "watch_once")
    FileUtils.rm_f(binary)
    stdout, stderr, status = run_command(
      RbConfig.ruby,
      bin_path,
      "watch",
      File.join(ROOT, "examples", "bouncing_ball.rb"),
      "--backend", "headless",
      "--spinel", spinel_path,
      "-o", binary,
      "--once",
      "--no-run"
    )
    assert status.success?, stderr + stdout
    assert File.executable?(binary)
    assert_includes stdout, "Built #{binary}"
  end
end

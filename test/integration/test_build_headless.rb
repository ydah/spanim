# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "support"

class TestBuildHeadless < Minitest::Test
  include SpanimIntegration

  def test_builds_and_runs_bouncing_ball_with_headless_backend
    binary = File.join(ROOT, ".spanim", "test", "bouncing_ball_headless")
    FileUtils.rm_f(binary)
    stdout, stderr, status = build_headless(File.join(ROOT, "examples", "bouncing_ball.rb"), binary)
    assert status.success?, stderr + stdout
    assert File.executable?(binary)

    stdout, stderr, status = run_command(binary, env: { "SP2D_HEADLESS_FRAMES" => "1" })
    assert status.success?, stderr
    assert_includes stdout, "init 800 450 bouncing ball 60"
    assert_includes stdout, "circle 83.00 225.00 28.00"
  end
end

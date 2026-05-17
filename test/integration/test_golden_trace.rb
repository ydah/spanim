# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "support"

class TestGoldenTrace < Minitest::Test
  include SpanimIntegration

  def test_bouncing_ball_matches_golden_trace
    binary = File.join(ROOT, ".spanim", "test", "golden_bouncing_ball")
    FileUtils.rm_f(binary)
    stdout, stderr, status = build_headless(File.join(ROOT, "examples", "bouncing_ball.rb"), binary)
    assert status.success?, stderr + stdout

    stdout, stderr, status = run_command(binary, env: { "SP2D_HEADLESS_FRAMES" => "3" })
    assert status.success?, stderr
    assert_equal File.read(File.join(ROOT, "test", "integration", "golden", "bouncing_ball.trace")), stdout
  end
end

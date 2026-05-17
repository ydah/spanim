# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require "open3"

class TestBuildHeadless < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_builds_and_runs_bouncing_ball_with_headless_backend
    spinel = ENV["SPINEL"] || File.expand_path("../spinel/spinel", ROOT)
    skip "Spinel executable not found" unless File.executable?(spinel)

    binary = File.join(ROOT, ".spanim", "test", "bouncing_ball_headless")
    FileUtils.rm_f(binary)
    command = [
      RbConfig.ruby,
      File.join(ROOT, "bin", "spanim"),
      "build",
      File.join(ROOT, "examples", "bouncing_ball.rb"),
      "--backend", "headless",
      "--spinel", spinel,
      "-o", binary
    ]
    stdout, stderr, status = Open3.capture3(*command)
    assert status.success?, stderr + stdout
    assert File.executable?(binary)

    stdout, stderr, status = Open3.capture3({ "SP2D_HEADLESS_FRAMES" => "3" }, binary)
    assert status.success?, stderr
    assert_equal File.read(File.join(ROOT, "test", "integration", "golden", "bouncing_ball.trace")), stdout
  end
end

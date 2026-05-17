# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "support"

class TestWebTarget < Minitest::Test
  include SpanimIntegration

  def test_web_target_c_only_generates_c
    require_spinel!

    stdout, stderr, status = run_command(
      RbConfig.ruby,
      bin_path,
      "build",
      File.join(ROOT, "examples", "bouncing_ball.rb"),
      "--backend", "headless",
      "--target", "web",
      "--spinel", spinel_path,
      "--c-only"
    )
    assert status.success?, stderr + stdout
    assert_includes stdout, "Wrote "
  end
end

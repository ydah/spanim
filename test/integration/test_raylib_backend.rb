# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "support"

class TestRaylibBackend < Minitest::Test
  include SpanimIntegration

  def test_bouncing_ball_compiles_with_raylib_backend_when_available
    skip "pkg-config raylib not found" unless raylib_available?

    binary = File.join(ROOT, ".spanim", "test", "raylib", "bouncing_ball")
    FileUtils.rm_f(binary)
    stdout, stderr, status = build_raylib(File.join(ROOT, "examples", "bouncing_ball.rb"), binary)
    assert status.success?, stderr + stdout
    assert File.executable?(binary), "#{binary} was not created"
  end
end

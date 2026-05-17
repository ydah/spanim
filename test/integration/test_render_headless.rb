# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require "tmpdir"
require_relative "support"

class TestRenderHeadless < Minitest::Test
  include SpanimIntegration

  def test_render_writes_headless_frames
    require_spinel!

    Dir.mktmpdir do |dir|
      stdout, stderr, status = run_command(
        RbConfig.ruby,
        bin_path,
        "render",
        File.join(ROOT, "examples", "bouncing_ball.rb"),
        "--backend", "headless",
        "--spinel", spinel_path,
        "--frames", "2",
        "--out", dir,
        "--format", "txt"
      )
      assert status.success?, stderr + stdout
      assert File.file?(File.join(dir, "000000.txt"))
      assert File.file?(File.join(dir, "000001.txt"))
      assert_includes stdout, "Rendered 2 frames"
    end
  end
end

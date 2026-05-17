# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require "open3"

class TestHeadlessC < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_headless_backend_outputs_stable_trace
    workdir = File.join(ROOT, ".spanim", "test")
    FileUtils.mkdir_p(workdir)
    binary = File.join(workdir, "headless_fixture")
    command = [
      ENV.fetch("CC", "cc"),
      "-I", File.join(ROOT, "native"),
      File.join(ROOT, "test", "fixtures", "headless_fixture.c"),
      File.join(ROOT, "native", "sp2d_headless.c"),
      "-lm",
      "-o", binary
    ]
    stdout, stderr, status = Open3.capture3(*command)
    assert status.success?, stderr + stdout

    stdout, stderr, status = Open3.capture3({ "SP2D_HEADLESS_FRAMES" => "2" }, binary)
    assert status.success?, stderr
    assert_equal expected_trace, stdout
  end

  private

  def expected_trace
    <<~TRACE
      init 320 240 fixture 30
      begin 0
      clear 1 2 3 255
      circle 10.00 20.00 5.00 4 5 6 255
      rect 1.00 2.00 3.00 4.00 7 8 9 255
      rect_lines 2.00 3.00 4.00 5.00 1.50 10 11 12 255
      line 0.00 1.00 2.00 3.00 2.50 13 14 15 255
      text hello 4.00 5.00 16 17 18 19 255
      end 0
      begin 1
      clear 1 2 3 255
      circle 10.00 20.00 5.00 4 5 6 255
      rect 1.00 2.00 3.00 4.00 7 8 9 255
      rect_lines 2.00 3.00 4.00 5.00 1.50 10 11 12 255
      line 0.00 1.00 2.00 3.00 2.50 13 14 15 255
      text hello 4.00 5.00 16 17 18 19 255
      end 1
      close
    TRACE
  end
end

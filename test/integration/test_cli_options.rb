# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require "tmpdir"
require_relative "support"

class TestCliOptions < Minitest::Test
  include SpanimIntegration

  def test_doctor_reports_spinel_commit_for_headless_backend
    require_spinel!

    stdout, stderr, status = run_command(
      RbConfig.ruby,
      bin_path,
      "doctor",
      "--backend", "headless",
      "--spinel", spinel_path
    )
    assert status.success?, stderr + stdout
    assert_includes stdout, "spanim doctor"
    assert_includes stdout, "git:"
    assert_includes stdout, "backend:"
  end

  def test_c_only_respects_custom_workdir
    require_spinel!

    Dir.mktmpdir do |dir|
      output = File.join(dir, "app.c")
      workdir = File.join(dir, "work")
      stdout, stderr, status = run_command(
        RbConfig.ruby,
        bin_path,
        "build",
        File.join(ROOT, "examples", "bouncing_ball.rb"),
        "--backend", "headless",
        "--spinel", spinel_path,
        "--workdir", workdir,
        "--c-only",
        "-o", output
      )
      assert status.success?, stderr + stdout
      assert File.file?(File.join(workdir, "app.concat.rb"))
      assert File.file?(File.join(workdir, "app.c"))
      assert_includes stdout, "Wrote #{File.join(workdir, "app.c")}"
    end
  end

  def test_raylib_backend_fails_before_c_compile_when_raylib_is_missing
    skip "raylib is installed" if raylib_available?
    require_spinel!

    stdout, stderr, status = run_command(
      RbConfig.ruby,
      bin_path,
      "build",
      File.join(ROOT, "examples", "bouncing_ball.rb"),
      "--backend", "raylib",
      "--spinel", spinel_path,
      "-o", File.join(ROOT, ".spanim", "test", "raylib_missing")
    )
    refute status.success?, stdout
    assert_includes stderr, "raylib backend requires pkg-config raylib"
    refute_includes stderr, "raylib.h"
  end

  private

  def raylib_available?
    _stdout, _stderr, status = Open3.capture3("pkg-config", "--exists", "raylib")
    status.success?
  rescue SystemCallError
    false
  end
end

# frozen_string_literal: true

require "fileutils"
require "open3"
require "rbconfig"

module SpanimIntegration
  ROOT = File.expand_path("../..", __dir__)

  def bin_path
    File.join(ROOT, "bin", "spanim")
  end

  def spinel_path
    ENV["SPINEL"] || File.expand_path("../spinel/spinel", ROOT)
  end

  def require_spinel!
    skip "Spinel executable not found" unless File.executable?(spinel_path)
  end

  def run_command(*command, env: {})
    Open3.capture3(env, *command)
  end

  def build_headless(example_path, output_path, extra_args: [])
    require_spinel!
    build_example(example_path, output_path, "headless", extra_args: extra_args)
  end

  def build_raylib(example_path, output_path, extra_args: [])
    require_spinel!
    build_example(example_path, output_path, "raylib", extra_args: extra_args)
  end

  def raylib_available?
    _stdout, _stderr, status = Open3.capture3("pkg-config", "--exists", "raylib")
    status.success?
  rescue SystemCallError
    false
  end

  private

  def build_example(example_path, output_path, backend, extra_args: [])
    command = [
      RbConfig.ruby,
      bin_path,
      "build",
      example_path,
      "--backend", backend,
      "--spinel", spinel_path,
      "-o", output_path
    ]
    command.concat(extra_args)
    run_command(*command)
  end
end

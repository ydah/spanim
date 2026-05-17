# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "support"

class TestExamplesHeadless < Minitest::Test
  include SpanimIntegration

  def test_all_examples_build_with_headless_backend
    Dir[File.join(ROOT, "examples", "*.rb")].sort.each do |example|
      name = File.basename(example, ".rb")
      binary = File.join(ROOT, ".spanim", "test", "examples", "#{name}_headless")
      FileUtils.rm_f(binary)

      stdout, stderr, status = build_headless(example, binary)
      assert status.success?, "#{example}\n#{stderr}#{stdout}"
      assert File.executable?(binary), "#{binary} was not created"
    end
  end
end

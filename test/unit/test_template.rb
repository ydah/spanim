# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"

$LOAD_PATH.unshift(File.expand_path("../../lib", __dir__))
require "spanim_cli/template"

class TestTemplate < Minitest::Test
  def test_writes_project_template
    Dir.mktmpdir do |dir|
      root = File.join(dir, "demo")
      SpanimCLI::Template.new(root).write

      assert File.file?(File.join(root, "examples", "main.rb"))
      assert File.file?(File.join(root, "spanim.yml"))
      assert File.file?(File.join(root, ".gitignore"))
      assert File.file?(File.join(root, "README.md"))
      assert_includes File.read(File.join(root, "examples", "main.rb")), "class MainScene"
    end
  end

  def test_refuses_to_overwrite_existing_files
    Dir.mktmpdir do |dir|
      root = File.join(dir, "demo")
      FileUtils.mkdir_p(File.join(root, "examples"))
      File.write(File.join(root, "examples", "main.rb"), "existing")

      error = assert_raises(SpanimCLI::SourceBundleError) do
        SpanimCLI::Template.new(root).write
      end
      assert_includes error.message, "file already exists"
    end
  end
end

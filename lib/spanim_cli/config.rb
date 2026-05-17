# frozen_string_literal: true

module SpanimCLI
  class Config
    attr_reader :root

    def initialize(root: File.expand_path("../..", __dir__))
      @root = root
    end

    def runtime_files
      [
        File.join(root, "runtime", "spanim_native.rb"),
        File.join(root, "runtime", "spanim_math.rb"),
        File.join(root, "runtime", "spanim_runtime.rb")
      ]
    end

    def native_dir
      File.join(root, "native")
    end

    def default_workdir
      File.join(root, ".spanim", "build")
    end

    def find_spinel(explicit_path = nil)
      return explicit_path if explicit_path && !explicit_path.empty?
      return ENV.fetch("SPINEL") if ENV.key?("SPINEL") && !ENV.fetch("SPINEL").empty?

      candidates = [
        File.join(root, "vendor", "spinel", "spinel"),
        File.expand_path("../spinel/spinel", root)
      ]
      candidates.each do |path|
        return path if File.executable?(path)
      end

      find_on_path("spinel")
    end

    def find_cc(explicit_path = nil)
      return explicit_path if explicit_path && !explicit_path.empty?

      ENV.fetch("CC", nil) || find_on_path("cc")
    end

    def spinel_dir(spinel_path)
      return nil if spinel_path.nil? || spinel_path.empty?

      expanded = if spinel_path.include?(File::SEPARATOR)
        File.expand_path(spinel_path, root)
      else
        resolved = find_on_path(spinel_path)
        resolved ? File.expand_path(resolved) : spinel_path
      end
      File.dirname(expanded)
    end

    private

    def find_on_path(name)
      ENV.fetch("PATH", "").split(File::PATH_SEPARATOR).each do |dir|
        path = File.join(dir, name)
        return path if File.executable?(path) && !File.directory?(path)
      end
      nil
    end
  end
end

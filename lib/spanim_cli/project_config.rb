# frozen_string_literal: true

require "yaml"
require "spanim_cli/source_bundle"

module SpanimCLI
  class ProjectConfig
    FILE_NAME = "spanim.yml"
    BUILD_KEYS = %w[backend output spinel spinel_dir workdir cc target].freeze

    attr_reader :root, :path

    def initialize(root)
      @root = root
      @path = File.join(root, FILE_NAME)
    end

    def build_options
      data = read
      source = data.fetch("build", data)
      BUILD_KEYS.each_with_object({}) do |key, options|
        next unless source.key?(key)

        options[key.tr("-", "_").to_sym] = source[key]
      end
    end

    private

    def read
      return {} unless File.file?(path)

      data = YAML.safe_load(File.read(path), permitted_classes: [], aliases: false)
      return {} if data.nil?
      raise SourceBundleError, "#{FILE_NAME} must contain a mapping" unless data.is_a?(Hash)

      stringify_keys(data)
    rescue Psych::Exception => e
      raise SourceBundleError, "failed to read #{FILE_NAME}: #{e.message}"
    end

    def stringify_keys(value)
      return value.each_with_object({}) { |(key, val), out| out[key.to_s] = stringify_keys(val) } if value.is_a?(Hash)

      value
    end
  end
end

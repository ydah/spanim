# frozen_string_literal: true

require "fileutils"
require "spanim_cli/source_bundle"

module SpanimCLI
  class Template
    attr_reader :root

    def initialize(root)
      @root = root
    end

    def write
      FileUtils.mkdir_p(File.join(root, "examples"))
      files = {
        "examples/main.rb" => main_example,
        "spanim.yml" => spanim_yml,
        ".gitignore" => gitignore,
        "README.md" => readme
      }
      existing = files.keys.map { |path| File.join(root, path) }.find { |path| File.exist?(path) }
      raise SourceBundleError, "file already exists: #{existing}" if existing

      files.each { |path, content| write_file(path, content) }
    end

    private

    def write_file(relative_path, content)
      path = File.join(root, relative_path)
      FileUtils.mkdir_p(File.dirname(path))
      File.write(path, content)
    end

    def main_example
      <<~RUBY
        class MainScene < Spanim::Scene
          def initialize
            @x = 80.0
            @vx = 160.0
            @background = Spanim::Color.rgb(18, 18, 24)
            @ball = Spanim::Color.rgb(90, 190, 140)
            @ink = Spanim::Color.rgb(240, 240, 245)
          end

          def update(t, dt)
            @x = @x + @vx * dt
            if @x > 740.0
              @x = 740.0
              @vx = -@vx
            elsif @x < 60.0
              @x = 60.0
              @vx = -@vx
            end
          end

          def draw(canvas)
            canvas.clear(@background)
            canvas.text("spanim", 24.0, 24.0, 28, @ink)
            canvas.circle(@x, 225.0, 28.0, @ball)
          end
        end

        Spanim.run(MainScene.new, 800, 450, "spanim", 60)
      RUBY
    end

    def gitignore
      <<~TEXT
        /.spanim/
        /build/
        *.o
        *.dSYM/
      TEXT
    end

    def spanim_yml
      <<~YAML
        build:
          backend: headless
          output: build/main_headless
      YAML
    end

    def readme
      <<~TEXT
        # spanim project

        Build the sample with the headless backend:

        ```sh
        ruby path/to/spanim/bin/spanim build examples/main.rb --backend headless --spinel path/to/spinel -o build/main_headless
        SP2D_HEADLESS_FRAMES=3 ./build/main_headless
        ```

        Build with raylib after installing raylib and pkg-config:

        ```sh
        ruby path/to/spanim/bin/spanim build examples/main.rb -o build/main
        ```
      TEXT
    end
  end
end

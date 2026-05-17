module Spanim
  module Key
    SPACE = 32
    LEFT = 263
    RIGHT = 262
    UP = 265
    DOWN = 264
  end

  class Color
    attr_accessor :r, :g, :b, :a

    def initialize(r, g, b, a)
      @r = r
      @g = g
      @b = b
      @a = a
    end

    def self.rgba(r, g, b, a)
      Color.new(r, g, b, a)
    end

    def self.rgb(r, g, b)
      Color.new(r, g, b, 255)
    end
  end

  class Scene
    def setup
    end

    def update(t, dt)
    end

    def draw(canvas)
    end
  end

  class Canvas
    def clear(color)
      SpanimNative.sp2d_clear(color.r, color.g, color.b, color.a)
    end

    def circle(x, y, radius, color)
      SpanimNative.sp2d_draw_circle(x, y, radius, color.r, color.g, color.b, color.a)
    end

    def rect(x, y, w, h, color)
      SpanimNative.sp2d_draw_rect(x, y, w, h, color.r, color.g, color.b, color.a)
    end

    def rect_lines(x, y, w, h, thickness, color)
      SpanimNative.sp2d_draw_rect_lines(x, y, w, h, thickness, color.r, color.g, color.b, color.a)
    end

    def line(x1, y1, x2, y2, thickness, color)
      SpanimNative.sp2d_draw_line(x1, y1, x2, y2, thickness, color.r, color.g, color.b, color.a)
    end

    def text(s, x, y, size, color)
      SpanimNative.sp2d_draw_text(s, x, y, size, color.r, color.g, color.b, color.a)
    end

    def texture(texture, x, y, scale, rotation, color)
      SpanimNative.sp2d_draw_texture(texture.id, x, y, scale, rotation, color.r, color.g, color.b, color.a)
    end

    def key_down(key)
      SpanimNative.sp2d_key_down(key)
    end

    def mouse_x
      SpanimNative.sp2d_mouse_x
    end

    def mouse_y
      SpanimNative.sp2d_mouse_y
    end
  end

  class Texture
    attr_accessor :id

    def initialize(id)
      @id = id
    end

    def self.load(path)
      Texture.new(SpanimNative.sp2d_load_texture(path))
    end

    def unload
      SpanimNative.sp2d_unload_texture(@id)
      @id = 0
    end
  end

  class Sound
    attr_accessor :id

    def initialize(id)
      @id = id
    end

    def self.load(path)
      Sound.new(SpanimNative.sp2d_load_sound(path))
    end

    def play
      SpanimNative.sp2d_play_sound(@id)
    end

    def stop
      SpanimNative.sp2d_stop_sound(@id)
    end

    def unload
      SpanimNative.sp2d_unload_sound(@id)
      @id = 0
    end
  end

  class App
    def initialize(scene, width, height, title, fps)
      @scene = scene
      @width = width
      @height = height
      @title = title
      @fps = fps
      @canvas = Canvas.new
    end

    def run
      SpanimNative.sp2d_init(@width, @height, @title, @fps)
      @scene.setup
      while SpanimNative.sp2d_should_close == false
        t = SpanimNative.sp2d_time
        dt = SpanimNative.sp2d_frame_time
        @scene.update(t, dt)
        SpanimNative.sp2d_begin_frame
        @scene.draw(@canvas)
        if SpanimNative.sp2d_render_enabled
          SpanimNative.sp2d_capture_frame
        end
        SpanimNative.sp2d_end_frame
      end
      SpanimNative.sp2d_close
    end
  end

  def self.run(scene, width, height, title, fps)
    app = App.new(scene, width, height, title, fps)
    app.run
  end
end

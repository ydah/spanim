class InputDemo < Spanim::Scene
  def initialize
    @bg = Spanim::Color.rgb(16, 18, 22)
    @idle = Spanim::Color.rgb(90, 150, 220)
    @active = Spanim::Color.rgb(245, 190, 85)
    @text = Spanim::Color.rgb(238, 240, 242)
    @x = 400.0
    @y = 225.0
  end

  def update(t, dt)
    @x = SpanimNative.sp2d_mouse_x
    @y = SpanimNative.sp2d_mouse_y
  end

  def draw(c)
    c.clear(@bg)
    c.text("input demo", 24.0, 24.0, 24, @text)
    if c.key_down(Spanim::Key::SPACE)
      c.circle(@x, @y, 34.0, @active)
    else
      c.circle(@x, @y, 28.0, @idle)
    end
  end
end

Spanim.run(InputDemo.new, 800, 450, "input demo", 60)

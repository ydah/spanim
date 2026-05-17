class ClockDemo < Spanim::Scene
  def initialize
    @bg = Spanim::Color.rgb(20, 22, 27)
    @ring = Spanim::Color.rgb(120, 145, 170)
    @hand = Spanim::Color.rgb(245, 200, 100)
    @text = Spanim::Color.rgb(238, 240, 242)
  end

  def draw(c)
    t = SpanimNative.sp2d_time
    phase = Spanim::Anim.ping_pong(t, 4.0)
    y = Spanim::Anim.lerp(160.0, 290.0, phase)
    c.clear(@bg)
    c.text("clock pulse", 24.0, 24.0, 24, @text)
    c.circle(400.0, 225.0, 120.0, @ring)
    c.line(400.0, 225.0, 400.0, y, 6.0, @hand)
  end
end

Spanim.run(ClockDemo.new, 800, 450, "clock", 60)

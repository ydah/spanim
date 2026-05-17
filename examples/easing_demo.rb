class EasingDemo < Spanim::Scene
  def initialize
    @bg = Spanim::Color.rgb(14, 19, 24)
    @track = Spanim::Color.rgb(70, 86, 100)
    @dot = Spanim::Color.rgb(90, 190, 140)
    @label = Spanim::Color.rgb(238, 240, 242)
  end

  def draw(c)
    t = Spanim::Anim.ping_pong(SpanimNative.sp2d_time, 2.0)
    x = Spanim::Anim.lerp(80.0, 720.0, Spanim::Ease.in_out_quad(t))
    c.clear(@bg)
    c.text("ease in_out_quad", 24.0, 24.0, 24, @label)
    c.line(80.0, 225.0, 720.0, 225.0, 4.0, @track)
    c.circle(x, 225.0, 24.0, @dot)
  end
end

Spanim.run(EasingDemo.new, 800, 450, "easing demo", 60)

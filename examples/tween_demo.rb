class TweenDemo < Spanim::Scene
  def initialize
    @bg = Spanim::Color.rgb(17, 18, 22)
    @start = Spanim::Color.rgb(80, 150, 240)
    @finish = Spanim::Color.rgb(245, 180, 85)
    @ink = Spanim::Color.rgb(238, 240, 242)
    @x = Spanim::TweenFloat.new(80.0, 720.0, 2.0, Spanim::EaseType::IN_OUT_CUBIC).loop.yoyo
    @color = Spanim::TweenColor.new(@start, @finish, 2.0, Spanim::EaseType::SMOOTHSTEP)
  end

  def draw(c)
    t = SpanimNative.sp2d_time
    c.clear(@bg)
    c.text("tween demo", 24.0, 24.0, 24, @ink)
    c.circle(@x.value(t), 225.0, 28.0, @color.value(Spanim::Anim.ping_pong(t, 2.0)))
  end
end

Spanim.run(TweenDemo.new, 800, 450, "tween demo", 60)

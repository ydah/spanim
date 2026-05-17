class BouncingBall < Spanim::Scene
  def initialize
    @x = 80.0
    @y = 225.0
    @vx = 180.0
    @radius = 28.0
    @bg = Spanim::Color.rgb(18, 18, 24)
    @ball = Spanim::Color.rgb(255, 120, 80)
    @white = Spanim::Color.rgb(240, 240, 245)
  end

  def update(t, dt)
    @x = @x + @vx * dt
    if @x > 760.0
      @x = 760.0
      @vx = -@vx
    elsif @x < 40.0
      @x = 40.0
      @vx = -@vx
    end
  end

  def draw(c)
    c.clear(@bg)
    c.text("Spinel 2D Animation", 24.0, 24.0, 24, @white)
    c.circle(@x, @y, @radius, @ball)
  end
end

Spanim.run(BouncingBall.new, 800, 450, "bouncing ball", 60)

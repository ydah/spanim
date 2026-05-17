class SpriteDemo < Spanim::Scene
  def initialize
    @bg = Spanim::Color.rgb(18, 20, 24)
    @tint = Spanim::Color.rgb(255, 255, 255)
    @ink = Spanim::Color.rgb(238, 240, 242)
  end

  def setup
    @texture = Spanim::Texture.load("assets/player.png")
  end

  def draw(c)
    c.clear(@bg)
    c.text("sprite demo", 24.0, 24.0, 24, @ink)
    c.texture(@texture, 360.0, 185.0, 2.0, 0.0, @tint)
  end
end

Spanim.run(SpriteDemo.new, 800, 450, "sprite demo", 60)

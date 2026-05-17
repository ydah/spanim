class AudioDemo < Spanim::Scene
  def initialize
    @bg = Spanim::Color.rgb(20, 18, 24)
    @ink = Spanim::Color.rgb(238, 240, 242)
    @pulse = Spanim::Color.rgb(245, 120, 120)
    @played = false
  end

  def setup
    @sound = Spanim::Sound.load("assets/click.wav")
  end

  def update(t, dt)
    if @played == false
      @sound.play
      @played = true
    end
  end

  def draw(c)
    c.clear(@bg)
    c.text("audio demo", 24.0, 24.0, 24, @ink)
    c.circle(400.0, 225.0, 32.0, @pulse)
  end
end

Spanim.run(AudioDemo.new, 800, 450, "audio demo", 60)

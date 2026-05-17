module Spanim
  module Anim
    def self.clamp01(x)
      if x < 0.0
        0.0
      elsif x > 1.0
        1.0
      else
        x
      end
    end

    def self.lerp(a, b, t)
      a + (b - a) * t
    end

    def self.ping_pong(t, duration)
      phase = (t % duration) / duration
      if phase < 0.5
        phase * 2.0
      else
        (1.0 - phase) * 2.0
      end
    end
  end

  module Ease
    def self.linear(t)
      Anim.clamp01(t)
    end

    def self.smoothstep(t)
      x = Anim.clamp01(t)
      x * x * (3.0 - 2.0 * x)
    end

    def self.in_out_quad(t)
      x = Anim.clamp01(t)
      if x < 0.5
        2.0 * x * x
      else
        y = -2.0 * x + 2.0
        1.0 - (y * y) / 2.0
      end
    end
  end
end

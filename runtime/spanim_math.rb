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

    def self.lerp_int(a, b, t)
      (a + (b - a) * t).to_i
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

    def self.in_sine(t)
      x = Anim.clamp01(t)
      1.0 - SpanimNative.sp2d_cos((x * 3.141592653589793) / 2.0)
    end

    def self.out_sine(t)
      x = Anim.clamp01(t)
      SpanimNative.sp2d_sin((x * 3.141592653589793) / 2.0)
    end

    def self.in_out_cubic(t)
      x = Anim.clamp01(t)
      if x < 0.5
        4.0 * x * x * x
      else
        y = -2.0 * x + 2.0
        1.0 - (y * y * y) / 2.0
      end
    end

    def self.elastic(t)
      x = Anim.clamp01(t)
      if x == 0.0
        0.0
      elsif x == 1.0
        1.0
      else
        y = x * 10.0 - 10.0
        -(2.0 ** y) * SpanimNative.sp2d_sin((x * 10.0 - 10.75) * 2.0943951023931953)
      end
    end
  end

  module EaseType
    LINEAR = 0
    SMOOTHSTEP = 1
    IN_OUT_QUAD = 2
    IN_SINE = 3
    OUT_SINE = 4
    IN_OUT_CUBIC = 5
    ELASTIC = 6
  end

  class TweenFloat
    def initialize(from, to, duration, ease_type)
      @from = from
      @to = to
      @duration = duration
      @ease_type = ease_type
      @delay = 0.0
      @looping = false
      @yoyo = false
    end

    def delay(seconds)
      @delay = seconds
      self
    end

    def loop
      @looping = true
      self
    end

    def yoyo
      @yoyo = true
      self
    end

    def value(t)
      Anim.lerp(@from, @to, eased(progress(t)))
    end

    def progress(t)
      local = t - @delay
      if local <= 0.0
        0.0
      elsif @looping
        phase = (local % @duration) / @duration
        if @yoyo && phase > 0.5
          (1.0 - phase) * 2.0
        elsif @yoyo
          phase * 2.0
        else
          phase
        end
      else
        Anim.clamp01(local / @duration)
      end
    end

    def eased(t)
      if @ease_type == EaseType::SMOOTHSTEP
        Ease.smoothstep(t)
      elsif @ease_type == EaseType::IN_OUT_QUAD
        Ease.in_out_quad(t)
      elsif @ease_type == EaseType::IN_SINE
        Ease.in_sine(t)
      elsif @ease_type == EaseType::OUT_SINE
        Ease.out_sine(t)
      elsif @ease_type == EaseType::IN_OUT_CUBIC
        Ease.in_out_cubic(t)
      elsif @ease_type == EaseType::ELASTIC
        Ease.elastic(t)
      else
        Ease.linear(t)
      end
    end
  end

  class TweenColor
    def initialize(from, to, duration, ease_type)
      @r = TweenFloat.new(from.r, to.r, duration, ease_type)
      @g = TweenFloat.new(from.g, to.g, duration, ease_type)
      @b = TweenFloat.new(from.b, to.b, duration, ease_type)
      @a = TweenFloat.new(from.a, to.a, duration, ease_type)
    end

    def value(t)
      Color.rgba(@r.value(t).to_i, @g.value(t).to_i, @b.value(t).to_i, @a.value(t).to_i)
    end
  end

  class Timeline
    def initialize
      @tweens = []
    end

    def add(tween)
      @tweens << tween
      @tweens.length - 1
    end

    def value(index, t)
      @tweens[index].value(t)
    end
  end
end

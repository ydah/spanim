# frozen_string_literal: true

require "minitest/autorun"

module SpanimNative
  def self.sp2d_sin(x)
    Math.sin(x)
  end

  def self.sp2d_cos(x)
    Math.cos(x)
  end
end

require_relative "../../runtime/spanim_math"
require_relative "../../runtime/spanim_runtime"

class TestTween < Minitest::Test
  def test_tween_float_interpolates
    tween = Spanim::TweenFloat.new(10.0, 20.0, 2.0, Spanim::EaseType::LINEAR)
    assert_in_delta 10.0, tween.value(0.0)
    assert_in_delta 15.0, tween.value(1.0)
    assert_in_delta 20.0, tween.value(2.0)
  end

  def test_tween_float_loops_and_yoyos
    tween = Spanim::TweenFloat.new(0.0, 10.0, 2.0, Spanim::EaseType::LINEAR).loop.yoyo
    assert_in_delta 10.0, tween.value(1.0)
    assert_in_delta 5.0, tween.value(1.5)
  end

  def test_tween_color_interpolates_channels
    from = Spanim::Color.rgba(0, 10, 20, 30)
    to = Spanim::Color.rgba(100, 110, 120, 130)
    color = Spanim::TweenColor.new(from, to, 2.0, Spanim::EaseType::LINEAR).value(1.0)
    assert_equal [50, 60, 70, 80], [color.r, color.g, color.b, color.a]
  end
end

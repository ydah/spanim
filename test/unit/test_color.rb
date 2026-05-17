# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../runtime/spanim_math"
require_relative "../../runtime/spanim_runtime"

class TestColor < Minitest::Test
  def test_rgb_sets_alpha
    color = Spanim::Color.rgb(1, 2, 3)
    assert_equal 1, color.r
    assert_equal 2, color.g
    assert_equal 3, color.b
    assert_equal 255, color.a
  end

  def test_rgba_sets_channels
    color = Spanim::Color.rgba(4, 5, 6, 7)
    assert_equal [4, 5, 6, 7], [color.r, color.g, color.b, color.a]
  end

  def test_channels_are_mutable
    color = Spanim::Color.rgb(0, 0, 0)
    color.r = 200
    color.a = 128
    assert_equal [200, 0, 0, 128], [color.r, color.g, color.b, color.a]
  end
end

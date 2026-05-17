# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../runtime/spanim_math"

class TestEase < Minitest::Test
  def test_clamp01
    assert_in_delta 0.0, Spanim::Anim.clamp01(-1.0)
    assert_in_delta 0.4, Spanim::Anim.clamp01(0.4)
    assert_in_delta 1.0, Spanim::Anim.clamp01(2.0)
  end

  def test_lerp
    assert_in_delta 15.0, Spanim::Anim.lerp(10.0, 20.0, 0.5)
  end

  def test_ping_pong
    assert_in_delta 0.0, Spanim::Anim.ping_pong(0.0, 2.0)
    assert_in_delta 0.5, Spanim::Anim.ping_pong(0.5, 2.0)
    assert_in_delta 1.0, Spanim::Anim.ping_pong(1.0, 2.0)
    assert_in_delta 0.5, Spanim::Anim.ping_pong(1.5, 2.0)
  end

  def test_smoothstep
    assert_in_delta 0.0, Spanim::Ease.smoothstep(-1.0)
    assert_in_delta 0.5, Spanim::Ease.smoothstep(0.5)
    assert_in_delta 1.0, Spanim::Ease.smoothstep(2.0)
  end

  def test_in_out_quad
    assert_in_delta 0.0, Spanim::Ease.in_out_quad(0.0)
    assert_in_delta 0.5, Spanim::Ease.in_out_quad(0.5)
    assert_in_delta 1.0, Spanim::Ease.in_out_quad(1.0)
  end
end

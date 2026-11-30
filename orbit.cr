require "garnet-ecs"
require "garnet-math"

module Garnet::Examples::LanternQuay
  # The orbiting view around the traveler, on the camera entity.
  struct Orbit < Garnet::Component
    private DEFAULT_YAW   = 0.26_f32
    private DEFAULT_PITCH = 0.68_f32
    private TURN          = (2 * ::Math::PI).to_f32

    getter yaw : Float32
    getter pitch : Float32

    def initialize(@yaw = DEFAULT_YAW, @pitch = DEFAULT_PITCH)
    end

    def rotate(horizontal : Float32, vertical = 0_f32) : Nil
      @yaw = (yaw + horizontal) % TURN
      @pitch = (pitch + vertical).clamp(0.52_f32, 1.22_f32)
    end

    def reset : Nil
      @yaw = DEFAULT_YAW
      @pitch = DEFAULT_PITCH
    end

    # Maps a screen-relative stick direction to world X/Z.
    def movement(x : Float32, z : Float32) : Garnet::Math::Vec3
      scale = {::Math.sqrt(x*x + z*z), 1_f32}.max
      sine, cosine = ::Math.sin(yaw), ::Math.cos(yaw)
      Garnet::Math::Vec3.new((x * cosine + z * sine) / scale, 0_f32, (z * cosine - x * sine) / scale)
    end

    # Inverse of `#movement`: the stick direction that walks along world X/Z.
    def steering(x : Float32, z : Float32) : Tuple(Float32, Float32)
      sine, cosine = ::Math.sin(yaw), ::Math.cos(yaw)
      {(x * cosine - z * sine).to_f32, (x * sine + z * cosine).to_f32}
    end

    def view(feet : Garnet::Math::Vec3, *, lower_player = 0_f32) : Garnet::Math::Mat4
      focus = feet + Garnet::Math::Vec3.new(0_f32, 0.95_f32, 0_f32)
      rise = ::Math.sin(pitch)
      planar = ::Math.cos(pitch)
      direction = Garnet::Math::Vec3.new(::Math.sin(yaw) * planar, rise, ::Math.cos(yaw) * planar)
      matrix = Garnet::Math::Mat4
      matrix.identity.translate(0_f32, -lower_player, 0_f32) * matrix.look_at(focus + direction * 25_f32, focus)
    end
  end
end

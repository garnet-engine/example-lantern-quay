require "garnet-physics3d"
require "./island"

module Garnet::Examples::LanternQuay
  class CollisionSpace
    private alias P = Garnet::Physics3D
    private RADIUS      = 0.23_f32
    private HALF_HEIGHT = 0.52_f32
    private BODY_OFFSET = V.new(0_f32, HALF_HEIGHT + RADIUS, 0_f32)
    private SPEED       = 3.7_f32

    @world : P::World
    @player : P::Body?
    @motor = P::CharacterMotor.new(SPEED)

    def initialize(seconds : Float32)
      @world = P::World.new(seconds)
      # The coast and room boundaries enclose a level walking surface.
      # Keep the floor one contact margin below the sprite's visual origin.
      box(0_f32, -0.51_f32, 0_f32, 100_f32, 1_f32, 100_f32)
    end

    def place_player(feet : V) : Nil
      remove_player
      @player = @world.capsule(:kinematic, HALF_HEIGHT, RADIUS, at: feet + BODY_OFFSET)
      @motor = P::CharacterMotor.new(SPEED)
      refresh
    end

    def remove_player : Nil
      if body = @player
        @world.remove(body)
      end
      @player = nil
    end

    def move_player(x : Float32, z : Float32) : V
      body = @player.not_nil!
      @motor.update(@world, body, x, -z)
      @world.step
      @world.position(body) - BODY_OFFSET
    end

    def box(x, y, z, width, height, depth) : Nil
      @world.box(:fixed, V.new(width.to_f32 / 2, height.to_f32 / 2, depth.to_f32 / 2), at: V.new(x.to_f32, y.to_f32, z.to_f32))
    end

    def trunk(x : Float32, z : Float32, radius : Float32, height : Float32) : Nil
      @world.capsule(:fixed, height / 2 - radius, radius, at: V.new(x, height / 2, z))
    end

    def mesh(positions : Indexable(V), indices : Indexable(UInt32)) : Nil
      @world.triangle_mesh(positions, indices)
    end

    # Vertical strips stop the player at the terrain and pier edges.
    def boundary(outline : Array(Tuple(Float32, Float32))) : Nil
      vertices = [] of V
      indices = [] of UInt32
      outline.each do |(x, z)|
        vertices << V.new(x, -0.15_f32, z) << V.new(x, 1.1_f32, z)
      end
      outline.size.times do |i|
        a = (i * 2).to_u32
        b = ((i + 1) % outline.size * 2).to_u32
        indices.concat([a, b, a + 1, b, b + 1, a + 1])
      end
      mesh(vertices, indices)
    end

    def refresh : Nil
      @world.step
    end

    def close : Nil
      @world.close
    end
  end
end

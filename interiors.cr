require "./island_scenery"

module Garnet::Examples::LanternQuay
  class Scenery
    private INTERIOR_CLEAR = Color.new(0.012_f32, 0.021_f32, 0.026_f32, 1_f32)
    private POOL           = G::Fragment3D.new(
      glsl: "#version 330 core\nin vec3 worldPosition;\nuniform vec4 userParameters;\nout vec4 pixel;\n" +
            WATER_SHADING + "\nvoid main() { pixel = vec4(quayPool(worldPosition.xz, userParameters.x), 1.0); }",
      metal: "#define vec2 float2\n#define vec3 float3\n" + WATER_SHADING +
             "\nfragment float4 mesh3d_fragment(Mesh3DVertex input [[stage_in]], constant float4 &params [[buffer(4)]]) { " +
             "return float4(quayPool(input.world_position.xz, params.x), 1.0); }")
    private CRYSTAL = Model::Geometry.revolve([
      M::Vec2.new(0.29_f32, 0_f32), M::Vec2.new(0.36_f32, 0.24_f32),
      M::Vec2.new(0.27_f32, 0.76_f32), M::Vec2.new(0.002_f32, 1_f32),
    ], sides: 5)
    @cave_water : Entity?
    @pool_mesh : G::Mesh3D?

    private def interior(kind : RoomKind) : Entity
      @rooms[kind] ||= build_interior(kind)
    end

    private def build_interior(kind : RoomKind) : Entity
      # Rooms are built on first entry, from a system, where `World#create`
      # is not allowed: build the subtree detached and adopt it.
      root = Entity.new
      root << S::Scene3DRoot.new
      @collider_build = space = @collisions.space(kind)
      if kind.cave?
        crystal_cavern(root)
      else
        furnish_room(root, kind)
      end
      root << S::Drawables3D.new(batch_boxes(@static))
      space.refresh
      @world.adopt(root)
      root
    ensure
      @static.clear
      @collider_build = nil
    end

    private def furnish_room(root : Entity, kind : RoomKind) : Nil
      oak = textured(@wood, Color.new(0.71_f32, 0.55_f32, 0.37_f32, 1_f32))
      clay = textured(@plaster, Color.new(0.69_f32, 0.46_f32, 0.29_f32, 1_f32), normal_scale: 0.20_f32)
      cream = textured(@plaster, Color.new(0.92_f32, 0.77_f32, 0.55_f32, 1_f32), normal_scale: 0.21_f32)
      floor = kind.lighthouse? || kind.mill? ? @stone : oak
      box(0, -0.18, 0, 10.0, 0.38, 8.45, @stone)
      @static << G::Draw3D.new(ground(9.8, 8.3, 5, 4), Matrix.identity.translate(0_f32, 0.025_f32, 0_f32), material: floor)
      box(0, 1.32, -4.1, 10.0, 2.62, 0.24, kind.barn? ? oak : cream)
      box(0, 2.57, -4.1, 10.08, 0.18, 0.36, @wood)
      [-4.85_f32, 4.85_f32].each do |x|
        box(x, 0.62, 0, 0.22, 1.23, 8.28, kind.barn? ? oak : cream)
        box(x, 1.27, 0, 0.32, 0.13, 8.45, @wood)
        [-4.0_f32, -1.35_f32, 1.37_f32, 4.06_f32].each do |z|
          h = z < -3_f32 ? 2.6_f32 : 1.37_f32
          box(x, h / 2, z, 0.29, h, 0.26, @wood)
        end
        box(x * 0.60_f32, 0.17, 4.11, 3.78, 0.33, 0.20, @wood)
      end
      box(0, 0.08, 4.28, 1.45, 0.16, 0.43, @stone)
      box(0, 0.049, 3.57, 1.58, 0.06, 1.16, clay)
      [-0.90_f32, 0.90_f32].each do |x|
        box(x, 0.74, 4.10, 0.13, 1.48, 0.20, @wood)
        box(x, 1.48, 4.10, 0.27, 0.13, 0.26, @iron)
      end
      [-2.38_f32, 0_f32, 2.38_f32].each do |x|
        box(x, 1.30, -3.92, 0.15, 2.62, 0.15, @wood)
      end
      glass = emissive(Color.new(0.44_f32, 0.57_f32, 0.65_f32, 1_f32), Color.new(0.24_f32, 0.38_f32, 0.46_f32, 1_f32))
      [-1.45_f32, 2.89_f32].each do |x|
        box(x, 1.78, -3.94, 1.22, 1.02, 0.15, @wood)
        box(x, 1.78, -3.85, 0.90, 0.76, 0.06, glass)
        box(x, 1.78, -3.80, 0.07, 0.76, 0.08, @wood)
        box(x, 1.78, -3.80, 0.92, 0.07, 0.08, @wood)
        box(x, 1.25, -3.75, 1.32, 0.13, 0.31, @wood)
      end
      table(-3.35_f32, -1.27_f32, oak)
      case kind
      when .inn?
        counter = textured(@wood, Color.new(0.72_f32, 0.40_f32, 0.26_f32, 1_f32))
        box(0.45, 0.51, -3.25, 4.15, 1.02, 0.81, counter)
        box(0.45, 1.08, -3.25, 4.45, 0.16, 1.0, oak)
        7.times { |i| box(-1.07 + i * 0.49, 1.28, -3.39, 0.21, 0.31, 0.21, i.even? ? clay : cream) }
      when .barn?, .mill?
        crate_grid(1.78_f32, -3.26_f32)
        crate_grid(-3.97_f32, -3.23_f32)
        hay = textured(@meadow, Color.new(0.79_f32, 0.56_f32, 0.16_f32, 1_f32))
        [1.5_f32, 2.66_f32, 3.81_f32].each { |x| box(x, 0.32, -2.87, 1.02, 0.64, 0.85, hay, ry: x * 0.14_f32, solid: true) }
      when .workshop?, .lighthouse?
        box(0.21, 0.24, -2.91, 3.85, 0.46, 1.22, oak)
        box(0.21, 0.51, -2.91, 4.03, 0.13, 1.4, @wood)
        5.times do |i|
          box(-1.17 + 0.58 * i, 0.73, -3.13, 0.22, 0.28, 0.44, i.even? ? @iron : clay, ry: i * 0.14_f32)
        end
        if kind.lighthouse?
          box(-3.30, 0.85, -1.43, 1.40, 0.055, 0.57, cream, ry: 0.12_f32)
          3.times { |i| box(-3.4 + 0.13 * i, 0.89, -1.42, 0.036, 0.04, 0.46, clay, ry: 0.31_f32 * i) }
        end
      when .cottage?
        box(3.5, 0.33, -3.05, 1.68, 0.65, 1.7, oak)
        box(3.5, 0.71, -2.79, 1.52, 0.15, 1.2, clay)
        box(3.5, 0.76, -3.46, 1.37, 0.25, 0.37, cream)
        box(3.5, 0.66, -3.94, 1.77, 1.31, 0.12, @wood)
      else
      end
      lamp = emissive(Color.new(0.89_f32, 0.58_f32, 0.24_f32, 1_f32), EMBER)
      [-3.68_f32, 3.90_f32].each do |x|
        box(x, 1.8, -3.78, 0.33, 0.12, 0.44, @iron)
        box(x, 2.01, -3.70, 0.25, 0.31, 0.20, lamp)
        box(x, 2.19, -3.70, 0.36, 0.08, 0.31, @iron)
      end
      lights = [G::Light3D.point(V.new(-3.5_f32, 2.4_f32, -2.95_f32), 7.6_f32, EMBER, 5.7_f32),
                G::Light3D.point(V.new(3.75_f32, 2.25_f32, -2.55_f32), 7.25_f32, EMBER, 5.0_f32),
                G::Light3D.point(V.new(0_f32, 2.4_f32, 4.5_f32), 6.2_f32, Color.new(0.43_f32, 0.59_f32, 0.76_f32, 1_f32), 2.1_f32)]
      root << S::Environment3D.new(G::Environment3D.new(Color.new(0.28_f32, 0.21_f32, 0.17_f32, 1_f32), lights))
    end

    private def table(x, z, material) : Nil
      box(x, 0.78, z, 2.1, 0.16, 1.1, material)
      [-0.85_f32, 0.85_f32].each do |dx|
        [-0.43_f32, 0.43_f32].each { |dz| box(x + dx, 0.40, z + dz, 0.13, 0.8, 0.13, @wood) }
      end
    end

    private def crystal_cavern(root : Entity) : Nil
      slate = textured(@stone, Color.new(0.40_f32, 0.49_f32, 0.57_f32, 1_f32))
      basalt = textured(@stone, Color.new(0.27_f32, 0.34_f32, 0.45_f32, 1_f32))
      quartz = emissive(Color.new(0.22_f32, 0.71_f32, 0.82_f32, 1_f32), Color.new(0.06_f32, 0.51_f32, 0.65_f32, 1_f32))
      floor = Island::CAVE_FLOOR
      land_strip(floor, slate, y: 0_f32, tile: 2.35_f32)
      random = Random.new(9126_u64)
      floor.each_with_index do |(z, west, east), i|
        next if i == floor.size - 1
        [{west, -1_f32}, {east, 1_f32}].each do |(edge, side)|
          h = 1.4_f32 + random.rand.to_f32 * 1.7_f32
          boulder(edge + side * 0.54_f32, -0.18, z, 1.82, h, 2.68, i.even? ? slate : basalt, yaw: random.rand.to_f32 * 6_f32, lean: side * 0.18_f32)
          boulder(edge + side * 0.36_f32, -0.12, z + 1.34, 1.60, h * 0.75_f32, 1.7, basalt, yaw: i * 0.9_f32)
        end
      end
      6.times do |i|
        x = (i - 2.5_f32) * 1.42_f32
        boulder(x, -0.10, -6.35, 1.74, 2.2 + random.rand.to_f32 * 2.0, 1.9, i.even? ? basalt : slate, yaw: i * 0.92_f32, lean: (i % 3 - 1) * 0.26_f32)
      end
      [{-3.75_f32, -4.82_f32}, {0.35_f32, -4.82_f32}, {4.38_f32, -1.3_f32}, {3.84_f32, -4.1_f32}, {-4.2_f32, 1.2_f32}].each_with_index do |(x, z), i|
        boulder(x, -0.02, z, 1.1, 0.56, 0.95, basalt, yaw: i * 0.51_f32)
        4.times do |shard|
          size = 0.63_f32 + random.rand.to_f32 * 0.90_f32
          @static << G::Draw3D.new(CRYSTAL, Matrix.identity.translate(x + (shard - 1.5_f32) * 0.25_f32, 0.24_f32, z + random.rand.to_f32 * 0.35_f32)
            .rotate_y(shard * 0.96_f32).rotate_z((shard - 1.5_f32) * 0.28_f32).scale(0.48_f32, size, 0.48_f32), material: quartz)
        end
      end
      pool_bed = textured(@stone, Color.new(0.12_f32, 0.24_f32, 0.29_f32, 1_f32))
      basin = [{-4.40_f32, 2.23_f32, 4.74_f32}, {-3.67_f32, 1.80_f32, 5.18_f32}, {-1.45_f32, 1.81_f32, 5.22_f32}, {-0.83_f32, 2.22_f32, 4.68_f32}]
      land_strip(basin, pool_bed, y: 0.026_f32)
      water = Entity.new
      root << water
      @cave_water = water
      @pool_mesh = land_mesh(basin, 0.031_f32, 2.5_f32)
      5.times { |i| box(0, 0.039, 4.98 - i * 0.37, 1.95, 0.09, 0.31, @stone, ry: i * 0.026_f32) }
      lights = [G::Light3D.point(V.new(-3.50_f32, 1.35_f32, -4.81_f32), 6.8_f32, Color.new(0.20_f32, 0.70_f32, 0.78_f32, 1_f32), 5.6_f32),
                G::Light3D.point(V.new(3.95_f32, 1.48_f32, -2.45_f32), 7.6_f32, Color.new(0.17_f32, 0.55_f32, 1_f32, 1_f32), 6.7_f32),
                G::Light3D.point(V.new(0_f32, 1.42_f32, 4.42_f32), 6.4_f32, Color.new(0.89_f32, 0.65_f32, 0.38_f32, 1_f32), 3.1_f32)]
      root << S::Environment3D.new(G::Environment3D.new(Color.new(0.14_f32, 0.20_f32, 0.24_f32, 1_f32), lights))
    end

    private def update_pool : Nil
      if water = @cave_water
        water << S::MeshDrawable3D.new(@pool_mesh.not_nil!, G::Material3D.new(unlit: true, casts_shadow: false,
          program: POOL, parameters: StaticArray[@time, 0_f32, 0_f32, 0_f32]))
      end
    end

    private def emissive(tint, emission) : G::Material3D
      G::Material3D.new(tint: tint, physical: G::PhysicalMaterial3D.new(roughness: 0.31_f32, emission: emission))
    end
  end
end

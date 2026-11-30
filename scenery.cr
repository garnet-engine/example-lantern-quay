require "./town"
require "garnet-model"
require "garnet-graphics-stb"

module Garnet::Examples::LanternQuay
  alias G = Garnet::Graphics
  alias S = Garnet::Scene::Components
  alias M = Garnet::Math
  alias Matrix = M::Mat4
  alias Color = Garnet::Color

  class Scenery
    private WATER_SHADING = shore_shader + {{ read_file("#{__DIR__}/water.glsl") }}
    private WATER         = G::Fragment3D.new(
      glsl: "#version 330 core\nin vec3 worldPosition;\nuniform vec4 userParameters;\nout vec4 pixel;\n" +
            WATER_SHADING + "\nvoid main() { pixel = vec4(quayWater(worldPosition.xz, userParameters.x, userParameters.y, userParameters.z, userParameters.w), 1.0); }",
      metal: "#define vec2 float2\n#define vec3 float3\n" + WATER_SHADING +
             "\nfragment float4 mesh3d_fragment(Mesh3DVertex input [[stage_in]], constant float4 &params [[buffer(4)]]) { " +
             "return float4(quayWater(input.world_position.xz, params.x, params.y, params.z, params.w), 1.0); }")
    private REPEAT = G::Sampler3D.new(wrap_u: :repeat, wrap_v: :repeat)
    private BOX    = box_mesh
    private GABLE  = G::Mesh3D.new(
      G::Stream(Float32).new([-0.5_f32, 0_f32, 0_f32, 0.5_f32, 0_f32, 0_f32, 0_f32, 1_f32, 0_f32]),
      G::Stream(UInt32).new([0_u32, 1_u32, 2_u32]), uvs: G::Stream(Float32).new([0_f32, 1_f32, 1_f32, 1_f32, 0.5_f32, 0_f32]))
    private NIGHT_CLEAR = Color.new(0.014_f32, 0.026_f32, 0.055_f32, 1_f32)
    private DAY_CLEAR   = Color.new(0.098_f32, 0.157_f32, 0.186_f32, 1_f32)
    private STONE_TINT  = Color.new(0.91_f32, 0.98_f32, 0.99_f32, 1_f32)
    private EMBER       = Color.new(1_f32, 0.47_f32, 0.12_f32, 1_f32)
    private WOOD_TINT   = Color.new(0.49_f32, 0.59_f32, 0.65_f32, 1_f32)

    @world : World
    @collisions : Collisions
    @quest : Quest
    @whereabouts : Whereabouts
    @root : Entity
    @camera : Entity
    @shadow : Entity
    @rooms = {} of RoomKind => Entity
    @water : Entity
    @player : Entity
    @mill : Entity
    @foliage : G::Texture
    @plants = [] of Tuple(Entity, Int32, V, Float32)
    @plant_night : Bool?
    @people : Array(Entity)
    @actors : Tuple(G::Texture, G::Texture)
    @static = [] of G::Draw3D
    @collider_build : CollisionSpace?
    @lights = [] of Tuple(V, Float32)
    @lamps = [] of Tuple(V, Float32, Float32, Float32)
    @glow : Entity
    @lighting_state : Tuple(Bool, Int32, Int32)?
    @window_night : Bool?
    @stone : G::Material3D
    @plaster : G::Material3D
    @roof : G::Material3D
    @wood : G::Material3D
    @meadow : G::Material3D
    @iron = G::Material3D.new(tint: Color.new(0.11_f32, 0.15_f32, 0.17_f32, 1_f32),
      physical: G::PhysicalMaterial3D.new(metallic: 0.86_f32, roughness: 0.4_f32))
    # Seconds of game time, for the water, pool and windmill.
    @time = 0_f32

    def initialize(@world : World)
      @collisions = @world.resource(Collisions)
      @quest = @world.resource(Quest)
      @whereabouts = @world.resource(Whereabouts)
      @root = @world.spawn(Name.new("exterior"), S::Scene3DRoot.new)
      @camera = @world.first?(Orbit).not_nil![0]
      @player = @world.first?(Traveler).not_nil![0]
      @shadow = @world.create(@root)
      @water = @world.create(@root)
      @mill = @world.create(@root)
      @foliage = asset("foliage.png")
      @people = [] of Entity
      @world.query(Villager) { |entity, _| @people << entity }
      @people.each { |entity| @world.reparent(entity, @root) }
      @glow = @world.create(@root)
      @actors = {asset("traveler.png"), asset("villagers.png")}
      @stone = material("stone", STONE_TINT, 0.85_f32)
      @plaster = material("plaster", Color::WHITE, 0.92_f32)
      @roof = material("roof", Color.new(0.91_f32, 0.70_f32, 0.65_f32, 1_f32), 0.65_f32)
      @wood = material("wood", WOOD_TINT, 0.78_f32)
      @meadow = G::Material3D.new(texture: asset("meadow.jpg"), sampler: REPEAT,
        physical: G::PhysicalMaterial3D.new(roughness: 0.94_f32))
      # Components first added inside a system only appear at the phase
      # boundary, so seed the ones `present` replaces each frame.
      @camera << S::Camera3D.orthographic(18.6)
      @camera << S::Transform3D.new
      @camera << S::ScreenCamera3D.new(root: @root, clear_color: DAY_CLEAR)
      @player << S::Billboard3D.new(upright: true)
      @people.each { |entity| entity << S::Billboard3D.new(upright: true) }
      @shadow << S::Camera3D.orthographic(26_f32)
      @root << S::ShadowView3D.new(@shadow, G::RenderTarget.new(1024, 1024), bias: 0.0022_f32, strength: 0.80_f32)
      @water << S::Transform3D.new(position: V.new(0_f32, -0.28_f32, 0_f32))
      @collider_build = exterior = @collisions.space(nil)
      build
      exterior.refresh
      @collider_build = nil
      @world.create(@root) << S::Drawables3D.new(batch_boxes(@static))
      @static.clear
      update(@root)
    end

    # The root the traveler is drawn in: outdoors or the current room.
    # Interiors (and their collision furniture) are built on first entry.
    def current_root : Entity
      @whereabouts.room.try { |room| interior(room.kind) } || @root
    end

    # Animates the island and aims the camera (`quay.scenery`, PostUpdate).
    def advance(seconds : Float32) : Nil
      @time += seconds
      update(current_root)
    end

    # Points the camera at the traveler and shows its view (`quay.view`,
    # PrepareRender, before extraction).
    def present(screen : Garnet::Scene::Screen) : Nil
      return unless screen.visible?
      width, height = screen.pixel_width, screen.pixel_height
      room = @whereabouts.room
      aspect = width.to_f32 / height
      point = @player[S::Transform3D].position
      orbit = @camera[Orbit]
      if room
        size = room.kind.cave? ? 14.8_f32 : 11.8_f32
        @camera << S::Camera3D.orthographic({size, (size + 1.8_f32) / aspect}.max)
        view = orbit.view(point, lower_player: 1.15_f32)
        clear = INTERIOR_CLEAR
      else
        quay = ((point.z + 11_f32) / 4.2_f32).clamp(0_f32, 1_f32)
        @camera << S::Camera3D.orthographic({18.6_f32 + 1.8_f32 * quay, 28.0_f32 / aspect}.max)
        view = orbit.view(point, lower_player: 2.7_f32)
        clear = @quest.night? ? NIGHT_CLEAR : DAY_CLEAR
      end
      @camera << S::Transform3D.new(view.inverse_affine_3d?.not_nil!)
      @camera << S::ScreenCamera3D.new(root: current_root, clear_color: clear)
    end

    private def self.box_mesh : G::Mesh3D
      vertices = [
        {-0.5_f32, -0.5_f32, 0.5_f32}, {0.5_f32, -0.5_f32, 0.5_f32}, {0.5_f32, 0.5_f32, 0.5_f32}, {-0.5_f32, 0.5_f32, 0.5_f32},
        {0.5_f32, -0.5_f32, -0.5_f32}, {-0.5_f32, -0.5_f32, -0.5_f32}, {-0.5_f32, 0.5_f32, -0.5_f32}, {0.5_f32, 0.5_f32, -0.5_f32},
      ]
      positions = [] of Float32
      normals = [] of Float32
      uv = [] of Float32
      indices = [] of UInt32
      faces = [
        { {0, 1, 2, 3}, {0_f32, 0_f32, 1_f32} }, { {4, 5, 6, 7}, {0_f32, 0_f32, -1_f32} },
        { {1, 4, 7, 2}, {1_f32, 0_f32, 0_f32} }, { {5, 0, 3, 6}, {-1_f32, 0_f32, 0_f32} },
        { {3, 2, 7, 6}, {0_f32, 1_f32, 0_f32} }, { {5, 4, 1, 0}, {0_f32, -1_f32, 0_f32} },
      ]
      faces.each_with_index do |(face, normal), index|
        face.each { |corner| positions.concat(vertices[corner]); normals.concat(normal) }
        uv.concat([0_f32, 1_f32, 1_f32, 1_f32, 1_f32, 0_f32, 0_f32, 0_f32])
        start = (index * 4).to_u32
        indices.concat([start, start + 1, start + 2, start, start + 2, start + 3])
      end
      G::Mesh3D.new(G::Stream(Float32).new(positions), G::Stream(UInt32).new(indices),
        uvs: G::Stream(Float32).new(uv), normals: G::Stream(Float32).new(normals))
    end

    private def ground(width, depth, repeat_x, repeat_z) : G::Mesh3D
      x, z = width.to_f32 / 2_f32, depth.to_f32 / 2_f32
      a, b = repeat_x.to_f32, repeat_z.to_f32
      G::Mesh3D.new(G::Stream(Float32).new([-x, 0_f32, -z, -x, 0_f32, z, x, 0_f32, z, x, 0_f32, -z]),
        G::Stream(UInt32).new([0_u32, 1_u32, 2_u32, 0_u32, 2_u32, 3_u32]),
        uvs: G::Stream(Float32).new([0_f32, 0_f32, 0_f32, b, a, b, a, 0_f32]),
        normals: G::Stream(Float32).new([0_f32, 1_f32, 0_f32] * 4))
    end

    private WATER_MESH = G::Mesh3D.new(G::Stream(Float32).new([-70_f32, 0_f32, -70_f32, -70_f32, 0_f32, 70_f32,
                                                               70_f32, 0_f32, 70_f32, 70_f32, 0_f32, -70_f32]), G::Stream(UInt32).new([0_u32, 1_u32, 2_u32, 0_u32, 2_u32, 3_u32]))

    private def asset(name : String, *, linear = false) : G::Texture
      source = Content::FileSource.new(File.join(__DIR__, "assets", name))
      decoder = G::STBDecoder.new
      return G::Texture.load(source, decoder) unless linear
      image = source.open { |io| decoder.decode(io) }
      G::Texture.new(G::Image.new(image.width, image.height, image.pixels, image.row_stride, G::ColorSpace::Linear))
    end

    private def material(name, tint, roughness) : G::Material3D
      normal = G::MaterialMap3D.new(asset("#{name}-normal.png", linear: true), REPEAT)
      G::Material3D.new(tint: tint, texture: asset("#{name}.jpg"), sampler: REPEAT,
        physical: G::PhysicalMaterial3D.new(roughness: roughness, normal_map: normal, normal_scale: 0.38_f32))
    end

    private def box(x, y, z, w, h, d, mat : G::Material3D, *, rx = 0_f32, ry = 0_f32, rz = 0_f32, solid = false) : Nil
      transform = Matrix.identity.translate(x.to_f32, y.to_f32, z.to_f32).rotate_y(ry).rotate_x(rx).rotate_z(rz)
        .scale(w.to_f32, h.to_f32, d.to_f32)
      @static << G::Draw3D.new(BOX, transform, material: mat)
      if solid && (space = @collider_build)
        if rx == 0 && ry == 0 && rz == 0
          space.box(x, y, z, w, h, d)
        else
          collide_mesh(BOX, transform)
        end
      end
    end

    private def collide_mesh(mesh : G::Mesh3D, transform : Matrix) : Nil
      return unless space = @collider_build
      vertices = [] of V
      mesh.positions.to_a.each_slice(3, reuse: true) do |point|
        x, y, z, _ = transform.transform(point[0], point[1], point[2])
        vertices << V.new(x, y, z)
      end
      space.mesh(vertices, mesh.indices.to_a)
    end

    private def build : Nil
      coast
      ground_tint = Color.new(0.60_f32, 0.66_f32, 0.53_f32, 1_f32)
      commons = G::Material3D.new(tint: ground_tint, texture: @stone.texture, sampler: REPEAT, physical: @stone.physical)
      plaza = [{-7.75_f32, -14.3_f32, 5.6_f32}, {-5.9_f32, -16.85_f32, 8.60_f32},
               {-1_f32, -16.13_f32, 8.84_f32}, {3_f32, -16.13_f32, 8.82_f32}, {6.60_f32, -14.72_f32, 8.42_f32}]
      land_strip(plaza, commons, y: 0.010_f32)
      [
        {-3.6_f32, 3.72_f32, 24.5_f32, 2.05_f32},
        {0_f32, -0.3_f32, 3.05_f32, 7.98_f32},
        {4.65_f32, 0.32_f32, 3.4_f32, 3.2_f32},
      ].each_with_index do |(x, z, width, depth), index|
        @static << G::Draw3D.new(ground(width, depth, width / 2.3_f32, depth / 2.3_f32),
          Matrix.identity.translate(x, 0.012_f32 + index * 0.005_f32, z), material: @stone)
      end
      Island::BUILDINGS.each { |building| house(building) }
      lighthouse
      windmill
      green_spaces
      well
      pier
      stalls
      Island::SEAWALL.each do |z|
        box(8.79, 0.27, z, 0.34, 0.54, 1.24, @stone)
        box(8.79, 0.56, z, 0.43, 0.14, 1.27, @stone)
      end
      [{-4.2_f32, 3.55_f32}, {4.3_f32, 1.45_f32}, {-2.25_f32, -2.7_f32}, {7.9_f32, -1.75_f32}, {8.43_f32, 4.45_f32}].each do |(x, z)|
        lamp_post(x, z)
      end
      @static.concat(stacks)
      forest
      beach
      farms
      @plants.each { |(entity, _, _, _)| entity << S::Billboard3D.new(upright: true) }
    end

    private def house(b : Building) : Nil
      x, z, w, d, h = b.x, b.z, b.width, b.depth, b.height
      front = b.front
      rise = w * 0.38_f32
      rural = b.style == 3
      wall = rural ? G::Material3D.new(tint: Color.new(0.78_f32, 0.68_f32, 0.50_f32, 1_f32),
        texture: @plaster.texture, sampler: REPEAT, physical: @plaster.physical) : @plaster
      box(x, 0.21, z, w + 0.15, 0.42, d + 0.18, @stone)
      box(x, h / 2 + 0.2, z, w, h - 0.4, d, wall)
      @static << G::Draw3D.new(GABLE, Matrix.identity.translate(x, h - 0.02_f32, front).scale(w, rise, 1_f32), material: wall)
      @static << G::Draw3D.new(GABLE, Matrix.identity.translate(x, h - 0.02_f32, z - d / 2).scale(w, rise, 1_f32), material: wall)
      pitch = ::Math.atan(rise / (w / 2)).to_f32
      slope = ::Math.sqrt((w / 2) ** 2 + rise ** 2).to_f32 + 0.46_f32
      [-1_f32, 1_f32].each do |side|
        box(x + side * w / 4, h + rise / 2, z, slope, 0.19, d + 0.65, @roof, rz: -side * pitch)
        box(x + side * w / 4, h + rise / 2 - 0.075_f32, front + 0.29_f32, slope + 0.05, 0.17, 0.13, @wood, rz: -side * pitch)
        box(x + side * w / 2, h / 2, front + 0.02_f32, 0.19, h, 0.17, @wood)
        box(x + side * w / 2, h / 2, z, 0.12, 0.15, d + 0.09, @wood)
        box(x + side * w / 2, h - 0.12, z, 0.20, 0.18, d + 0.26, @wood)
        [-0.27_f32, 0.27_f32].each do |off|
          box(x + side * (w / 2 + 0.025_f32), h / 2, z + d * off, 0.11, h - 0.32, 0.15, @wood)
        end
      end
      box(x, h + rise + 0.07, z, 0.20, 0.20, d + 0.72, @wood)
      box(x, h - 0.11_f32, front + 0.07_f32, w + 0.16, 0.18, 0.22, @wood)
      box(x, 1.07, front + 0.075_f32, w + 0.04, 0.11, 0.14, @wood)
      box(x, 0.93, front + 0.07_f32, 0.89, 1.84, 0.12, @wood)
      box(x, 0.13, front + 0.37_f32, 1.18, 0.25, 0.65, @stone)
      box(x, 0.065, front + 0.68_f32, 1.35, 0.12, 0.43, @stone)
      box(x + 0.27, 0.87, front + 0.18, 0.075, 0.075, 0.08, @iron)
      side_window(x - w * 0.29, h * 0.61, front + 0.044_f32)
      side_window(x + w * 0.29, h * 0.61, front + 0.044_f32)
      side_window(x, h + rise * 0.28, front + 0.048_f32, width: 0.48_f32, height: 0.5_f32)
      box(x + w * 0.23, h + rise - 0.15, z - d * 0.22, 0.46, 1.43, 0.53, @stone)
      box(x + w * 0.23, h + rise + 0.62, z - d * 0.22, 0.61, 0.17, 0.65, @stone)
      if b.style == 1 || b.style == 2
        canvas = solid(b.style == 1 ? Color.new(0.13_f32, 0.33_f32, 0.23_f32, 1_f32) : Color.new(0.53_f32, 0.22_f32, 0.15_f32, 1_f32))
        awning(x, 2.05_f32, front + 0.58_f32, 2.2_f32, canvas)
      end
    end

    private def side_window(x, y, z, *, width = 0.64_f32, height = 0.82_f32) : Nil
      x, y, z = x.to_f32, y.to_f32, z.to_f32
      box(x, y, z, width + 0.14, height + 0.13, 0.095, @wood)
      @lamps << {V.new(x, y, z + 0.057_f32), width, height, 0.035_f32}
      box(x, y - height / 2, z + 0.09, width + 0.31, 0.11, 0.23, @wood)
      box(x, y + height / 2, z + 0.07, width + 0.13, 0.10, 0.17, @wood)
      box(x, y, z + 0.084, 0.044, height, 0.051, @wood)
      box(x, y + 0.045, z + 0.084, width, 0.049, 0.056, @wood)
      [-(width / 2 + 0.14), width / 2 + 0.14].each do |offset|
        box(x + offset, y, z + 0.026, 0.20, height * 0.91, 0.095, @wood, ry: (offset > 0 ? -0.34_f32 : 0.34_f32))
      end
    end

    private def awning(x, y, z, w, canvas) : Nil
      off_white = solid(Color.new(0.75_f32, 0.59_f32, 0.38_f32, 1_f32))
      9.times do |i|
        horizontal = x + (i - 4) * w / 9
        paint = i.even? ? canvas : off_white
        box(horizontal, y, z, w / 9 + 0.006, 0.08, 1.22, paint, rx: 0.22_f32)
        box(horizontal, y - 0.18, z + 0.57, w / 9 + 0.006, 0.20, 0.058, paint)
      end
      [x - w / 2, x + w / 2].each { |post| box(post, y / 2, z + 0.49, 0.11, y, 0.10, @wood, solid: true) }
    end

    private def lighthouse : Nil
      pillar = Model::Geometry.revolve([M::Vec2.new(0.78_f32, 0_f32), M::Vec2.new(0.73_f32, 0.24_f32),
                                        M::Vec2.new(0.52_f32, 3.2_f32), M::Vec2.new(0.77_f32, 3.49_f32)], sides: 14)
      @static << G::Draw3D.new(pillar, Matrix.identity.translate(0_f32, 3.9_f32, -5.6_f32), material: @plaster)
      box(0, 7.44, -5.6, 1.6, 0.26, 1.6, @iron)
      roof = Model::Geometry.revolve([M::Vec2.new(0.90_f32, 0_f32), M::Vec2.new(0.55_f32, 0.32_f32),
                                      M::Vec2.new(0.09_f32, 0.74_f32), M::Vec2.new(0_f32, 0.88_f32)], sides: 12)
      @static << G::Draw3D.new(roof, Matrix.identity.translate(0_f32, 8.51_f32, -5.6_f32), material: @roof)
      @lamps << {V.new(0_f32, 8.0_f32, -5.6_f32), 1.17_f32, 0.95_f32, 1.17_f32}
      [-0.62, 0.62].each do |x|
        [-6.22, -4.98].each { |z| box(x, 8.02, z, 0.09, 1.08, 0.09, @iron) }
      end
      @lights << {V.new(0_f32, 8.1_f32, -4.4_f32), 10_f32}
    end

    private def windmill : Nil
      cloth = solid(Color.new(0.78_f32, 0.63_f32, 0.37_f32, 1_f32))
      beam = @wood
      blades = [] of G::Draw3D
      four = ::Math::PI.to_f32 / 2
      4.times do |index|
        rotation = Matrix.identity.rotate_z(index * four)
        blades << G::Draw3D.new(BOX, rotation.translate(0_f32, 0.93_f32, 0_f32).scale(0.085_f32, 1.90_f32, 0.08_f32), material: beam)
        blades << G::Draw3D.new(BOX, rotation.translate(0.20_f32, 1.26_f32, 0.003_f32)
          .rotate_z(-0.10_f32).scale(0.34_f32, 1.10_f32, 0.034_f32), material: cloth)
        4.times do |rib|
          blades << G::Draw3D.new(BOX, rotation.translate(0.19_f32, 0.86_f32 + rib * 0.27_f32, 0.028_f32)
            .scale(0.39_f32, 0.042_f32, 0.045_f32), material: beam)
        end
      end
      blades << G::Draw3D.new(BOX, Matrix.identity.scale(0.27_f32, 0.27_f32, 0.22_f32), material: @iron)
      @mill << S::Drawables3D.new(blades)
    end

    private def green_spaces : Nil
      soil = solid(Color.new(0.086_f32, 0.121_f32, 0.073_f32, 1_f32))
      Island::PLANTER_TREES.each do |x, z, size|
        box(x, 0.075, z, 1.34, 0.16, 1.17, @stone)
        box(x, 0.157, z, 1.16, 0.065, 0.99, soil)
        @plants << {@world.create(@root), 0, V.new(x, 0.18_f32, z), size}
      end
      Island::PLANTERS.each_with_index do |(x, z), i|
        box(x, 0.15, z, 0.72, 0.31, 0.62, @wood)
        box(x, 0.309, z, 0.59, 0.027, 0.51, soil)
        @plants << {@world.create(@root), 1 + i % 3, V.new(x, 0.32_f32, z), 0.86_f32 + (i % 3) * 0.11_f32}
      end
    end

    private def well : Nil
      x, z = Island::WELL
      rim = Model::Geometry.revolve([M::Vec2.new(0.73_f32, 0_f32), M::Vec2.new(0.77_f32, 0.11_f32),
                                     M::Vec2.new(0.68_f32, 0.52_f32), M::Vec2.new(0.75_f32, 0.59_f32),
                                     M::Vec2.new(0.73_f32, 0.71_f32), M::Vec2.new(0.51_f32, 0.71_f32),
                                     M::Vec2.new(0.51_f32, 0.2_f32)], sides: 18)
      @static << G::Draw3D.new(rim, Matrix.identity.translate(x, 0_f32, z), material: @stone)
      [-0.62, 0.62].each { |offset| box(x + offset, 1.21, z, 0.13, 2.14, 0.13, @wood) }
      box(x, 2.21, z, 1.39, 0.15, 0.17, @wood)
      box(x + 0.10, 2.24, z, 0.07, 0.11, 0.28, @iron)
      box(x + 0.1, 1.65, z, 0.031, 1.12, 0.031, @wood)
      box(x + 0.1, 1.08, z, 0.25, 0.27, 0.25, @wood)
    end

    private def pier : Nil
      23.times do |i|
        x = 8.65_f32 + i * 0.205_f32
        box(x, -0.045, 3.62, 0.194, 0.16, 2.25, @wood)
      end
      5.times do |i|
        x = 8.82_f32 + i * 1.06_f32
        [2.52_f32, 4.72_f32].each do |z|
          box(x, 0.20, z, 0.21, 1.34, 0.20, @wood, solid: true)
          box(x, 0.87, z, 0.25, 0.11, 0.25, @iron)
          box(x, 0.52, z, 0.25, 0.075, 0.24, @iron)
        end
      end
      hull = Model::Geometry.loft([
        [V.new(-1.48_f32, 0.16_f32, 0_f32), V.new(-0.65_f32, -0.09_f32, 0.46_f32), V.new(0.8_f32, -0.09_f32, 0.41_f32), V.new(1.37_f32, 0.12_f32, 0_f32), V.new(0.8_f32, -0.09_f32, -0.41_f32), V.new(-0.65_f32, -0.09_f32, -0.46_f32)],
        [V.new(-1.56_f32, 0.31_f32, 0_f32), V.new(-0.70_f32, 0.27_f32, 0.69_f32), V.new(0.95_f32, 0.26_f32, 0.60_f32), V.new(1.46_f32, 0.32_f32, 0_f32), V.new(0.95_f32, 0.26_f32, -0.60_f32), V.new(-0.70_f32, 0.27_f32, -0.69_f32)],
      ])
      @static << G::Draw3D.new(hull, Matrix.identity.translate(12.0_f32, -0.07_f32, 1.13_f32).rotate_y(0.19_f32), material: @wood)
      box(12.0, 0.09, 1.10, 1.94, 0.10, 0.79, @wood, ry: 0.18_f32)
      box(11.83, 0.94, 1.15, 0.105, 1.77, 0.10, @wood)
      box(12.51, 1.64, 1.15, 1.57, 0.08, 0.08, @wood)
      canvas = solid(Color.new(0.72_f32, 0.62_f32, 0.43_f32, 1_f32))
      @static << G::Draw3D.new(GABLE, Matrix.identity.translate(12.42_f32, 0.46_f32, 1.18_f32)
        .rotate_z(0.16_f32).scale(1.58_f32, 1.19_f32, 1_f32), material: canvas)
    end

    private def stalls : Nil
      x, z = -4.3_f32, 3.24_f32
      awning(x, 2.23_f32, z, 2.15_f32, solid(Color.new(0.09_f32, 0.29_f32, 0.18_f32, 1_f32)))
      box(x, 0.91, z, 2.0, 0.13, 0.79, @wood)
      @collider_build.try &.box(x, 0.49_f32, z, 2.0_f32, 0.98_f32, 0.79_f32)
      [x - 0.83, x + 0.83].each do |leg|
        [z - 0.30, z + 0.30].each { |depth| box(leg, 0.44, depth, 0.14, 0.90, 0.12, @wood) }
      end
      6.times do |i|
        sx = x - 0.72_f32 + i * 0.27_f32
        box(sx, 1.05, z + 0.04, 0.21, 0.16, 0.25, i.even? ? @iron : @stone, ry: i * 0.19_f32)
      end
    end

    private def lamp_post(x, z) : Nil
      box(x, 0.15, z, 0.31, 0.30, 0.31, @stone)
      box(x, 1.04, z, 0.115, 1.82, 0.115, @iron, solid: true)
      box(x, 1.98, z, 0.32, 0.10, 0.32, @iron)
      box(x, 2.35, z, 0.38, 0.11, 0.36, @iron)
      [-0.14, 0.14].each do |dx|
        [-0.14, 0.14].each { |dz| box(x + dx, 2.16, z + dz, 0.035, 0.34, 0.035, @iron) }
      end
      @lamps << {V.new(x, 2.16_f32, z), 0.24_f32, 0.31_f32, 0.24_f32}
      @lights << {V.new(x, 1.93_f32, z), 4.8_f32}
    end

    private def stacks : Array(G::Draw3D)
      barrel = Model::Geometry.revolve([
        M::Vec2.new(0.27_f32, 0_f32), M::Vec2.new(0.34_f32, 0.16_f32),
        M::Vec2.new(0.35_f32, 0.52_f32), M::Vec2.new(0.27_f32, 0.70_f32),
        M::Vec2.new(0_f32, 0.70_f32),
      ], sides: 14)
      band = Model::Geometry.revolve([M::Vec2.new(0.353_f32, -0.023_f32), M::Vec2.new(0.353_f32, 0.025_f32)], sides: 14)
      result = [] of G::Draw3D
      [-8.65_f32, 7.7_f32, -6.1_f32, 4.6_f32, 8.25_f32].zip([-3.10_f32, -2.48_f32, -6.18_f32, 3.28_f32, 3.65_f32]).each do |(x, z)|
        @collider_build.try &.trunk(x, z, 0.33_f32, 0.74_f32)
        result << G::Draw3D.new(barrel, Matrix.identity.translate(x, 0_f32, z), material: @wood)
        [0.2_f32, 0.47_f32].each { |h| result << G::Draw3D.new(band, Matrix.identity.translate(x, h, z), material: @iron) }
        crate = Matrix.identity.translate(x + 0.64_f32, 0.23_f32, z + 0.28_f32)
          .rotate_y(0.20_f32).scale(0.48_f32, 0.46_f32, 0.55_f32)
        result << G::Draw3D.new(BOX, crate, material: @wood)
        collide_mesh(BOX, crate)
      end
      result
    end

    private def solid(color) : G::Material3D
      G::Material3D.new(tint: color, physical: G::PhysicalMaterial3D.new(roughness: 0.77_f32))
    end

    private def update_lighting : Nil
      night = @quest.night?
      feet = @player[S::Transform3D].position
      center = V.new(feet.x, 0_f32, feet.z)
      sun = night ? V.new(-3_f32, 7_f32, -4_f32) : V.new(-6_f32, 8_f32, 5_f32)
      @shadow << S::Transform3D.new(Matrix.look_at(center + sun * 2.5_f32, center).inverse_affine_3d?.not_nil!)
      cell_x = (feet.x / 3_f32).floor.to_i
      cell_z = (feet.z / 3_f32).floor.to_i
      new_state = {night, cell_x, cell_z}
      return if @lighting_state == new_state
      @lighting_state = new_state
      light = G::Light3D.directional(sun, night ? Color.new(0.36_f32, 0.55_f32, 1_f32, 1_f32) : Color.new(1_f32, 0.81_f32, 0.59_f32, 1_f32), night ? 0.88_f32 : 1.6_f32)
      lights = [light]
      point = V.new((cell_x + 0.5_f32) * 3_f32, 1_f32, (cell_z + 0.5_f32) * 3_f32)
      local = @lights.sort_by { |(position, _)| (position - point).dot(position - point) }
      local.first(G::Environment3D::MAX_LIGHTS - 1).each do |(position, range)|
        lights << G::Light3D.point(position, range, EMBER, night ? 6.0_f32 : 1.25_f32)
      end
      base = night ? Color.new(0.16_f32, 0.21_f32, 0.34_f32, 1_f32) : Color.new(0.39_f32, 0.43_f32, 0.52_f32, 1_f32)
      sky = night ? Color.new(0.12_f32, 0.16_f32, 0.30_f32, 1_f32) : Color.new(0.27_f32, 0.30_f32, 0.34_f32, 1_f32)
      probe = G::DiffuseProbe3D.new(StaticArray[base, base, sky, Color::BLACK, base, base])
      fog = G::Fog3D.new(night ? NIGHT_CLEAR : DAY_CLEAR, 0.012_f32, -0.1_f32, 0.34_f32)
      @root << S::Environment3D.new(G::Environment3D.new(Color::BLACK, lights, nil, fog, diffuse_probe: probe))
      return if @window_night == night
      @window_night = night
      emission = night ? EMBER : Color.new(0.21_f32, 0.13_f32, 0.052_f32, 1_f32)
      dark_glass = Color.new(0.19_f32, 0.14_f32, 0.10_f32, 1_f32)
      mat = G::Material3D.new(tint: dark_glass, casts_shadow: false, physical: G::PhysicalMaterial3D.new(roughness: 0.25_f32, emission: emission))
      lit = @lamps.map do |(p, w, h, d)|
        G::Draw3D.new(BOX, Matrix.identity.translate(p.x, p.y, p.z).scale(w, h, d), material: mat)
      end
      @glow << S::Drawables3D.new(batch_boxes(lit))
    end

    private def update(root : Entity) : Nil
      # A room built this frame is adopted at the phase boundary; move the
      # traveler in once it belongs to the world.
      @world.reparent(@player, root) unless @player.parent == root || !@world.same?(root.world)
      cave = @whereabouts.room.try(&.kind.cave?)
      if root == @root
        update_outdoors
      elsif cave
        update_pool
      end
      traveler = @player[Traveler]
      walk = traveler.walking? ? traveler.walk_frame : 0
      tint = cave ? Color.new(0.60_f32, 0.80_f32, 0.9_f32, 1_f32) : nil
      place_actor(@player, @actors[0], walk % 3, walk // 3, nil, 2.03_f32, traveler.face_left?, tint: tint)
    end

    private def update_outdoors : Nil
      update_lighting
      orbit = @camera[Orbit]
      @water << S::MeshDrawable3D.new(WATER_MESH, G::Material3D.new(unlit: true, casts_shadow: false,
        program: WATER, parameters: StaticArray[@time, @quest.night? ? 1_f32 : 0_f32, orbit.yaw, orbit.pitch]))
      @mill << S::Transform3D.new(Matrix.identity.translate(5.2_f32, 3.18_f32, -2.05_f32).rotate_z(@time * 0.44_f32))
      if @plant_night != @quest.night?
        @plant_night = @quest.night?
        @plants.each do |(entity, slot, spot, size)|
          place_actor(entity, @foliage, slot % 2, slot // 2, spot, size, anchor_x: slot == 0 ? 0.34_f32 : 0.5_f32)
        end
      end
      @people.each do |entity|
        i = entity[Villager].index
        pose = ((@time * 1.55_f32 + i * 0.37_f32).to_i) % 2
        place_actor(entity, @actors[1], PEOPLE[i].sprite, pose, nil, 1.93_f32, i >= 3)
      end
    end

    # Gives *entity* a camera-facing sprite quad; *position*, if given, places it.
    private def place_actor(entity, texture, column, row, position : V?, size, flip = false, *, anchor_x = 0.5_f32, tint = nil) : Nil
      region = G::TextureRegion.new(texture, column * 256, row * 256, width: 256, height: 256)
      tint ||= @quest.night? ? Color.new(0.60_f32, 0.72_f32, 0.91_f32, 1_f32) : Color::WHITE
      # The mirrored local mesh retains the same centered foot anchor.
      scale_x = flip ? -size : size
      local = Matrix.identity.translate(-scale_x * anchor_x, size * 0.965_f32, 0_f32).scale(scale_x, size, 1_f32)
      style = G::Material3D.new(region: region, tint: tint, sampler: G::Sampler3D.new, alpha: :cutout, cutoff: 0.42_f32, unlit: true)
      entity << S::Drawables3D.new([G::Draw3D.new(G::Mesh3D::PLANE, local, material: style)])
      entity << S::Transform3D.new(position: position) if position
    end
  end

  # Builds the island scene and draws it through the traveler's camera.
  #
  # Systems: `quay.scenery` (PostUpdate, before transforms) animates water,
  # windmill, lighting and sprites; `quay.view` (PrepareRender, before
  # `scene.extract`) aims the camera and picks the root it shows.
  class Presentation
    include Garnet::Plugin

    def build(world : World) : Nil
      world.require_plugin(Town)
      world.require_plugin(Garnet::Scene::Plugin)
      world.add_resource(Scenery.new(world))
      world.schedule.add(:post_update, order: Garnet::Scene::TRANSFORM_ORDER - 50, name: "quay.scenery") do |w, seconds|
        w.resource(Scenery).advance(seconds)
      end
      world.schedule.add(:prepare_render, order: Garnet::Scene::EXTRACT_ORDER - 10, name: "quay.view") do |w, _|
        w.resource(Scenery).present(w.resource(Garnet::Scene::Screen))
      end
    end
  end
end

require "./scenery"

module Garnet::Examples::LanternQuay
  class Scenery
    private ROCK = Model::Geometry.revolve([
      M::Vec2.new(0.52_f32, -0.12_f32), M::Vec2.new(0.63_f32, 0.17_f32),
      M::Vec2.new(0.51_f32, 0.66_f32), M::Vec2.new(0.31_f32, 0.96_f32),
      M::Vec2.new(0.08_f32, 1.06_f32), M::Vec2.new(0_f32, 1.05_f32),
    ], sides: 7)
    private FIR = Model::Geometry.revolve([
      M::Vec2.new(0.17_f32, 0_f32), M::Vec2.new(0.72_f32, 0.09_f32),
      M::Vec2.new(0.59_f32, 0.24_f32), M::Vec2.new(0.34_f32, 0.63_f32),
      M::Vec2.new(0.01_f32, 1_f32),
    ], sides: 9)

    # Recreate the same shoreline in each backend's water fragment shader.
    private def self.shore_shader : String
      String.build do |io|
        io << "float quayShore(vec2 p) {\n"
        first = Island::SHORE.first
        last = Island::SHORE.last
        io << "if (p.y < #{first[0]}) return length(p - vec2(clamp(p.x, #{first[1]}, #{first[2]}), #{first[0]}));\n"
        (Island::SHORE.size - 1).times do |i|
          z0, west0, east0 = Island::SHORE[i]
          z1, west1, east1 = Island::SHORE[i + 1]
          io << "if (p.y <= #{z1}) { float t = (p.y - (#{z0})) / #{z1 - z0};\n"
          io << "float west = abs(p.x - mix(#{west0}, #{west1}, t)) * #{edge_scale(west1 - west0, z1 - z0)};\n"
          io << "float east = abs(p.x - mix(#{east0}, #{east1}, t)) * #{edge_scale(east1 - east0, z1 - z0)};\n"
          io << "return min(west, east); }\n"
        end
        io << "return length(p - vec2(clamp(p.x, #{last[1]}, #{last[2]}), #{last[0]})); }\n"
      end
    end

    private def self.edge_scale(dx, dz) : Float32
      dz / ::Math.sqrt(dx * dx + dz * dz)
    end

    private def batch_boxes(draws : Array(G::Draw3D)) : Array(G::Draw3D)
      source_xyz = BOX.positions.to_a
      source_normals = BOX.normals.not_nil!.to_a
      source_uv = BOX.uvs.not_nil!.to_a
      source_indices = BOX.indices.to_a
      clusters = {} of Tuple(G::Material3D, Int32, Int32) => Array(G::Draw3D)
      out = [] of G::Draw3D
      draws.each do |draw|
        if draw.mesh.positions.same?(BOX.positions)
          key = {draw.material, (draw.transform[0, 3] / 7_f32).floor.to_i, (draw.transform[2, 3] / 7_f32).floor.to_i}
          (clusters[key] ||= [] of G::Draw3D) << draw
        else
          out << draw
        end
      end
      clusters.each do |(material, _, _), group|
        if group.size == 1
          out << group.first
          next
        end
        positions = Array(Float32).new(source_xyz.size * group.size)
        normals = Array(Float32).new(source_normals.size * group.size)
        uv = Array(Float32).new(source_uv.size * group.size)
        indices = Array(UInt32).new(source_indices.size * group.size)
        group.each do |draw|
          offset = (positions.size // 3).to_u32
          inverse = draw.transform.inverse_affine_3d?.not_nil!
          BOX.vertex_count.times do |vertex|
            index = vertex * 3
            x, y, z, _ = draw.transform.transform(source_xyz[index], source_xyz[index + 1], source_xyz[index + 2])
            positions << x << y << z
            nx, ny, nz = source_normals[index], source_normals[index + 1], source_normals[index + 2]
            normal = V.new(inverse[0, 0] * nx + inverse[1, 0] * ny + inverse[2, 0] * nz,
              inverse[0, 1] * nx + inverse[1, 1] * ny + inverse[2, 1] * nz,
              inverse[0, 2] * nx + inverse[1, 2] * ny + inverse[2, 2] * nz).normalized
            normals << normal.x << normal.y << normal.z
          end
          uv.concat(source_uv)
          source_indices.each { |index| indices << offset + index }
        end
        mesh = G::Mesh3D.new(G::Stream(Float32).new(positions), G::Stream(UInt32).new(indices),
          uvs: G::Stream(Float32).new(uv), normals: G::Stream(Float32).new(normals))
        out << G::Draw3D.new(mesh, material: material)
      end
      out.sort_by(&.material.hash)
    end

    private def coast : Nil
      land_strip(Island::SHORE, @meadow, y: 0_f32, tile: 3.8_f32)
      sand = textured(@plaster, Color.new(0.83_f32, 0.62_f32, 0.36_f32, 1_f32), normal_scale: 0.17_f32)
      cliff = textured(@stone, Color.new(0.54_f32, 0.53_f32, 0.43_f32, 1_f32))
      outline = Island::SHORE.map { |(z, x, _)| V.new(x, 0_f32, z) }
      Island::SHORE.reverse_each { |(z, _, x)| outline << V.new(x, 0_f32, z) }
      outline << outline.first
      strip(outline.map { |p| {p, V.new(p.x, -0.51_f32, p.z)} }, cliff, wall: true)
      beach_inland = [{-21.05_f32, 10.52_f32}, {-18.50_f32, 6.10_f32}, {-14.00_f32, 4.85_f32},
                      {-10.0_f32, 5.50_f32}, {-7.25_f32, 11.15_f32}]
      beach_z = beach_inland.map(&.[0]) + Island::SHORE.map(&.[0]).select { |z| -21.05_f32 < z < -7.25_f32 }
      beach_profile = beach_z.sort.uniq.map do |z|
        after = beach_inland.index { |(row_z, _)| row_z >= z }.not_nil!.clamp(1, beach_inland.size - 1)
        za, xa = beach_inland[after - 1]
        zb, xb = beach_inland[after]
        east = Island.edges(Island::SHORE, z)[1] - 0.012_f32
        {z, {xa + (xb - xa) * ((z - za) / (zb - za)), east - 0.03_f32}.min, east}
      end
      land_strip(beach_profile, sand, y: 0.014_f32, tile: 3.55_f32)
    end

    private def land_strip(profile, material, *, y, tile = 2.5_f32) : Nil
      @static << G::Draw3D.new(land_mesh(profile, y, tile), material: material)
    end

    private def land_mesh(profile, y, tile) : G::Mesh3D
      rows = profile.map { |(z, west, east)| {V.new(west, y, z), V.new(east, y, z)} }
      strip_mesh(rows, tile, false)
    end

    private def strip(rows, material, *, tile = 2.5_f32, wall = false) : Nil
      @static << G::Draw3D.new(strip_mesh(rows, tile, wall), material: material)
    end

    private def strip_mesh(rows, tile, wall) : G::Mesh3D
      xyz = [] of Float32
      uv = [] of Float32
      ix = [] of UInt32
      distance = 0_f32
      rows.each_with_index do |(left, right), i|
        if i > 0
          along = left - rows[i - 1][0]
          distance += ::Math.sqrt(along.dot(along))
          a = ((i - 1) * 2).to_u32
          ix.concat([a, a + 2, a + 1, a + 1, a + 2, a + 3])
        end
        {left, right}.each do |v|
          xyz << v.x << v.y << v.z
          if wall
            uv << distance / tile << v.y / tile
          else
            uv << v.x / tile << v.z / tile
          end
        end
      end
      normals = wall ? nil : G::Stream(Float32).new([0_f32, 1_f32, 0_f32] * rows.size * 2)
      G::Mesh3D.new(G::Stream(Float32).new(xyz), G::Stream(UInt32).new(ix), uvs: G::Stream(Float32).new(uv), normals: normals)
    end

    private def road(coordinates, width, material, *, y) : Nil
      points = coordinates.map { |(x, z)| V.new(x, y, z) }
      2.times do
        rounded = [points.first]
        (points.size - 1).times do |i|
          a, b = points[i], points[i + 1]
          rounded << a * 0.78_f32 + b * 0.22_f32 << a * 0.22_f32 + b * 0.78_f32
        end
        rounded << points.last
        points = rounded
      end
      last = points.size - 1
      edges = points.map_with_index do |p, i|
        delta = (points[{i + 1, last}.min] - points[{i - 1, 0}.max]).normalized
        normal = V.new(-delta.z, 0_f32, delta.x) * (width * (0.5_f32 + 0.07_f32 * ::Math.sin(i * 1.37_f32)))
        {p + normal, p - normal}
      end
      strip(edges, material, tile: 2.6_f32)
    end

    private def textured(base : G::Material3D, tint, *, normal_scale = 0.30_f32, emission = Color::BLACK) : G::Material3D
      G::Material3D.new(texture: base.texture, tint: tint, sampler: REPEAT,
        physical: G::PhysicalMaterial3D.new(roughness: 0.81_f32, normal_map: base.physical.try(&.normal_map),
          normal_scale: normal_scale, emission: emission))
    end

    private def forest : Nil
      gravel = textured(@stone, Color.new(0.69_f32, 0.53_f32, 0.29_f32, 1_f32), normal_scale: 0.24_f32)
      road(Island::FOREST_ROAD, 1.62_f32, gravel, y: 0.027_f32)
      path = textured(@plaster, Color.new(0.58_f32, 0.46_f32, 0.23_f32, 1_f32), normal_scale: 0.15_f32)
      road(Island::BEACH_ROAD, 1.35_f32, path, y: 0.032_f32)
      needles = [Color.new(0.11_f32, 0.22_f32, 0.11_f32, 1_f32), Color.new(0.16_f32, 0.27_f32, 0.12_f32, 1_f32),
                 Color.new(0.22_f32, 0.29_f32, 0.12_f32, 1_f32)].map { |tint| textured(@meadow, tint) }
      random = Random.new(32147_u64)
      Island::TREES.each_with_index do |(x, z), index|
        height = 3.25_f32 + 1.8_f32 * random.rand.to_f32
        if index % 3 == 0
          @plants << {@world.create(@root), 0, V.new(x, 0.03_f32, z), height * 1.08_f32}
        else
          width = 0.88_f32 + 0.41_f32 * random.rand.to_f32
          yaw = random.rand.to_f32 * 6.28_f32
          box(x, height * 0.17_f32, z, 0.25, height * 0.34_f32, 0.24, @wood, ry: yaw)
          3.times do |layer|
            taper = width * (1_f32 - layer * 0.225_f32)
            @static << G::Draw3D.new(FIR, Matrix.identity.translate(x, height * (0.21_f32 + 0.225_f32 * layer), z)
              .rotate_y(yaw + 0.71_f32 * layer).scale(taper, height * 0.39_f32, taper), material: needles[(index + layer) % 3])
          end
        end
        if index.even?
          shrub = V.new(x + 0.5_f32, 0.03_f32, z + 0.31_f32)
          @plants << {@world.create(@root), 1 + index % 3, shrub, 0.86_f32 + 0.4_f32 * random.rand.to_f32}
        end
      end
      lamp_post(-3.48_f32, -8.2_f32)
      lamp_post(-9.36_f32, -15.1_f32)
      lamp_post(-15.45_f32, -23.1_f32)
      waymarker(-4.12_f32, -8.6_f32)
      waymarker(-16.32_f32, -25.1_f32)
    end

    private def waymarker(x, z) : Nil
      box(x, 0.77, z, 0.15, 1.58, 0.13, @wood, solid: true)
      board = textured(@wood, Color.new(0.70_f32, 0.63_f32, 0.47_f32, 1_f32))
      box(x - 0.34, 1.45, z, 1.02, 0.24, 0.15, board, rz: 0.12_f32)
      box(x + 0.34, 1.10, z, 1.02, 0.24, 0.15, board, rz: -0.12_f32)
    end

    private def boulder(x, y, z, width, height, depth, material, *, yaw = 0_f32, lean = 0_f32) : Nil
      transform = Matrix.identity.translate(x.to_f32, y.to_f32, z.to_f32)
        .rotate_y(yaw).rotate_z(lean).scale(width.to_f32, height.to_f32, depth.to_f32)
      @static << G::Draw3D.new(ROCK, transform, material: material)
      collide_mesh(ROCK, transform)
    end

    private def beach : Nil
      rock = textured(@stone, Color.new(0.59_f32, 0.63_f32, 0.55_f32, 1_f32))
      pale = textured(@stone, Color.new(0.76_f32, 0.67_f32, 0.49_f32, 1_f32))
      dark = G::Material3D.new(tint: Color.new(0.012_f32, 0.021_f32, 0.027_f32, 1_f32), unlit: true)
      x = Island::CAVE_DOOR.position.x
      box(x, 1.05, -18.14, 2.71, 2.12, 0.20, dark, solid: true)
      [{-2.35_f32, 0.0_f32, 2.8_f32, 2.9_f32, 2.8_f32}, {-1.36_f32, 0.02_f32, 1.0_f32, 2.34_f32, 1.45_f32},
       {1.4_f32, 0.02_f32, 1.02_f32, 2.55_f32, 1.44_f32}, {2.23_f32, -0.03_f32, 2.7_f32, 2.94_f32, 2.85_f32},
       {-0.65_f32, 1.82_f32, 2.45_f32, 1.06_f32, 1.61_f32}, {0.72_f32, 1.88_f32, 2.6_f32, 1.13_f32, 1.65_f32}].each_with_index do |(dx, y, w, h, d), i|
        boulder(x + dx, y, -17.67, w, h, d, i.even? ? pale : rock, yaw: i * 0.71_f32, lean: (i % 3 - 1) * 0.13_f32)
      end
      [{7.7_f32, -19.6_f32, 4.75_f32, 4.01_f32}, {5.98_f32, -18.95_f32, 3.4_f32, 3.55_f32},
       {10.1_f32, -19.1_f32, 3.5_f32, 3.76_f32}, {10.88_f32, -17.8_f32, 2.12_f32, 1.98_f32},
       {12.8_f32, -15.5_f32, 1.16_f32, 0.80_f32}, {11.95_f32, -11.8_f32, 1.39_f32, 0.54_f32},
       {5.40_f32, -13.82_f32, 0.68_f32, 0.65_f32}, {13.9_f32, -13.05_f32, 0.66_f32, 0.28_f32}].each_with_index do |(px, z, w, h), i|
        boulder(px, 0_f32, z, w, h, w * 0.78_f32, i.even? ? rock : pale, yaw: i * 0.76_f32, lean: 0.13_f32)
      end
      plank = textured(@wood, Color.new(0.54_f32, 0.43_f32, 0.28_f32, 1_f32))
      5.times do |i|
        box(x, 0.025, -15.93_f32 - i * 0.32_f32, 1.15, 0.055, 0.30, plank, ry: (i - 2) * 0.045_f32)
      end
      lamp_post(6.82_f32, -15.78_f32)
    end

    private def farms : Nil
      soil = textured(@stone, Color.new(0.43_f32, 0.29_f32, 0.17_f32, 1_f32), normal_scale: 0.15_f32)
      stalk = solid(Color.new(0.32_f32, 0.24_f32, 0.063_f32, 1_f32))
      grain = solid(Color.new(0.68_f32, 0.50_f32, 0.15_f32, 1_f32))
      random = Random.new(7163_u64)
      [{-23.3_f32, -25.95_f32}, {-13.2_f32, -33.50_f32}].each do |(x, z)|
        box(x, 0.029, z, 4.5, 0.069, 3.3, soil)
        7.times do |row|
          rx = x + (row - 3) * 0.58_f32
          box(rx, 0.091, z, 0.45, 0.10, 3.22, soil)
          8.times do |plant|
            px = rx + (random.rand.to_f32 - 0.5_f32) * 0.36_f32
            pz = z + (plant - 3.5_f32) * 0.37_f32
            h = 0.38_f32 + random.rand.to_f32 * 0.31_f32
            lean = (random.rand.to_f32 - 0.5_f32) * 0.38_f32
            box(px, h / 2, pz, 0.037, h, 0.034, stalk, rz: lean)
            box(px - lean * h / 2, h, pz, 0.085, 0.19, 0.068, grain, rz: lean)
          end
        end
        [-2.28_f32, 2.28_f32].each do |offset|
          4.times do |i|
            dz = (i - 1.5_f32) * 1.07_f32
            box(x + offset, 0.42, z + dz, 0.14, 0.84, 0.15, @wood, solid: true)
          end
          [0.34_f32, 0.62_f32].each { |y| box(x + offset, y, z, 0.085, 0.10, 3.26, @wood, solid: true) }
        end
      end
      step = textured(@stone, Color.new(0.73_f32, 0.63_f32, 0.44_f32, 1_f32))
      road([{-22.8_f32, -26.95_f32}, {-18.2_f32, -26.35_f32}, {-12.8_f32, -26.35_f32}], 1.35_f32, step, y: 0.029_f32)
      lamp_post(-17.25_f32, -27.4_f32)
      lamp_post(-13.95_f32, -26.13_f32)
      lamp_post(-21.89_f32, -27.1_f32)
      crate_grid(-11.1_f32, -26.5_f32)
    end

    private def crate_grid(x, z) : Nil
      yellow = solid(Color.new(0.79_f32, 0.43_f32, 0.12_f32, 1_f32))
      3.times do |i|
        cx = x + i * 0.72_f32
        box(cx, 0.24, z, 0.62, 0.48, 0.57, @wood, solid: true)
        [-0.28_f32, 0.28_f32].each { |side| box(cx + side, 0.50, z, 0.055, 0.13, 0.60, @wood) }
        4.times { |j| box(cx + (j - 1.5_f32) * 0.13_f32, 0.48, z, 0.1, 0.15, 0.24, yellow, rz: j * 0.20_f32) }
      end
    end
  end
end

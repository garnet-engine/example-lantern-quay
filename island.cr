require "garnet-scene"

module Garnet::Examples::LanternQuay
  alias V = Garnet::Math::Vec3

  enum District
    Quay
    Forest
    Beach
    Farm

    def title : String
      case self
      in .quay?   then "Lantern Quay"
      in .forest? then "Brackenwood"
      in .beach?  then "Gullstrand"
      in .farm?   then "Alderwick Farms"
      end
    end
  end

  enum RoomKind
    Lighthouse
    Workshop
    Mill
    Inn
    Cottage
    Barn
    Cave
  end

  record Door, name : String, kind : RoomKind, position : V do
    def exit_z : Float32
      kind.cave? ? 4.65_f32 : 3.55_f32
    end
  end

  record Building, x : Float32, z : Float32, width : Float32, depth : Float32, height : Float32, style : Int32,
    name : String, room : RoomKind do
    def front : Float32
      z + depth / 2
    end

    def door : Door
      Door.new(name, room, V.new(x, 0_f32, front + 0.85_f32))
    end
  end

  module Island
    # Each row gives world z, west shore x and east shore x. Terrain and
    # walking limits share the same linear interpolation between rows.
    private SHORE_POINTS = [
      {-37_f32, -22_f32, -16_f32}, {-36_f32, -26_f32, -12_f32}, {-32_f32, -29_f32, -6_f32},
      {-28_f32, -28_f32, -4_f32}, {-25_f32, -26_f32, -1_f32}, {-21_f32, -23_f32, 11.2_f32},
      {-18.5_f32, -22_f32, 14.3_f32}, {-14_f32, -20_f32, 15.4_f32}, {-10_f32, -19_f32, 15_f32},
      {-7_f32, -18_f32, 11.5_f32}, {-3_f32, -17_f32, 8.9_f32}, {4_f32, -17_f32, 8.9_f32},
      {7_f32, -15.3_f32, 8.5_f32}, {9_f32, -9.8_f32, 6.6_f32}, {10_f32, -3.2_f32, 0.4_f32},
    ]
    SHORE = rounded_shore

    private def self.rounded_shore : Array(Tuple(Float32, Float32, Float32))
      rows = [SHORE_POINTS.first]
      (SHORE_POINTS.size - 1).times do |i|
        a = SHORE_POINTS[i]
        b = SHORE_POINTS[i + 1]
        [0.19_f32, 0.81_f32].each do |t|
          rows << {a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t}
        end
      end
      rows << SHORE_POINTS.last
      rows
    end

    # Source of `shaders/shore.slang`, the Slang module that recreates this
    # shoreline in the water fragment shaders: `quayShore(p)` is the distance
    # from world xz *p* to the nearest shore edge, using the same linear
    # interpolation between rows as terrain and walking limits. The spec keeps
    # the checked-in module equal to this text; after changing the shore, write
    # it to `shaders/shore.slang` and run `garnet shaders build`.
    def self.shore_slang : String
      String.build do |io|
        io << "// Generated from Island::SHORE by Island.shore_slang (island.cr). Do not edit.\n"
        io << "module shore;\n\n"
        io << "public float quayShore(float2 p) {\n"
        first = SHORE.first
        last = SHORE.last
        io << "    if (p.y < #{first[0]}) return length(p - float2(clamp(p.x, #{first[1]}, #{first[2]}), #{first[0]}));\n"
        (SHORE.size - 1).times do |i|
          z0, west0, east0 = SHORE[i]
          z1, west1, east1 = SHORE[i + 1]
          io << "    if (p.y <= #{z1}) {\n"
          io << "        float t = (p.y - (#{z0})) / #{z1 - z0};\n"
          io << "        float west = abs(p.x - lerp(#{west0}, #{west1}, t)) * #{edge_scale(west1 - west0, z1 - z0)};\n"
          io << "        float east = abs(p.x - lerp(#{east0}, #{east1}, t)) * #{edge_scale(east1 - east0, z1 - z0)};\n"
          io << "        return min(west, east);\n"
          io << "    }\n"
        end
        io << "    return length(p - float2(clamp(p.x, #{last[1]}, #{last[2]}), #{last[0]}));\n"
        io << "}\n"
      end
    end

    private def self.edge_scale(dx, dz) : Float32
      dz / ::Math.sqrt(dx * dx + dz * dz)
    end

    FOREST_ROAD = [
      {-2.55_f32, -6.7_f32}, {-2.55_f32, -7.7_f32}, {-4.75_f32, -10_f32}, {-8.5_f32, -12.5_f32},
      {-10.5_f32, -16_f32}, {-10_f32, -20_f32}, {-13.2_f32, -23_f32}, {-17.2_f32, -24.5_f32},
      {-18_f32, -28_f32}, {-18.2_f32, -32.5_f32},
    ]
    BEACH_ROAD = [{-2.55_f32, -7.7_f32}, {0.5_f32, -8.6_f32}, {4_f32, -9.2_f32}, {7.8_f32, -11.1_f32}, {8.3_f32, -13.7_f32}]
    CAVE_DOOR  = Door.new("Tideglass Cave", RoomKind::Cave, V.new(8.3_f32, 0_f32, -16.1_f32))
    CAVE_FLOOR = [{-6.5_f32, -3.6_f32, 3.6_f32}, {-4.25_f32, -5.2_f32, 5.2_f32}, {-1.65_f32, -5.8_f32, 5.81_f32},
                  {1.8_f32, -5.2_f32, 5.0_f32}, {4.65_f32, -4.16_f32, 4.22_f32}, {5.35_f32, -2.5_f32, 2.7_f32}]

    BUILDINGS = [
      Building.new(0_f32, -5.45_f32, 3.55_f32, 3.35_f32, 3.35_f32, 0, "Lighthouse", RoomKind::Lighthouse),
      Building.new(-5.3_f32, -3.9_f32, 4.25_f32, 3.2_f32, 2.75_f32, 1, "Carpenter's workshop", RoomKind::Workshop),
      Building.new(5.2_f32, -4.0_f32, 4.0_f32, 3.45_f32, 2.7_f32, 2, "Quay mill", RoomKind::Mill),
      Building.new(-7.1_f32, 1.55_f32, 3.0_f32, 3.5_f32, 2.5_f32, 2, "Sea Lantern Inn", RoomKind::Inn),
      Building.new(6.7_f32, 1.9_f32, 3.5_f32, 3.1_f32, 2.5_f32, 1, "Dockside cottage", RoomKind::Cottage),
      Building.new(-12.6_f32, -7.9_f32, 3.8_f32, 3.6_f32, 2.8_f32, 0, "Netmaker's house", RoomKind::Workshop),
      Building.new(-12.8_f32, -2.8_f32, 4.2_f32, 3.4_f32, 2.9_f32, 2, "West quay bakery", RoomKind::Mill),
      Building.new(-12.3_f32, 2.5_f32, 3.4_f32, 3.75_f32, 2.8_f32, 1, "Sailmaker's cottage", RoomKind::Cottage),
      Building.new(-7.2_f32, -8.45_f32, 3.5_f32, 2.8_f32, 2.5_f32, 0, "North gate lodge", RoomKind::Cottage),
      Building.new(-23.15_f32, -29.6_f32, 4.1_f32, 3.45_f32, 2.8_f32, 3, "Alderwick farmhouse", RoomKind::Cottage),
      Building.new(-13.0_f32, -29.35_f32, 4.95_f32, 4.1_f32, 3.15_f32, 3, "Harvest barn", RoomKind::Barn),
      Building.new(-20.6_f32, -34.1_f32, 3.5_f32, 2.9_f32, 2.45_f32, 3, "Orchard storehouse", RoomKind::Barn),
    ]
    DOORS = BUILDINGS.map(&.door) + [CAVE_DOOR]

    WELL          = {1.45_f32, -0.7_f32}
    PIER_FRONT    =  4.69_f32
    PIER_BACK     =  2.55_f32
    PIER_END      = 13.25_f32
    SEAWALL       = [-2.44_f32, -1.19_f32, 0.065_f32, 1.32_f32, 5.42_f32]
    PLANTER_TREES = [
      {-8.6_f32, -5.9_f32, 3.8_f32}, {-4.17_f32, -6.75_f32, 3.4_f32}, {3.2_f32, -7.1_f32, 3.8_f32},
      {-8.9_f32, 5.8_f32, 3.5_f32}, {4.18_f32, 5.93_f32, 3.3_f32},
    ]
    PLANTERS = [{-3.8_f32, -2.1_f32}, {2.2_f32, -3.35_f32}, {7.12_f32, -2.30_f32}, {-6.55_f32, 4.65_f32},
                {7.6_f32, 4.6_f32}, {-1.68_f32, 6.24_f32}, {2.06_f32, 6.30_f32}]

    # Trunks sit outside the roads. The same placements drive art and collision.
    TREES = [
      {-6.65_f32, -11.8_f32}, {-4.9_f32, -13.4_f32}, {-6.0_f32, -15.6_f32}, {-7.3_f32, -17.25_f32},
      {-7.9_f32, -19.8_f32}, {-11.3_f32, -22.4_f32}, {-9.7_f32, -23.5_f32}, {-8.15_f32, -25.1_f32},
      {-11.2_f32, -12.4_f32}, {-12.45_f32, -14.9_f32}, {-13.0_f32, -17.7_f32}, {-13.95_f32, -20.0_f32},
      {-14.4_f32, -12.3_f32}, {-15.7_f32, -14.25_f32}, {-16.55_f32, -17.6_f32}, {-16.8_f32, -20.7_f32},
      {-17.1_f32, -22.1_f32}, {-19.1_f32, -23.3_f32}, {-20.9_f32, -21.1_f32}, {-20.2_f32, -18.7_f32},
      {-18.55_f32, -18.85_f32}, {-18.1_f32, -15.9_f32}, {-16.3_f32, -11.14_f32}, {-3.28_f32, -11.8_f32},
      {-2.1_f32, -14.0_f32}, {-0.8_f32, -16.8_f32}, {-3.96_f32, -18.75_f32}, {-5.8_f32, -21.9_f32},
      {-1.6_f32, -21.4_f32}, {0.8_f32, -18.9_f32}, {1.3_f32, -14.3_f32}, {3.3_f32, -12.9_f32},
      {-0.05_f32, -12.0_f32}, {-3.6_f32, -16.3_f32}, {-5.9_f32, -18.3_f32}, {-16.7_f32, -15.7_f32},
      {-19.6_f32, -16.3_f32}, {-16.3_f32, -18.68_f32}, {-10.3_f32, -24.4_f32}, {-5.2_f32, -23.6_f32},
      {-24.7_f32, -32.7_f32}, {-25.7_f32, -30.0_f32}, {-26.4_f32, -27.9_f32}, {-22.6_f32, -33.0_f32},
      {-11.7_f32, -33.0_f32}, {-10.5_f32, -30.9_f32}, {-8.7_f32, -32.4_f32}, {-7.9_f32, -29.4_f32},
    ]

    def self.district(x : Float32, z : Float32) : District
      return District::Farm if x < -9_f32 && z < -24_f32
      return District::Beach if x > 4.5_f32 && z < -9.15_f32
      return District::Forest if z < -9.4_f32 || (x > -5_f32 && z < -7.6_f32)
      District::Quay
    end

    def self.coast_boundary : Array(Tuple(Float32, Float32))
      west = SHORE.map { |(z, x, _)| {x, z} }
      east = SHORE.reverse.map { |(z, _, x)| {x, z} }
      front = edges(SHORE, PIER_FRONT)[1]
      back = edges(SHORE, PIER_BACK)[1]
      west + east.select { |(_, z)| z > PIER_FRONT } +
        [{front, PIER_FRONT}, {PIER_END, PIER_FRONT}, {PIER_END, PIER_BACK}, {back, PIER_BACK}] +
        east.select { |(_, z)| z < PIER_BACK }
    end

    def self.edges(profile, z : Float32) : Tuple(Float32, Float32)
      after = profile.index { |section| section[0] >= z }.not_nil!.clamp(1, profile.size - 1)
      z0, left0, right0 = profile[after - 1]
      z1, left1, right1 = profile[after]
      t = (z - z0) / (z1 - z0)
      {left0 + (left1 - left0) * t, right0 + (right1 - right0) * t}
    end

    def self.cave_boundary : Array(Tuple(Float32, Float32))
      CAVE_FLOOR.map { |(z, x, _)| {x, z} } + CAVE_FLOOR.reverse.map { |(z, _, x)| {x, z} }
    end
  end
end

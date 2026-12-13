require "spec"
require "json"
require "uuid"
require "garnet-engine/default_plugins"
require "../town"

alias Quay = Garnet::Examples::LanternQuay

# Drives a headless island world through the engine's input path: a virtual
# gamepad for walking and key taps for interaction, one fixed step per frame.
private class QuayRun
  getter world : Garnet::World = Quay.world
  @devices : Garnet::Input::Devices
  @stick = {0_f32, 0_f32}

  def initialize
    world.add_plugins(Garnet::DefaultPlugins.headless(project_dir: File.expand_path("..", __DIR__)))
    world.add_plugin(Quay::Town.new)
    @devices = world.resource(Garnet::Input::Devices)
    @devices.focus(true)
  end

  def position : Garnet::Math::Vec3
    Quay::Town.position(world)
  end

  def quest : Quay::Quest
    world.resource(Quay::Quest)
  end

  def room : Quay::Door?
    world.resource(Quay::Whereabouts).room
  end

  def orbit : Quay::Orbit
    Quay::Town.orbit(world)
  end

  # Walks along world X/Z.
  def steer(x, z) : Nil
    steer_view(*orbit.steering(x.to_f32, z.to_f32))
  end

  # Pushes the stick, relative to the camera.
  def steer_view(x, z) : Nil
    @stick = {x.to_f32, z.to_f32}
    @devices.gamepad(0, Garnet::Input::GamepadSample.reading(*@stick))
  end

  def advance(frames = 1) : Nil
    frames.times { world.frame(Quay::STEP) }
  end

  # Taps E with the stick centred; returns whether anything opened or moved rooms.
  def interact : Bool
    before = {quest.dialogue, room}
    tap(:e)
    before != {quest.dialogue, room}
  end

  def choose(accept : Bool) : Nil
    tap(accept ? Garnet::Input::Key::Num1 : Garnet::Input::Key::Num2)
  end

  def walk(x, z) : Nil
    600.times do
      dx = x - position.x
      dz = z - position.z
      break if dx.abs < 0.07 && dz.abs < 0.07
      scale = {dx.abs, dz.abs, 1}.max
      steer(dx / scale, dz / scale)
      advance
    end
    steer(0, 0)
    position.x.should be_close(x, 0.08)
    position.z.should be_close(z, 0.08)
  end

  def close : Nil
    world.close
  end

  private def tap(key : Garnet::Input::Key) : Nil
    held = @stick
    steer_view(0, 0)
    @devices.key(key, :press)
    advance
    @devices.key(key, :release)
    advance
    steer_view(*held)
  end
end

describe Quay::Town do
  it "orbits the same character and maps screen movement into the rotated world" do
    run = QuayRun.new
    start = run.position
    original = run.orbit.view(start)
    rotated = Quay::Orbit.new
    rotated.rotate((::Math::PI / 2).to_f32)
    rotated.view(start).should_not eq(original)
    rotated.view(start).transform(start.x, start.y, start.z)[0].should be_close(0, 0.001)
    run.world.first?(Quay::Orbit).not_nil![0] << rotated
    run.steer_view(0, -1)
    run.advance(15)
    run.position.x.should be < start.x - 0.5
    run.position.z.should be_close(start.z, 0.30)
  ensure
    run.try &.close
  end

  it "stops at the stone planter around a quay tree" do
    run = QuayRun.new
    run.walk(0, 7)
    run.walk(4.18, 7)
    run.steer(0, -1)
    run.advance(90)
    run.position.z.should be_close(6.75, 0.06)
    run.position.y.should be_close(0, 0.02)
  ensure
    run.try &.close
  end

  it "stops at a forest trunk and lets the player walk around it" do
    run = QuayRun.new
    [{-2.55, 4.5}, {-2.55, -7.7}, {-4.75, -10}, {-4.75, -10.4}, {-6.65, -10.4}].each { |(x, z)| run.walk(x, z) }
    run.steer(0, -1)
    run.advance(19)
    run.position.z.should be_close(-11.38, 0.08)
    run.walk(-5.85, -11.35)
    run.walk(-5.85, -12.3)
  ensure
    run.try &.close
  end

  it "enters the lighthouse and returns to the exterior doorstep" do
    run = QuayRun.new
    run.walk(0, -2.9)
    run.interact.should be_true
    run.walk(1.1, 0)
    run.interact.should be_false
    run.walk(0, 3.6)
    run.interact.should be_true
    run.position.z.should be_close(-2.9, 0.1)
    run.quest.errand.waiting?.should be_true
  ensure
    run.try &.close
  end

  it "walks from the quay along a winding inland route to the farm settlement" do
    run = QuayRun.new
    [{-2.55, 4.5}, {-2.55, -7.7}, {-4.75, -10}, {-8.5, -12.5}, {-10.5, -16}, {-10, -20},
     {-13.2, -23}, {-17.2, -24.5}, {-18, -28}].each { |(x, z)| run.walk(x, z) }
    Quay::Town.district(run.world).should eq(Quay::District::Farm)
    run.walk(-19.2, -27.9)
    run.interact.should be_true
    run.quest.dialogue.not_nil!.speaker.should eq("Rowan")
    run.choose(true)
    run.walk(-18, -25.5)
    run.walk(-13, -25.5)
    run.walk(-13, -26.45)
    run.interact.should be_true
    run.room.not_nil!.name.should eq("Harvest barn")
    run.interact.should be_true
    Quay::Town.district(run.world).should eq(Quay::District::Farm)
  ensure
    run.try &.close
  end

  it "follows the beach fork into Tideglass Cave and back, stopping at the shore" do
    run = QuayRun.new
    [{-2.55, 4.5}, {-2.55, -7.7}, {0.5, -8.62}, {4, -9.3}, {7.8, -11.1}, {8.3, -16.1}].each { |(x, z)| run.walk(x, z) }
    Quay::Town.district(run.world).should eq(Quay::District::Beach)
    before = run.position
    run.interact.should be_true
    run.room.not_nil!.kind.should eq(Quay::RoomKind::Cave)
    run.walk(-1.7, -3.9)
    run.interact.should be_false
    run.walk(0, 4.65)
    run.interact.should be_true
    (run.position - before).length.should be < 0.01
    run.steer(1, 0)
    run.advance(220)
    _, shoreline = Quay::Island.edges(Quay::Island::SHORE, run.position.z)
    (shoreline - run.position.x).should be_close(0.24, 0.05)
  ensure
    run.try &.close
  end

  it "walks on fixed ticks, advances the sprite and collides with the lighthouse wall" do
    run = QuayRun.new
    start = run.position
    run.steer(0, -1)
    run.advance(18)
    run.position.z.should be < start.z
    run.world.first?(Quay::Traveler).not_nil![1].walk_frame.should_not eq(0)
    run.advance(220)
    run.position.z.should be_close(-3.55, 0.06)
  ensure
    run.try &.close
  end

  it "opens a nearby conversation and completes a three-stop errand" do
    run = QuayRun.new
    run.interact.should be_false
    run.steer(0, -1)
    run.advance(22)
    run.interact.should be_true
    run.quest.dialogue.not_nil!.speaker.should eq("Mara")
    saved = run.position
    run.advance(20)
    run.position.should eq(saved)
    run.choose(false)
    run.quest.errand.waiting?.should be_true
    run.interact.should be_true
    run.choose(true)
    run.quest.errand.accepted?.should be_true
    run.steer(-1, 0)
    run.advance(53)
    run.interact.should be_true
    run.quest.dialogue.not_nil!.speaker.should eq("Ivo")
    run.choose(true)
    run.quest.errand.carrying?.should be_true
    run.steer(1, 0)
    run.advance(53)
    run.interact.should be_true
    run.choose(true)
    run.quest.errand.complete?.should be_true
  ensure
    run.try &.close
  end

  it "lets the player meet Nessa without changing quest progress" do
    run = QuayRun.new
    run.steer(1, 0)
    run.advance(60)
    run.steer(0, -1)
    run.advance(58)
    run.steer(0, 0)
    run.interact.should be_true
    run.quest.dialogue.not_nil!.speaker.should eq("Nessa")
    run.choose(true)
    run.quest.errand.waiting?.should be_true
  ensure
    run.try &.close
  end
end

describe Quay::Island do
  it "keeps the water shaders' shore module in step with the island shoreline" do
    File.read(File.expand_path("../shaders/shore.slang", __DIR__)).should eq(Quay::Island.shore_slang)
  end
end

describe "Lantern Quay texture assets" do
  it "keeps a distinct import identity for every texture" do
    assets = File.expand_path("../assets", __DIR__)
    textures = Dir.children(assets).select { |name| File.extname(name).downcase.in?(".png", ".jpg") }
    textures.should_not be_empty
    ids = textures.map do |texture|
      sidecar = JSON.parse(File.read(File.join(assets, "#{texture}.garnet.json")))
      sidecar["kind"].as_s.should eq("texture")
      UUID.new(sidecar["guid"].as_s)
    end
    ids.uniq.size.should eq(textures.size)
  end
end

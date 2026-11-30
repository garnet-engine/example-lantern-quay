require "./game"
require "garnet-engine"
require "garnet-engine/default_plugins"

module Garnet::Examples::LanternQuay
  # The verification route: complete the errand, talk to all five villagers,
  # follow both road branches and visit three interiors.
  #
  # `Route.record` walks it closed-loop in a headless world, feeding a virtual
  # gamepad and keys into `Input::Devices`, and saves the recorded input tape
  # with the frames to screenshot. `Route.capture` replays that tape through
  # `App::Capture`, so a capture run uses exactly the live input path.
  module Route
    PATH = File.join(__DIR__, "capture", "route.json")

    # Rooms, people and districts a successful run reaches.
    ROOMS     = [RoomKind::Lighthouse, RoomKind::Cave, RoomKind::Barn]
    DISTRICTS = District.values

    # The recorded route: input tape, named screenshot frames and final feet.
    class Recording
      include JSON::Serializable
      getter shots : Hash(String, Int32)
      getter feet : Array(Float32)
      getter tape : JSON::Any

      def initialize(@shots, @feet, @tape)
      end

      def input : Input::Tape
        Input::Tape.from_json(@tape.to_json)
      end
    end

    # Replays the recorded route, writing `<name>.png` for each shot into
    # *directory*, and checks the outcome when the tape ends.
    def self.capture(directory : String) : App::Capture
      recording = File.open(PATH) { |io| Recording.from_json(io) }
      tape = recording.input
      capture = App::Capture.new(frames: tape.size, directory: directory, named: recording.shots, tape: tape)
      capture.on_finish do |world|
        check(world)
        feet = Town.position(world)
        expected = V.new(recording.feet[0], recording.feet[1], recording.feet[2])
        unless (feet - expected).length < 0.05
          raise "Replay diverged: ended at #{feet}, recorded #{expected}"
        end
        puts "LANTERN_QUAY_PASS npcs=5 errand=complete districts=4 interiors=3 lighting=daylight,dusk orbit=pass"
      end
      capture
    end

    # Raises unless the route's goals are met in *world*.
    def self.check(world : World) : Nil
      quest = world.resource(Quest)
      raise "Did not complete the errand" unless quest.errand.complete?
      raise "Met only #{quest.met.to_a}" unless quest.met.size == PEOPLE.size
      raise "Entered only #{quest.entered.to_a}" unless ROOMS.all? { |room| quest.entered.includes?(room) }
      raise "Reached only #{quest.districts.to_a}" unless quest.districts.size == DISTRICTS.size
      raise "Ended indoors" if world.resource(Whereabouts).room
    end

    # Walks the route headless and writes the recording to *path*.
    def self.record(path : String = PATH) : Nil
      world = LanternQuay.world
      world.add_plugins(Garnet::DefaultPlugins.headless(project_dir: __DIR__))
      world.add_plugin(Game.new)
      pilot = Pilot.new(world)
      begin
        pilot.run
        Route.check(world)
        feet = Town.position(world)
        tape = world.resource(Input::Devices).stop_recording.not_nil!
        Dir.mkdir_p(File.dirname(path))
        File.write(path, Recording.new(pilot.shots, [feet.x, feet.y, feet.z], JSON.parse(tape.to_json)).to_json)
        puts "Recorded #{tape.size} frames and #{pilot.shots.size} shots to #{path}"
      ensure
        world.close
      end
    end

    # Drives a world through the route with closed-loop steering.
    class Pilot
      getter shots = {} of String => Int32
      @frames = 0
      @devices : Input::Devices

      def initialize(@world : World)
        @devices = world.resource(Input::Devices)
        @devices.focus(true)
        @devices.record
      end

      def run : Nil
        frame
        shot("daylight")
        viewpoint = feet
        # The right stick orbits and tilts the camera by 1.87 and 0.23 radians.
        frames = 62
        stick(0_f32, 0_f32, 1.87_f32 / (1.85_f32 * frames * STEP), -0.23_f32 / (1.2_f32 * frames * STEP))
        frames.times { frame }
        stick(0_f32, 0_f32)
        frame
        shot("orbit")
        raise "Orbit moved the traveler from #{viewpoint} to #{feet}" unless (feet - viewpoint).length < 0.001_f32
        tap(:home)
        tick(0_f32, -1_f32, 22)
        raise "Player sprite did not animate" if traveler.walk_frame == 0
        talk("Mara")
        shot("conversation")
        tap(:num1)
        raise "Did not accept the errand" unless quest.errand.accepted?
        tick(-1_f32, 0_f32, 53)
        talk("Ivo")
        tap(:num1)
        raise "Did not collect the oil" unless quest.errand.carrying?
        tick(1_f32, 0_f32, 53)
        talk("Mara")
        tap(:num1)
        raise "Did not complete the errand" unless quest.errand.complete?
        tap(:l)
        raise "Dusk control did not toggle" unless quest.night?
        shot("dusk")
        tick(1_f32, 0_f32, 60)
        tick(0_f32, -1_f32, 39)
        talk("Nessa")
        tap(:num1)
        raise "Nessa's conversation did not close" if quest.dialogue
        explore
      end

      private def explore : Nil
        tap(:l)
        walk_to(3.6_f32, 3.2_f32)
        walk_to(0_f32, 3.2_f32)
        walk_to(0_f32, -2.9_f32)
        visit("lighthouse", RoomKind::Lighthouse, -2_f32)
        walk_to(0_f32, -2.75_f32)
        walk_to(-2.55_f32, -2.75_f32)
        walk_to(-2.55_f32, -7.7_f32)
        Island::BEACH_ROAD.skip(1).each { |(x, z)| walk_to(x, z) }
        walk_to(8.3_f32, -16.1_f32)
        raise "Could not reach Gullstrand" unless Town.district(@world).beach?
        shot("beach")
        visit("cave", RoomKind::Cave, 0.2_f32)
        Island::BEACH_ROAD.reverse_each { |(x, z)| walk_to(x, z) }
        Island::FOREST_ROAD.each_with_index do |(x, z), i|
          next if i < 2 || i == Island::FOREST_ROAD.size - 1
          walk_to(x, z)
          shot("forest") if i == 4
        end
        raise "Could not reach Alderwick" unless Town.district(@world).farm?
        shot("farm")
        walk_to(-19.2_f32, -27.9_f32)
        talk("Rowan")
        tap(:num1)
        walk_to(-18_f32, -25.5_f32)
        walk_to(-15.3_f32, -25.25_f32)
        talk("Elin")
        tap(:num1)
        walk_to(-13_f32, -25.5_f32)
        walk_to(-13_f32, -26.45_f32)
        visit("barn", RoomKind::Barn, 0_f32)
        raise "Errand state changed during exploration" unless quest.errand.complete?
      end

      private def quest : Quest
        @world.resource(Quest)
      end

      private def feet : V
        Town.position(@world)
      end

      private def traveler : Traveler
        @world.first?(Traveler).not_nil![1]
      end

      private def talk(speaker : String) : Nil
        tap(:e)
        raise "Could not talk to #{speaker}" unless quest.dialogue.try(&.speaker) == speaker
      end

      private def visit(shot, kind, z : Float32) : Nil
        exterior = feet
        tap(:e)
        door = @world.resource(Whereabouts).room
        raise "Could not enter #{shot}" unless door.try(&.kind) == kind
        walk_to(0_f32, z)
        frame # Let the interior settle before the screenshot.
        shot(shot)
        walk_to(0_f32, door.not_nil!.exit_z)
        tap(:e)
        raise "Could not leave #{shot}: room #{@world.resource(Whereabouts).room.try(&.name)} feet #{feet} doorstep #{exterior}" unless @world.resource(Whereabouts).room.nil? && (feet - exterior).length < 0.01_f32
      end

      private def walk_to(x : Float32, z : Float32) : Nil
        600.times do
          dx = x - feet.x
          dz = z - feet.z
          if dx.abs < 0.07_f32 && dz.abs < 0.07_f32
            steer(0_f32, 0_f32)
            return
          end
          scale = {dx.abs, dz.abs, 1_f32}.max.to_f32
          steer(dx / scale, dz / scale)
          frame
        end
        raise "Could not walk from #{feet} to (#{x}, #{z})"
      end

      private def tick(x, z, count) : Nil
        steer(x, z)
        count.times { frame }
        steer(0_f32, 0_f32)
      end

      # Steers along world X/Z through the camera-relative stick.
      private def steer(x : Float32, z : Float32) : Nil
        sx, sz = Town.orbit(@world).steering(x, z)
        stick(sx, sz)
      end

      private def tap(key : Input::Key) : Nil
        @devices.key(key, :press)
        frame
        @devices.key(key, :release)
        frame
      end

      private def shot(name : String) : Nil
        @shots[name] = @frames
      end

      private def frame : Nil
        @world.frame(STEP)
        @frames += 1
      end

      private def stick(move_x : Float32, move_y : Float32, look_x = 0_f32, look_y = 0_f32) : Nil
        @devices.gamepad(0, Input::GamepadSample.reading(move_x, move_y, look_x, look_y))
      end
    end
  end
end

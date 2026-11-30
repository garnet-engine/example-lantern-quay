require "./collision"
require "./orbit"
require "garnet-input"
require "garnet-scene"

module Garnet::Examples::LanternQuay
  STEP = 1_f32 / 60

  # Creates a world with the island's fixed step.
  def self.world : World
    World.new(fixed_seconds: STEP, max_fixed_steps: 6)
  end

  enum Errand
    Waiting
    Accepted
    Carrying
    Complete
  end

  record Person, id : Symbol, name : String, position : V, occupation : String, sprite : Int32
  record Dialogue, speaker : String, text : String, accept : String, decline : String? = nil, next_step : Errand? = nil

  PEOPLE = [
    Person.new(:keeper, "Mara", V.new(0_f32, 0_f32, 3.1_f32), "Harbor keeper", 0),
    Person.new(:carpenter, "Ivo", V.new(-3.2_f32, 0_f32, 3.7_f32), "Carpenter", 1),
    Person.new(:miller, "Nessa", V.new(3.75_f32, 0_f32, 0.25_f32), "Miller", 2),
    Person.new(:farmer, "Rowan", V.new(-19.85_f32, 0_f32, -28.3_f32), "Orchard keeper", 1),
    Person.new(:beekeeper, "Elin", V.new(-15.1_f32, 0_f32, -25.25_f32), "Beekeeper", 2),
  ]

  # Answers the open conversation. Emitted by the `:accept`/`:decline`
  # actions and by the dialogue buttons.
  record Choice, accept : Bool
  # Switches between daylight and dusk.
  record ToggleLight

  # The player character: walk-cycle state. Its feet are its `Transform3D`.
  struct Traveler < Garnet::Component
    getter walk_frame : Int32
    getter? walking : Bool
    getter? face_left : Bool
    getter distance : Float32

    def initialize(@walk_frame = 0, @walking = false, @face_left = false, @distance = 0_f32)
    end
  end

  # A villager; *index* selects its `PEOPLE` entry.
  struct Villager < Garnet::Component
    getter index : Int32

    def initialize(@index)
    end

    def person : Person
      PEOPLE[index]
    end
  end

  # Quest and presentation state shared by gameplay and the console.
  class Quest
    property errand = Errand::Waiting
    property dialogue : Dialogue?
    property? night = false
    # Speakers, rooms and districts reached so far (checked by capture runs).
    getter met = Set(String).new
    getter entered = Set(RoomKind).new
    getter districts = Set(District).new

    def objective : String
      case errand
      in .waiting?  then "Speak with Mara by the quay."
      in .accepted? then "Pick up lantern oil from Ivo."
      in .carrying? then "Bring the lantern oil back to Mara."
      in .complete? then "The harbor lights are ready."
      end
    end
  end

  # Where the traveler is: outdoors, or in *room* with the doorstep to return to.
  class Whereabouts
    property room : Door?
    property return_position : V?
  end

  # One kinematic-capsule physics world per room (see collision.cr).
  class Collisions
    @spaces = {} of RoomKind? => CollisionSpace
    getter current : CollisionSpace

    def initialize
      @current = space(nil)
    end

    def space(kind : RoomKind?) : CollisionSpace
      @spaces[kind] ||= begin
        space = CollisionSpace.new(STEP)
        kind ? Town.room_colliders(space, kind) : Town.exterior_colliders(space)
        space
      end
    end

    def relocate(feet : V, kind : RoomKind?) : Nil
      @current.remove_player
      @current = space(kind)
      @current.place_player(feet)
    end

    def close : Nil
      @spaces.each_value(&.close)
      @spaces.clear
    end
  end

  # Island gameplay: walking, conversations, the errand, doors and light.
  #
  # Systems (all named `quay.*`):
  # - `quay.controls` (FixedUpdate): interaction, choices, light, orbit keys;
  # - `quay.walk` (FixedUpdate): moves the traveler's capsule from `:move`;
  # - `quay.choices` (Update): applies `Choice` and `ToggleLight` events;
  # - `quay.drag` (Update): right-drag orbit.
  class Town
    include Garnet::Plugin
    alias Transform3D = Garnet::Scene::Components::Transform3D
    private ORBIT_RATE = 1.85_f32
    private TILT_RATE  = 1.2_f32

    def self.bind(map : Input::ActionMap) : Nil
      map.button(:interact, [Input::Key::E.control, Input.button(:a)])
      map.button(:accept, [Input::Key::Num1.control, Input::Key::Kp1.control])
      map.button(:decline, [Input::Key::Num2.control, Input::Key::Kp2.control, Input.button(:b)])
      map.button(:light, [Input::Key::L.control, Input.button(:y)])
      map.button(:recenter, [Input::Key::Home.control, Input.button(:right_thumb)])
      map.button(:leave, [Input::Key::Escape.control])
      # Q/R and the right stick orbit; the stick also tilts.
      map.axis(:look_x, negative: [Input::Key::Q.control], positive: [Input::Key::R.control],
        analog: [Input::ActionMap::Source.new(Input.axis(:look_x))])
      map.axis(:look_y, analog: [Input::ActionMap::Source.new(Input.axis(:look_y), -1_f32)])
    end

    def build(world : World) : Nil
      input = world.require_plugin(Input::Plugin)
      Town.bind(input.map)
      world.add_resource(Quest.new)
      world.add_resource(Whereabouts.new)
      collisions = world.add_resource(Collisions.new)
      feet = V.new(0_f32, 0_f32, 5_f32)
      collisions.current.place_player(feet)
      world.spawn(Garnet::Name.new("traveler"), Traveler.new, Transform3D.new(position: feet))
      world.spawn(Garnet::Name.new("camera"), Orbit.new)
      PEOPLE.each_with_index do |person, index|
        world.spawn(Garnet::Name.new(person.name), Villager.new(index), Transform3D.new(position: person.position))
      end
      world.schedule.add(:fixed_update, name: "quay.controls") { |w, seconds| controls(w, seconds) }
      world.schedule.add(:fixed_update, order: 10, name: "quay.walk") { |w, _| walk(w) }
      world.schedule.add(:update, name: "quay.choices") { |w, _| choices(w) }
      world.schedule.add(:update, name: "quay.drag") { |w, _| drag(w) }
    end

    def close(world : World) : Nil
      world.resource?(Collisions).try(&.close)
    end

    # The traveler's feet.
    def self.position(world : World) : V
      world.first?(Traveler, Transform3D).not_nil![2].position
    end

    def self.orbit(world : World) : Orbit
      world.first?(Orbit).not_nil![1]
    end

    def self.district(world : World) : District
      point = world.resource(Whereabouts).return_position || position(world)
      Island.district(point.x, point.z)
    end

    def self.nearby(world : World) : Person?
      return if world.resource(Whereabouts).room
      feet = position(world)
      candidate = PEOPLE.min_by { |person| distance_squared(feet, person.position) }
      candidate if distance_squared(feet, candidate.position) <= 1.55_f32 ** 2
    end

    def self.nearby_door(world : World) : Door?
      return if world.resource(Whereabouts).room
      feet = position(world)
      door = Island::DOORS.min_by { |entry| distance_squared(feet, entry.position) }
      return if distance_squared(feet, door.position) > 1.22_f32 ** 2
      if person = nearby(world)
        return if distance_squared(feet, person.position) <= distance_squared(feet, door.position)
      end
      door
    end

    def self.prompt(world : World) : String
      if current = world.resource(Whereabouts).room
        near_exit?(world, current) ? "E  Leave #{current.name}" : current.name
      elsif door = nearby_door(world)
        "E  Enter #{door.name}"
      elsif person = nearby(world)
        "E  Talk to #{person.name}  ·  #{person.occupation}"
      else
        case district(world)
        in .quay?   then "Forest road behind the lighthouse"
        in .forest? then "Alderwick inland  ·  Gullstrand east"
        in .beach?  then "Look for the cave among the rocks"
        in .farm?   then "Orchards and the harvest barn"
        end
      end
    end

    # Talks, enters or leaves, as the E key does. Returns whether anything happened.
    def self.interact(world : World) : Bool
      quest = world.resource(Quest)
      where = world.resource(Whereabouts)
      return false if quest.dialogue
      if current = where.room
        return false unless near_exit?(world, current)
        relocate(world, where.return_position.not_nil!, nil)
        where.return_position = nil
        where.room = nil
        return true
      end
      if door = nearby_door(world)
        where.return_position = position(world)
        relocate(world, V.new(0_f32, 0_f32, door.exit_z - 0.48_f32), door.kind)
        where.room = door
        quest.entered << door.kind
        return true
      end
      person = nearby(world) || return false
      quest.dialogue = dialogue_for(person, quest.errand)
      quest.met << person.name
      true
    end

    def self.choose(world : World, accept : Bool) : Nil
      quest = world.resource(Quest)
      if open = quest.dialogue
        quest.errand = open.next_step || quest.errand if accept
        quest.dialogue = nil
      end
    end

    private def controls(world : World, seconds : Float32) : Nil
      actions = world.resource(Input::Actions)
      quest = world.resource(Quest)
      if actions.pressed?(:interact)
        quest.dialogue ? world.emit(Choice.new(true)) : Town.interact(world)
      end
      world.emit(Choice.new(true)) if actions.pressed?(:accept)
      world.emit(Choice.new(false)) if actions.pressed?(:decline)
      world.emit(ToggleLight.new) if actions.pressed?(:light)
      if actions.pressed?(:leave)
        quest.dialogue ? world.emit(Choice.new(false)) : world.exit
      end
      camera = world.first?(Orbit).not_nil![0]
      orbit = camera.mut(Orbit)
      orbit.reset if actions.pressed?(:recenter)
      return if quest.dialogue
      turn, tilt = actions.vector(:look)
      orbit.rotate(turn * ORBIT_RATE * seconds, -tilt * TILT_RATE * seconds) unless turn == 0 && tilt == 0
    end

    private def choices(world : World) : Nil
      quest = world.resource(Quest)
      world.events(Choice) { |choice| Town.choose(world, choice.accept) }
      world.events(ToggleLight) { quest.night = !quest.night? }
    end

    private def drag(world : World) : Nil
      mouse = world.resource(Input::Devices).mouse
      dragging = mouse.held?(Input::MouseButton::Right) && world.resource(Quest).dialogue.nil?
      return unless dragging
      camera = world.first?(Orbit).not_nil![0]
      world.events(Input::MouseMoveEvent) do |move|
        camera.mut(Orbit).rotate(move.dx * 0.008_f32, -move.dy * 0.006_f32)
      end
    end

    private def walk(world : World) : Nil
      quest = world.resource(Quest)
      return if quest.dialogue
      x, z = world.resource(Input::Actions).vector(:move)
      orbit = Town.orbit(world)
      motion = orbit.movement(x, z)
      player = world.first?(Traveler).not_nil![0]
      transform = player.mut(Transform3D)
      old = transform.position
      feet = world.resource(Collisions).current.move_player(motion.x, motion.z)
      transform.position = feet unless feet == old
      delta = feet - old
      state = player[Traveler]
      sideways = delta.x * ::Math.cos(orbit.yaw) - delta.z * ::Math.sin(orbit.yaw)
      face_left = sideways.abs > 0.002_f32 ? sideways < 0 : state.face_left?
      distance = ::Math.sqrt(delta.x * delta.x + delta.z * delta.z).to_f32
      walking = distance > 0.0001_f32
      total = state.distance + distance
      frame = walking ? (total / 0.24_f32).floor.to_i % 6 : state.walk_frame
      updated = Traveler.new(frame, walking, face_left, total)
      player << updated unless updated == state
      quest.districts << Town.district(world)
    end

    private def self.relocate(world : World, feet : V, kind : RoomKind?) : Nil
      world.resource(Collisions).relocate(feet, kind)
      world.first?(Traveler, Garnet::Mut(Transform3D)).not_nil![2].position = feet
      player = world.first?(Traveler).not_nil![0]
      player << player[Traveler].copy_with(walking: false)
    end

    private def self.near_exit?(world : World, door : Door) : Bool
      distance_squared(position(world), V.new(0_f32, 0_f32, door.exit_z)) <= 1.1_f32 ** 2
    end

    private def self.distance_squared(a : V, b : V) : Float32
      delta = a - b
      delta.dot(delta)
    end

    private def self.dialogue_for(person : Person, errand : Errand) : Dialogue
      case person.id
      when :keeper
        case errand
        when .waiting?
          Dialogue.new(person.name, "Ivo has a flask of lamp oil for the harbor. Can you bring it back before the boats come in?", "I'll fetch it.", "Maybe later.", Errand::Accepted)
        when .accepted?
          Dialogue.new(person.name, "Ivo is by the carpenter's workbench on the west side. Look for the green awning.", "I'll find him.")
        when .carrying?
          Dialogue.new(person.name, "That's the oil. Thank you. Now the fishing boats will see the harbor mouth after sunset.", "Hand over the oil", "In a moment.", Errand::Complete)
        else
          Dialogue.new(person.name, "There they are, right on time. See the lanterns along the water? Every one is lit.", "Good night.")
        end
      when :carpenter
        if errand.accepted?
          Dialogue.new(person.name, "Mara's flask is right here. Tell her the new lantern bracket is ready as well.", "Take the flask", "Leave it here.", Errand::Carrying)
        else
          Dialogue.new(person.name, "Salt works its way into every joint. A little oil and a good fit will keep the timber sound.", "That makes sense.")
        end
      when :farmer
        Dialogue.new(person.name, "The sea wind sweetens the apples here. The barn's open if you want to see where we keep the harvest.", "Thanks, Rowan.")
      when :beekeeper
        Dialogue.new(person.name, "I carry our honey to the quay along the old forest road. At the fork, the sandy track leads to Tideglass Cave.", "I'll look for that fork.")
      else
        Dialogue.new(person.name, "When the wind comes from the sea, the whole quay smells of warm bread and rain.", "I can smell it now.")
      end
    end

    def self.exterior_colliders(space : CollisionSpace) : Nil
      space.boundary(Island.coast_boundary)
      Island::BUILDINGS.each do |building|
        space.box(building.x, building.height / 2, building.z, building.width, building.height, building.depth)
      end
      Island::TREES.each { |(x, z)| space.trunk(x, z, 0.18_f32, 1.45_f32) }
      Island::PLANTER_TREES.each do |(x, z, _)|
        space.box(x, 0.16_f32, z, 1.34_f32, 0.32_f32, 1.17_f32)
        space.trunk(x, z, 0.21_f32, 1.65_f32)
      end
      Island::PLANTERS.each { |(x, z)| space.box(x, 0.16_f32, z, 0.72_f32, 0.32_f32, 0.62_f32) }
      Island::SEAWALL.each { |z| space.box(8.79_f32, 0.3_f32, z, 0.34_f32, 0.60_f32, 1.24_f32) }
      x, z = Island::WELL
      space.trunk(x, z, 0.76_f32, 1.55_f32)
      space.box(Island::CAVE_DOOR.position.x, 1.1_f32, -19.4_f32, 4.9_f32, 2.2_f32, 2.35_f32)
    end

    def self.room_colliders(space : CollisionSpace, kind : RoomKind) : Nil
      if kind.cave?
        space.boundary(Island.cave_boundary)
        space.box(3.62_f32, 0.5_f32, -2.62_f32, 3.85_f32, 1_f32, 3.62_f32)
      else
        space.boundary([{-4.85_f32, -4_f32}, {-4.85_f32, 4.14_f32}, {4.85_f32, 4.14_f32}, {4.85_f32, -4_f32}])
        space.box(-3.35_f32, 0.43_f32, -1.27_f32, 2.1_f32, 0.86_f32, 1.1_f32)
        case kind
        when .inn?
          space.box(0.45_f32, 0.54_f32, -3.25_f32, 4.45_f32, 1.08_f32, 1_f32)
        when .workshop?, .lighthouse?
          space.box(0.21_f32, 0.29_f32, -2.91_f32, 4.03_f32, 0.58_f32, 1.4_f32)
        when .cottage?
          space.box(3.5_f32, 0.37_f32, -3.05_f32, 1.68_f32, 0.74_f32, 1.7_f32)
        else
          # The barn and mill build their colliders from the placed crates.
        end
      end
    end
  end
end

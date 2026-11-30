require "./interiors"
require "./console"

module Garnet::Examples::LanternQuay
  # The whole game: island gameplay (`Town`), the 3D scene (`Presentation`)
  # and the HUD (`Console`). Needs a host that provides input and rendering,
  # such as `App::Desktop`, or `HeadlessDriver` in tests.
  class Game
    include Garnet::Plugin

    def build(world : World) : Nil
      world.require_plugin(Town)
      world.require_plugin(Presentation)
      world.require_plugin(Console)
    end
  end
end

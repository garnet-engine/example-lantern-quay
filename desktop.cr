require "garnet-engine/desktop"
require "./route"

alias Quay = Garnet::Examples::LanternQuay

# GARNET_QUAY_RECORD_ROUTE=1 re-records capture/route.json headless.
if ENV["GARNET_QUAY_RECORD_ROUTE"]?
  Quay::Route.record
  exit
end

world = Quay.world
world.add_plugins(
  Garnet::DefaultPlugins.new(
    project_dir: __DIR__,
    title: "Lantern Quay",
    width: 1280,
    height: 800,
    min_size: {700, 480},
    capture_from_env: !ENV["GARNET_QUAY_CAPTURE"]?,
  )
)
# GARNET_QUAY_CAPTURE=dir replays the route and writes named screenshots.
# (Added after DefaultPlugins/App::Desktop so capture owns FramePolicy.)
if directory = ENV["GARNET_QUAY_CAPTURE"]?
  world.add_plugin(Quay::Route.capture(directory))
end
world.add_plugin(Quay::Game.new)
world.run

require "spec"
require "./route"

private def count_views(drawing : Garnet::Graphics::Drawing) : Int32
  drawing.to_a.sum do |op|
    case op
    when Garnet::Graphics::View3DOp  then 1
    when Garnet::Graphics::PictureOp then count_views(op.content)
    else                                  0
    end
  end
end

describe Garnet::Examples::LanternQuay::Route do
  it "replays the recorded capture tape headless and reaches every goal, drawing the 3D view" do
    world = Garnet::Examples::LanternQuay.world
    world.add_resource(Garnet::Scene::Screen.new(1280, 800, 1))
    world.add_plugins(Garnet::DefaultPlugins.headless(project_dir: __DIR__))
    rendering = world.add_plugin(Garnet::App::Rendering.new)
    capture = world.add_plugin(Garnet::Examples::LanternQuay::Route.capture(File.tempname("quay-capture")))
    world.add_plugin(Garnet::Examples::LanternQuay::Game.new)
    finished = false
    capture.on_finish { finished = true }
    world.driver = Garnet::HeadlessDriver.new(frames: 4000, seconds: Garnet::Examples::LanternQuay::STEP)
    world.run
    finished.should be_true
    views = count_views(rendering.last_frame.not_nil!.drawing)
    views.should eq(1)
  end
end

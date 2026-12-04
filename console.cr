require "./town"
require "garnet-ui"
require "garnet-ui/plugin"
require "garnet-text-system"

module Garnet::Examples::LanternQuay
  # Marker components for Lantern Quay's HUD and conversation UI nodes.
  struct HudPanel < Garnet::Component; end

  struct FooterPanel < Garnet::Component; end

  struct LocationLabel < Garnet::Component; end

  struct ObjectiveLabel < Garnet::Component; end

  struct PromptLabel < Garnet::Component; end

  struct LightButton < Garnet::Component; end

  struct DialogSpeaker < Garnet::Component; end

  struct DialogText < Garnet::Component; end

  struct PositiveButton < Garnet::Component; end

  struct NegativeButton < Garnet::Component; end

  struct ConversationDialog < Garnet::Component; end

  # UI synchronization state stored as a World resource.
  class ConsoleState
    getter family : Garnet::Text::FontFamily
    property last_dialogue : Dialogue? = nil
    property last_location : String? = nil
    property last_objective : String? = nil
    property last_prompt : String? = nil
    property last_night : Bool? = nil
    property dimensions : Tuple(Float32, Float32)? = nil

    def initialize(@family = Garnet::Text.system_family)
    end
  end

  # Pure ECS HUD, prompt, light button and conversation dialog, run by
  # `UI::Plugin`. System `quay.console` (PostUpdate) refreshes captions from
  # `Quest`, `Whereabouts` and the screen size.
  class Console
    include Garnet::Plugin
    alias U = Garnet::UI
    alias L = Garnet::Layout
    alias T = Garnet::Text

    private IVORY  = Color.new(0.90_f32, 0.81_f32, 0.62_f32, 1_f32)
    private STEEL  = Color.new(0.46_f32, 0.56_f32, 0.60_f32, 1_f32)
    private INK    = Color.new(0.017_f32, 0.032_f32, 0.043_f32, 0.96_f32)
    private AMBER  = Color.new(0.87_f32, 0.49_f32, 0.18_f32, 1_f32)
    private BUTTON = Color.new(0.065_f32, 0.112_f32, 0.13_f32, 1_f32)

    def build(world : World) : Nil
      world.require_plugin(Town)
      state = world.resource(ConsoleState) { ConsoleState.new }
      root = build_ui(world, state)
      world.add_plugin(U::Plugin.new(root, U::Theme.dark.with_colors({:surface => INK, :border => STEEL})))
      world.adopt(root)
      world.schedule.add(:post_update, name: "quay.console") { |w, _| refresh(w) }
    end

    private def build_ui(world : World, state : ConsoleState) : Entity
      family = state.family
      root = U::Widgets.panel
      hud = U::Widgets.panel(U::Style.new(layout: L::Style.new(padding: 12_f32, gap: 3_f32)))
      hud << HudPanel.new
      hud << U::BoxStyle.new(fill: INK, radius: 9_f32, top: U::Border.new(2_f32, AMBER))
      location = title(family, "Lantern Quay", 21_f32, IVORY)
      location << LocationLabel.new
      hud << location
      objective = title(family, "", 13_f32, STEEL)
      objective << ObjectiveLabel.new
      hud << objective
      root << hud

      light_button = button(family, "Dusk  ·  L", "light", ToggleLight.new)
      light_button << LightButton.new
      root << light_button

      footer = U::Widgets.panel(U::Style.new(layout: L::Style.new(padding: 8_f32, gap: 1_f32)))
      footer << FooterPanel.new
      footer << U::BoxStyle.new(fill: INK, radius: 7_f32)
      prompt = title(family, "", 15_f32, IVORY)
      prompt << PromptLabel.new
      footer << prompt
      footer << title(family, "WASD / arrows  Walk     E  Interact     L  Change light", 11_f32, STEEL)
      footer << title(family, "Q / R or right drag  Orbit     Home  Reset camera", 11_f32, STEEL)
      root << footer

      dialog = U::Widgets.dialog(root, 478_f32, 205_f32, label: "Conversation",
        dismiss_outside: false, backdrop: Color.new(0, 0, 0, 0.34))
      # Open while `Quest#dialogue` is set (see `refresh`).
      dialog << ConversationDialog.new
      # The modal keeps Escape, which declines like the `:leave` action.
      dialog << U::Dismissible.new(false) { world.emit(Choice.new(false)); nil }
      dialog_speaker = title(family, "", 24_f32, IVORY)
      dialog_speaker << DialogSpeaker.new
      dialog_text = title(family, "", 15_f32, Color::WHITE)
      dialog_text << DialogText.new
      positive = button(family, "", "positive", Choice.new(true))
      positive << PositiveButton.new
      negative = button(family, "", "negative", Choice.new(false))
      negative << NegativeButton.new
      content = U::Widgets.panel(U::Style.new(layout: L::Style.new(padding: 17_f32, gap: 11_f32)))
      content << dialog_speaker
      content << dialog_text
      content << positive
      content << negative
      dialog << content
      root
    end

    private def refresh(world : World) : Nil
      state = world.resource(ConsoleState)
      family = state.family
      screen = world.resource(Garnet::Scene::Screen)
      quest = world.resource(Quest)
      width, height = screen.width, screen.height

      if state.dimensions != {width, height}
        state.dimensions = {width, height}
        world.query(HudPanel) { |e, _| place(e, 16_f32, 16_f32, 302_f32, 76_f32, padding: 10_f32) }
        world.query(FooterPanel) { |e, _| place(e, 16_f32, height - 80, 352_f32, 64_f32, padding: 7_f32) }
        world.query(LightButton) { |e, _| place(e, width - 139, 16_f32, 123_f32, 40_f32, padding: 7_f32) }
      end

      location = world.resource(Whereabouts).room.try(&.name) || Town.district(world).title
      if location != state.last_location
        state.last_location = location
        world.query(LocationLabel) { |e, _| caption(e, family, location, 21_f32, IVORY) }
      end

      objective = quest.objective
      if objective != state.last_objective
        state.last_objective = objective
        world.query(ObjectiveLabel) { |e, _| caption(e, family, objective, 13_f32, STEEL) }
      end

      prompt = Town.prompt(world)
      if prompt != state.last_prompt
        state.last_prompt = prompt
        world.query(PromptLabel) { |e, _| caption(e, family, prompt, 15_f32, IVORY) }
      end

      if state.last_night != quest.night?
        state.last_night = quest.night?
        text = quest.night? ? "Daylight  ·  L" : "Dusk  ·  L"
        world.query(LightButton) { |e, _| caption(e, family, text, 14_f32, IVORY) }
      end

      if state.last_dialogue != quest.dialogue
        state.last_dialogue = current = quest.dialogue
        if current
          world.query(DialogSpeaker) { |e, _| caption(e, family, current.speaker, 24_f32, IVORY) }
          world.query(DialogText) { |e, _| caption(e, family, current.text, 15_f32, Color::WHITE) }
          world.query(PositiveButton) { |e, _| caption(e, family, "1  #{current.accept}", 14_f32, IVORY) }
          world.query(NegativeButton) do |e, _|
            caption(e, family, "2  #{current.decline}", 14_f32, IVORY)
            e << e[U::Style].with_display(!current.decline.nil?)
          end
        end
        world.query(ConversationDialog) { |e, _| e << U::Shown.new(!current.nil?) }
      end
    end

    private def place(entity, x, y, width, height, *, padding) : Nil
      layout = L::Style.new(absolute: true, x: x.to_f32, y: y.to_f32, width: L::Length.points(width), height: L::Length.points(height), padding: padding, gap: 3_f32)
      entity << entity[U::Style].with_layout(layout)
    end

    private def caption(entity, family, text, size, color) : Nil
      entity << U::Caption.new(U::Label.new(text, family, size, color))
    end

    private def title(family, text, size, color) : Entity
      U::Widgets.label(U::Label.new(text, family, size, color))
    end

    private def button(family, text, id, event) : Entity
      node = U::Widgets.button(U::Label.new(text, family, 14_f32, IVORY),
        U::Style.new(layout: L::Style.new(height: L::Length.points(32_f32), padding: 5_f32)))
      node << U::BoxStyle.new(fill: BUTTON, border: U::Border.new(1_f32, STEEL), radius: 6_f32)
      node << U::Semantics.new(:button, test_id: id)
      node[U::Interactive].state.on_click_emit(event)
      node
    end
  end
end

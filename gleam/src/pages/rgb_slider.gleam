import gleam/int
import gleam/result
import lustre/attribute.{class}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

pub const title = "Synthèse additive RVB"

// MODEL

pub type Model {
  Model(red: Int, green: Int, blue: Int)
}

pub type Channel {
  Red
  Green
  Blue
}

pub fn init() -> Model {
  Model(red: 0, green: 0, blue: 0)
}

// UPDATE

pub type Msg {
  UserMovedSlider(Channel, Int)
}

pub fn update(model: Model, msg: Msg) -> Model {
  let UserMovedSlider(channel, value) = msg
  case channel {
    Red -> Model(..model, red: value)
    Green -> Model(..model, green: value)
    Blue -> Model(..model, blue: value)
  }
}

// VIEW

pub fn view(model: Model) -> Element(Msg) {
  html.div([class("rgb")], [
    html.div([class("rgb-sliders")], [
      slider(Red, model.red),
      slider(Green, model.green),
      slider(Blue, model.blue),
    ]),
    html.div([class("rgb-circles")], [
      circle(Red, rgb(model.red, 0, 0)),
      circle(Green, rgb(0, model.green, 0)),
      circle(Blue, rgb(0, 0, model.blue)),
    ]),
  ])
}

fn slider(channel: Channel, value: Int) -> Element(Msg) {
  html.div([class("rgb-slider")], [
    html.label([], [html.text(label(channel) <> " : " <> int.to_string(value))]),
    html.input([
      attribute.type_("range"),
      class("color-slider " <> css_class(channel)),
      attribute.min("0"),
      attribute.max("255"),
      attribute.value(int.to_string(value)),
      event.on_input(fn(value) {
        UserMovedSlider(channel, value |> int.parse |> result.unwrap(0))
      }),
    ]),
  ])
}

/// A circle of light, placed by the stylesheet according to its channel.
fn circle(channel: Channel, color: String) -> Element(msg) {
  html.div(
    [
      class("rgb-circle " <> css_class(channel)),
      attribute.style("background-color", color),
    ],
    [],
  )
}

fn label(channel: Channel) -> String {
  case channel {
    Red -> "Rouge"
    Green -> "Vert"
    Blue -> "Bleu"
  }
}

fn css_class(channel: Channel) -> String {
  case channel {
    Red -> "red"
    Green -> "green"
    Blue -> "blue"
  }
}

fn rgb(red: Int, green: Int, blue: Int) -> String {
  "rgb("
  <> int.to_string(red)
  <> ", "
  <> int.to_string(green)
  <> ", "
  <> int.to_string(blue)
  <> ")"
}

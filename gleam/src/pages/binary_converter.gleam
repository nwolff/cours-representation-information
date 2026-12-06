import bin_hex_utils
import gleam/int
import lustre/attribute.{class}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

pub const title = "Convertisseur binaire-décimal-hexadécimal"

// MODEL

pub type Model {
  Model(bin: String, dec: String, hex: String)
}

pub fn init() -> Model {
  Model(bin: "", dec: "", hex: "")
}

// UPDATE

pub type Base {
  Bin
  Dec
  Hex
}

pub type Msg {
  UserTyped(Base, String)
}

pub fn update(model: Model, msg: Msg) -> Model {
  let UserTyped(base, input) = msg
  case input {
    "" -> init()
    _ ->
      case parse(base, input) {
        Ok(number) ->
          Model(
            bin: bin_hex_utils.bin(number),
            dec: number
              |> int.to_string
              |> bin_hex_utils.chunk(every: 3, with: "'"),
            hex: number
              |> bin_hex_utils.hex
              |> bin_hex_utils.chunk(every: 2, with: "'"),
          )
        // Keep what the student typed, so they can see and fix it.
        Error(Nil) -> set(model, base, input)
      }
  }
}

fn parse(base: Base, input: String) -> Result(Int, Nil) {
  case base {
    Bin -> bin_hex_utils.parse_binary_string(input)
    Dec -> bin_hex_utils.parse_decimal_string(input)
    Hex -> bin_hex_utils.parse_hex_string(input)
  }
}

fn set(model: Model, base: Base, value: String) -> Model {
  case base {
    Bin -> Model(..model, bin: value)
    Dec -> Model(..model, dec: value)
    Hex -> Model(..model, hex: value)
  }
}

// VIEW

pub fn view(model: Model) -> Element(Msg) {
  element.fragment([
    html.h2([], [html.text("Convertir des nombres")]),
    html.p([], [
      html.text("Fonctionne pour les nombres positifs jusqu'à 2"),
      html.sup([], [html.text("32")]),
      html.text(" - 1"),
    ]),
    html.br([]),
    field("bin", "Binaire", model.bin, Bin),
    field("dec", "Décimal", model.dec, Dec),
    field("hex", "Hexadécimal", model.hex, Hex),
  ])
}

fn field(id: String, label: String, value: String, base: Base) -> Element(Msg) {
  html.div([class("my-3")], [
    html.label([attribute.for(id), class("form-label")], [html.text(label)]),
    html.div([], [
      html.input([
        attribute.id(id),
        attribute.value(value),
        event.on_input(UserTyped(base, _)),
        class("form-control form-control-lg"),
      ]),
    ]),
  ])
}

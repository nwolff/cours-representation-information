import bin_hex_utils
import gleam/int
import gleam/string
import lustre/attribute.{class}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event

pub const title = "Convertisseur unicode"

// MODEL

pub type Model {
  Model(hex: String, text: String)
}

pub fn init() -> Model {
  Model(hex: "", text: "")
}

// UPDATE

pub type Msg {
  UserTypedHex(String)
  UserTypedText(String)
}

pub fn update(_model: Model, msg: Msg) -> Model {
  case msg {
    UserTypedHex(hex) -> {
      let text = case string.replace(hex, " ", "") {
        "" -> ""
        digits ->
          case bin_hex_utils.hex_from_string(string.lowercase(digits)) {
            Ok(code) -> character(code)
            Error(error) -> error
          }
      }
      Model(hex: string.uppercase(hex), text:)
    }

    UserTypedText(text) -> {
      let hex = case string.to_utf_codepoints(text) {
        [] -> ""
        [first, ..] -> first |> string.utf_codepoint_to_int |> int.to_base16
      }
      Model(hex:, text:)
    }
  }
}

/// The character with the given code, or the replacement character "�" if
/// there is none.
fn character(code: Int) -> String {
  case string.utf_codepoint(code) {
    Ok(codepoint) -> string.from_utf_codepoints([codepoint])
    Error(Nil) -> "\u{FFFD}"
  }
}

// VIEW

pub fn view(model: Model) -> Element(Msg) {
  element.fragment([
    html.h2([], [html.text("Convertir un caractère unicode")]),
    field("string", "Caractère", model.text, UserTypedText),
    field(
      "hex",
      "Numéro Unicode du caractère (en hexadécimal)",
      model.hex,
      UserTypedHex,
    ),
  ])
}

fn field(
  id: String,
  label: String,
  value: String,
  on_input: fn(String) -> Msg,
) -> Element(Msg) {
  html.div([class("my-3")], [
    html.label([attribute.for(id), class("form-label")], [html.text(label)]),
    html.div([], [
      html.input([
        attribute.id(id),
        attribute.value(value),
        event.on_input(on_input),
        class("form-control form-control-lg"),
      ]),
    ]),
  ])
}

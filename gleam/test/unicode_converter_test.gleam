import lustre
import lustre/dev/simulate
import pages/unicode_converter
import support.{shows_input, type_in}

fn converter() {
  lustre.simple(
    fn(_) { unicode_converter.init() },
    unicode_converter.update,
    unicode_converter.view,
  )
  |> simulate.start(Nil)
}

pub fn from_hex_test() {
  let page = converter() |> type_in("hex", "1f 600")
  assert shows_input(page, "hex", "1F 600")
  assert shows_input(page, "string", "😀")
}

pub fn from_invalid_hex_test() {
  let page = converter() |> type_in("hex", "4z")
  assert shows_input(
    page,
    "string",
    "\"4z\" is not a valid hexadecimal string because z is not a valid hexadecimal character.",
  )
}

pub fn from_too_large_hex_test() {
  let page = converter() |> type_in("hex", "110000")
  assert shows_input(page, "string", "\u{FFFD}")
}

pub fn from_text_uses_first_character_test() {
  let page = converter() |> type_in("string", "éa")
  assert shows_input(page, "hex", "E9")
  assert shows_input(page, "string", "éa")
}

pub fn from_emoji_test() {
  let page = converter() |> type_in("string", "😀")
  assert shows_input(page, "hex", "1F600")
}

import lustre
import lustre/dev/simulate
import pages/binary_converter
import support.{shows_input, type_in}

fn converter() {
  lustre.simple(
    fn(_) { binary_converter.init() },
    binary_converter.update,
    binary_converter.view,
  )
  |> simulate.start(Nil)
}

pub fn from_decimal_test() {
  let page = converter() |> type_in("dec", "1234567")
  assert shows_input(page, "bin", "1'0010'1101'0110'1000'0111")
  assert shows_input(page, "dec", "1'234'567")
  assert shows_input(page, "hex", "12'D6'87")
}

pub fn from_binary_test() {
  let page = converter() |> type_in("bin", "1111 1111")
  assert shows_input(page, "bin", "1111'1111")
  assert shows_input(page, "dec", "255")
  assert shows_input(page, "hex", "FF")
}

pub fn from_hex_test() {
  let page = converter() |> type_in("hex", "ff")
  assert shows_input(page, "bin", "1111'1111")
  assert shows_input(page, "dec", "255")
  assert shows_input(page, "hex", "FF")
}

pub fn keeps_invalid_input_test() {
  let page = converter() |> type_in("dec", "12") |> type_in("dec", "12x")
  assert shows_input(page, "dec", "12x")
  assert shows_input(page, "bin", "1100")
}

pub fn clears_everything_test() {
  let page = converter() |> type_in("dec", "12") |> type_in("hex", "")
  assert shows_input(page, "bin", "")
  assert shows_input(page, "dec", "")
  assert shows_input(page, "hex", "")
}

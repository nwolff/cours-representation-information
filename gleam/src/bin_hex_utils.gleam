//// Conversions between numbers and their binary / hexadecimal representations,
//// as displayed and typed by students.

import gleam/int
import gleam/list
import gleam/result
import gleam/string

/// Binary representation of `n`, with digits grouped by 4.
pub fn bin(n: Int) -> String {
  case n < 0 {
    True -> "-" <> bin(int.negate(n))
    False -> n |> int.to_base2 |> chunk(every: 4, with: "'")
  }
}

/// Hexadecimal representation of `n`, in uppercase.
pub fn hex(n: Int) -> String {
  case n < 0 {
    True -> "-" <> hex(int.negate(n))
    False -> int.to_base16(n)
  }
}

/// Binary representation of `n` on `num_bits` bits, with digits grouped by 4.
/// Negative numbers are represented in two's complement.
pub fn bin_rel(n: Int, on num_bits: Int) -> String {
  n
  |> twos_complement(num_bits)
  |> int.to_base2
  |> string.pad_start(to: num_bits, with: "0")
  |> chunk(every: 4, with: "'")
}

/// Hexadecimal representation of `n` on `num_bits` bits, one digit for every
/// 4 bits. Negative numbers are represented in two's complement.
pub fn hex_rel(n: Int, on num_bits: Int) -> String {
  n
  |> twos_complement(num_bits)
  |> int.to_base16
  |> string.pad_start(to: { num_bits + 3 } / 4, with: "0")
}

/// The number whose binary representation is `n` in two's complement on
/// `num_bits` bits: on 8 bits, -9 is stored as 2⁸ - 9 = 247 = 1111'0111.
fn twos_complement(n: Int, num_bits: Int) -> Int {
  case n < 0 {
    // 2^num_bits. Not `int.bitwise_shift_left(1, num_bits)`: on JavaScript,
    // shifts only work on 32 bits.
    True -> int.product(list.repeat(2, times: num_bits)) + n
    False -> n
  }
}

/// Groups characters by `size`, starting from the right, separated by `separator`.
///
/// The string is reversed so the groups can be made from the left, then
/// reversed back: this one reverse restores both the order of the groups and
/// the characters inside them. The separator is reversed too, so it must
/// read the same both ways (like "'" or " ").
pub fn chunk(s: String, every size: Int, with separator: String) -> String {
  s
  |> string.reverse
  |> string.to_graphemes
  |> list.sized_chunk(into: size)
  |> list.map(string.concat)
  |> string.join(separator)
  |> string.reverse
}

// PARSING

/// Digit group separators that are ignored when parsing, so that "1'422" or
/// "111 0101" can be parsed. Pasted text often contains typographic apostrophes
/// or non-breaking spaces instead of plain ones, so those are accepted too.
const separators = [
  "'", "’", "‘", "ʼ", "′", "`", "´", " ", "\t", "\u{00A0}", "\u{2009}",
  "\u{202F}",
]

fn remove_separators(s: String) -> String {
  s
  |> string.to_graphemes
  |> list.filter(fn(c) { !list.contains(separators, c) })
  |> string.concat
}

pub fn parse_binary_string(s: String) -> Result(Int, Nil) {
  case s |> remove_separators |> string.to_utf_codepoints {
    [] -> Error(Nil)
    digits -> digits |> parse_digits(2) |> result.replace_error(Nil)
  }
}

pub fn parse_decimal_string(s: String) -> Result(Int, Nil) {
  s |> remove_separators |> int.parse
}

pub fn parse_hex_string(s: String) -> Result(Int, Nil) {
  s
  |> remove_separators
  |> string.lowercase
  |> hex_from_string
  |> result.replace_error(Nil)
}

/// Parses a hexadecimal number, optionally preceded by a minus sign.
/// The error explains why the string is not valid.
pub fn hex_from_string(s: String) -> Result(Int, String) {
  let #(sign, digits) = case s {
    "-" <> rest -> #(-1, rest)
    _ -> #(1, s)
  }
  case s {
    "" -> Error("Empty strings are not valid hexadecimal strings.")
    _ ->
      digits
      |> string.to_utf_codepoints
      |> parse_digits(16)
      |> result.map(fn(n) { sign * n })
      |> result.map_error(fn(invalid) {
        "\""
        <> s
        <> "\" is not a valid hexadecimal string because "
        <> string.from_utf_codepoints([invalid])
        <> " is not a valid hexadecimal character."
      })
  }
}

/// Parses digits in the given base, or returns the first invalid digit.
fn parse_digits(
  digits: List(UtfCodepoint),
  base: Int,
) -> Result(Int, UtfCodepoint) {
  list.try_fold(digits, 0, fn(total, digit) {
    case digit_value(digit) {
      Ok(value) if value < base -> Ok(total * base + value)
      _ -> Error(digit)
    }
  })
}

fn digit_value(digit: UtfCodepoint) -> Result(Int, Nil) {
  let code = string.utf_codepoint_to_int(digit)
  case code {
    _ if code >= 0x30 && code <= 0x39 -> Ok(code - 0x30)
    _ if code >= 0x61 && code <= 0x66 -> Ok(code - 0x61 + 10)
    _ if code >= 0x41 && code <= 0x46 -> Ok(code - 0x41 + 10)
    _ -> Error(Nil)
  }
}

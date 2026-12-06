import bin_hex_utils.{
  bin, bin_rel, chunk, hex, hex_from_string, hex_rel, parse_binary_string,
  parse_decimal_string, parse_hex_string,
}

// CHUNK

pub fn chunk_empty_is_empty_test() {
  assert chunk("", every: 4, with: "'") == ""
}

pub fn chunk_short_does_not_change_test() {
  assert chunk("1000", every: 4, with: "'") == "1000"
}

pub fn chunk_just_once_test() {
  assert chunk("10000", every: 4, with: "'") == "1'0000"
}

pub fn chunk_just_before_twice_test() {
  assert chunk("10000000", every: 4, with: "'") == "1000'0000"
}

pub fn chunk_twice_test() {
  assert chunk("100000000", every: 4, with: "'") == "1'0000'0000"
}

pub fn chunk_by_three_test() {
  assert chunk("1234567", every: 3, with: "'") == "1'234'567"
}

pub fn chunk_seven_digits_test() {
  assert chunk("1110001", every: 4, with: "'") == "111'0001"
}

// BIN

pub fn bin_0_test() {
  assert bin(0) == "0"
}

pub fn bin_3_test() {
  assert bin(3) == "11"
}

pub fn bin_255_test() {
  assert bin(255) == "1111'1111"
}

// BIN REL

pub fn bin_rel_10_on_8_bits_test() {
  assert bin_rel(10, on: 8) == "0000'1010"
}

pub fn bin_rel_255_on_8_bits_test() {
  assert bin_rel(255, on: 8) == "1111'1111"
}

pub fn bin_rel_minus_9_on_8_bits_test() {
  assert bin_rel(-9, on: 8) == "1111'0111"
}

pub fn bin_rel_minus_1_on_8_bits_test() {
  assert bin_rel(-1, on: 8) == "1111'1111"
}

pub fn bin_rel_minus_128_on_8_bits_test() {
  assert bin_rel(-128, on: 8) == "1000'0000"
}

pub fn bin_rel_minus_9_on_16_bits_test() {
  assert bin_rel(-9, on: 16) == "1111'1111'1111'0111"
}

// HEX

pub fn hex_0_test() {
  assert hex(0) == "0"
}

pub fn hex_256_test() {
  assert hex(256) == "100"
}

pub fn hex_255_test() {
  assert hex(255) == "FF"
}

// HEX REL

pub fn hex_rel_10_on_8_bits_test() {
  assert hex_rel(10, on: 8) == "0A"
}

pub fn hex_rel_127_on_8_bits_test() {
  assert hex_rel(127, on: 8) == "7F"
}

pub fn hex_rel_minus_128_on_8_bits_test() {
  assert hex_rel(-128, on: 8) == "80"
}

pub fn hex_rel_minus_1_on_8_bits_test() {
  assert hex_rel(-1, on: 8) == "FF"
}

pub fn hex_rel_minus_9_on_8_bits_test() {
  assert hex_rel(-9, on: 8) == "F7"
}

pub fn hex_rel_minus_9_on_16_bits_test() {
  assert hex_rel(-9, on: 16) == "FFF7"
}

// PARSING

pub fn parse_binary_test() {
  assert parse_binary_string("1111'0111") == Ok(247)
}

pub fn parse_binary_with_spaces_test() {
  assert parse_binary_string("111 0101") == Ok(117)
}

pub fn parse_binary_rejects_other_digits_test() {
  assert parse_binary_string("102") == Error(Nil)
}

pub fn parse_binary_rejects_empty_test() {
  assert parse_binary_string("'") == Error(Nil)
}

pub fn parse_decimal_with_typographic_apostrophe_test() {
  assert parse_decimal_string("1’422") == Ok(1422)
}

pub fn parse_decimal_with_non_breaking_spaces_test() {
  assert parse_decimal_string("1\u{00A0}000\u{202F}000") == Ok(1_000_000)
}

pub fn parse_decimal_rejects_letters_test() {
  assert parse_decimal_string("12a") == Error(Nil)
}

pub fn parse_hex_any_case_test() {
  assert parse_hex_string("Ff'fF") == Ok(65_535)
}

pub fn parse_hex_rejects_other_letters_test() {
  assert parse_hex_string("fg") == Error(Nil)
}

pub fn hex_from_string_test() {
  assert hex_from_string("ff") == Ok(255)
}

pub fn hex_from_string_invalid_character_test() {
  assert hex_from_string("fg")
    == Error(
      "\"fg\" is not a valid hexadecimal string because g is not a valid hexadecimal character.",
    )
}

pub fn hex_from_string_negative_test() {
  assert hex_from_string("-1a") == Ok(-26)
}

pub fn hex_from_string_empty_test() {
  assert hex_from_string("")
    == Error("Empty strings are not valid hexadecimal strings.")
}

pub fn hex_from_string_explains_error_test() {
  assert hex_from_string("1g2h")
    == Error(
      "\"1g2h\" is not a valid hexadecimal string because g is not a valid hexadecimal character.",
    )
}

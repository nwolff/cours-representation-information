//// Random numbers used to build the binary and hexadecimal exercises.

import gleam/int
import gleam/list
import prng/random.{type Generator}

pub type ExercisesData {
  ExercisesData(
    dec2bin: List(Int),
    bin2dec: List(Int),
    addition: List(#(Int, Int)),
    dec2bin_relative: List(Int),
    bin2dec_relative: List(Int),
    addition_relative: List(#(Int, Int)),
    bin2hex: List(Int),
    hex2bin: List(Int),
    dec2hex: List(Int),
    hex2dec: List(Int),
    hex2dec_relative: List(Int),
  )
}

pub fn generator() -> Generator(ExercisesData) {
  use dec2bin <- random.then(conversion_numbers())
  use bin2dec <- random.then(conversion_numbers())
  use addition <- random.then(addition())
  use dec2bin_relative <- random.then(relative_conversion_numbers())
  use bin2dec_relative <- random.then(relative_conversion_numbers())
  use addition_relative <- random.then(addition_relative())
  use bin2hex <- random.then(conversion_numbers())
  use hex2bin <- random.then(conversion_numbers())
  use dec2hex <- random.then(conversion_numbers())
  use hex2dec <- random.then(conversion_numbers())
  use hex2dec_relative <- random.map(relative_conversion_numbers())
  ExercisesData(
    dec2bin:,
    bin2dec:,
    addition:,
    dec2bin_relative:,
    bin2dec_relative:,
    addition_relative:,
    bin2hex:,
    hex2bin:,
    dec2hex:,
    hex2dec:,
    hex2dec_relative:,
  )
}

fn conversion_numbers() -> Generator(List(Int)) {
  all([s(), l(), xl()])
}

fn relative_conversion_numbers() -> Generator(List(Int)) {
  all([negative(xs()), m(), negative(m())])
}

fn addition() -> Generator(List(#(Int, Int))) {
  all([pair(s(), m()), pair(m(), l()), pair(l(), m())])
}

fn addition_relative() -> Generator(List(#(Int, Int))) {
  all([
    pair(m(), negative(m())),
    pair(m(), negative(m())),
    pair(negative(s()), negative(s())),
  ])
}

// SIZES

fn xs() -> Generator(Int) {
  random.int(5, 7)
}

fn s() -> Generator(Int) {
  random.int(8, 15)
}

fn m() -> Generator(Int) {
  random.int(16, 127)
}

fn l() -> Generator(Int) {
  random.int(128, 255)
}

fn xl() -> Generator(Int) {
  random.int(256, 511)
}

// COMBINATORS

fn negative(generator: Generator(Int)) -> Generator(Int) {
  random.map(generator, int.negate)
}

fn pair(first: Generator(a), second: Generator(b)) -> Generator(#(a, b)) {
  use a <- random.then(first)
  use b <- random.map(second)
  #(a, b)
}

/// A list with one value from each generator.
fn all(generators: List(Generator(a))) -> Generator(List(a)) {
  use rest, generator <- list.fold_right(generators, random.constant([]))
  use first <- random.then(generator)
  use others <- random.map(rest)
  [first, ..others]
}

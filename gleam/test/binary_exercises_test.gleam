import bin_hex_utils
import binary_exercises_data.{type ExercisesData}
import gleam/list
import lustre/dev/query
import pages/binary_exercises
import prng/random

fn data(seed: Int) -> ExercisesData {
  let #(data, _) =
    random.step(binary_exercises_data.generator(), random.new_seed(seed))
  data
}

fn in_ranges(numbers: List(Int), ranges: List(#(Int, Int))) -> Bool {
  list.length(numbers) == list.length(ranges)
  && list.zip(numbers, ranges)
  |> list.all(fn(pair) {
    let #(n, #(low, high)) = pair
    low <= n && n <= high
  })
}

pub fn numbers_are_in_their_ranges_test() {
  let #(many, _) =
    binary_exercises_data.generator()
    |> random.fixed_size_list(100)
    |> random.step(random.new_seed(42))
  use data <- list.each(many)
  assert in_ranges(data.dec2bin, [#(8, 15), #(128, 255), #(256, 511)])
  assert in_ranges(data.dec2bin_relative, [#(-7, -5), #(16, 127), #(-127, -16)])
}

pub fn same_seed_same_exercises_test() {
  assert data(42) == data(42)
  assert data(42) != data(43)
}

pub fn shows_every_question_with_its_answer_test() {
  let #(exercises, _) =
    random.step(binary_exercises.generator(), random.new_seed(42))
  let page = binary_exercises.view(exercises)

  let exercise = query.element(query.class("exercise"))
  assert list.length(query.find_all(in: page, matching: exercise)) == 11

  let answer = query.element(query.class("answer"))
  assert list.length(query.find_all(in: page, matching: answer)) == 33
}

pub fn answer_follows_its_question_test() {
  let #(exercises, _) =
    random.step(binary_exercises.generator(), random.new_seed(42))
  let assert [first_exercise, ..] = exercises
  let assert [binary_exercises.Question(question:, answer:), ..] =
    first_exercise.questions
  let assert [binary_exercises.Decimal(n)] = question
  assert answer == [binary_exercises.Binary(bin_hex_utils.bin(n))]
}

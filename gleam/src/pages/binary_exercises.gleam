import bin_hex_utils.{bin, bin_rel, hex, hex_rel}
import binary_exercises_data.{type ExercisesData}
import gleam/int
import gleam/list
import gleam/string
import lustre/attribute.{class}
import lustre/element.{type Element}
import lustre/element/html
import prng/random.{type Generator}

pub const title = "Exercices binaire et hexadécimal"

// MODEL

pub type Part {
  Text(String)
  Decimal(Int)
  Binary(String)
  Hexadecimal(String)
  Gap
}

pub type Question {
  Question(question: List(Part), answer: List(Part))
}

pub type Exercise {
  Exercise(title: String, description: String, questions: List(Question))
}

pub type Model =
  List(Exercise)

pub fn generator() -> Generator(Model) {
  random.map(binary_exercises_data.generator(), exercises_from_data)
}

pub fn exercises_from_data(data: ExercisesData) -> List(Exercise) {
  [
    Exercise(
      title: "1. Convertir ces nombres décimaux vers le binaire",
      description: "Utiliser la grille de conversion décimal-binaire",
      questions: list.map(data.dec2bin, fn(n) {
        Question([Decimal(n)], [Binary(bin(n))])
      }),
    ),
    Exercise(
      title: "2. Convertir ces nombres binaires positifs vers le décimal",
      description: "Utiliser la grille de conversion décimal-binaire",
      questions: list.map(data.bin2dec, fn(n) {
        Question([Binary(bin(n))], [Decimal(n)])
      }),
    ),
    Exercise(
      title: "3. Effectuer ces additions de nombres positifs en binaire",
      description: "Vérifier les calculs en passant par le décimal",
      questions: list.map(data.addition, fn(pair) {
        let #(a, b) = pair
        Question([Binary(bin(a)), Text("+"), Binary(bin(b))], [
          Binary(bin(a + b)),
          Gap,
          ..verification(a, b)
        ])
      }),
    ),
    Exercise(
      title: "4. Convertir ces nombres décimaux relatifs vers le binaire",
      description: "En complément à deux sur 8 bits",
      questions: list.map(data.dec2bin_relative, fn(n) {
        Question([Decimal(n)], [Binary(bin_rel(n, on: 8))])
      }),
    ),
    Exercise(
      title: "5. Convertir ces nombres binaires relatifs en complément à deux vers le décimal",
      description: "",
      questions: list.map(data.bin2dec_relative, fn(n) {
        Question([Binary(bin_rel(n, on: 8))], [Decimal(n)])
      }),
    ),
    Exercise(
      title: "6. Effectuer ces additions binaires de nombres relatifs en complément à 2",
      description: "Vérifier les calculs en passant par le décimal",
      questions: list.map(data.addition_relative, fn(pair) {
        let #(a, b) = pair
        Question(
          [Binary(bin_rel(a, on: 8)), Text("+"), Binary(bin_rel(b, on: 8))],
          [Binary(bin_rel(a + b, on: 8)), Gap, ..verification(a, b)],
        )
      }),
    ),
    Exercise(
      title: "7. Convertir ces nombres binaires vers l'hexadécimal",
      description: "",
      questions: list.map(data.bin2hex, fn(n) {
        Question([Binary(bin(n))], [Hexadecimal(hex(n))])
      }),
    ),
    Exercise(
      title: "8. Convertir ces nombres hexadécimaux vers le binaire",
      description: "",
      questions: list.map(data.hex2bin, fn(n) {
        Question([Hexadecimal(hex(n))], [Binary(bin(n))])
      }),
    ),
    Exercise(
      title: "9. Convertir ces nombres décimaux vers l'hexadécimal",
      description: "",
      questions: list.map(data.dec2hex, fn(n) {
        Question([Decimal(n)], [Hexadecimal(hex(n))])
      }),
    ),
    Exercise(
      title: "A. Convertir ces nombres hexadécimaux positifs vers le décimal",
      description: "",
      questions: list.map(data.hex2dec, fn(n) {
        Question([Hexadecimal(hex(n))], [Decimal(n)])
      }),
    ),
    Exercise(
      title: "B. Convertir ces nombres hexadécimaux relatifs sur 8 bits vers le décimal",
      description: "",
      questions: list.map(data.hex2dec_relative, fn(n) {
        Question([Hexadecimal(hex_rel(n, on: 8))], [Decimal(n)])
      }),
    ),
  ]
}

fn verification(a: Int, b: Int) -> List(Part) {
  [
    Text("Vérification: "),
    Decimal(a),
    Text("+"),
    Decimal(b),
    Text("="),
    Decimal(a + b),
  ]
}

// VIEW

pub fn view(exercises: Model) -> Element(msg) {
  element.fragment([
    html.h1([], [html.text(title)]),
    html.p([], [
      html.text(
        "Passer le doigt ou la souris sur une question pour voir la solution",
      ),
    ]),
    html.br([]),
    ..list.map(exercises, view_exercise)
  ])
}

fn view_exercise(exercise: Exercise) -> Element(msg) {
  html.div([class("exercise")], [
    html.h5([], [html.text(exercise.title)]),
    html.p([], [html.text(exercise.description)]),
    html.ul(
      [class("list-group list-group-flush w-50")],
      list.map(exercise.questions, view_question),
    ),
    html.br([]),
  ])
}

/// The answer is revealed when hovering the question (see style.css).
fn view_question(question: Question) -> Element(msg) {
  html.li([class("list-group-item")], [
    html.div([], [
      html.div([class("question")], list.map(question.question, view_part)),
      html.div([class("answer")], list.map(question.answer, view_part)),
    ]),
  ])
}

fn view_part(part: Part) -> Element(msg) {
  case part {
    Text(s) -> html.text(" " <> s <> " ")
    Decimal(n) -> html.text(int.to_string(n))
    Binary(b) -> html.code([], [html.text(b)])
    Hexadecimal(h) ->
      html.span([], [
        html.text("(" <> h <> ")"),
        html.sub([], [html.text("16")]),
      ])
    Gap -> html.text(string.repeat("\u{00A0}", times: 6))
  }
}

//// Gleam doesn't track side effects, so this test checks by reading the
//// source code that they only happen in the entry point, the edge of the app.
//// Everything else (conversions, random generators, pages, layout) must be
//// pure: the same arguments always give the same result.
////
//// It's a textual check, so it can be fooled (by aliasing a module, for
//// example), but it catches the honest mistakes.

import gleam/list
import gleam/string
import simplifile

/// The only module allowed to have side effects.
const entry_point = "src/representation_information.gleam"

/// The only JavaScript code, used by the entry point.
const ffi = "src/representation_information_ffi.mjs"

type Rule {
  Rule(description: String, breaks: fn(String) -> Bool)
}

/// What only the entry point is allowed to do.
fn rules() -> List(Rule) {
  [
    Rule("draws a random number", fn(code) {
      uses(code, "gleam/int", "random")
      || uses(code, "gleam/float", "random")
      || uses(code, "gleam/list", "shuffle")
      || uses(code, "gleam/list", "sample")
    }),
    Rule("writes an effect", uses(_, "lustre/effect", "from")),
    Rule("reads or changes the url", imports(_, "modem")),
    Rule("prints", fn(code) { imports(code, "gleam/io") || has_echo(code) }),
    Rule("calls JavaScript or Erlang", string.contains(_, "@external")),
  ]
}

pub fn only_the_entry_point_has_side_effects_test() {
  let assert Ok(files) = simplifile.get_files(in: "src")
  let violations = {
    use file <- list.flat_map(files)
    case string.ends_with(file, ".gleam") && file != entry_point {
      False -> []
      True -> {
        let assert Ok(code) = simplifile.read(file)
        let code = normalise(code)
        use rule <- list.filter_map(rules())
        case rule.breaks(code) {
          True -> Ok(file <> " " <> rule.description)
          False -> Error(Nil)
        }
      }
    }
  }
  assert violations == []
}

pub fn the_only_javascript_is_the_entry_point_ffi_test() {
  let assert Ok(files) = simplifile.get_files(in: "src")
  let javascript =
    list.filter(files, fn(file) {
      string.ends_with(file, ".mjs") || string.ends_with(file, ".js")
    })
  assert javascript == [ffi]
}

/// The rules themselves must catch what they are meant to catch.
pub fn rules_catch_side_effects_test() {
  let broken = fn(code) {
    list.filter_map(rules(), fn(rule) {
      case rule.breaks(normalise(code)) {
        True -> Ok(rule.description)
        False -> Error(Nil)
      }
    })
  }
  assert broken("import gleam/int\nfn f() { int.random(10) }")
    == ["draws a random number"]
  assert broken("import gleam/int.{random}\nfn f() { random(10) }")
    == ["draws a random number"]
  assert broken(
      "import gleam/float.{\n  floor,\n  random,\n}\nfn f() { random() }",
    )
    == ["draws a random number"]
  assert broken("import gleam/list\nfn f(l) { list.shuffle(l) }")
    == ["draws a random number"]
  assert broken("import lustre/effect\nfn f() { effect.from(g) }")
    == ["writes an effect"]
  assert broken("import modem\n") == ["reads or changes the url"]
  assert broken("fn f(x) { x |> echo }") == ["prints"]
  assert broken("@external(javascript, \"./f.mjs\", \"f\")\nfn f() -> Nil")
    == ["calls JavaScript or Erlang"]
  assert broken("import gleam/int\nfn f(n) { int.to_string(n) }") == []
  assert broken("// int.random(10) is impure") == []
  assert broken("import lustre/effect\nfn f() { effect.none() }") == []
}

// MATCHING SOURCE CODE

/// Whether the code imports the module, then uses one of its functions,
/// qualified (`int.random(…)`) or not (`import gleam/int.{random}`).
fn uses(code: String, module: String, function: String) -> Bool {
  let name = module_name(module)
  list.any(import_lines(code, module), fn(line) {
    string.contains(code, name <> "." <> function <> "(")
    || list.contains(unqualified_imports(line), function)
  })
}

fn imports(code: String, module: String) -> Bool {
  import_lines(code, module) != []
}

fn import_lines(code: String, module: String) -> List(String) {
  use line <- list.filter(string.split(code, "\n"))
  let line = string.trim(line)
  line == "import " <> module
  || string.starts_with(line, "import " <> module <> ".")
  || string.starts_with(line, "import " <> module <> " ")
}

/// The functions in `import gleam/int.{random, to_string}`.
fn unqualified_imports(import_line: String) -> List(String) {
  case string.split_once(import_line, ".{") {
    Ok(#(_, names)) ->
      names
      |> string.replace("}", "")
      |> string.split(",")
      |> list.map(string.trim)
    Error(Nil) -> []
  }
}

fn module_name(module: String) -> String {
  case list.last(string.split(module, "/")) {
    Ok(name) -> name
    Error(Nil) -> module
  }
}

/// Gleam's `echo` keyword prints a value, for debugging.
fn has_echo(code: String) -> Bool {
  code
  |> string.replace("\n", " ")
  |> string.replace("(", " ")
  |> string.split(" ")
  |> list.contains("echo")
}

/// Removes comments, and puts imports split by `gleam format` on one line.
fn normalise(code: String) -> String {
  code
  |> string.split("\n")
  |> list.map(fn(line) {
    case string.split_once(line, "//") {
      Ok(#(before, _)) -> before
      Error(Nil) -> line
    }
  })
  |> string.join("\n")
  |> string.replace("{\n", "{")
  |> string.replace(",\n", ",")
  |> string.replace("\n}", "}")
}

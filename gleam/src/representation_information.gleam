import gleam/int
import gleam/option.{type Option, None, Some}
import gleam/uri.{type Uri}
import layout
import lustre
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import modem
import pages/binary_converter
import pages/binary_exercises
import pages/home
import pages/not_found
import pages/rgb_slider
import pages/unicode_converter
import prng/random
import route.{type Route}

pub fn main() {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}

// MODEL

pub type Model {
  HomePage
  /// The exercises are `None` until they have been generated.
  BinaryExercisesPage(Option(binary_exercises.Model))
  BinaryConverterPage(binary_converter.Model)
  UnicodeConverterPage(unicode_converter.Model)
  RgbSliderPage(rgb_slider.Model)
  NotFoundPage(uri: Uri)
}

fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  let #(model, effect) = case modem.initial_uri() {
    Ok(uri) -> go_to(route.from_uri(uri))
    Error(Nil) -> go_to(route.Home)
  }
  #(model, effect.batch([modem.init(UserNavigatedTo), effect]))
}

/// Displays the route's page, in its initial state.
fn go_to(route: Route) -> #(Model, Effect(Msg)) {
  let model = case route {
    route.Home -> HomePage
    route.BinaryExercises -> BinaryExercisesPage(None)
    route.BinaryConverter -> BinaryConverterPage(binary_converter.init())
    route.UnicodeConverter -> UnicodeConverterPage(unicode_converter.init())
    route.RgbSlider -> RgbSliderPage(rgb_slider.init())
    route.NotFound(uri:) -> NotFoundPage(uri)
  }
  let effect = case route {
    route.BinaryExercises -> generate_exercises()
    _ -> effect.none()
  }
  #(model, effect.batch([set_title(model), effect]))
}

/// A new set of exercises each time the page is displayed.
fn generate_exercises() -> Effect(Msg) {
  use dispatch <- effect.from
  let seed = random.new_seed(int.random(random.max_int))
  let #(exercises, _seed) = random.step(binary_exercises.generator(), seed)
  dispatch(ExercisesGenerated(exercises))
}

fn current_route(model: Model) -> Route {
  case model {
    HomePage -> route.Home
    BinaryExercisesPage(_) -> route.BinaryExercises
    BinaryConverterPage(_) -> route.BinaryConverter
    UnicodeConverterPage(_) -> route.UnicodeConverter
    RgbSliderPage(_) -> route.RgbSlider
    NotFoundPage(uri:) -> route.NotFound(uri:)
  }
}

// UPDATE

pub type Msg {
  UserNavigatedTo(Uri)
  ExercisesGenerated(binary_exercises.Model)
  BinaryConverterMsg(binary_converter.Msg)
  UnicodeConverterMsg(unicode_converter.Msg)
  RgbSliderMsg(rgb_slider.Msg)
}

fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    UserNavigatedTo(uri) -> {
      let route = route.from_uri(uri)
      // Following a link to the current page keeps its state.
      case route == current_route(model) {
        True -> #(model, effect.none())
        False -> go_to(route)
      }
    }
    _ -> #(update_page(model, msg), effect.none())
  }
}

fn update_page(model: Model, msg: Msg) -> Model {
  case msg, model {
    ExercisesGenerated(exercises), BinaryExercisesPage(None) ->
      BinaryExercisesPage(Some(exercises))
    BinaryConverterMsg(page_msg), BinaryConverterPage(page_model) ->
      BinaryConverterPage(binary_converter.update(page_model, page_msg))
    UnicodeConverterMsg(page_msg), UnicodeConverterPage(page_model) ->
      UnicodeConverterPage(unicode_converter.update(page_model, page_msg))
    RgbSliderMsg(page_msg), RgbSliderPage(page_model) ->
      RgbSliderPage(rgb_slider.update(page_model, page_msg))
    // A message from a page that is no longer displayed.
    _, _ -> model
  }
}

// VIEW

fn title(model: Model) -> String {
  case model {
    HomePage -> home.title
    BinaryExercisesPage(_) -> binary_exercises.title
    BinaryConverterPage(_) -> binary_converter.title
    UnicodeConverterPage(_) -> unicode_converter.title
    RgbSliderPage(_) -> rgb_slider.title
    NotFoundPage(_) -> not_found.title
  }
}

fn set_title(model: Model) -> Effect(msg) {
  let page_title = title(model)
  use _dispatch <- effect.from
  set_document_title(page_title)
}

@external(javascript, "./representation_information_ffi.mjs", "set_document_title")
fn set_document_title(title: String) -> Nil

fn view(model: Model) -> Element(Msg) {
  case model {
    HomePage -> layout.view(home.view())
    BinaryExercisesPage(Some(exercises)) ->
      layout.view(binary_exercises.view(exercises))
    BinaryExercisesPage(None) -> layout.view(element.none())
    BinaryConverterPage(page_model) ->
      binary_converter.view(page_model)
      |> element.map(BinaryConverterMsg)
      |> layout.view
    UnicodeConverterPage(page_model) ->
      unicode_converter.view(page_model)
      |> element.map(UnicodeConverterMsg)
      |> layout.view
    // The RGB slider and the "not found" pages take the whole screen.
    RgbSliderPage(page_model) ->
      rgb_slider.view(page_model) |> element.map(RgbSliderMsg)
    NotFoundPage(_) -> not_found.view()
  }
}

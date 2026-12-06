import gleam/uri.{type Uri}
import lustre/attribute.{type Attribute}

pub type Route {
  Home
  BinaryExercises
  BinaryConverter
  UnicodeConverter
  RgbSlider
  NotFound(uri: Uri)
}

pub fn from_uri(uri: Uri) -> Route {
  case uri.path_segments(uri.path) {
    [] -> Home
    ["binary-exercises"] -> BinaryExercises
    ["binary-converter"] -> BinaryConverter
    ["unicode-converter"] -> UnicodeConverter
    ["r-g-b-slider"] -> RgbSlider
    _ -> NotFound(uri:)
  }
}

/// An `href` attribute for a link to the route.
pub fn href(route: Route) -> Attribute(msg) {
  attribute.href(case route {
    Home -> "/"
    BinaryExercises -> "/binary-exercises"
    BinaryConverter -> "/binary-converter"
    UnicodeConverter -> "/unicode-converter"
    RgbSlider -> "/r-g-b-slider"
    NotFound(uri:) -> uri.to_string(uri)
  })
}

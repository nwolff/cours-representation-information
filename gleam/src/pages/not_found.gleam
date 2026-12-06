import lustre/element.{type Element}
import lustre/element/html

pub const title = "Page not found"

pub fn view() -> Element(msg) {
  html.text(title)
}

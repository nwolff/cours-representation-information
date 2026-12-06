import lustre/attribute.{class, href}
import lustre/element.{type Element}
import lustre/element/html
import route.{type Route}

/// The navigation bar above the page's content.
pub fn view(content: Element(msg)) -> Element(msg) {
  element.fragment([
    html.nav([class("navbar navbar-dark bg-dark navbar-expand-sm")], [
      html.div([class("container-fluid")], [
        html.ul([class("navbar-nav")], [
          html.a([class("navbar-brand"), route.href(route.Home)], [
            html.img([
              attribute.src("/brand.png"),
              attribute.width(30),
              attribute.height(30),
            ]),
          ]),
          nav_link("Exercices binaire et hexadécimal", route.BinaryExercises),
          nav_link("bin-dec-hex", route.BinaryConverter),
          nav_link("Unicode", route.UnicodeConverter),
          nav_link("RVB", route.RgbSlider),
        ]),
        html.a(
          [
            class("nav-link ms-auto text-secondary"),
            href("/about.html"),
            attribute.target("_blank"),
            attribute.title("À propos"),
          ],
          [html.text("ⓘ")],
        ),
      ]),
    ]),
    html.div([class("container pt-4")], [html.main([], [content])]),
  ])
}

fn nav_link(label: String, to: Route) -> Element(msg) {
  html.a([class("nav-item nav-link mx-2"), route.href(to)], [
    html.text(label),
  ])
}

import lustre/attribute.{class}
import lustre/element.{type Element}
import lustre/element/html

pub const title = "Accueil"

pub fn view() -> Element(msg) {
  element.fragment([
    html.h1([], [html.text("Représentation de l'information")]),
    html.div([class("my-3")], [
      html.text("Utilisez le menu au dessus pour choisir une activité"),
    ]),
  ])
}

import lustre
import lustre/dev/query
import lustre/dev/simulate
import pages/rgb_slider
import support.{shows}

fn slider() {
  lustre.simple(fn(_) { rgb_slider.init() }, rgb_slider.update, rgb_slider.view)
  |> simulate.start(Nil)
}

fn move(page, channel: String, value: String) {
  let slider = query.and(query.class("color-slider"), query.class(channel))
  simulate.input(page, on: query.element(slider), value:)
}

fn circle(channel: String, color: String) {
  query.and(
    query.class("rgb-circle " <> channel),
    query.style("background-color", color),
  )
}

pub fn starts_black_test() {
  let page = slider()
  assert shows(page, query.text("Rouge : 0"))
  assert shows(page, circle("red", "rgb(0, 0, 0)"))
}

pub fn moving_a_slider_lights_its_circle_test() {
  let page = slider() |> move("green", "200")
  assert shows(page, query.text("Vert : 200"))
  assert shows(page, circle("green", "rgb(0, 200, 0)"))
  assert shows(page, circle("red", "rgb(0, 0, 0)"))
}

pub fn sliders_are_independent_test() {
  let page = slider() |> move("red", "10") |> move("blue", "255")
  assert shows(page, circle("red", "rgb(10, 0, 0)"))
  assert shows(page, circle("blue", "rgb(0, 0, 255)"))
}

//// Helpers to check what a simulated page displays.

import lustre/dev/query.{type Selector}
import lustre/dev/simulate.{type Simulation}

/// Whether the page shows an element matching the selector.
pub fn shows(simulation: Simulation(model, msg), selector: Selector) -> Bool {
  query.has(in: simulate.view(simulation), matching: selector)
}

/// Whether the input with the given id contains the value.
pub fn shows_input(
  simulation: Simulation(model, msg),
  id: String,
  value: String,
) -> Bool {
  shows(simulation, query.and(query.id(id), query.attribute("value", value)))
}

/// Types the value into the input with the given id.
pub fn type_in(
  simulation: Simulation(model, msg),
  id: String,
  value: String,
) -> Simulation(model, msg) {
  simulate.input(simulation, on: query.element(query.id(id)), value:)
}

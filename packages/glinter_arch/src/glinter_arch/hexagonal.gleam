import gleam/list

pub type Layer(driver) {
  Domain
  Application
  Infrastructure
  Driver(driver)
}

// Generic primitive: returns the prefix of `ordered` up to and including `layer`.
// Used by callers with custom layer types (e.g. a future CQRS addition).
pub fn depend_inward(ordered: List(layer), layer: layer) -> List(layer) {
  case ordered {
    [] -> []
    [first, ..] if first == layer -> [first]
    [first, ..rest] -> [first, ..depend_inward(rest, layer)]
  }
}

// Standard hexagonal allowed_layers for Layer(driver).
// driver_allowed: which driver variants this driver variant may import.
// Driver intentionally cannot see Infrastructure (the hexagonal rule).
pub fn allowed_layers(
  driver_allowed: fn(driver) -> List(driver),
  layer: Layer(driver),
) -> List(Layer(driver)) {
  case layer {
    Driver(d) ->
      list.append([Domain, Application], list.map(driver_allowed(d), Driver))
    other -> depend_inward([Domain, Application, Infrastructure], other)
  }
}

// Standard path-segment to layer mapper.
// Delegates driver-specific path parsing to the caller.
// Falls back to Domain for unrecognised path prefixes.
pub fn categorize_layer(
  categorize_driver: fn(List(String)) -> driver,
  path_parts: List(String),
) -> Layer(driver) {
  case path_parts {
    ["domain", ..] -> Domain
    ["application", ..] -> Application
    ["infrastructure", ..] -> Infrastructure
    ["driver", ..tail] -> Driver(categorize_driver(tail))
    _ -> Domain
  }
}

pub fn describe_layer(
  describe_driver: fn(driver) -> String,
  layer: Layer(driver),
) -> String {
  case layer {
    Domain -> "Domain"
    Application -> "Application"
    Infrastructure -> "Infrastructure"
    Driver(d) -> "Driver(" <> describe_driver(d) <> ")"
  }
}

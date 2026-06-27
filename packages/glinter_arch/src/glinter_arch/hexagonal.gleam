pub type Layer(app, driver) {
  Domain
  Application(app)
  Infrastructure
  Driver(driver)
}

pub fn is_layer_allowed(
  app_allowed: fn(app, app) -> Bool,
  app_sees_domain: fn(app) -> Bool,
  driver_allowed: fn(driver, driver) -> Bool,
  from: Layer(app, driver),
  to: Layer(app, driver),
) -> Bool {
  case from, to {
    from, to if from == to -> True
    Domain, _ -> False
    Application(from_a), Domain -> app_sees_domain(from_a)
    Application(from_a), Application(to_a) -> app_allowed(from_a, to_a)
    Application(_), _ -> False
    Infrastructure, Domain
    | Infrastructure, Application(_)
    | Infrastructure, Infrastructure
    -> True
    Infrastructure, _ -> False
    Driver(_), Domain | Driver(_), Application(_) -> True
    Driver(from_d), Driver(to_d) -> driver_allowed(from_d, to_d)
    Driver(_), _ -> False
  }
}

pub fn categorize_layer(
  categorize_app: fn(List(String)) -> app,
  categorize_driver: fn(List(String)) -> driver,
  path_parts: List(String),
) -> Layer(app, driver) {
  case path_parts {
    ["domain", ..] -> Domain
    ["application", ..tail] -> Application(categorize_app(tail))
    ["infrastructure", ..] -> Infrastructure
    ["driver", ..tail] -> Driver(categorize_driver(tail))
    _ -> Domain
  }
}

pub fn describe_layer(
  describe_app: fn(app) -> String,
  describe_driver: fn(driver) -> String,
  layer: Layer(app, driver),
) -> String {
  case layer {
    Domain -> "Domain"
    Application(a) -> "Application(" <> describe_app(a) <> ")"
    Infrastructure -> "Infrastructure"
    Driver(d) -> "Driver(" <> describe_driver(d) <> ")"
  }
}

pub type Application {
  Commands
  Queries
}

pub fn is_application_allowed(from: Application, to: Application) -> Bool {
  from == to
}

pub fn application_sees_domain(_app: Application) -> Bool {
  True
}

pub fn categorize_application(path_parts: List(String)) -> Application {
  case path_parts {
    ["queries", ..] -> Queries
    _ -> Commands
  }
}

pub fn describe_application(app: Application) -> String {
  case app {
    Commands -> "Commands"
    Queries -> "Queries"
  }
}

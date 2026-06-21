/// Converts a `Result` into the shape `use` expects: on `Error`, calls `handle_error`
/// instead of executing the rest of the `use` block.
pub fn on_error(
  value: Result(a, e),
  handle_error: fn(e) -> r,
) -> fn(fn(a) -> r) -> r {
  fn(next: fn(a) -> r) -> r {
    case value {
      Ok(ok) -> next(ok)
      Error(err) -> handle_error(err)
    }
  }
}

/// Converts a `Result` into the shape `use` expects: on `Error`, returns `on_error_response`
/// instead of executing the rest of the `use` block.
pub fn on_error_value(
  value value: Result(a, e),
  on_error on_error_response: r,
) -> fn(fn(a) -> r) -> r {
  on_error(value, fn(_) { on_error_response })
}

import gleam/list

pub type Category(bc, layer, ext) {
  Bc(bc, layer)
  Shared(layer)
  Bootstrap
  External(ext)
}

pub type Config(bc, layer, ext) {
  Config(
    allowed_layers: fn(layer) -> List(layer),
    allowed_externals: fn(layer) -> List(ext),
    is_universally_allowed_ext: fn(ext) -> Bool,
    is_cross_bc_link: fn(layer, layer) -> Bool,
    allowed_cross_bc: List(#(bc, bc)),
  )
}

pub fn is_allowed(
  config: Config(bc, layer, ext),
  from: Category(bc, layer, ext),
  to: Category(bc, layer, ext),
) -> Bool {
  case from, to {
    from, to if from == to -> True
    Bc(from_ctx, from_layer), Bc(to_ctx, to_layer) if from_ctx == to_ctx ->
      list.contains(config.allowed_layers(from_layer), to_layer)
    Shared(from_layer), Shared(to_layer) ->
      list.contains(config.allowed_layers(from_layer), to_layer)
    Bc(_, from_layer), Shared(to_layer) ->
      list.contains(config.allowed_layers(from_layer), to_layer)
    Bootstrap, Bc(_, _) | Bootstrap, Shared(_) -> True
    Bc(from_bc, from_layer), Bc(to_bc, to_layer) ->
      config.is_cross_bc_link(from_layer, to_layer)
      && list.contains(config.allowed_cross_bc, #(from_bc, to_bc))
    _, External(ext) ->
      config.is_universally_allowed_ext(ext)
      || case from {
        Bootstrap -> True
        Bc(_, layer) | Shared(layer) ->
          list.contains(config.allowed_externals(layer), ext)
        _ -> False
      }
    _, _ -> False
  }
}

pub fn describe(
  describe_bc_fn: fn(bc, layer) -> String,
  describe_layer_fn: fn(layer) -> String,
  describe_ext_fn: fn(ext) -> String,
  category: Category(bc, layer, ext),
) -> String {
  case category {
    Bc(bc, layer) -> describe_bc_fn(bc, layer)
    Shared(layer) -> "Shared(" <> describe_layer_fn(layer) <> ")"
    Bootstrap -> "Bootstrap"
    External(ext) -> "External(" <> describe_ext_fn(ext) <> ")"
  }
}

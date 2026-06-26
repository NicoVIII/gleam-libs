import glance
import gleam/bool
import gleam/dict
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string
import glinter/rule
import glinter_arch/result_ext
import glinter_arch/source_map

pub type Config(layer) {
  Config(
    allowed_imports: dict.Dict(layer, List(layer)),
    path_layer_pairs: List(#(layer, String)),
  )
}

fn find_layers_for_path(
  path: String,
  path_layer_pairs: List(#(layer, String)),
) -> Set(layer) {
  list.filter_map(path_layer_pairs, fn(pair) {
    let #(layer, prefix) = pair
    use <- bool.guard(path == prefix, Ok(layer))
    use <- bool.guard(!string.starts_with(path, prefix <> "/"), Error(Nil))
    Ok(layer)
  })
  |> set.from_list
}

fn import_visitor(
  import_def: glance.Definition(glance.Import),
  config: Config(layer),
  allowed_layers: Set(layer),
) -> List(rule.RuleError) {
  let build_error = fn() {
    [
      rule.error(
        "Import from forbidden layer",
        details: import_def.definition.module,
        location: import_def.definition.location,
      ),
    ]
  }

  let layers =
    find_layers_for_path(import_def.definition.module, config.path_layer_pairs)
  use <- bool.guard(set.is_empty(layers), build_error())

  let forbidden_layers = set.difference(layers, allowed_layers)
  use <- bool.guard(set.is_empty(forbidden_layers), [])
  build_error()
}

pub fn rule(config: Config(layer), source_map: source_map.T) -> rule.Rule {
  rule.module_rule_from_fn("depends_only_on", rule.Error, fn(module, source) {
    use module_path <-
      source_map.get(source_map, source)
      |> result_ext.on_error_value([
        rule.error(
          "File not found in source map",
          details: "",
          location: glance.Span(0, 1),
        ),
      ])
    let layers = find_layers_for_path(module_path, config.path_layer_pairs)

    use <- bool.guard(set.is_empty(layers), [])

    let allowed_layers =
      set.to_list(layers)
      |> list.flat_map(fn(layer) {
        dict.get(config.allowed_imports, layer) |> result.unwrap([])
      })
      |> set.from_list()
    module.imports
    |> list.flat_map(import_visitor(_, config, allowed_layers))
  })
}

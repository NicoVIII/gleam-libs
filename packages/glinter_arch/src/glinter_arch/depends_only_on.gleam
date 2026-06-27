import glance
import gleam/list
import glinter/rule
import glinter_arch/result_ext
import glinter_arch/source_map

pub type Config(category) {
  Config(
    categorize: fn(String) -> category,
    is_allowed: fn(category, category) -> Bool,
    describe: fn(category) -> String,
  )
}

fn check_import(
  import_def: glance.Definition(glance.Import),
  config: Config(category),
  from_cat: category,
) -> List(rule.RuleError) {
  let to_cat = config.categorize(import_def.definition.module)
  case config.is_allowed(from_cat, to_cat) {
    True -> []
    False -> [
      rule.error(
        "Import from forbidden category " <> config.describe(to_cat),
        details: "from "
          <> config.describe(from_cat)
          <> " to "
          <> config.describe(to_cat),
        location: import_def.definition.location,
      ),
    ]
  }
}

pub fn check_file(
  module_path: String,
  module: glance.Module,
  config: Config(category),
) -> List(rule.RuleError) {
  let from_cat = config.categorize(module_path)
  list.flat_map(module.imports, check_import(_, config, from_cat))
}

pub fn rule(config: Config(category), source_map: source_map.T) -> rule.Rule {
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
    check_file(module_path, module, config)
  })
}

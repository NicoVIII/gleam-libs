import glance
import glinter_arch/depends_only_on

fn parse(src: String) -> glance.Module {
  let assert Ok(m) = glance.module(src)
  m
}

// 1D layered config

type Layer {
  Domain
  Infra
  External
}

fn simple_config() -> depends_only_on.Config(Layer) {
  depends_only_on.Config(
    categorize: fn(path) {
      case path {
        "myapp/domain/" <> _ -> Domain
        "myapp/domain" -> Domain
        "myapp/infra/" <> _ -> Infra
        "myapp/infra" -> Infra
        _ -> External
      }
    },
    is_allowed: fn(from, to) {
      case from {
        Domain -> to == Domain || to == External
        Infra -> True
        External -> True
      }
    },
    describe: fn(cat) {
      case cat {
        Domain -> "Domain"
        Infra -> "Infra"
        External -> "External"
      }
    },
  )
}

fn domain_cannot_import_infra_test() {
  let errors =
    depends_only_on.check_file(
      "myapp/domain/model",
      parse("import myapp/infra/repo"),
      simple_config(),
    )
  let assert [_] = errors
}

fn domain_can_import_external_test() {
  let errors =
    depends_only_on.check_file(
      "myapp/domain/model",
      parse("import gleam/list"),
      simple_config(),
    )
  let assert [] = errors
}

fn infra_can_import_domain_test() {
  let errors =
    depends_only_on.check_file(
      "myapp/infra/repo",
      parse("import myapp/domain/model"),
      simple_config(),
    )
  let assert [] = errors
}

// 2D config (BoundedContext × Layer)

type BcLayer {
  BcDomain
  BcInfra
}

type BcCategory {
  Layer(context: String, layer: BcLayer)
  Ext
}

fn bc_config() -> depends_only_on.Config(BcCategory) {
  depends_only_on.Config(
    categorize: fn(path) {
      case path {
        "bc_a/domain/" <> _ -> Layer("bc_a", BcDomain)
        "bc_a/domain" -> Layer("bc_a", BcDomain)
        "bc_a/infra/" <> _ -> Layer("bc_a", BcInfra)
        "bc_a/infra" -> Layer("bc_a", BcInfra)
        "bc_b/domain/" <> _ -> Layer("bc_b", BcDomain)
        "bc_b/domain" -> Layer("bc_b", BcDomain)
        "bc_b/infra/" <> _ -> Layer("bc_b", BcInfra)
        "bc_b/infra" -> Layer("bc_b", BcInfra)
        _ -> Ext
      }
    },
    is_allowed: fn(from, to) {
      case from, to {
        Ext, _ -> True
        _, Ext -> True
        Layer(fc, _), Layer(tc, _) if fc == tc -> True
        Layer(_, BcInfra), Layer(_, BcInfra) -> True
        _, _ -> False
      }
    },
    describe: fn(cat) {
      case cat {
        Layer(ctx, BcDomain) -> ctx <> "/domain"
        Layer(ctx, BcInfra) -> ctx <> "/infra"
        Ext -> "external"
      }
    },
  )
}

fn cross_context_domain_import_forbidden_test() {
  let errors =
    depends_only_on.check_file(
      "bc_a/domain/model",
      parse("import bc_b/domain/model"),
      bc_config(),
    )
  let assert [_] = errors
}

fn cross_context_infra_import_allowed_test() {
  let errors =
    depends_only_on.check_file(
      "bc_a/infra/repo",
      parse("import bc_b/infra/repo"),
      bc_config(),
    )
  let assert [] = errors
}

pub fn main() {
  domain_cannot_import_infra_test()
  domain_can_import_external_test()
  infra_can_import_domain_test()
  cross_context_domain_import_forbidden_test()
  cross_context_infra_import_allowed_test()
}

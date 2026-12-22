[private]
default:
    @just --list

# Run every check
check: check-format lint test

# Format every package
format: (in-packages "gleam format src test")

check-format: (in-packages "gleam format --check src test")

# Lint every package
lint: (in-packages "gleam run -m glinter")

# Test every package
test: (in-packages "gleam test")

[private]
in-packages command:
    #!/usr/bin/env bash
    set -euo pipefail
    for package in packages/*/; do
        echo "== $package"
        (cd "$package" && {{ command }})
    done

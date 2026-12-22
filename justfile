[private]
default:
    @just --list

# Run every check
check: test

# Test every package
test:
    #!/usr/bin/env bash
    set -euo pipefail
    for package in packages/*/; do
        echo "== $package"
        (cd "$package" && gleam test)
    done

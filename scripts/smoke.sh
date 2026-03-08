#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -f "$HOME/.cargo/env" ]]; then
  # Ensure cargo/wasm-pack are available in non-login shells.
  # shellcheck disable=SC1090
  source "$HOME/.cargo/env"
fi

if ! command -v fstar.exe >/dev/null 2>&1; then
  echo "error: fstar.exe not found in PATH"
  echo "hint: eval \$(opam env --switch=fstar)"
  exit 1
fi

if ! command -v z3-4.13.3 >/dev/null 2>&1; then
  echo "error: z3-4.13.3 not found in PATH"
  echo "hint: install z3.4.13.3 in the fstar opam switch"
  exit 1
fi

if ! command -v cargo >/dev/null 2>&1; then
  echo "error: cargo not found in PATH"
  exit 1
fi

if ! command -v wasm-pack >/dev/null 2>&1; then
  echo "error: wasm-pack not found in PATH"
  exit 1
fi

echo "==> F* smoke: RDF.Graph.Executable"
(
  cd "$ROOT_DIR/formal/fstar"
  FSTAR_Z3_PATH="$(command -v z3-4.13.3)" fstar.exe RDF.Graph.Executable.fst
)

echo "==> Rust smoke: rdf_tests"
(
  cd "$ROOT_DIR/rdf-wasm"
  cargo test --test rdf_tests -- --nocapture
)

echo "==> Rust smoke: sparql_large_graph"
(
  cd "$ROOT_DIR/rdf-wasm"
  cargo test --test sparql_large_graph -- --nocapture
)

echo "==> WASM build smoke"
(
  cd "$ROOT_DIR/rdf-wasm"
  ./build.sh
)

echo "smoke pass"

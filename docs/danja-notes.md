# Danja Notes

## Smoke Check Note

Keeping the smoke-check logic documented here for reference.
In this environment, running with `TMPDIR=/tmp` may be needed for the WASM build step:

```bash
TMPDIR=/tmp bash /home/danny/github/factoidal/scripts/smoke.sh
```

Current `scripts/smoke.sh` contents:

```bash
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

pick_z3() {
  if command -v z3-4.13.3 >/dev/null 2>&1; then
    echo "z3-4.13.3"
    return 0
  fi

  if command -v z3 >/dev/null 2>&1; then
    local v
    v="$(z3 --version 2>/dev/null || true)"
    if [[ "$v" == *"4.13.3"* ]]; then
      echo "z3"
      return 0
    fi
  fi

  return 1
}

if ! Z3_BIN="$(pick_z3)"; then
  echo "error: no compatible Z3 (4.13.3) found in PATH"
  echo "hint: eval \$(opam env --switch=fstar) && export PATH=\"\$(opam var bin):\$PATH\""
  if command -v z3 >/dev/null 2>&1; then
    echo "found z3: $(z3 --version 2>/dev/null || echo unknown version)"
  fi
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
  FSTAR_Z3_PATH="$(command -v "$Z3_BIN")" fstar.exe RDF.Graph.Executable.fst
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
```

## SPARQL F* Fixes (2026-03-08)

Context:
- F* verification was failing in `formal/fstar/SPARQL11.Algebra.fst` with a subtyping/equality-type issue around line 1131.

Changes made:
- Removed invalid alias declaration:
  - `let solution_sequence = list solution_mapping`
- Replaced `solution_sequence` usages with explicit `list solution_mapping` type annotations.
- Fixed one malformed type annotation:
  - `Tot list solution_mapping` -> `Tot (list solution_mapping)`
- Updated lemma equalities on solution lists from `=` to `==` where non-`eqtype` values are involved.
- Reworked two lemma proofs (`join_empty_r`, `minus_empty_r`) into direct recursive forms that discharge cleanly.
- Fixed `lemma_bgp_empty_graph` signature to use valid lemma syntax with explicit `ensures` and `decreases`.
- Added trailing `#pop-options` to balance top-level `#push-options`.

Verification result:
- `fstar.exe SPARQL11.Algebra.fst` now succeeds with all VCs discharged.
- `make verify` in `formal/fstar` now succeeds for the module set.

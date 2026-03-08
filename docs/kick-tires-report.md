# Kick-the-Tires Report

Date: 2026-03-08
Repo: `/home/danny/github/factoidal`
Scope: smoke sanity check (non-W3C focus)

## Status Summary
- PASS: `RDF.Graph.Executable.fst` verification with `z3-4.13.3`
- PASS: Rust smoke tests
  - `cargo test --test rdf_tests -- --nocapture`
  - `cargo test --test sparql_large_graph -- --nocapture`
- PASS: WASM smoke build (`cd rdf-wasm && ./build.sh`)
- WARN: `SPARQL11.Algebra.fst` reports subtyping failure (known, out of scope for this pass)
- INFO: W3C suite failures intentionally out of scope for this run

## Notes
- This baseline is intended as a fast confidence pass after toolchain setup.
- Use `scripts/smoke.sh` to rerun the same checks consistently.

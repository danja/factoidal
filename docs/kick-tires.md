# Kick-the-Tires Plan

## Goal
Run a focused sanity-check pass to confirm the codebase builds, core tests execute, and the main verification/documented workflows are still coherent.

## Scope
- Rust/WASM implementation health (`rdf-wasm`)
- F* verification pipeline smoke check (`formal/fstar`)
- W3C test harness sanity (selected representative checks)
- Basic repository hygiene checks (layout, docs-command drift)

## Non-Goals
- Full performance optimization
- Large refactors
- Closing all historical roadmap items in one pass

## Preconditions
- Run from repo root: `/home/danny/github/factoidal`
- Tooling expected from `CLAUDE.md`:
  - Rust toolchain (`cargo`)
  - WASM build dependencies (`wasm-pack` as needed by `rdf-wasm/build.sh`)
  - Optional but preferred: `opam` switch `fstar`, `fstar.exe`, `z3`, `krml`

## Execution Plan

### Phase 1: Baseline Inventory (Fast, no mutations)
1. Capture repository status and potential local drift:
   - `git status --short`
   - `git submodule status`
2. Validate key paths exist:
   - `rdf-wasm/`
   - `formal/fstar/`
   - `tests/w3c/`
3. Confirm documented commands are still present/referenced:
   - Inspect `rdf-wasm/build.sh`
   - Inspect `formal/fstar/Makefile`

Exit criteria:
- No missing critical directories/scripts
- No surprising workspace state that blocks reliable test interpretation

### Phase 2: Rust/WASM Smoke
1. Rust compile + unit/integration tests:
   - `cd rdf-wasm && cargo test`
2. WASM build path:
   - `cd rdf-wasm && ./build.sh`
3. If build script fails, run direct diagnostic build:
   - `cd rdf-wasm && cargo build`

Exit criteria:
- `cargo test` completes
- WASM build either succeeds or fails with a clearly isolated/tooling-specific cause

### Phase 3: F* Pipeline Sanity
1. Check F* toolchain visibility:
   - `eval $(opam env --switch=fstar) && fstar.exe --version`
   - `eval $(opam env --switch=fstar) && z3 --version`
2. Run formal verification command:
   - `eval $(opam env --switch=fstar) && cd formal/fstar && make verify`
3. Optional extraction smoke:
   - `eval $(opam env --switch=fstar) && cd formal/fstar && make extract-c`

Exit criteria:
- Verification command runs and outcome is explicit (pass/fail with module-level reason)
- Any extraction failure categorized as expected limitation vs regression

### Phase 4: W3C Harness Spot Check
1. Identify harness entry points in `tests/` and/or `rdf-wasm` test modules.
2. Run a small, representative subset (not full exhaustive matrix) across:
   - RDF parser/serializer path (N-Triples or Turtle)
   - SPARQL query path
3. Record sample counts and failing categories.

Exit criteria:
- At least one passing representative test per major feature lane (RDF + SPARQL)
- Any failures grouped by parser, algebra/eval, serialization, or harness issues

### Phase 5: Documentation-to-Reality Drift
1. Compare `CLAUDE.md` Build & Test instructions to actual outcomes.
2. Note stale commands, changed counts, or environment assumptions.
3. Propose minimal doc updates if drift is found.

Exit criteria:
- Clear list of confirmed-accurate vs stale instructions

## Reporting Format
For each phase, report:
- `Status`: PASS | WARN | FAIL
- `Evidence`: exact command(s) run
- `Outcome`: concise result summary
- `Next action`: rerun, fix, or defer with rationale

## Severity Rubric
- `Critical`: blocks core build/test workflow entirely
- `High`: major feature lane broken (RDF or SPARQL)
- `Medium`: partial breakage, workaround exists
- `Low`: doc/tooling papercut

## Timebox
- Target first pass: 30-60 minutes
- If blocked >10 minutes on one step, capture blocker and continue to next phase

## Deliverables
1. Completed sanity-check report in chat (phase-by-phase)
2. Prioritized issue list with severity and probable owner area
3. Suggested immediate next commands to stabilize any failing lane

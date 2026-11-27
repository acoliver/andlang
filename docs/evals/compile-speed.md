# Compile-speed suite

## Goal

G3: Go/C-class build times and small caches. Rust is the main comparison;
C (with ccache) and Go are reference points.

## Scenarios

For each test project, measure:

| Scenario | Description |
|---|---|
| `cold` | empty cache, full build (debug and release) |
| `noop` | rebuild with nothing changed |
| `body_edit` | change one function body in a leaf module |
| `body_edit_core` | change one function body in a module most others import |
| `sig_edit` | change one public function signature in that core module |
| `check_body_edit` | `check` (no codegen) after `body_edit_core` |
| `test_build` | build all tests |
| `cache_size` | size of the cache/target directory after cold debug + release + test builds |

## Projects

| Project | Size | Notes |
|---|---|---|
| `maturity` | all maturity programs | available from v0.03 |
| `andlang_compiler` | the self-hosted compiler | from v0.1 |
| `synthetic_N` | generated packages with N modules, M functions each, a dependency DAG and generic-heavy code | scaling curves; equivalent Rust workspace and C project generated from the same description |
| `port_X` | a real Rust crate ported to Andlang (after v0.7) | apples-to-apples |

## Targets

| Milestone | Target |
|---|---|
| v0.1 | `self_build` cold < 10 s; `body_edit` < 2 s (per-module C caching) |
| v0.4 (build model) | `check_body_edit` < 0.5 s on `andlang_compiler`; `body_edit_core` rebuilds no downstream package; `cache_size` ≤ 1/10 of the equivalent Rust `target/` |
| v0.4 (tier-1 dylibs) | changing one dependency package in a dev build relinks only that package; link time for the test binary ≤ 1/3 of the static link |
| 0.9 (first public release) | `body_edit` debug build at least 5× faster than `cargo build` on equivalent projects; cold debug build at least 3× faster than Cargo; warm release rebuild after a leaf `body_edit` re-optimizes only the changed package (ThinLTO summaries cached) |

CI fails if `cold`, `body_edit` or `cache_size` regress by more than 10%
against the previous release on the reference machine.

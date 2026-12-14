# Evaluations

How we know each milestone is done and whether Andlang is meeting its goals.

| Eval | Measures | Goal | Gate |
|---|---|---|---|
| [Conformance](conformance.md) | Compiler implements the spec, rule by rule | correctness | every milestone |
| [Maturity programs](maturity.md) | Language can express real programs | expressiveness | every milestone |
| [Performance](performance.md) | Runtime speed, memory and size vs C and Rust, including SIMD and graphics groups | G2, G5a | recorded from v0.03; targets from v0.1; parity at 0.9 |
| [Compile speed](compile-speed.md) | Build time and cache size vs Rust (and C, Go) | G3 | recorded from v0.03; targets from v0.1 |
| [LLM](llm.md) | How reliably models write correct Andlang | G4 | baseline at v0.09; targets after v0.2 |
| Self-hosting fixed point and diverse double-compiling | Compiler compiles itself identically, from two independent bootstraps | G6 | v0.1 ([`../roadmap/v0.1-mvp.md`](../roadmap/v0.1-mvp.md)) |
| [Proof maintenance](proof-maintenance.md) | Handwritten repair, invalidation and replay after controlled edits | D023, D028 | proposed v0.3 pilot (#203) |
| Formal status | Rocq model coverage (ownership core, then full core); certified-pipeline proof status; proof status; differential-test mismatches; `--check-ub` and BMC results on `std` | D017 | from v0.2 ([`../spec/full/20-semantics.md`](../spec/full/20-semantics.md)) |

All eval results are written as JSON under `evals/results/<version>/` and
summarized in a Markdown report per release, so trends are visible in git
history.

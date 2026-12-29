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
| [Proof maintenance](proof-maintenance.md) | Handwritten repair, invalidation and replay after controlled edits | D023, D028 | v0.3 measurement plan (#203) |
| [User-program verification](../roadmap/formal-plan.md) | Implementation, contract adequacy and requirements, with proof coverage and named assumptions | D023, D028 | [Conditional lexer pilot](../../formal/pilot/Report.md) in v0.2, general verification in stages |
| [Standard library proofs](../roadmap/formal-plan.md#standard-library-proofs-before-10) | Ownership, implementation, adequacy and independent requirements, with Rocq replay | D031 | Ownership before 0.9, contracts for reference modules by 0.9, all of `std` before 1.0 |
| [Language and compiler assurance](../spec/full/20-semantics.md) | Ownership proofs, interpreter comparisons and preservation of checked properties through lowering | D023 | [Model](../../formal/README.md) in v0.2, combined reference artifact in 0.9, approved profile in 1.0 |

All eval results are written as JSON under `evals/results/<version>/` and
summarized in a Markdown report per release, so trends are visible in git
history.

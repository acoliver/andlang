# Roadmap

**Current milestone · v0.2.** The [v0.1 compiler](../evals/results/v0.1.md)
reproduces its own C output. The [v0.2 plan](v0.2-plan.md) records the
ownership model proof and the conditional lexer proofs. Integrating the
replacement ownership checker remains open. Developers can already
[run contracts and check individual calls](../verification.md).

## Language and verification milestones

Formal definition of every shipped feature and verification of user
programs are project goals throughout. The table gives targets from
v0.2 onward. A language feature can be available before the verifier can
prove a particular property of programs that use it.

| Version | Language and tools | Verification |
|---|---|---|
| v0.01–v0.09 | [Bootstrap compiler and core language](ladder.md) | Executable contracts and conformance fixtures |
| v0.1 | Self-hosting compiler | [Fixed point and conformance results](../evals/results/v0.1.md) |
| v0.2 | Enforce the new ownership rules, complete the bootstrap transition and supply tooling data | Prove the ownership model, compare Core execution with native runs and replay the lexer pilot |
| v0.3 | Package interfaces, shared build store and development libraries | Track contract dependencies and protected requirements. Reuse caller proofs across compatible private edits. |
| v0.4 | Direct LLVM backend | Check source and LLVM correspondence for selected operations |
| v0.5 | C interop and SIMD | Preview static checks for absence of runtime errors on a restricted subset |
| v0.6 | Threads, full-profile features and graphics | Prove functional contracts, invariants and termination measures in the supported sequential subset |
| v0.7 | Python, JS and WebAssembly integration | Stabilize `andlang verify` for the supported subset. Check contract adequacy and independent requirements. |
| v0.8 | Stable ABI, Rust integration and async runtime | Check composition across packages and explicit foreign assumptions. Exercise protocols. |
| Before 0.9 | Standard library ownership | Validate ownership evidence for every `std` body, including those temporarily trusted in v0.2 |
| 0.9 | Usable for real projects: documentation site, stable diagnostics and registered names | Prove the contracts of the library modules used by the reference programs. Publish coverage and replay the combined proof for a reference program. |
| Before 1.0 | Entire standard library and compiler phases | Replay machine-checked proofs for all of `std`. Prove or validate each compiler phase against Core. |
| 1.0 | Language freeze after feedback | Require the composed source-to-LLVM proof for accepted artifacts in the approved profile |

**Any missing standard library proof blocks 1.0.** The
[library release check](formal-plan.md#standard-library-proofs-before-10)
covers every shipped implementation, including code outside the example
programs. The [trust table](formal-plan.md#trust-is-temporary) lists the
temporary assumptions that must be discharged.

The [theorem ledger](../design/formal-verification.md#13-theorem-ledger)
defines the technical claims. The [coverage matrix](formal-plan.md#3-coverage-matrix-for-11)
maps each application requirement to its first evidence and planned
stable support. The [1.0 boundary](../spec/full/20-semantics.md)
ends at the exact pre-optimization LLVM IR. D023 superseded the former
CompCert plan.

## Detailed plans

| Document | Contents |
|---|---|
| [`v0.01-hello-world.md`](v0.01-hello-world.md) | Stage0 design and the plan to hello world |
| [`ladder.md`](ladder.md) | v0.02 to v0.09: scope, exit criteria and test programs per milestone |
| [`v0.1-mvp.md`](v0.1-mvp.md) | The self-hosting milestone and its acceptance criteria |
| [`v0.2-plan.md`](v0.2-plan.md) | The v0.2 plan (approved): decisions before the ownership checker, release gates, order |
| [`formal-plan.md`](formal-plan.md) | The formal plan (D028): three judgments, evidence rules, protected intent, and the coverage matrix for #11 from v0.2 to 1.0 |
| [`post-0.1.md`](post-0.1.md) | Milestones to 0.9 and 1.0: performance parity, shared libraries, SIMD, GPU, interop |
| [Build conformance and results](https://github.com/acoliver/andlang-build/blob/main/docs/results/README.md) | andlang-build's checked index of measured workloads and pass/fail suites, with a status per platform and workload, and its [Cargo-equivalence table](https://github.com/acoliver/andlang-build/blob/main/docs/design/cargo-matrix.md); release rows stay "not run" until pinned reference runs (#24) |
| [Sparquic 0.9 proposal](sparquic-target.md) | C-free application proof target and twelve component decisions for review (#143) |

## Proposed array work across milestones

[Design and rationale](../design/array-pipelines.md) ·
[Milestone acceptance criteria](post-0.1.md) ·
[Proof obligations](formal-plan.md#proposed-array-evidence).

Prioritize stable Rust slice operations and sequential iteration before
parallel packages and kernel research. Review the ownership extension
during v0.2. Target the first library operations in v0.3, measure
one-pass execution in v0.4 and carry checked length facts into SIMD in
v0.5. From v0.6, parallelism and multidimensional views are experiments.
Only promote features with conformance and evidence for their claimed
scope. Keep the approved v0.2 gates and D023 assurance boundary intact.

## Rules for every milestone

Each milestone is published as a 0.x release, and `main` is published nightly
([D032](../design/decisions.md#d032-nightly-releases-and-a-release-for-every-0x-version)).

1. A milestone is done only when its exit criteria pass in CI on macOS
   (arm64) and Linux (x86_64).
2. Give every shipped feature a formal definition and
   [conformance tests](../evals/conformance.md) labeled with the rules
   they check. Report proof coverage and remaining assumptions separately.
3. Tests from earlier milestones never regress.
4. Spec changes made while implementing are recorded in
   [`../design/decisions.md`](../design/decisions.md) and applied to the spec
   in the same commit.
5. Performance and compile-speed numbers are recorded from v0.03 onward so
   regressions are visible early ([`../evals/performance.md`](../evals/performance.md),
   [`../evals/compile-speed.md`](../evals/compile-speed.md)).
6. **Proposed in #135.** Apply the [feature cost rule](../design/goals.md)
   before promoting a feature. See the [milestone deltas](goose.md) for
   arena identity, validated positions, performance audits and storage.

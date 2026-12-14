# Roadmap

```
v0.01  Hello world               stage0 (Rust) lexes, parses, emits C, runs it
v0.02  Integers and control      const/var, arithmetic, if/else, exit codes
v0.03  Loops and functions       while/loop/for-range, calls, recursion, moves
v0.04  Structs                   structs, methods, tuples, consts, statics
v0.05  Enums and matching        enums, match, is, Option/Result, ?
v0.06  Memory and text           arrays, slices, str/String, Box, Drop, refs, defer
v0.07  Generics                  generics, traits, derives, List/Map/Set, closures
v0.08  Programs                  modules, packages, extern "C", fs/env/process
v0.09  Ready to self-host        diagnostics, JSON output, tests, Andlang lexer in Andlang
v0.1   MVP: self-hosting          the compiler is written in Andlang (fixed point)
v0.2   Safety complete           Rocq ownership model + proof, interpreter, exclusivity checker, fmt, LSP
v0.3   Build model               interfaces, invalidation, shared cache (20 worktrees), tier-1 dylibs (D022)
v0.4   LLVM backend              LLVM IR directly for dev and release, debug info, unwinding (D022)
v0.5   C interop and SIMD        import c, C export, toolchain, Simd/std.arch, CBMC + fuzz
v0.6   Full language, graphics   closures, dyn, Rc/Arc, comptime, threads, GPU/Metal/hardware
v0.7   Beachheads                Python, JS/TS (Node-API, WASM, bun:ffi)
v0.8   Ecosystem, stable ABI     @stable, Rust bridge, build integrations, async, Windows
0.9    FIRST PUBLIC RELEASE      targets met; certified (verified) build mode (D016, D019)
1.0    Stable                    language frozen after public feedback
```

| Document | Contents |
|---|---|
| [`v0.01-hello-world.md`](v0.01-hello-world.md) | Stage0 design and the plan to hello world |
| [`ladder.md`](ladder.md) | v0.02 to v0.09: scope, exit criteria and test programs per milestone |
| [`v0.1-mvp.md`](v0.1-mvp.md) | The self-hosting milestone and its acceptance criteria |
| [`v0.2-plan.md`](v0.2-plan.md) | The v0.2 plan (approved): decisions before the ownership checker, release gates, order |
| [`formal-plan.md`](formal-plan.md) | The formal plan (D028): three judgments, evidence rules, protected intent, and the coverage matrix for #11 from v0.2 to 1.0 |
| [`post-0.1.md`](post-0.1.md) | Milestones to the first public release (0.9) and 1.0: performance parity, shared libraries, SIMD, GPU, interop |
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

1. A milestone is done only when its exit criteria pass in CI on macOS
   (arm64) and Linux (x86_64).
2. Every feature lands with conformance tests labeled with the spec rules
   they check ([`../evals/conformance.md`](../evals/conformance.md)).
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

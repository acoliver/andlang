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
v0.2   Safety complete           exclusivity checker, fmt, LSP basics
v0.3+  Performance and interop   LLVM backend, C import/export, perf parity work
1.0    Stable                    frozen core language, editions from here on
```

| Document | Contents |
|---|---|
| [`v0.01-hello-world.md`](v0.01-hello-world.md) | Stage0 design and the plan to hello world |
| [`ladder.md`](ladder.md) | v0.02 to v0.09: scope, exit criteria and test programs per milestone |
| [`v0.1-mvp.md`](v0.1-mvp.md) | The self-hosting milestone and its acceptance criteria |
| [`post-0.1.md`](post-0.1.md) | Long-term milestones toward 1.0, including interop and performance parity |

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

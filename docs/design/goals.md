# Andlang design goals

This document states what Andlang is for and what it is not for. Every
language, compiler and tooling decision is checked against it, using the
questions in [`decision-checklist.md`](decision-checklist.md).

## The one-sentence pitch

Rust-class runtime performance and memory safety, with C/Go-class build
times, no garbage collector, and syntax that humans and LLMs read and write
reliably, usable from inside existing ecosystems on day one.

## Primary goals

Goals are listed in priority order. When two goals conflict, the higher one
wins unless the decision record says otherwise.

### G1. Memory safety without a garbage collector

- Safe code has no undefined behavior: no use-after-free, double free, data
  races, out-of-bounds access or uninitialized reads.
- No tracing GC. Memory is freed deterministically: values are destroyed when
  their owner goes out of scope.
- Reference counting exists only where the programmer writes it (`Rc`, `Arc`,
  `Shared`). The compiler never inserts reference counting silently.
- Unsafe code is possible, explicit (`unsafe`), and searchable.

### G2. Rust-class runtime performance

- Values are stored inline. Layout is controllable (`@repr(C)`, field order,
  packing).
- No hidden costs: no implicit allocation, no implicit reference counting,
  no implicit copies of non-`copy` types, no hidden dynamic dispatch.
- No stack unwinding. Panics abort. Errors are values.
- Release builds specialize where measurements justify the cost (D022).
  Track actual cross-module body imports.
- Target for the broader adoption milestone (0.9): geometric mean within 5% of idiomatic Rust on the
  benchmark suite in [`../evals/performance.md`](../evals/performance.md),
  with no single benchmark worse than 1.25×.

### G3. Fast builds and small caches

- Separate compilation with real interface boundaries. An ordinary private
  body edit never forces downstream packages to recompile.
- Every build artifact is content-addressed, deterministic and shareable
  between machines.
- No compiled macros and no per-dependency build scripts.
- Dev builds share equivalent layouts and witness ABIs. Build each
  matching instance once across all consumers (D022).
- Targets for the self-hosted compiler: `andlang check` after a body edit in
  well under one second; cache size at least 10× smaller than an equivalent
  Cargo `target/`. See [`../evals/compile-speed.md`](../evals/compile-speed.md).

### G4. Readable and writable by humans and LLMs

- Syntax borrows from Rust, Swift, Go and TypeScript, so models trained on
  those languages carry their habits over.
- Generics use `[T]`. There is no turbofish (`::<>`), no lifetime tick
  syntax, and no context-dependent parsing.
- Everything a function needs to be understood is in its signature: no
  global type inference, no overloading, no implicit conversions.
- One canonical formatter. One obvious way to do common things.
- Diagnostics have stable codes, JSON output and machine-applicable fixes.
- The core language specification fits in a model's context window.

### G5. Live inside existing ecosystems

- Import C headers directly. Export C headers and libraries.
- Build Python extension modules, Node/Bun native addons and WASM components
  from the same source.
- Use Rust crates through a cached bridge without bringing Cargo's build cost
  into every build.
- See [`interop.md`](interop.md).

### G5a. High-end and hardware work

- Portable SIMD and platform intrinsics at C speed (D014).
- GPU access through libraries (wgpu-native, Vulkan, D3D12), Apple
  frameworks through the Objective-C runtime, and direct hardware access
  (volatile, MMIO, inline assembly, checked GPU buffer layouts) (D015).

### G5b. Correctness you can check

- Contracts are part of the language; every `unsafe fn` states its safety
  condition (D017).
- The meaning of programs is defined by an executable reference
  interpreter, and the ownership rules are proved sound in Rocq before they
  are enforced.
- Users can check contracts at run time, by model checking and by fuzzing;
  static proofs are optional.

### G6. Self-hosting

- The Andlang compiler is written in Andlang. That is the v0.1 milestone and
  the first serious test of the language.

## Non-goals

These are deliberately out of scope. Proposals that need them are rejected
unless the goals above change.

- **A tracing garbage collector**, optional or otherwise.
- **Exceptions and stack unwinding.**
- **Function overloading and implicit conversions.**
- **Token-level macros or user-compiled procedural macros.** Compile-time
  evaluation (`comptime`) covers the use cases.
- **Inheritance.** Composition plus traits.
- **Global (whole-program) type inference.**
- **A stable ABI by default.** The default ABI stays free to change. Stable
  ABIs are explicit opt-ins (`extern "C"`, and `@stable` from v0.8).
  Same-compiler shared libraries exist from v0.4 (D013).
- **C++ import before demand is proven.** C shims cover C++ until then.
- **Its own package registry before an ecosystem exists.** Git URL plus
  content hash is enough at first.

## Principles

1. **Explicit beats implicit.** Writing code costs an LLM nothing; reading
   hidden behavior costs everyone.
2. **Interfaces are stable, bodies are free.** Nothing about a function body
   leaks into its callers' compilation.
3. **Local reasoning.** A function can be type-checked, borrow-checked and
   understood from its own body plus the signatures it uses.
4. **Pay only for what you use, and see what you pay.**
5. **Reuse before rebuild.** Use LLVM, clang, lld, existing debuggers and
   existing ecosystems rather than reinventing them.
6. **Freeze early.** Language churn hurts LLMs more than imperfect syntax.
   After 1.0, breaking changes go through editions only.

## Feature cost rule (proposed, #135)

Preserve separate compilation, bounded shared storage and the existing
[build](../evals/compile-speed.md) and [runtime](../evals/performance.md)
targets when adding features. Measure their effects on users who enable
them and on ordinary programs that do not. Keep a feature experimental
or revise it if it would require relaxing a gate.

Ordinary builds never launch a solver or replay a proof. Proof-dependent
optimizations are opt-in, independently cached and bound to validated
evidence for the exact inputs. Without that evidence, retain the safe
operation. Fail a requested strict audit when its guarantee is unmet.
Additional specialization requires a measured benefit that justifies
its build time, artifact size and invalidation cost. Keep the shared path
when evidence is inconclusive. Apply this rule to both
[the Goose proposals](goose.md) and
[the Futhark proposals](https://github.com/acoliver/andlang/pull/129).

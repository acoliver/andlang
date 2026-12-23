# Andlang design goals

This document states what Andlang is for and what it is not for. Every
language, compiler and tooling decision is checked against it, using the
questions in [`decision-checklist.md`](decision-checklist.md).

## The one-sentence pitch

Andlang aims to let developers write and formally verify systems software
with Rust-class performance and memory safety, C/Go-class build times,
no garbage collector and syntax that humans and coding agents can read
and write reliably.

## Formal semantics and program verification

Formal verification is a core design goal across the language, compiler
and tools. It applies to the programs developers write. It also shapes
how we build Andlang itself.

- **Define every shipped feature.** Give it a versioned formal meaning
  independent of the compiler implementation. Publish which properties
  have machine-checked proofs, for which programs and under which assumptions.
- **Let developers prove application behavior.** Check an implementation
  against its contract, check the contract for missed cases and unwanted
  outcomes, and check the combined contracts against independently stated
  requirements. Keep the requirements reviewable when a person or an
  agent changes the implementation.
- **Use the same rules ourselves.** Apply the same semantics and evidence
  standards to the self-hosted compiler, verifier and standard library.
  Check how source guarantees carry through compilation. Require
  [machine-checked proofs for the entire standard library](../roadmap/formal-plan.md#standard-library-proofs-before-10)
  before 1.0.
- **Keep verification practical.** Make proof work incremental and
  separately requested. A project can require proofs for release while
  keeping ordinary builds independent of solvers.

See [an application example](../verification.md), the
[decisions](decisions.md) D023 and D028 and the
[coverage plan](../roadmap/formal-plan.md).

## Primary goals

The numbered goals below are in priority order. When two conflict, the
higher one wins unless the decision record says otherwise. The formal
semantics and evidence requirements above apply across these goals.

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
- Errors are values. Panics abort by default. Keep [host containment](../spec/full/10-errors.md#104-panics-in-libraries-errlib-full)
  opt-in at explicit boundaries.
- Release builds specialize where measurements justify the cost (D022).
  Track actual cross-module body imports.
- Target for the first public release (0.9): geometric mean within 5% of idiomatic Rust on the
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
- Generics use `[T]` in v0.1. The [v0.2 migration](angle-package-preview.md)
  adopts `<T>` (D026) without a turbofish or lifetime tick syntax.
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

- Give callers the preconditions, outcomes, effects and resource duties
  they need at package boundaries, including the assumptions made about
  foreign code. Mark safety obligations on unsafe interfaces.
- Distinguish a verified guarantee from a test, an assumption or an open
  obligation. Keep runtime contract settings independent of proof policy.
- Use the [reference interpreter](executable-core.md) to reproduce
  counterexamples and check compiled behavior against the language rules.

### G6. Self-hosting

- The [v0.1 compiler](../evals/results/v0.1.md) builds itself. The
  [lexer pilot](../../formal/pilot/Report.md) exercises verification on
  compiler code. Self-hosting tests reproducibility. Proofs establish
  specific properties under stated assumptions.

## Non-goals

These are deliberately out of scope. Proposals that need them are rejected
unless the goals above change.

- **A tracing garbage collector**, optional or otherwise.
- **General exception handling or implicit unwinding.**
- **Function overloading and implicit conversions.**
- **Token-level macros or user-compiled procedural macros.** Compile-time
  evaluation (`comptime`) covers the use cases.
- **Inheritance.** Composition plus traits.
- **Global (whole-program) type inference.**
- **A stable ABI by default.** The default ABI stays free to change. Stable
  ABIs are explicit opt-ins (`extern "C"`, and `@stable` from v0.8).
  Same-compiler shared libraries are planned for v0.3 (D013, D022).
- **C++ import before demand is proven.** C shims cover C++ until then.
- **Its own package registry before an ecosystem exists.** Git URL plus
  content hash is enough at first.

## Principles

1. **Explicit beats implicit.** Writing code costs an LLM nothing; reading
   hidden behavior costs everyone.
2. **Track interface dependencies.** A private body edit leaves callers
   alone unless they used the body or a fact that changed. Track code
   and proof dependencies separately.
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

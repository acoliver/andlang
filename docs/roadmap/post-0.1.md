# After v0.1: toward 0.9 and 1.0

Each milestone is published as a 0.x release, with nightly builds in between
([D032](../design/decisions.md#d032-nightly-releases-and-a-release-for-every-0x-version)).
Order is indicative; each milestone gets a detailed plan when it starts.

The **proposed array work** below belongs to
[#128](../design/array-pipelines.md). Acceptance criteria apply to the
named feature. An unproved extension stays unavailable without moving
the already approved gates. Experiments do not gate a release.

## Proposed refinement work across milestones

[Shared rules and acceptance cases](../design/refinements.md) for
[#177](https://github.com/acoliver/andlang/issues/177). Each row belongs
to the existing milestone owner and depends on evidence for the named
feature. A failed prototype does not delay ownership soundness.

| Earliest | Work to review |
|---|---|
| v0.2 | Exercise finite transfer rules independently. Reconcile existing optional layout (#178) and error propagation (#179) promises. Trial a scoped nonempty view (#181). |
| v0.3 | Remaining variants on stable locals (#180), checked nonempty library API and declared interface dependencies before D022 freezes. |
| v0.4 | Check representation, drops and residual bounds sites in LLVM lowering. Preserve fallback behavior. |
| v0.5 | Use validated minimum lengths and equal lengths in #128 and #135. Compare to explicit checks, including stale descriptors. |
| v0.6 | Evaluate tuple-shaped callback signatures with Fn, including parameter modes and return origins. Review variance at D025 boundaries. Reuse §13 reflection for derives. |
| v0.7 | Review restricted predicates with #170 and outcome-sensitive facts with D028. Keep proof search optional. |
| v0.8–0.9 | Validate cross-package claims, foreign reentry, non-exhaustive enums, same-layout generic sharing and private edit cost before promotion. |

<a id="v02-safety-complete-and-tooling-basics"></a>

## v0.2: ownership enforcement and tooling

The detailed plan, with acceptance evidence and the decisions that come
first, is [`v0.2-plan.md`](v0.2-plan.md) (approved 2026-12-06).

**Proposal [#170](https://github.com/acoliver/andlang/issues/170).**
The [Albite comparison and milestone deltas](../design/albite.md) keep
0.2 limited to independent tooling and region design. They leave the
approved gates and ordering intact. Earlier constant evaluation and
const parameters are experiments pending cost measurements.

The [application verification plan](formal-plan.md) and
[theorem ledger](../design/formal-verification.md) define the evidence
required at each milestone. [Run an example](../verification.md) to see
what application developers can do today.

- **Ownership.** The Rocq model gate is closed ([sem.model]). Integrate
  the replacement checker, reject the required conflicts and check the
  compiler and standard library under the same rules ([own.excl]).
- **Execution.** Use Core ([sem.core]) and `andlang interp` ([sem.interp])
  to compare native and interpreted behavior ([sem.diff]). Run external
  operations through bindings or declared models, or refuse them by name.
- **Proof pilot.** The [lexer report](../../formal/pilot/Report.md) records
  conditional proofs on exported Core and the remaining assumptions.
  The interpreter can exhibit a weak postcondition on a real call.
- **Tools and bootstrap.** The self-hosted compiler provides
  [JSON diagnostics, definition spans and type queries](../design/tooling.md).
  Finish the agreed language changes and formatter migration, check
  grammar coverage and make the C seed the default bootstrap.
  Keep Rust as an alternate path.
  An LSP server, MCP server and example corpus are outside these gates.

**Proposed array work.** Review the sibling grant representation under the
[v0.2 plan](v0.2-plan.md). Preserve whole-collection conflicts for
ordinary indices. No new parser or checker feature in this milestone.

## v0.3: build model and tier-1 shared libraries

> **Proposed for 0.9** · [Sparquic #148](sparquic-allocation.md). Reserve an allocation-effect projection for checking transitive `@no_alloc` across packages.

Decision D022, [`../design/build-architecture.md`](../design/build-architecture.md).

**Proposed in #212.** Review [typed service dependencies](../design/typed-services.md)
and the test execution record before freezing interfaces. Prototype scoped
binding in 0.4 and review syntax in 0.5 after measuring specialization.

- Package interfaces (`.andi`) with separately hashed semantic, ABI,
  body and contract projections; per-function checking and recorded
  dependencies, so a private body edit rebuilds no downstream package.
- Record proof dependencies, compare protected claims with their approved
  baseline and demonstrate that a caller can reuse a proof when a replacement
  provider satisfies the same contract. Keep search and replay separate.
- Per-module objects (still through C), per-layout generic compilation in
  dev builds, and generic instances built once per matching inputs.
- A build driver with a bounded, content-addressed store shared by all
  worktrees; the 20-worktree acceptance test becomes a failing gate.
- **Tier-1 shared libraries** ([abi.dylib]): dev/CI builds link `std` and
  dependencies dynamically.
- The panic-containment design (opt-in boundaries, D010 abort by default)
  settled before v0.4 fixes the ABI.
- Compile-speed targets enforced in CI.
- Executable Core lowered from the ownership MIR
  ([one ownership MIR](../design/ownership-migration.md#one-ownership-mir-2026-12-15)),
  so execution and ownership share one ordered operation list. The ownership
  facts then travel with the operations into the backends.
- **Proposed in #135.** Before freezing interfaces, review the
  [milestone schedule](goose.md) for validated positions and performance
  summaries. Keep the initial library change separate from v0.4 code
  generation and the later storage experiments.

**Proposed array work.** Ship shared split, chunks, windows, sized zip variants
and the first lazy map/filter/fold chain. Compare all contract modes.
Record capture origins and proof dependencies before freezing interfaces.
Target with_split_mut and with_chunks_mut only after [own.partition]
replay and lowering checks. Test stale child rejection and parent reuse.

## v0.4: LLVM backend for development and release

**Proposed in #213.** Measure [bounds and overflow checks in the lexer](../design/lexer-checks.md)
at the LLVM handoff. Keep entry traps and demonstrate loop check removal
only with adequate evidence. Report optimized machine code separately.

> **Proposed for 0.9** · [Sparquic #144](sparquic-runtime.md). Use the first LLVM target to demonstrate an Andlang-only application dependency graph.

- LLVM IR generated directly through the LLVM C API (D022), emitting
  native objects: cheap code generation for dev and CI builds, the
  optimizing pipeline for `--release`. C output is no longer on the
  normal build path. Retain C for bootstrap and unusual targets.
- Check source elaboration and the lowering of a small set of integer,
  branch, trap and call operations to the pinned LLVM IR.
- DWARF/CodeView debug info, frame pointers, lldb/gdb pretty-printers;
  opt-in panic containment lowered through LLVM's exception handling.
- Target: geomean ≤ 1.25× Rust on performance groups A+B.
- Random program generator (Csmith-style) run through both backends and
  the interpreter in nightly CI ([sem.compiler]).
- No in-house backend: one is considered only with the evidence D022
  names.

**Proposed array work.** Finish sequential adapters in [trait.adapters].
Exercise two disjoint mutable selections through the checked constructor
if available. Demonstrate zero intermediate buffers and ordered effects
against a hand loop. Run the [build-cost cases](../evals/compile-speed.md).
A missing optimization must preserve semantics.

## v0.5: C interop and SIMD

> **Proposed for 0.9** · [Sparquic #150](sparquic-crypto.md). Require a verified scalar definition for each crypto acceleration path shipped in the application.

- `import c "header.h"` via libclang ([ffi.cimport]).
- C export: static/shared libraries with generated headers.
- Single-binary toolchain with bundled clang/lld and libc sysroots;
  cross-compilation.
- **SIMD** ([`../spec/full/17-simd.md`](../spec/full/17-simd.md)): `Simd`,
  `Mask`, `@target_feature`, `@multiversion`, `std.arch`, aligned
  allocation; SIMD benchmark group.
- Preview `verify --aorte` for the absence of runtime errors in the
  supported subset. Check direct calls and annotated loops, including
  array bounds and arithmetic. Measure incremental verification after
  an edit. Report bounded checks and fuzzing separately.
- **Contract checking tools** (D017 tier 2): `andlang verify --bmc` (CBMC
  on the generated C, checking contracts and undefined behavior up to loop
  bounds) and `andlang fuzz` (inputs generated from `requires`, checked
  against `ensures`); loop `invariant`/`decreases` ([contract.loop]).

**Proposed array work.** Reuse established length equalities for zip and
fixed-width blocks with a scalar tail. Compare scalar and SIMD outputs
at widths W−1, W and W+1. Include zero length and a stale fact after
rebinding. Retain checks on paths lacking evidence. Fuzz bad shapes too.

## v0.6: full-profile language and graphics

> **Proposed for 0.9** · [Sparquic #154](sparquic-workers.md). Exercise disjoint worker state, shared decisions and proof-preserving atomic lowering.

- `take` closures, `Fn` traits, `dyn Trait`, `impl Trait`, explicit
  origins ([own.origin]).
- `Rc`, `Arc`, `Weak`, `Cell`, `RefCell`; operator overloading.
- `comptime` functions, const generics, user derives.
- Threads, `Send`/`Sync`, `Mutex`, `Shared`, atomics.
- **Graphics and hardware** ([`../spec/full/18-gpu-hardware.md`](../spec/full/18-gpu-hardware.md)):
  `@gpu_layout`, `Pod`, volatile access, inline assembly, the `objc`
  runtime package and reference bindings for wgpu-native, Vulkan and
  Metal; hot reload through tier-1 shared libraries.
- Graphics benchmark group and a demo renderer.
- Prove functional postconditions, invariants and termination measures
  in the supported sequential subset. Check erasure of proof-only code.
  Extend the ownership argument to the agreed Core constructs. Thread
  support alone provides no proof of concurrent protocols.

**Proposed array work.** Experiment with scoped parallel map, ordered output,
OR reduction and inclusive scan under [conc.array_ops]. Compare with
sequential execution at one and multiple workers. Reject overlapping
writes and missing Send or Sync. Report concurrency claims separately.

## v0.7: beachheads

> **Proposed for 0.9** · [Sparquic #151](sparquic-tls.md). Exercise checked authentication policy across an Andlang TLS stack and its clients.

- Stabilize `andlang verify` for supported programs. Exercise a compiler
  traversal and a buffer API with a client. Report implementation,
  contract adequacy and independent requirements separately. Exercise
  a single-threaded protocol across two packages.
- Python extension modules (build backend, abi3 wheels).
- JS/TS: Node-API addons, WASM + JS glue + `.d.ts`, `bun:ffi` libraries.
- WASM Component Model.
- The beachhead demo: a slow JS/TS or Python library reimplemented in
  Andlang, with published comparisons.

**Proposed array work.** Try a read-only strided matrix package and a
checked transpose from a host buffer. Test empty dimensions, overflow,
out-of-bounds strides and host lifetime. Record foreign premises.

## v0.8: ecosystem reach and stable ABI

> **Proposed for 0.9** · [Sparquic #146](sparquic-udp.md). Stage verified datagrams before async and require observable equivalence for batched I/O.

- **`@stable` tier-2 ABI** ([abi.stable]) with `andlang abi-check`.
- Extend [Rust interoperability](../design/interop.md) to the D025
  provider and API projection model. Preserve the existing Cargo dependency,
  crate export and managed development workflows.
- Build integrations: Cargo helper crate, CMake, Bazel, npm.
- Git dependencies with content hashes.
- Structured async and an I/O runtime library.
- Windows support (COFF and CodeView through LLVM).
- Check package composition and foreign premises for selected providers.
  Connect source evidence to lowering for supported aggregates, drops
  and generic instances ([sem.certified]).

**Proposed array work.** For supported Rust adapters test a borrowed slice
round trip, early return and refusal of an escaping child. Tie the
lifetime to its owner and pin layout and panic assumptions. Keep
adapter costs separate from the pure Andlang measurements.

## Before 0.9

- Validate ownership evidence for every `std` implementation. Retire
  the temporary assumptions for library bodies, borrowed results and
  consuming iterators in the [trust table](formal-plan.md#trust-is-temporary).

<a id="09-first-public-release"></a>

## 0.9: usable, not yet frozen

- Register domains (`andlang.dev`), the GitHub org (`andlang-lang`) and
  package names shortly before release.
- Ship the [documented verification subset](formal-plan.md#6-the-v09-specification-subset).
  Publish the status of every requirement in the coverage matrix and
  distinguish proved, conditional, tested and open properties ([sem.tcb]).
- The Rocq model covers every ownership rule in the core profile, and
  `std` packages pass `--check-ub` and bounded model checking runs.
- Replay a combined proof of source elaboration, ownership safety,
  program properties and LLVM lowering on a closed reference example.
  General static contract verification for the supported subset comes
  before this milestone.
- Prove the contracts for every library module used by the reference
  programs and their dependencies. Publish the outstanding proofs by
  module against the [full library plan](formal-plan.md#standard-library-proofs-before-10).
- Spec complete for everything shipped; every `[core]` and shipped `[full]`
  label has conformance tests.
- Stable diagnostic codes and JSON schema.
- Targets ([`../evals/performance.md`](../evals/performance.md),
  [`../evals/compile-speed.md`](../evals/compile-speed.md),
  [`../evals/llm.md`](../evals/llm.md)) met and published:
  - performance: geomean ≤ 1.05× Rust, no benchmark worse than 1.25×;
  - compile speed: debug edit-rebuild ≥ 5× faster than Cargo, cache ≤ 1/10
    of Cargo's `target/`;
  - LLM: agent-loop pass@1 ≥ 95% of Rust.
- Public documentation site, tutorial, and the beachhead demos.

**Proposed array work.** Publish conformance, costs and the S/I/A/R
scope of shipped operations. Use the existing bounded buffer client
if selected under D028 §6. Exclude experimental workers, foreign code
and floating-point algebra from sequential proof claims.

## After 0.9, toward 1.0

- **Block 1.0 until every shipped standard library implementation has
  machine-checked proofs.** Independently replay the evidence for the
  release revision, including private, generic and unsafe code. Follow
  the [library release check](formal-plan.md#standard-library-proofs-before-10).
- Prove or validate the compiler's ownership lowering, elaboration,
  move and initialization checks and code generation against their
  specifications ([#211](https://github.com/acoliver/andlang/issues/211)).
- Collect public feedback and make remaining breaking changes.
- Require the [D023 compilation argument](../spec/full/20-semantics.md)
  for every accepted artifact in the approved profile. It ends at
  the exact IR supplied to LLVM before optimization. Name the remaining
  trust assumptions for each target.
- Report adequacy and requirements for the reference artifact. Publish
  open items with reasons, including any unsupported concurrency,
  progress or relational claims. An open research question cannot
  excuse a missing proof of a shipped library operation.
- Extend the Rocq model to origins, closures and threads, and prove that
  `std`'s `unsafe` types are safely encapsulated (D017, tier 4b).
- Objective-C header import; Andlang compute kernels (SPIR-V/MSL/PTX,
  [hw.kernels]); shader binding generator.
- C++ import if demand is proven.
- **Proposed array work.** Before 1.0 settle the stable API for proven
  sequential operations. Assess restricted integer pipelines under
  [hw.kernels] separately. Automatic differentiation remains research.
- **1.0:** language frozen; later changes only through editions.

# After v0.1: toward the first public release (0.9)

The first public release is **0.9** (decision D016). Everything before it is
developed locally and shared privately. Order is indicative; each milestone
gets a detailed plan when it starts.

## v0.2: safety complete and tooling basics

- Law of exclusivity checker ([own.excl]); fix violations in the compiler
  and std.
- `andlang fmt` (canonical, no options).
- LSP basics: diagnostics, go to definition, hover types; tree-sitter
  grammar.
- `llms.txt`, curated example corpus, MCP server (check, build, test,
  explain).
- Retire stage0 from the default build (kept for bootstrapping from source).
- **Formal core** (D017 tiers 0 and 4a):
  - core-language chapter and desugaring rules ([sem.core]);
  - reference interpreter `andlang interp`, used for `comptime`, as the
    semantics oracle and with `--check-ub` ([sem.interp]);
  - differential testing: every run test compiled and interpreted, results
    must match ([sem.diff]);
  - Rocq model of the ownership core in `formal/` with a mechanized
    type-safety proof ([sem.model]). **The exclusivity checker is
    implemented only after the model's rules are stated and proved.**

## v0.3: performance backend

- LLVM backend for `--release`: LLVM IR generated directly through the LLVM C
  API (D018); C output is no longer used for release builds.
- DWARF debug info, frame pointers, lldb/gdb pretty-printers.
- Target: geomean ≤ 1.25× Rust on performance groups A+B.
- Random program generator (Csmith-style) run through both backends and
  the interpreter in nightly CI ([sem.compiler]).

## v0.4: build model and tier-1 shared libraries

- Package interfaces (`.andi`), interface hashing, per-function parallel
  checking.
- Per-layout generic compilation in dev builds; shared generic-instance
  cache.
- Content-addressed cache with remote sharing.
- **Tier-1 shared libraries** ([abi.dylib]): dev/CI builds link `std` and
  dependencies dynamically.
- **In-house native dev backend** (D018): core IR to aarch64 and x86_64
  object files (aarch64 Mach-O first, then ELF) with linear-scan register
  allocation and DWARF;
  default for dev and CI builds. C output is no longer on the normal build
  path.
- Compile-speed targets enforced in CI.

## v0.5: C interop and SIMD

- `import c "header.h"` via libclang ([ffi.cimport]).
- C export: static/shared libraries with generated headers.
- Single-binary toolchain with bundled clang/lld and libc sysroots;
  cross-compilation.
- **SIMD** ([`../spec/full/17-simd.md`](../spec/full/17-simd.md)): `Simd`,
  `Mask`, `@target_feature`, `@multiversion`, `std.arch`, aligned
  allocation; SIMD benchmark group.
- **Contract checking tools** (D017 tier 2): `andlang verify --bmc` (CBMC
  on the generated C, checking contracts and undefined behavior up to loop
  bounds) and `andlang fuzz` (inputs generated from `requires`, checked
  against `ensures`); loop `invariant`/`decreases` ([contract.loop]).

## v0.6: full-profile language and graphics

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
- Rocq model extended to the full core language (drops, enums, `match`, raw
  pointers, explicit checks) ([sem.certified]).

## v0.7: beachheads

- Python extension modules (build backend, abi3 wheels).
- JS/TS: Node-API addons, WASM + JS glue + `.d.ts`, `bun:ffi` libraries.
- WASM Component Model.
- The beachhead demo: a slow JS/TS or Python library reimplemented in
  Andlang, with published comparisons.

## v0.8: ecosystem reach and stable ABI

- **`@stable` tier-2 ABI** ([abi.stable]) with `andlang abi-check`.
- Rust crate bridge (cached single staticlib).
- Build integrations: Cargo helper crate, CMake, Bazel, npm.
- Git dependencies with content hashes.
- Structured async and an I/O runtime library.
- Windows support (COFF in the native backend).
- Verified core-to-Clight translation and its proof in Rocq; verified core
  checker ([sem.certified]).

## 0.9: first public release

- Register domains (`andlang.dev`), the GitHub org (`andlang-lang`) and
  package names shortly before release.
- **Certified build mode** `--certified` (D019): end-to-end theorem proved,
  `andlang-certify` released, the compiler's own test suite and maturity
  programs pass in certified mode on x86_64 and aarch64.
- Formal status published: the Rocq model covers every ownership rule in
  the core profile; `std` packages pass `--check-ub` and BMC runs; release
  notes list the state of each D017 tier ([sem.tcb]).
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

## After 0.9, toward 1.0

- Collect public feedback; make remaining breaking changes.
- Formal methods, further tiers (D017):
  - optional static proofs of contracts (tier 3; `ghost`, `proof`);
  - Rocq model extended to origins, closures, threads; RustBelt-style
    proofs that `std`'s `unsafe` types are safely encapsulated (tier 4b);
  - translation validation of drop elaboration and borrow-related
    lowering in the non-certified pipeline (tier 4c);
  - verifying the front end (parser through desugaring) remains a research
    goal.
- Objective-C header import; Andlang compute kernels (SPIR-V/MSL/PTX,
  [hw.kernels]); shader binding generator.
- C++ import if demand is proven.
- **1.0:** language frozen; later changes only through editions.

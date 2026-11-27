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

## v0.3: performance backend

- LLVM backend through the LLVM C API for `--release`.
- DWARF debug info, frame pointers, lldb/gdb pretty-printers.
- Choose the fast dev backend by measurement (D002).
- Target: geomean ≤ 1.25× Rust on performance groups A+B.

## v0.4: build model and tier-1 shared libraries

- Package interfaces (`.andi`), interface hashing, per-function parallel
  checking.
- Per-layout generic compilation in dev builds; shared generic-instance
  cache.
- Content-addressed cache with remote sharing.
- **Tier-1 shared libraries** ([abi.dylib]): dev/CI builds link `std` and
  dependencies dynamically.
- Compile-speed targets enforced in CI.

## v0.5: C interop and SIMD

- `import c "header.h"` via libclang ([ffi.cimport]).
- C export: static/shared libraries with generated headers.
- Single-binary toolchain with bundled clang/lld and libc sysroots;
  cross-compilation.
- **SIMD** ([`../spec/full/17-simd.md`](../spec/full/17-simd.md)): `Simd`,
  `Mask`, `@target_feature`, `@multiversion`, `std.arch`, aligned
  allocation; SIMD benchmark group.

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
- Windows support.

## 0.9: first public release

- Register domains (`andlang.dev`), the GitHub org (`andlang-lang`) and
  package names shortly before release.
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
- Objective-C header import; Andlang compute kernels (SPIR-V/MSL/PTX,
  [hw.kernels]); shader binding generator.
- C++ import if demand is proven.
- **1.0:** language frozen; later changes only through editions.

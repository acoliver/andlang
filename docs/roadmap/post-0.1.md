# After v0.1: toward 1.0

Order is indicative. Each milestone gets its own detailed plan when it
starts. Every item references the design documents it implements.

## v0.2: safety complete and tooling basics

- Law of exclusivity checker ([own.excl]); fix violations it finds in the
  compiler and std.
- `andlang fmt` (canonical, no options).
- LSP basics: diagnostics, go to definition, hover types.
- tree-sitter grammar.
- `llms.txt`, curated example corpus, MCP server (check, build, test,
  explain).
- Retire stage0 from the default build (kept for bootstrap from source).

## v0.3: performance backend

- LLVM backend through the LLVM C API for `--release`
  ([`../design/architecture.md`](../design/architecture.md)).
- DWARF debug info, frame pointers, lldb/gdb pretty-printers.
- Choose the fast dev backend by measurement (Cranelift via shim, QBE, or
  in-house) (D002).
- Performance target: geometric mean within 1.25× of Rust on the benchmark
  suite.

## v0.4: build model

- Package interfaces (`.andi`), interface hashing, per-function parallel
  checking.
- Per-layout generic compilation in dev builds.
- Content-addressed cache with remote sharing.
- Compile-speed targets in [`../evals/compile-speed.md`](../evals/compile-speed.md)
  enforced in CI.

## v0.5: interop P0

- `import c "header.h"` via libclang ([ffi.cimport]).
- C export: static/shared libraries with generated headers.
- Single-binary toolchain with bundled clang/lld and libc sysroots;
  cross-compilation targets.

## v0.6: full-profile language features

- `take` closures, `Fn` traits, `dyn Trait`, `impl Trait`.
- `Rc`, `Arc`, `Weak`, `Cell`, `RefCell`.
- Operator overloading on user types.
- `comptime` functions, const generics, user derives.
- Threads (`thread.scope`, `spawn`), `Send`/`Sync`, `Mutex`, `Shared`,
  atomics.

## v0.7: beachheads

- Python extension modules (build backend, abi3 wheels).
- JS/TS: Node-API addons, WASM + JS glue + `.d.ts`, `bun:ffi` libraries.
- WASM Component Model.
- The beachhead demo: a slow JS/TS or Python library reimplemented in
  Andlang, with published comparisons
  ([`../design/interop.md`](../design/interop.md)).

## v0.8: ecosystem reach

- Rust crate bridge (cached single staticlib).
- Build integrations: Cargo helper crate, CMake, Bazel, npm.
- Git dependencies with content hashes.
- LLM-assisted porting pipeline with differential testing.

## v0.9: async and polish

- Structured async, I/O runtime library.
- Windows support.
- Performance target: geometric mean within 1.05× of Rust, no benchmark
  worse than 1.25× ([`../evals/performance.md`](../evals/performance.md)).

## 1.0: stable

- Core language frozen; changes only through editions.
- Spec complete for everything shipped; conformance suite covers every
  label.
- Stable diagnostics codes and JSON schema.
- Opt-in stable ABI (`@stable`) remains experimental until a real
  distribution use case requires it.

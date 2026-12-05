# Compiler and build architecture (long-term)

This document describes where the toolchain is going after v0.1. It is not a
description of stage0. Stage0's structure and the rules it follows are in
[`../../stage0/ARCHITECTURE.md`](../../stage0/ARCHITECTURE.md); its
original plan is in
[`../roadmap/v0.01-hello-world.md`](../roadmap/v0.01-hello-world.md).

## Compilation stages

```
source (.and)
  │ parse (per file, parallel, cacheable; no type information needed)
  ▼
AST ──► name resolution (per package)
  │
  ▼
package interface (.andi)  ◄── the only thing downstream packages read
  │
  ▼
typed IR ──► per-function checking (types, moves, borrows) in parallel
  │
  ▼
AIR (Andlang IR: explicit drops, moves, layouts)
  │
  ├─► dev pipeline:    per-layout generics ─► LLVM (cheap codegen) ─► link (tier-1 dylibs)
  └─► release pipeline: full specialization ─► LLVM (ThinLTO, PGO) ─► link
```

## Packages and interfaces

- A **package** is a directory with an `andlang.toml` manifest. It is the
  unit of separate compilation and of interface generation.
- Compiling a package produces a **package interface** (`.andi`): public
  types, function signatures, trait declarations and impls, and the bodies of
  functions explicitly marked `@inline` or `@inlinable` and of `comptime`
  functions used across the boundary. Nothing else.
- The interface is hashed. Downstream packages are recompiled only when that
  hash changes. Editing a non-inline function body never changes it.
- Packages form a DAG (decision D009).

## Generics

| Pipeline | Strategy |
|---|---|
| Dev / CI | One compiled copy per **layout class** (size, alignment, trivially-destructible, trivially-movable). Trait methods are called through a dictionary. |
| Release | Full specialization per concrete type, then LLVM optimization. |
| Stable-ABI boundary (`@stable`) | One compiled copy, with value witness tables (size, align, copy, move, destroy) passed at run time, Swift-style. |

Both pipelines have identical semantics. The nightly CI runs the full test
suite against release builds to catch divergence.

Generic instances are cached by content hash and shared across packages in a
build, so `List[i64]` is compiled once per build, not once per package.

## Caching

- Every artifact (parsed file, interface, function IR, object code) is keyed
  by a hash of its inputs: source, compiler version, target, relevant flags.
- Outputs are deterministic and path-independent, so caches can be shared
  between developers and CI through a remote store (S3, an OCI registry, a
  GitHub Actions cache).
- The cache has a size cap and least-recently-used eviction.
- CI fails if cold build time, incremental check time or cache size regress
  beyond thresholds set in [`../evals/compile-speed.md`](../evals/compile-speed.md).

## Linking and shared libraries

Decision D013 ([abi.dylib], [abi.stable]).

| Build | Default linking | Why |
|---|---|---|
| Dev / CI | `std` and dependencies as tier-1 shared libraries | Fast incremental links; a rebuilt dependency is swapped without relinking dependents; smaller artifacts and caches; hot reload |
| Release | Static, with LTO across packages | Maximum performance; single self-contained binary |
| Distributed binary libraries / plugins | `@stable` tier-2 ABI or C ABI | Compatibility across compiler versions |

This is a large part of avoiding "CI from hell": a CI run that changes one
leaf package rebuilds and relinks only that package.

## Release builds: the honest trade-off

Matching Rust's speed requires full generic specialization and cross-package
optimization in release builds, and that costs compile time. It is bounded
by:

- running release builds only where needed (nightly, tags, benchmarks), not
  on every PR;
- caching optimized per-package artifacts and ThinLTO summaries by content
  hash, so unchanged packages are never re-optimized;
- ThinLTO (parallel) rather than full LTO by default;
- PGO as an opt-in for final releases.

A cold release build of a large program will take minutes, as with C++ and
Rust. A warm release build after a small change should take seconds to tens
of seconds. The compile-speed suite tracks both
([`../evals/compile-speed.md`](../evals/compile-speed.md)).

## Lazy analysis with a check-everything mode

- `andlang build` analyzes only code reachable from entry points (`main`,
  exports, tests), like Zig.
- `andlang check --all` (used in CI) type-checks every declaration, so unused
  code cannot hide errors.

## Backends

| Backend | Use | Status |
|---|---|---|
| C11 | Bootstrap and v0.1; per-module objects during the v0.3 build model; unusual targets; certified pipeline (Clight for CompCert) | v0.01, permanent |
| LLVM (IR via C API) | Dev and CI builds (cheap code generation), release builds, LTO, PGO, cross-language LTO with clang-compiled C | v0.4 |
| WASM | Through LLVM, plus Component Model glue | v0.7 |
| Certified | Verified core checker → verified core-to-Clight → CompCert (`--certified`) | 0.9 (D019) |

Decisions D018, D019 and D022; the build model and the LLVM integration are
in [`build-architecture.md`](build-architecture.md).

## Debugging and profiling

- Emit DWARF (and CodeView on Windows) so gdb, lldb and Visual Studio work.
- Keep frame pointers by default so perf, Instruments and samply work.
- Ship lldb and gdb pretty-printers for standard library types.
- Support ASan, TSan and UBSan through LLVM.
- Debug info defaults to line tables only in CI to keep artifacts small.

## Tests

- One test binary per package, not per test file.
- Each test runs in-process unless it is expected to panic; panicking tests
  run in a subprocess (panics abort, decision D010).

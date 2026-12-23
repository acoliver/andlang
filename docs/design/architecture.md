# Compiler and build architecture

The compiler and verifier share the meaning of an Andlang program.
A developer can build a program with no proof tools installed. The
[verification design](formal-verification.md) lets the developer also
ask which application requirements hold, which assumptions they rely
on and whether compilation preserves them.

## Current implementation

The [self-hosted compiler](../../compiler/) parses and checks Andlang,
checks moves and borrows, and emits C11. The [C seed](../../bootstrap/README.md)
can bootstrap it. [Stage0](../../stage0/ARCHITECTURE.md) remains the
Rust bootstrap and a conformance reference during the transition.

The interpreter executes [typed Core](executable-core.md). The compiler
can expose Core and record [observed calls](observed-calls.md).
The [ownership candidate](ownership-migration.md) and [lexer proofs](../../formal/pilot/README.md)
exercise different parts of the formal design. The candidate does not
yet decide which programs the regular compiler accepts. The lexer
exporters handle specific functions. General static verification is
still in development.

## Compilation stages

The remaining sections describe the target architecture. Each stage
can reuse work according to its own dependencies.

| Stage | Output and consumer |
|---|---|
| Parse, resolve and type-check | Declarations, types, contract predicates and the inputs each function reads |
| Check ownership | Ordered operations with explicit loans, moves and cleanup edges. The [ownership MIR](ownership-migration.md#one-ownership-mir-2026-12-15) is intended to feed executable Core as well. |
| Form package interfaces | Independently hashed public declarations, layout, imported bodies, contracts and proof dependencies |
| Build | Emit objects, reuse compatible instances and link the selected providers. D022 targets direct LLVM emission in v0.4. |
| Verify on request | Generate obligations from typed Core, contracts and requirements. Search for evidence and replay it against the exact goals. |
| Check compilation on request | Relate the selected source and dependencies to Core and the exact pre-optimization LLVM module for the supported profile. |

## Packages and interfaces

A package has an `andlang.toml` manifest. Dependencies form a directed
acyclic graph (D009). The [v0.3 build model](build-architecture.md)
records what each consumer reads from a package interface (`.andi`).
For example, a caller may depend on the contract of `charged` while
the linker needs the selected implementation and its ABI.

- A private change to `charged` requires proving its body again. A caller
  proved from the unchanged contract can reuse its proof. The application
  claim still depends on the selected implementation meeting the contract.
- A change to the fee rule invalidates proofs that used it, including
  those that read it through another helper. Rebuild native code only
  when the change also affects an input used for code generation.
- An external implementation can introduce a named assumption. Propagate
  it through callers until checked evidence discharges it for that provider.

## Verifying an application

[The withdrawal example](../verification.md) starts with a single call.
The planned verifier checks the body, the adequacy of the public contract
and the independent application rule separately. It uses the same
semantics for programs in this repository, including the compiler itself.

The compiler identifies each obligation and its source. The build driver
schedules proof search, independent replay and assembly of the evidence
for the selected packages. A solver can propose a proof. Only checked
replay earns proof credit. The interpreter can confirm a concrete
counterexample. A timeout remains an open obligation.

The [edit loop](formal-verification.md#63-incrementality-operating-cost-and-coverage)
reuses unaffected results. Release acceptance replays evidence from
clean inputs. Runtime contract checks follow the chosen contract mode
independently of either operation. Ordinary compilation does no proof work.

## Generics

| Pipeline | Strategy |
|---|---|
| Dev / CI | One compiled copy per **layout class** (size, alignment, trivially-destructible, trivially-movable). Trait methods are called through a dictionary. |
| Release | Specialize where measurements justify it, then optimize with LLVM. |
| Stable-ABI boundary (`@stable`) | One compiled copy, with value witness tables (size, align, copy, move, destroy) passed at run time, Swift-style. |

Both pipelines must preserve the same semantics. The driver caches generic
instances by their inputs across packages so matching requests can share
an instance.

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

With compatible link inputs, an edit to a private body can rebuild
and relink just its package. A change to an imported body, contract
or ABI invalidates the consumers of that input.

## Release builds: the honest trade-off

Release builds can spend more time specializing generics and optimizing
across packages. Measure this against the [compile-speed suite](../evals/compile-speed.md).
Cache optimized objects and ThinLTO summaries by their inputs. Keep
profile-guided optimization opt-in.

## Lazy analysis with a check-everything mode

The design allows builds to start at entry points and exports. A separate
whole-package check must still catch errors in unused declarations.
Verification reports must identify which roots and dependencies they cover.

## Backends

| Backend | Use | Status |
|---|---|---|
| C11 | Current compiler, bootstrap, planned v0.3 module objects and unusual targets | In use |
| LLVM via the C API | Development, CI and release builds with different optimization settings | Planned for v0.4 |
| WebAssembly | LLVM target and Component Model integration | Planned for v0.7 |

The [build model](build-architecture.md) and [assurance boundary](../spec/full/20-semantics.md)
share one planned LLVM path. For supported programs, the 1.0 goal is a
proof up to the exact IR supplied to LLVM. The optimizer, machine code
generator, linker, loader and named runtime and platform assumptions remain
outside that proof.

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

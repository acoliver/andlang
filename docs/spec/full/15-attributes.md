# 15. Attributes

Attributes are written `@name` or `@name(args)` before an item, field,
variant, parameter, statement or block. Unknown attributes are errors
(E0920); there are no user-defined attributes except `comptime` derives
([ct.derive]).

| Attribute | Applies to | Meaning | Profile |
|---|---|---|---|
| `@test`, `@test(should_panic)` | fn | test function [items.test] | core |
| `@derive(...)` | struct, enum | derive traits [trait.derive] | core |
| `@cfg(pred)` | item, field, variant, stmt | conditional compilation [ct.cfg] | core |
| `@repr(C)`, `@repr(transparent)` | struct, enum | layout [abi.layout] | core |
| `@export("name")` | `extern "C"` fn, static | export symbol with C linkage | core |
| `@link("lib")` | extern block | link a native library | core |
| `@safe` | foreign fn | callable without `unsafe` [ffi.extern] | core |
| `@inline`, `@inline(never)` | fn | inlining hint; `@inline` also exposes the body in the package interface | core |
| `@cold` | fn | unlikely to be called | core |
| `@deprecated("msg")` | item | warn on use (W0920) | core |
| `@allow(W0301)`, `@deny(W0301)` | item, block | lint levels | core |
| `@unchecked` | fn, block | arithmetic does not check overflow; wraps [attr.unchecked] | core |
| `@must_use` | fn, type | warn if the result is ignored | core |
| `@non_exhaustive` | enum, struct | downstream matches need `_` [attr.non_exhaustive] | full |
| `@inlinable` | fn | expose body for cross-package specialization without forcing inlining | full |
| `@specialize` | fn | always fully specialize generics, even in dev builds | full |
| `@fast_math` | fn | allow float reassociation [attr.fast_math] | full |
| `@repr(packed)`, `@repr(align(N))` | struct | layout | full |
| `@global_allocator` | static | replace the global allocator | full |
| `@comptime_budget(n)` | fn, block | compile-time step budget [ct.limits] | full |
| `@no_alloc` | fn | error if the function (transitively, within the package) allocates | full |
| `@no_rc` | fn | error if the function changes a reference count | full |
| `@target_feature(...)` | fn | compile with extra CPU features; unsafe to call [simd.target] | full |
| `@multiversion(targets = [...])` | fn | per-CPU versions with run-time dispatch [simd.target] | full |
| `@vectorize` | loop | report if the loop was not vectorized [simd.auto] | full |
| `@gpu_layout(std140 \| std430 \| scalar \| metal \| hlsl_cbuffer)` | struct | GPU buffer layout, checked [hw.layout] | full |
| `@naked` | fn | function body is only inline assembly [hw.asm] | full |
| `@stable(version = "N")` | package | tier-2 stable ABI [abi.stable] | full |
| `@frozen` | type | fixed layout under `@stable` [abi.stable] | full |
| `@lang("name")` | item, in the standard library only | an item the language rules refer to [attr.lang] | core |
| `@safety_doc_only("reason")` | unsafe fn | safety condition not expressible as a contract [contract.safety] | core |
| `@assume_contracts` | fn | optimizer may assume contracts (unsafe) [contract.check] | full |

### `@unchecked` [attr.unchecked] [core]

Inside an `@unchecked` function or block, `+ - *` and shifts on integers do
not panic on overflow; they wrap (shift counts are masked). This is defined
behavior. It does not disable bounds checks.

### `@lang` [attr.lang] [core]

`@lang("name")` marks a standard-library item that the language's own rules
refer to, so that an implementation finds it by its role and not by its
spelling. Examples are the traits behind `for` ([trait.iter]), comparison
operators and formatting, `Drop`, the indexing traits ([expr.index]) and
`List`. Only the standard library may use it. Elsewhere it is an error
(E0920). Which names exist is an agreement between the library and the
compiler, not part of the language.

### `@fast_math` [attr.fast_math] [full]

Allows reassociation, contraction (FMA) and assuming no NaN/infinity for
floating-point operations in the function. Results may differ between
builds.

### `@non_exhaustive` [attr.non_exhaustive] [full]

Other packages must include a wildcard arm when matching the enum and cannot
construct the struct with a literal.

### Performance requirements (proposal only, #135)

The [proposed guarantees](../../design/goose.md) for allocation, bounds
checks and panic behavior use the existing attribute grammar. No name
is added to the accepted table by this proposal. Unknown attributes
still produce E0920. A future request would require evidence for its
scope. It could never disable a check, change overflow behavior or
justify an optimizer assumption. [attr.unchecked] keeps its own meaning.

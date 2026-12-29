# 13. Compile-time evaluation

Andlang has no token macros and no compiled procedural macros. Code
generation and compile-time computation use **`comptime`**: ordinary
Andlang code run by an interpreter inside the compiler (similar to Zig).
That interpreter is the reference interpreter of [sem.interp], so
compile-time and run-time semantics are defined by the same implementation.

## 13.1 Constant evaluation [ct.const] [core]

The initializers of `const` and `static` items, array lengths, enum tag
values and field defaults are constant expressions.

- **[core]** A constant expression may use literals, other constants,
  arithmetic, bitwise, comparison and logical operators, `as` conversions,
  and struct, tuple, array and enum construction from constant operands.
- **[full]** It may also call any function that is comptime-evaluable
  ([ct.fn]).
- Evaluation has the same semantics as at run time: an operation that
  would panic at run time (overflow, division by zero, a bad shift) is a
  compile error (E1002); float results are bit-identical to run-time
  results. A constant that depends on itself is E1003; anything else that
  is not a constant expression is E1004.

## 13.2 `comptime` functions and blocks [ct.fn] [full]

- A function declared `comptime fn` can only run at compile time. A normal
  function can be called at compile time if everything it does is
  comptime-evaluable (no FFI, no I/O except the build-time APIs below, no
  raw pointer dereference).
- `comptime { ... }` evaluates a block at compile time and yields a constant
  value.
- Generic parameters declared `comptime` ([gen.const]) are bound to
  constant values.

## 13.3 Limits [ct.limits] [full]

- Compile-time evaluation is deterministic: no access to the clock, random
  numbers, environment or network.
- Each evaluation has a step budget (default 10 million steps), configurable
  with `@comptime_budget(n)`. Exceeding it is an error (E1001).
- Results are cached by the content hash of the evaluated function and its
  arguments.

## 13.4 Reflection [ct.reflect] [full]

`comptime` code can inspect types: `type_info[T]()` returns a description of
`T`'s kind, fields, variants, generic arguments and attributes. It cannot
inspect function bodies.

## 13.5 Derives [ct.derive] [full]

A user-defined derive is a `comptime` function that receives a type
description and returns generated items (as a structured declaration value,
not as text or tokens):

```andlang
@derive_macro
pub comptime fn Builder(t: TypeInfo) -> Items { ... }

@derive(Builder)
struct Config { host: String, port: u16 }
```

Generated items are added to the deriving type's module. They cannot add
imports or change name resolution of existing code, so names remain
resolvable from parsed source ([gram.constraints]).

## 13.6 Conditional compilation [ct.cfg] [core]

`@cfg(predicate)` on an item includes it only when the predicate holds.
Predicates: `target_os = "linux"`, `target_arch = "aarch64"`,
`target_family = "unix"`, `test`, `debug_assertions`, and `all(...)`,
`any(...)`, `not(...)`. Predicates are evaluated identically for every
package in a build, with one exception: under `andlang test`, `test`
holds only in the package under test ([items.test]).

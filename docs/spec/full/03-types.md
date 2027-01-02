# 3. Types

## 3.1 Overview [types.overview] [core]

Andlang is statically typed. Every expression has exactly one type, known at
compile time. Types are either **copy** (duplicated implicitly on use) or
**move** (transferred on use) ([own.copy], [own.move]).

Type categories:

| Category | Examples | Copy? |
|---|---|---|
| Primitive | `i32`, `u8`, `f64`, `bool`, `char` | yes |
| Unit | `()` | yes |
| Never | `Never` | n/a |
| Tuple | `(i32, String)` | if all elements are copy |
| Array | `[u8; 16]` | if the element is copy |
| Slice view | `[T]` | borrow only ([types.slice]) |
| String slice | `str` | borrow only |
| Struct, enum | `Point`, `Shape` | only if declared `copy` |
| Option | `T?` = `Option[T]` | if `T` is copy |
| Function type | `fn(i32) -> i32` | borrow only (non-escaping) |
| Raw pointer | `*T`, `*mut T` | yes |
| Trait object | `dyn Display` | never by value; behind `Box`, `Rc`, `ref` |

## 3.2 Integer types [types.int] [core]

| Type | Size | Range |
|---|---|---|
| `i8` `i16` `i32` `i64` `i128` | 1, 2, 4, 8, 16 bytes | two's complement |
| `u8` `u16` `u32` `u64` `u128` | 1, 2, 4, 8, 16 bytes | 0 to 2ⁿ−1 |
| `isize` `usize` | pointer width | |

- `usize` is the type of lengths, indices and sizes.
- `i128`/`u128` are **[full]**.

### 3.2.1 Arithmetic and overflow [types.int.overflow] [core]

- `+ - *` on integers **panic** on overflow, in every build mode (D008).
- `/` and `%` panic on division by zero, and on `MIN / -1` and `MIN % -1`
  for signed types.
- `%` result has the sign of the dividend (truncated division, like C and
  Rust).
- Shifts: `a << n` and `a >> n` panic if `n` is negative or
  `n >= bit width` of `a`. `n` may have any integer type. `>>` on signed
  integers is arithmetic, on unsigned is logical. Bits shifted out are
  discarded; that is not an overflow (`0x81u8 << 1 == 2`).
- Panic messages are exact (they are compared in differential testing,
  [sem.diff]): `attempt to add with overflow`, `attempt to subtract with
  overflow`, `attempt to multiply with overflow`, `attempt to divide by
  zero`, `attempt to divide with overflow`, `attempt to calculate the
  remainder with a divisor of zero`, `attempt to calculate the remainder
  with overflow`, `attempt to negate with overflow`, `attempt to shift left
  with overflow`, `attempt to shift right with overflow`. The location is
  the start of the operator's expression (for `x op= v`, the start of
  `x`).
- Explicit alternatives (methods on every integer type):
  `wrapping_add`, `wrapping_sub`, `wrapping_mul`, `wrapping_shl`, ...,
  `checked_add` (returns `T?`), `saturating_add`, `overflowing_add`
  (returns `(T, bool)`).
- In an `@unchecked` function or block ([attr.unchecked]) the operators do
  not check; overflow then has wrapping semantics (not undefined behavior).

### 3.2.2 Bitwise operators [types.int.bits] [core]

`& | ^ ~ << >>` are defined on integer types only. `~` is bitwise NOT.
Logical NOT on `bool` is `!`.

## 3.3 Floating-point types [types.float] [core]

`f32` and `f64` are IEEE 754 binary32 and binary64. Arithmetic follows IEEE
754 with round-to-nearest-even; no fast-math reassociation is permitted
unless requested with `@fast_math` ([attr.fast_math], full). Division by zero
yields infinity or NaN; it does not panic. Each operation rounds once:
compilers may not fuse `a * b + c` into a single fused multiply-add, so
results are bit-identical on every target (explicit `fma` is in
`std.math`). `%` is the IEEE `fmod` remainder (the sign of the dividend).
A float literal is rounded once, directly from its decimal digits, to its
type; a literal too large for its type (`1e400`) is an error (E0105). `==` on floats is IEEE equality
(`NaN != NaN`); floats implement `PartialEq` and `PartialOrd` but not `Eq`,
`Ord` or `Hash`.

## 3.4 `bool` [types.bool] [core]

`true` and `false`, one byte, values 0 and 1. `&&` and `||` short-circuit.

## 3.5 `char` [types.char] [core]

A Unicode scalar value (U+0000 to U+D7FF and U+E000 to U+10FFFF), stored as
4 bytes.

## 3.6 Unit and Never [types.unit] [core]

- `()` has one value, `()`. Functions without `->` return `()`.
- `Never` has no values. `return`, `break`, `continue`, `panic(...)` and
  `loop {}` without `break` have type `Never`, which coerces to every type.

## 3.7 Tuples [types.tuple] [core]

`(A, B, ...)` with two or more elements. Fields are `t.0`, `t.1`, ...
Layout is unspecified ([abi.layout]).

## 3.8 Arrays [types.array] [core]

`[T; N]` holds exactly `N` values of type `T` inline. `N` is a constant
expression of type `usize`. Indexing `a[i]` panics if `i >= N`. Arrays of
copy types are copy.

## 3.9 Slice views [types.slice] [core]

`[T]` is a view of a contiguous sequence of `T` owned by something else
(an array, a `List`, a buffer). `str` is a view of valid UTF-8 bytes.

- A slice view is a **borrow** (a pointer plus a length). It obeys the
  borrow rules in [own.ref]: it can be a parameter, a local `ref` binding, a
  borrowed return value, or a field of a `scoped` type. It cannot be stored
  in an ordinary struct, enum, collection or global.
- A slice view is read-only unless it is reached through a `mut` parameter
  or a `mut ref` binding: `fn fill(mut xs: [u8], v: u8)`, called as
  `fill(mut buf[..], 0)`. A mutable view allows writing elements, not
  changing the length.
- Slicing: `xs[a..b]`, `xs[a..]`, `xs[..b]`, `xs[..]`. Out-of-range bounds or
  `a > b` panic. For `str`, a bound that is not on a UTF-8 character
  boundary panics.
- `xs.len()` returns `usize`. Indexing `xs[i]` panics if out of bounds.

## 3.10 Strings [types.string] [core]

- `str`: borrowed UTF-8 view (string literals have type `str` and live for
  the whole program).
- `String`: owned, growable, heap-allocated UTF-8 buffer. Move type.
  `s[..]` or `s.as_str()` gives a `str` view.
- Indexing a string by integer is not allowed (E0410). Use `.bytes()`,
  `.chars()` or byte-range slicing.

## 3.11 Structs [types.struct] [core]

Named product types. See [items.struct]. A struct is a move type unless
declared `copy`.

## 3.12 Enums [types.enum] [core]

Sum types (tagged unions). Each value is exactly one variant. See
[items.enum].

## 3.13 Option [types.option] [core]

`Option[T]` is the prelude enum `enum Option[T] { None, Some(T) }`.

- `T?` is shorthand for `Option[T]`.
- `Option[ref T]`, `Option[Box[T]]` and `Option` of any type with a
  forbidden bit pattern (a "niche") have the same size as `T`
  ([abi.niche]).

## 3.14 Result [types.result] [core]

`Result[T, E]` is the prelude enum `enum Result[T, E] { Ok(T), Err(E) }`.
See [err.result].

## 3.15 Function types [types.fn] [core]

- A function item has a unique zero-sized type that coerces to a function
  type. Using an `unsafe fn` as a value requires `unsafe` ([unsafe.ops]).
- `fn(A, mut B, take C) -> R` is the type of a callable that borrows its
  environment. It is non-escaping: the same rules as a `ref` apply
  ([own.ref.where]). Parameter modes are part of the type.
- To store a callable, use an owned trait object: `Box[dyn Fn(A) -> R]`
  ([full]), constructed from a `take` closure ([expr.closure]).
- Plain function pointers without environment, for FFI and tables, are
  `extern "C" fn(A) -> R` ([ffi.fnptr]).

## 3.16 Raw pointers [types.ptr] [core]

`*T` (read-only) and `*mut T`. Copy, nullable, no lifetime tracking.
Dereferencing (`*p`) and pointer arithmetic require `unsafe`
([unsafe.ptr]).

## 3.17 Type inference [types.infer] [core]

- Inference is **local to a function body**. Function signatures, struct
  fields, constants and statics must be fully annotated.
- Local `const`/`var` types are inferred from the initializer and from later
  uses within the same function.
- Integer literals with no other constraint are `i64`; float literals are
  `f64`.
- Closure parameter types are inferred from the expected function type when
  the closure is passed directly as an argument.
- Generic arguments of calls are inferred from argument types and the
  expected return type. When they cannot be inferred, they are given
  explicitly: `parse[i32](s)`, `List[String].new()`.

## 3.18 Conversions [types.conv] [core]

There are no implicit conversions between types, with these exceptions:

1. `Never` coerces to any type.
2. A function item coerces to a compatible `fn(...)` type.
3. A value of type `T` coerces to `T?` (wrapped in `Some`) when the expected
   type is `T?`.
4. A `String` coerces to `str` when the expected type is `str`: the result
   is a borrow of the string's contents, as `s.as_str()` ([own.ref]).
5. **[full]** `Box[T]` coerces to `Box[dyn Trait]` when `T: Trait`
   (similarly `Rc`, `Arc`, `ref`).

Explicit numeric conversions:

| Form | Meaning | Errors |
|---|---|---|
| `x as T` | lossless conversion only (widening, `bool` to integer, `u8 as char`, int to float when exact for all values) | lossy conversion is a compile error (E0420) |
| `x as? T` | checked conversion, returns `T?` | none |
| `x as! T` | truncating/wrapping integer conversion, saturating float-to-int, rounding int-to-float | none |

- "Lossless" means lossless on **every** supported target, so a program
  that compiles for one target compiles for all: `isize`/`usize` are
  treated as at least 32 and at most 64 bits. `u32 as usize` and
  `usize as u64` are lossless; `u64 as usize` and `usize as u32` are not.
- An unsuffixed integer literal converted with `as` takes the target type
  directly (`65535 as u16` is a `u16` literal), rather than defaulting to
  `i64` first.
- `as!` between integers keeps the low bits (two's complement wrapping).
- Integer to float is lossless if every value of the source type is exact
  in the target: `i32`/`u32` to `f64`, `i16`/`u16` and smaller to `f32`.
  `f32 as f64` is lossless; `f64` to `f32` and float to integer need `as!`.
- `as!` from a float to an integer truncates toward zero and saturates at
  the target's limits; NaN converts to 0 (`300.7 as! u8 == 255`,
  `-1.0 as! u8 == 0`). `as!` to a float rounds to the nearest value.
- An integer literal is not a float: `const x: f64 = 1` is a mismatch
  (E0401); write `1.0`. An unsuffixed float literal defaults to `f64`.

Other conversions use the `From`/`Into` traits ([std.modules]).

## 3.19 Type equivalence [types.equiv] [core]

Nominal for structs, enums and traits. Structural for tuples, arrays,
slices, options, function types and pointers. Type aliases are transparent.

## 3.20 Layout [types.layout] [core]

Size, alignment and field order of non-`@repr` types are unspecified and may
change between compiler versions. See [abi.layout] for `@repr(C)` and
guaranteed layouts.

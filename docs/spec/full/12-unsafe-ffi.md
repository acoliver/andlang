# 12. Unsafe code, FFI and ABI

## 12.1 Unsafe operations [unsafe.ops] [core]

These operations are permitted only inside an `unsafe` block or an
`unsafe fn` body (E0901 otherwise):

1. dereferencing a raw pointer (`*p`, `(*p).field`, `*p = v`);
2. pointer arithmetic (`p.offset(n)`, `p.add(n)`) and casts between pointer
   and integer types;
3. calling an `unsafe fn`, including foreign functions not marked `@safe`;
4. reading or writing a `static mut`;
5. implementing an `unsafe trait` (`unsafe impl Send for T`);
6. accessing a field of a `@repr(C) union` ([full]);
7. calling `std.mem` and `std.ptr` operations marked unsafe
   (`transmute`, `MaybeUninit.assume_init`, `slice_from_raw_parts`, ...).

An `unsafe` block is a promise by the programmer that the operations inside
uphold the invariants in [`A-undefined-behavior.md`](A-undefined-behavior.md).
`unsafe fn` means callers must uphold documented preconditions. Each
`unsafe` block should be preceded by a `// SAFETY:` comment (lint W0901).

## 12.2 Raw pointers [unsafe.ptr] [core]

- `*T` and `*mut T` are copy types that may be null, dangling or unaligned.
  Creating them is safe; dereferencing them is unsafe.
- `std.ptr.addr_of(x)` and `std.ptr.addr_of_mut(mut x)` produce raw
  pointers to places without creating borrows.
- `xs.as_ptr()`, `xs.as_mut_ptr()`, `s.as_ptr()` give pointers to slice and
  string data.
- `p.is_null()`, `std.ptr.null[T]()`.

## 12.3 Foreign functions [ffi.extern] [core]

```andlang
extern "C" {
    fn malloc(size: usize) -> *mut u8
    fn free(p: *mut u8)
    @safe fn abs(x: i32) -> i32          // declared safe to call
}

@export("andlang_add")                   // exported with C linkage
pub extern "C" fn add(a: i32, b: i32) -> i32 { a + b }
```

- Supported ABIs: `"C"` (the platform C ABI) in core; `"system"` (stdcall
  on 32-bit Windows, C elsewhere) in full.
- Parameter and return types of `extern` functions must be FFI-safe
  (E0910): integers, floats, `bool`, `char` (as `u32`), raw pointers,
  `extern "C" fn` pointers, `@repr(C)` structs/enums of FFI-safe fields,
  `Option` of a non-null pointer type, and `()`.
- `@safe` on a foreign declaration asserts the function is safe for all
  argument values; calling it needs no `unsafe`.
- Variadic C functions: `fn printf(fmt: *u8, ...) -> i32` ([full]).
- Linking: `@link("m")` on an extern block, or `[c] libraries` in the
  manifest.

## 12.4 Function pointers [ffi.fnptr] [core]

`extern "C" fn(i32) -> i32` is a copy, non-null function pointer type with
the C calling convention, usable as an FFI callback. `extern "C" fn(...)?`
is a nullable one.

## 12.5 C strings [ffi.cstr] [core]

`c"literal"` has type `CStr` (a borrowed, NUL-terminated byte view).
`CString` is the owned version. `CStr.from_ptr(p)` is unsafe.

## 12.6 C header import [ffi.cimport] [full]

```andlang
import c "sqlite3.h" as sql
import c "<stdio.h>"
```

- The compiler parses the header with libclang (using the package's include
  paths and defines) and exposes functions, structs, enums, typedefs, and
  simple object-like macros that evaluate to constants.
- All imported functions are `unsafe` unless annotated safe in a sidecar
  file (`sqlite3.h.andmeta`) ([full], format TBD).
- Function-like macros, bit-fields and inline functions are not imported in
  the first version.

## 12.7 Data layout [abi.layout] [core]

- Default layout of structs, enums and tuples is unspecified
  ([types.layout]); the compiler may reorder fields and use niches.
- `@repr(C)` gives C layout: fields in declaration order with C alignment
  and padding. A `@repr(C)` enum without payloads has the size of C `int`
  unless a tag type is given (`enum E: u8`). `@repr(C)` enums with payloads
  have the layout of a C struct containing a tag followed by a union.
- `@repr(transparent)` on a single-field struct gives it the same layout and
  ABI as the field.
- `@repr(packed)` and `@repr(align(N))` ([full]).
- Guaranteed sizes: primitives as listed in [types]; `*T`, `Box[T]`,
  `ref T` (for sized `T`) are one pointer; slices and `str` are two words
  (pointer, length) in that order; `Option[Box[T]]`, `Option[ref T]`,
  `Option[extern "C" fn(...)]` and `Option[NonZeroU32]`-style types use the
  null niche and have the same size as the inner type [abi.niche].

## 12.8 Calling convention [abi.default] [core]

The ABI of non-`extern` functions is unspecified and may change between
compiler versions. Only `extern "C"` functions have a stable ABI.
Non-escaping closures are passed as a code pointer plus an environment
pointer [abi.closure].

## 12.9 Opt-in stable ABI [abi.stable] [experimental]

`@stable` on a package's public items will produce a versioned,
resilient ABI for distributing compiled libraries:

- types are opaque across the boundary unless marked `@frozen`;
- generic functions are compiled once and receive value witness tables
  (size, alignment, copy, move, destroy) and trait dictionaries at run time;
- `@inlinable` functions expose their bodies and may be specialized by
  clients;
- ownership transfer and allocator are part of each signature's contract.

This is specified so that today's decisions do not block it; it is not
scheduled.

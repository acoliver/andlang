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
   (`transmute`, `MaybeUninit.assume_init`, `slice_from_raw_parts`, ...);
8. using an `unsafe fn`, including a foreign function not marked `@safe`, as
   a value ([types.fn]). Calls through the value need no `unsafe`, so the
   author of the enclosing block or `unsafe fn` promises that every such call
   upholds the function's preconditions.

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
- `p.is_null()`, `std.ptr.null[T]()`, `std.ptr.read`, `std.ptr.write`,
  `std.ptr.copy_overlapping` and `std.ptr.copy_nonoverlapping`; the full list is in
  [core/stdlib.md](../core/stdlib.md).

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

### 12.3.1 Libraries [ffi.lib] [core]

`andlang build --lib FILE -o libname.a` builds a package as a library for
a program written in another language, instead of an executable.

- A library has no `main`. Its roots are its `@export` functions; one that
  exports nothing is an error (E0005).
- `--lib` (or `--lib=static`) writes an archive for the host's linker;
  `--lib=shared` writes a shared library for the loader. Only the exported
  names are visible to the host: the library's other functions and its copy
  of the runtime are private, so several Andlang libraries can be linked
  into one program.
- A library does not take over the process: it installs no signal handlers,
  reads no program arguments (`std.env.args()` is empty) and checks nothing
  at exit. Standard output is the process's.
- A host may call a library on several threads at once. The library's copy
  of the runtime shares no unsynchronized state between them. Data the host
  passes in, and anything foreign code shares, is the host's to
  synchronize.
- A panic in a library ends the host process (decision D010; [err.lib]).
- A shared library is named by its file name (`@rpath/NAME` on macOS, the
  soname elsewhere). Either kind replaces the file at `-o` in one step, so
  a program linking or running the old library never sees part of a new
  one.
- `andlang check --lib` and `andlang emit-c --lib` check a library and
  print its C, to be compiled with `-fvisibility=hidden`. `run` and `test`
  need a program.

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
  **null niche** [abi.niche] and have the same size as the inner type.

## 12.8 Calling convention [abi.default] [core]

The ABI of non-`extern` functions is unspecified and may change between
compiler versions. Only `extern "C"` functions have a stable ABI.
**Closures** [abi.closure]: a non-escaping closure is passed as a code
pointer plus an environment pointer.

## 12.9 Shared libraries, tier 1: same-compiler [abi.dylib] [full]

Decision D013. Any package can be built as an Andlang shared library
(`kind = ["dylib"]`, or automatically for dependencies in dev builds).

- The library uses the internal ABI ([abi.default]). It embeds an
  **ABI fingerprint**: compiler version, target, and the hashes of the
  package interfaces it was built against. The dynamic loader stub checks
  the fingerprint when the library is loaded and aborts with a clear message
  on mismatch, instead of crashing later.
- Generic instances needed by a client are compiled in the client (or in a
  shared per-build instance cache), not in the library, unless the library
  already exports that instance.
- **Dev and CI builds** link `std` and dependency packages dynamically by
  default: links are faster, artifacts are smaller, and rebuilding one
  dependency relinks nothing else. **Release builds** link statically by
  default (`--link=dynamic` to override).
- **Hot reload** ([full], v0.6): `std.dylib.load(path)` loads a
  same-fingerprint library at run time and looks up `pub` functions by
  name with type checking against the interface hash. This supports
  game/graphics edit-and-continue workflows.
- Tier-1 libraries are not meant to be distributed separately from the
  compiler that built them. Distribution uses tier 2 or the C ABI.

## 12.10 Shared libraries, tier 2: `@stable` ABI [abi.stable] [full]

Decision D013, planned for v0.8. `@stable(version = "1")` on a package
produces a versioned, resilient ABI for distributing compiled libraries and
plugins across compiler versions:

- **Resilient types:** a `pub` type is opaque across the boundary (clients
  access it through exported accessors and know its size only at run time)
  unless marked `@frozen`, which fixes its layout permanently for that ABI
  version.
- **Generics:** generic functions are compiled once and receive value
  witness tables (size, alignment, copy, move, destroy) and trait
  dictionaries at run time. `@inlinable` functions expose their bodies so
  clients may specialize them; their behavior then becomes part of the ABI.
- **Ownership and allocation:** each signature's parameter modes define who
  owns and who frees; all allocations crossing the boundary use the global
  allocator interface.
- **Evolution rules:** adding functions, adding fields to non-frozen types,
  adding enum variants to `@non_exhaustive` enums and adding trait methods
  with defaults are compatible changes. Everything else requires a new ABI
  version. `andlang abi-check old.andi new.andi` reports breaking changes.
- **Symbols** are versioned (`and$1$pkg$name`), and the library exports an
  ABI manifest that the loader checks.
- Calls through the stable ABI are slower than internal calls (indirection,
  no cross-boundary inlining except `@inlinable`); this is the deliberate
  cost of binary compatibility, the same trade Swift made.

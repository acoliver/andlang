# Andlang core profile (v0.1)

The **core profile** is the subset of Andlang that the bootstrap compiler
(stage0) implements and that the self-hosted compiler is written in. It is
the v0.1 MVP language.

- Every program valid in the core profile is a valid full-language program
  with the same meaning. The core profile removes features; it never changes
  them.
- Normative rules live in the full specification
  ([`../full/README.md`](../full/README.md)). Sections marked **[core]**
  there are in this profile; sections marked **[full]** or
  **[experimental]** are not, unless listed below.
- [`language.md`](language.md) is a compact, self-contained reference for the
  core profile, written to fit in an LLM's context window alongside a task.
- [`stdlib.md`](stdlib.md) lists the standard library API available in the
  core profile.

## Feature matrix

| Feature | Core | Milestone | Spec |
|---|---|---|---|
| UTF-8 source, comments, newline-terminated statements | yes | v0.01 | [lex.*] |
| ASCII identifiers only | yes | v0.01 | [lex.ident] |
| String literals, escapes | yes | v0.01 | [lex.literal.string] |
| String interpolation `"{x}"`, format specs | yes | v0.06 | [lex.literal.interp], [std.fmt.spec] |
| Raw and multi-line strings | yes | v0.06 | [lex.literal.string] |
| Integers `i8`–`i64`, `u8`–`u64`, `isize`, `usize` | yes | v0.02 | [types.int] |
| `i128`, `u128` | no | — | [types.int] |
| Overflow-checked arithmetic, `wrapping_*`, `checked_*` | yes | v0.02 | [types.int.overflow] |
| `@unchecked` | yes | v0.09 | [attr.unchecked] |
| `f32`, `f64`, `bool`, `char`, `()`, `Never` | yes | v0.02–v0.06 | [types.*] |
| `const`, `var`, shadowing, `const ... else` | yes | v0.02 / v0.05 | [stmt.bind] |
| `if`, `while`, `loop`, `break`/`continue` with labels | yes | v0.02–v0.03 | [expr.*] |
| `for` over ranges, arrays, slices, `List`, `Map` | yes | v0.03 / v0.06 / v0.07 | [expr.loop] |
| Functions, recursion, named arguments | yes | v0.03 | [items.fn] |
| Parameter modes (borrow, `mut`, `take`), `mut` call-site marker | yes | v0.03 | [own.param] |
| Structs, tuple structs, `copy struct`, field defaults (constant) | yes | v0.04 | [items.struct] |
| Methods, `impl` blocks, associated functions | yes | v0.04 | [items.impl] |
| Tuples | yes | v0.04 | [types.tuple] |
| Enums with payloads, C-like enums with tag types | yes | v0.05 | [items.enum] |
| `match`, guards, all pattern forms, exhaustiveness | yes | v0.05 | [pat.*] |
| `is` pattern tests | yes | v0.05 | [expr.is] |
| `Option` / `T?`, `Result`, `?` | yes | v0.05 | [types.option], [err.result] |
| Arrays `[T; N]` with literal `N` | yes | v0.06 | [types.array] |
| Slice views `[T]`, `str`, slicing | yes | v0.06 | [types.slice] |
| `String`, `Box[T]` | yes | v0.06 | [types.string], [mem.box] |
| `ref` / `mut ref` local bindings, borrowed returns | yes | v0.06 | [stmt.ref], [own.ref.return] |
| `scoped struct` (read-only borrow fields) | yes | v0.06 | [own.scoped] |
| Scoped status through generics (`List[str]`, `Map[str, usize]`) | yes | v0.07 | [own.scoped.types] |
| Destructors (`Drop`), drop order, drop flags | yes | v0.06 | [own.drop] |
| `defer` | yes | v0.06 | [stmt.defer] |
| Generics with bounds and `where` clauses | yes | v0.07 | [gen.decl] |
| Traits, default methods, associated types | yes | v0.07 | [trait.*] |
| Built-in `@derive` (Eq, PartialEq, Ord, PartialOrd, Hash, Clone, Debug, Default) | yes | v0.07 | [trait.derive] |
| `List`, `Map`, `Set`, iteration protocol | yes | v0.07 | [trait.iter] |
| Non-escaping closures | yes | v0.07 | [expr.closure] |
| Modules, imports, `pub`/`pkg`, packages with path dependencies | yes | v0.08 | [mod.*], [pkg.manifest] |
| `extern "C"`, raw pointers, `unsafe`, `@repr(C)`, `@export`, `@link` | yes | v0.08 | [unsafe.*], [ffi.*] |
| `@cfg`, `@test` | yes | v0.08 / v0.09 | [ct.cfg], [items.test] |
| `std.fs`, `std.env`, `std.process` | yes | v0.08 | [std.modules] |
| Constants and statics (constant initializers) | yes | v0.04 | [items.const], [items.static] |
| Use-after-move, initialization and second-class checks | yes | v0.03–v0.06 | [own.staging] |
| Law of exclusivity checking | **v0.2** | — | [own.excl] |
| Operator overloading on user types | no | — | [expr.op] |
| `take` closures, `Fn` traits, `dyn Trait`, `impl Trait` | no | — | [expr.closure], [trait.dyn] |
| `mut ref` fields in scoped types | no | — | [own.scoped] |
| Contracts: `requires`, `ensures`, `invariant`, `pure fn`, `requires(safety)`, run-time checking | yes | v0.08 | [contract.syntax], [contract.pure], [contract.meaning], [contract.safety], [contract.check], [contract.interface] |
| Loop invariants, `assert` | no (assert yes) | v0.08 | [contract.loop] |
| Core interpreter in the self-hosted compiler | no | v0.2 | [sem.interp] |
| Additional undefined behavior checks (`--check-ub`) | no | required for `std` by 0.9 | [sem.interp] |
| Explicit origins `ref(a) T` | no | — | [own.origin] |
| SIMD (`Simd[T, N]`, `std.arch`) | no | — | [simd.*] |
| GPU layouts, volatile, inline assembly, Objective-C runtime library | no | — | [hw.*] |
| Shared libraries (tier 1 and `@stable`) | no | — | [abi.dylib], [abi.stable] |
| `comptime` functions, const generics, reflection, user derives | no | — | [ct.*] |
| `Rc`, `Arc`, `Weak`, `Cell`, `RefCell` | no | — | [mem.rc] |
| Threads, `Send`/`Sync`, async | no | — | [conc.*] |
| Optional chaining `?.` | no | — | [expr.optchain] |
| C header import (`import c`) | no | — | [ffi.cimport] |
| Git dependencies, editions | no | — | [pkg.manifest] |

## Implementation requirements for core-profile compilers

These apply to stage0 and to the self-hosted compiler at v0.1.

1. **Output**: portable C11 (plus `__builtin_*_overflow`, supported by
   clang and gcc), compiled by `cc`, `clang`, `gcc` or `zig cc`.
2. **Determinism**: identical input and compiler version must produce
   byte-identical C output, independent of file paths, environment,
   hash-map iteration order and time. This is required for the self-hosting
   fixed point ([`../../roadmap/v0.1-mvp.md`](../../roadmap/v0.1-mvp.md)).
3. **Generics**: may be compiled by full specialization per concrete type.
4. **Panics**: print `panic: <message>` and `at <file>:<line>:<col>` to
   stderr and exit with status 101 ([err.panic]).
5. **Diagnostics**: every required error is reported with its code from
   [`../errors.md`](../errors.md), file, line and column, in human format
   and, from v0.09, `--format=json`.
6. **Platforms**: macOS (arm64, x86_64) and Linux (x86_64, aarch64). Windows
   is after v0.1.

# v0.02 to v0.09: the feature ladder

Each rung adds a coherent set of features to stage0, with conformance tests
and maturity programs that must pass before moving on. The structure follows
Nora Sandler's *Writing a C Compiler* (small, test-gated increments) and the
feature-by-feature organization of the *Crafting Interpreters* test suite.

Maturity programs are defined in
[`../evals/maturity.md`](../evals/maturity.md) and live in
`tests/maturity/`. Each program has expected output and is also implemented
in C and Rust for the performance suite where marked "bench".

## v0.02: integers and control

**Features:** `const`, `var`, assignment and compound assignment; all integer
types except 128-bit; `bool`; arithmetic, comparison, logical and bitwise
operators with overflow checks; `if`/`else` as statement and expression;
blocks as expressions; `std.process.exit`; `println` of integers via
interpolation of a single integer (`"{x}"`, minimal formatter).

**Exit criteria:**
- Conformance: `lex.literal.int`, `types.int`, `types.int.overflow`,
  `types.int.bits`, `types.bool`, `expr.if`, `stmt.bind`, `stmt.assign`,
  `expr.order`.
- Overflow, division by zero and bad shifts panic with exit code 101.
- Programs: `exit_code`, `arith_table`, `overflow_panics`.

**Status: done** (stage0). Integer literal inference is local unification
with `i64` defaulting; every operation is materialized in order in the C
output so [expr.order] holds; panic messages match [types.int.overflow]
exactly. Beyond the list above, `as`/`as!` integer conversions and `str`
comparison are implemented, because tests needed them. Verified with the
generated C compiled under AddressSanitizer and UndefinedBehaviorSanitizer.

## v0.03: loops and functions

**Features:** `while`, `loop` with `break value`, `for` over integer ranges,
labels; functions with parameters and returns, recursion, named arguments;
parameter modes (`mut` call-site marker, `take`); use-after-move checking for
the types that exist so far; `f64` arithmetic; `const`.

**Exit criteria:**
- Conformance: `expr.loop`, `expr.jump`, `items.fn`, `own.param`,
  `own.move` (basic), `types.float`, `items.const`.
- Programs: `fib` (bench), `factorial`, `fizzbuzz`, `count_primes` (trial
  division, bench), `collatz`, `gcd_lcm`, `ackermann` (bench).
- First performance baseline recorded for `fib` and `ackermann` vs C and
  Rust.

**Status: done** (stage0). 91 conformance tests including the seven
programs, all passing; also clean with the generated C under
AddressSanitizer and UndefinedBehaviorSanitizer. Baseline in
[`../evals/results/v0.03-baseline.md`](../evals/results/v0.03-baseline.md)
(`count_primes` added): parity with Rust built with overflow checks,
1.05× geomean vs release Rust. Notes:
- `f32` is implemented along with `f64`; float display matches Rust's `{}`.
- Use-after-move is checked for `take x` on `var` bindings, the only move
  of a copy type; moves of non-copy values arrive with them (v0.04).
- Exclusivity is checked within one call (`f(mut x, x)` is E0601); the
  general checker is still planned for v0.2 (D003).
- Unbounded recursion panics with `panic: stack overflow` (guard page plus
  an alternate signal stack, POSIX only for now).

## v0.04: structs

**Features:** structs, tuple structs, unit structs, `copy struct`, field
defaults, struct literals with shorthand and update syntax; `impl` blocks,
methods with `self`/`mut self`/`take self`, associated functions; tuples
and tuple destructuring; `static`; partial moves and definite
initialization.

**Exit criteria:**
- Conformance: `items.struct`, `items.impl`, `types.tuple`, `own.copy`,
  `own.move` (partial), `own.init`, `items.static`.
- Programs: `vectors` (2D/3D vector math), `bank_account`, `nbody` (bench,
  fixed 5 bodies as separate struct fields).

**Status: done** (stage0). 113 conformance tests including the ten
programs, all passing, also under AddressSanitizer and
UndefinedBehaviorSanitizer; the generated C is warning-free under strict
flags and cross-compiles for Linux (x86_64 glibc, aarch64 musl). Results in
[`../evals/results/v0.04.md`](../evals/results/v0.04.md): `nbody` is at
parity with C and 0.98× Rust; the suite geomean is 0.99× against Rust with
overflow checks. Notes:
- Moves are tracked per field path: a partial move leaves the other fields
  usable (E0506 for the whole), assigning the field makes the value whole
  again, and moving out of a borrowed parameter, `self` or a static is
  E0530.
- Exclusivity within one call now works on places, so disjoint fields can
  both be passed as `mut` (`interact(mut s.a, mut s.b)`), and a `mut self`
  receiver uses two-phase borrows (`c.add(c.n)` is accepted).
- Float methods `sqrt`, `abs`, `floor`, `ceil`, `round`, `trunc`, `min`,
  `max`, `is_nan` and `is_finite` were added for `nbody`; all are exact or
  correctly rounded, so results match on every target.
- The benchmark C twins are built with `-ffp-contract=off`, the same IEEE
  semantics as Andlang and Rust. Clang's default fusion computed different
  nbody results.
- Not in stage0 yet (E0200): generics on structs, trait impls, struct
  patterns (`const P { x, y } = p`), `static mut`, `scoped struct`.

## v0.05: enums and pattern matching

**Features:** enums with payloads, named payload fields, C-like enums with
tag types; `match` with all core pattern forms, guards, exhaustiveness and
unreachable-arm warnings; `is` tests; `const ... else`; prelude `Option`,
`Result` (as generic enums implemented specially until v0.07), `T?`, `?`
operator, `unwrap`/`expect`.

**Exit criteria:**
- Conformance: `items.enum`, `pat.*`, `expr.match`, `expr.is`, `stmt.bind`
  (else), `types.option`, `types.result`, `expr.try`, `err.panic`.
- Programs: `calculator` (tokenize + evaluate integer expressions from a
  hard-coded string), `traffic_light` (state machine), `safe_divide`.

**Status: done** (stage0). 146 conformance tests including the seventeen
programs, all passing, also under AddressSanitizer and
UndefinedBehaviorSanitizer; the generated C is warning-free under strict
flags and cross-compiles for Linux (x86_64 glibc, aarch64 musl). Results in
[`../evals/results/v0.05.md`](../evals/results/v0.05.md). Notes:
- Exhaustiveness and unreachable arms use Maranget's usefulness algorithm
  over variants, `bool`, integer ranges (split at the patterns' bounds)
  and strings. Missing cases are reported as patterns (`E.C(_, false)`,
  `200..`); guarded arms do not count toward coverage.
- Enums are tagged unions in C; the tag is the declared tag type for
  C-like enums. `Option` and `Result` are instances of built-in generic
  enums, one per payload type, until user generics arrive in v0.07.
- Pattern bindings borrow the matched place. Moving out of one is E0530,
  and `var` on a non-copy part is E0531; `match take x` moves. The
  unwrapping forms (`?`, `unwrap`, `expect`, `unwrap_or`) consume the whole
  value.
- The calculator needed to read a string's bytes before arrays and the
  v0.06 text API exist, so stage0 implements the core-library subset
  `s.len()`, `s.is_empty()`, `s.byte_at(i)`, and byte literals (`b'0'`).
- The conformance runner now rejects `// spec:` labels that the
  specification does not define, which found one stale label.
- Not in stage0 yet (E0200): `char` literals, patterns in `for`, variant
  constructors as function values, user generics, the other `Option` and
  `Result` methods (`map`, `ok_or`, ...).

## v0.06: memory and text

**Features:** fixed arrays and repeat literals; slice views and slicing;
`str` and `String` with the core methods; string interpolation with format
specs; raw and multi-line strings; `char`; `Box[T]`; `Drop` and complete drop
order with drop flags; `defer`; `ref`/`mut ref` bindings; borrowed returns
and the second-class rules ([own.ref.where]); `scoped struct`.

**Exit criteria:**
- Conformance: `types.array`, `types.slice`, `types.string`,
  `lex.literal.interp`, `std.fmt.spec`, `mem.box`, `own.drop`,
  `stmt.defer`, `stmt.ref`, `own.ref.where`, `own.ref.return`,
  `own.scoped`.
- Drop-order tests print from `Drop` implementations and compare exact
  output.
- Programs: `reverse_words`, `caesar_cipher`, `primes_sieve` (bench),
  `binary_trees` (bench, uses `Box`), `mandelbrot` (bench, writes PBM to
  stdout), `fannkuch_redux` (bench).

**Status: done** (stage0). 174 conformance tests including the 23
programs, all passing, also under AddressSanitizer and
UndefinedBehaviorSanitizer, and with debug builds checking that every
allocation is freed; the generated C is warning-free under strict flags and
cross-compiles for Linux (x86_64 glibc, aarch64 musl). Results in
[`../evals/results/v0.06.md`](../evals/results/v0.06.md). Notes:
- Destruction is compiled with drop functions per type, drop flags for
  locals and for the parts of locals that may be moved, and a stack of
  frames (block scopes with their `defer`s, statement temporaries, loops)
  that `return`, `break` and `continue` unwind. The drop-order test, the
  format-spec test and the string test are byte-identical to Rust twins.
- A new pass computes the origins of borrows (static data, parameters,
  locals, temporaries) and reports borrowed returns not derived from the
  parameters (E0613), borrows stored in bindings that outlive what they
  borrow (E0614, new in the error table), borrows stored through `mut`
  parameters (E0610), and non-static strings in `ref(static) str` fields
  (E0611).
- `to_upper`/`to_lower` use the full Unicode case mapping with the
  final-sigma rule, and the `char` predicates use tables that
  `tools/gen_unicode.py` generates from Python's `unicodedata`; the
  specification now states which properties they follow.
- `mut ref v = xs[a..b]` binds a mutable view. `mut` slice parameters are
  passed by value, since the view's length cannot change.
- `mandelbrot` writes plain PBM (`P1`, text), since stage0 has no byte
  output yet.
- Existing tests that stored `str` in ordinary structs and enums now
  declare them `scoped` (or use `ref(static) str`), as [own.ref.where]
  requires.
- Not in stage0 yet (E0200): `ref T` return types (borrowed returns of
  `str`, slices and scoped types work), `for ... in take`, iterators as
  values outside `for`, `==` on tuples, arrays, slices, `Option` and
  `Result`, explicit generic arguments, trait implementations other than
  `Drop`. E0612 needs `mut ref` returns and is untested.

## v0.07: generics, traits and collections

**Features:** generic functions, structs, enums and impls with bounds and
`where` clauses; traits with default methods and associated types; impls
with coherence and overlap checks; built-in `@derive`s; `List`, `Map`, `Set`
(written in Andlang in `std/`, using `unsafe` and `extern "C"` malloc for
storage); the iteration protocol and `for` over collections; non-escaping
closures; `Option`/`Result` become ordinary generic library enums.

**Exit criteria:**
- Conformance: `gen.*` (core), `trait.*` (core), `trait.derive`,
  `trait.iter`, `expr.closure` (non-escaping).
- Programs: `generic_sort` (quicksort and mergesort over `[T: Ord]`),
  `word_frequency` (Map), `graph_bfs` (arena + handles), `json_value`
  (enum tree, pretty printer), `spectral_norm` (bench), `k_nucleotide`
  (bench, Map heavy).

**Status: done** (stage0). 216 conformance tests including the 29
programs, all passing, also under AddressSanitizer and
UndefinedBehaviorSanitizer, and with debug builds checking that every
allocation is freed; the generated C is warning-free under strict flags and
cross-compiles for Linux (x86_64 glibc, aarch64 musl). Results in
[`../evals/results/v0.07.md`](../evals/results/v0.07.md). Notes:
- Generic code is checked once, against the bounds, and compiled to one
  instance per set of type arguments. Only functions reachable from `main`
  are emitted, so unused library code never reaches C.
- `List`, `Map`, `Set`, `Arena`/`Id`, the iteration traits, `Hasher` and
  the slice methods beyond the built-in ones are Andlang source in
  `stage0/std/`, compiled with every program. They allocate with
  `std.mem.alloc`/`realloc`/`free`, which use the same counted allocator
  as the rest of the runtime. The compiler knows `List`'s layout (for
  indexing, slicing and fast `for`), and calls a library type's `index`
  and `index_mut` methods for `m[k]` and `arena[id]`.
- To write the collections, part of v0.08's `unsafe` and FFI work was
  pulled forward: raw pointers, `unsafe` blocks and functions,
  `extern "C"` functions (foreign statics and C variadics are E0200), and
  `std.ptr` and `std.mem`. `@repr(C)`, `@export` and `@link` were left
  to v0.08.
- `Box.get` and `Box.get_mut` return borrows of the contents ([mem.box]).
  Stage0 requires a box place for these methods: bind an owned temporary
  to a local before calling `get`.
- `Option` and `Result` are declared in the prelude, and their
  comparisons are prelude impls that order as `@derive` would (`None`
  before `Some`, `Ok` before `Err`). Their variant predicates
  (`is_some`/`is_none`, `is_ok`/`is_err`), `unwrap_or`, and
  `Option.take_out` are also prelude methods, as are both `unwrap` methods.
  Both `expect` methods use the prelude for ordinary string messages;
  direct interpolated messages retain compiler lowering to preserve when
  their expressions run. `{o:?}` on these types is E0200.
- Tuples, arrays and slices compare element by element ([expr.op]),
  through library impls: tuples in `std/tuple_cmp.and`, which
  `tools/gen_prelude.py` generates for 2 to 12 elements, and slices in the
  prelude. Arrays compare as their slices, since there are no const
  generics. Comparing a tuple of more than 12 elements is E0200.
- Tuples have every standard trait as generated library impls
  (`std/tuple_clone_fmt_hash.and` as well), and slices `Debug` and `Hash`
  in the prelude. Arrays have no impls of their own: their comparison
  operators and `{a:?}` use their slices, also in generic code, but calling
  `clone`, `hash` or a comparison method on an array from generic code
  (including `List.sort` of arrays) is E0200.
- An associated type left open in a function's own bounds (`I: Iterator`,
  then `I.Item`) works; bounds on structs, enums and impls must fix
  their associated types (E0200).
- Stage0 checks direct argument overlap within a call ([own.excl]),
  including indexed borrows of the same collection, even when the
  arguments select different fields after the index. Stage0 also rejects
  moving, assigning to, or mutably borrowing a whole owner before the
  last read of a `const` view, tracking straight-line statements,
  blocks, `if` and `match` expressions (including guards), and
  short-circuit operators in supported positions, including binding
  initializers.
  For standalone `while`, `loop`, and direct `for` expressions it tracks
  fallthrough, `break`, and `continue` edges, plus condition exits for
  `while`, and exhaustion and source evaluation for `for`. Direct
  element iteration over local storage (including fields, fixed-array
  projections, and owned box contents), element iteration through a
  local reference or an explicit alias of inline local storage, and string
  iteration keep the source borrowed on paths that reach another step,
  including the separator held by `split`.
  Where there are no explicit early exits, liveness follows `defer`
  cleanup in reverse registration order after the block tail. A final
  direct `return`, `break`, or `continue` also checks registered defers
  across unconditional trailing blocks after evaluating the operand.
  An `if` checks cleanup separately on each arm when its arms have
  supported final jumps or fall through with a trackable result in tail
  position. A standalone `if` can also precede a suffix with no further
  early exits and a trackable tail result. A jump skips the suffix’s
  result and defer registrations. Multiple standalone `if` statements
  can each have a supported jump and a fallthrough arm; each jump
  sees only the defers registered before that statement. The path that
  falls through the conditionals can end in a direct jump (including
  through unconditional trailing blocks) or in an `if` whose two arms
  take supported jumps. An arm can itself end in a nested `if` whose
  branches both take supported jumps, including through unconditional
  trailing blocks. Nested conditionals can also mix supported jumps
  with fallthrough without a scoped result through those blocks and
  at multiple levels, including among successive standalone exits. A
  nested standalone `if` may precede a suffix with no further early
  exits. Only fallthrough registers its defers. A trackable borrowed
  suffix result is also supported when the containing arm supplies the
  enclosing block’s result, including through trailing blocks that
  forward the result. A nested arm can also contain successive
  supported conditionals before an ordinary or trackable borrowed tail
  result. Each jump unwinds only the defers registered before it,
  including those in enclosing scopes. Such a sequence can also end
  in a direct jump or a conditional whose branches both jump. A tail
  `if` with trackable borrowed results is also checked per arm after
  earlier supported conditional exits, including inside a nested arm that
  forwards its result to the enclosing block. A chain of trailing blocks
  can forward a trackable borrowed result through cleanup, including
  a borrowed `if` result, with or without supported early conditional
  exits. An arm of a tail `if` can also forward a borrowed result
  through trailing blocks and the enclosing cleanup. A direct jump can
  also carry a trackable borrowed result formed inside a block operand
  even after earlier supported conditional jumps. Supported early exits
  inside the operand run the defers registered on that path without
  inheriting the final jump’s result borrow. These exits are also checked
  when the block operand produces a non-scoped result. An `if` operand
  with a borrowed result or supported early exits is checked separately
  on each arm, including an implicit `else`. This includes arms that
  end in another borrowed `if` result. A block operand can also forward
  a borrowed `if` result through cleanup. Unguarded `match` jump operands
  with trackable borrowed results are checked separately on each arm. For
  scalar scrutinees and non-scoped copy values in temporaries, immutable
  owned locals, `take` parameters, or immutable statics, guards preserve
  borrows needed by later arms when they fail. This includes fields and
  fixed-array elements of those places. Supported jumps in guard blocks
  and `if` guards check the defers they unwind rather than the match
  continuation. An `if` branch that completes normally continues
  the match without running enclosing cleanup. Guards that always jump
  skip their arm bodies. Supported jumps within a `match` arm run their
  own cleanup, even for scalar operands.
  These transfers cover non-scoped results, stable references and views,
  and direct borrows and views traceable to a local owner. They also
  cover stable aggregate locals and aggregate literals whose members
  can be tracked individually. Other scoped results and jump paths are
  not yet tracked.
  Full live-borrow checking remains planned for v0.2 ([own.staging]).
- The default `Hasher` is a fixed 64-bit FNV-1a, not the per-process
  randomized hash that [std.modules] describes. Iteration order does not
  depend on it ([std.determinism]).
- `Arena` never removes values, so its handles' generation is always 0,
  and a handle that is out of range panics. `m[k] = v` on a `Map` is
  E0503 (use `get_mut` or `insert`).
- Patterns match through borrows, also nested ones (`Some(.Num(n))`
  against a `ref Json?`; added after the v0.07 release, stage0's
  `Pat::Deref`).
- `enumerate()` gives a value only for list and slice iterators; on
  other iterators it works only as the iterable of a `for`. Tuples do not
  implement `Hash`.
- A panic inside library code reports the location of the user call
  that reached the library.
  With `ANDLANG_BACKTRACE=1`, explicit library panics and implicit checks
  with source locations also show the library file, line and column.
  This is a single source frame, not a full backtrace.

## v0.08: real programs

**Features:** modules and imports, `pub`/`pkg` visibility, packages with
`andlang.toml` and path dependencies; `extern "C"` blocks, raw pointers,
`unsafe`, `@repr(C)`, `@export`, `@link`; `@cfg`; `std.fs`, `std.env`,
`std.path`, `std.process.Command`, `std.io` stdin/stdout. **Contracts**
(D017 tier 1): `requires`, `ensures` (`result`, `old`), struct/enum
`invariant`, `pure fn` with purity checking, `requires(safety)` on
`unsafe fn`, `assert`/`debug_assert`, run-time checking with
`--contracts=all|safety|none`.

**Exit criteria:**
- ✓ Conformance: `mod.*`, `pkg.manifest` (core), `items.vis`, `unsafe.*`,
  `ffi.extern`, `ffi.fnptr`, `ffi.cstr`, `abi.layout` (`@repr(C)`),
  `ct.cfg`, `contract.*` (core).
- ✓ Programs: `wc` (reads files from argv), `grep_lite`, `brainfuck`
  (interpreter; bench), `json_parse` (parse a file into the v0.07 value
  tree; bench), `call_c` (calls libm and qsort with a callback), a
  three-module package with a path dependency (`multi_module`).
- ✓ Interop smoke test: export a function with `@export`, call it from a C
  program (`stage0/tests/package/ffi.rs`).
- ✓ Contracts: `binary_search` and `bank_account` gain contracts; compile-fail
  tests for E1101–E1106; a test that a violated precondition and a violated
  postcondition each panic with the right message; std's `unsafe fn`s all
  carry `requires(safety)` or `@safety_doc_only`. (`tests/*/contract/`. E1102
  applies only to `std`, which has no `pub unsafe fn`, so it is covered by
  its user-code form W1102.)

**Status: done** (stage0). 1,333 conformance tests including the 36
maturity programs, all passing, also under AddressSanitizer and
UndefinedBehaviorSanitizer, and with debug builds checking that every
allocation is freed; the generated C compiles cleanly under strict warning
flags apart from unused-code warnings, and cross-compiles for Linux (x86_64
glibc, aarch64 musl). Results in
[`../evals/results/v0.08.md`](../evals/results/v0.08.md).

**Stage0 status:** `andlang run <package-dir>` reads `andlang.toml` and
executes `src/main.and`. It supports whole-module imports and selective
imports of Andlang functions from the same package and direct path
dependencies. For example, `import self.helpers` binds `helpers` for direct
calls such as `helpers.answer()` or function values such as
`const callback: fn() -> i32 = helpers.answer`, which can be called with
`callback()`. `import helper.math as h` binds `h` to `src/math.and` in the
dependency declared as `helper`; `import helper` binds `helper` to that
dependency's `src/lib.and`. Imports are file-local, can be shadowed by locals,
and are not re-exported. Whether called
directly or through a value, each function uses its declaring file's bindings.
`pub` functions are accessible across packages, `pkg` functions only within
their package, and private functions only within their declaring file.

Any module can declare structs and enums, generic or not, and selective
imports bind them (`import helper.{Point as P, Shape}`) for use in types,
literals, patterns and variant paths. Same-named types in different modules
stay distinct. Struct fields have their own visibility: outside the declaring
module, reading, assigning, initializing or matching a field requires
`pub` (or `pkg` within the package). A literal cannot fill an inaccessible
field implicitly through a default or `..base`. Impl blocks may appear in any
module. Inherent methods and associated functions have their own visibility,
checked at each call; methods of a trait impl are as visible as the trait.

Only source modules reachable from the executable entry through imports are
compiled. This slice does not build standalone libraries or emit package
interfaces. In package mode, `import std.path` provides lexical `join`,
`extension`, `file_stem`, and `parent`; `import std.fs` provides
`read_to_string`, and `import std.io.{Error}` provides its error type, with
`code()` and `Display`. `import std.env` provides `args` and `get` (D021).
`c"..."` has type `CStr` (static bytes and a NUL; `as_ptr`, `len`,
`is_empty`, `to_string` with a UTF-8 check, and `unsafe CStr.from_ptr` with
`requires(safety) !p.is_null()`), and `CString.new(text)` owns a copy
(`None` if `text` contains NUL; `as_ptr`, `len`, `as_c_str`). Stage0 puts
both in the prelude rather than `std.ffi`, and a `c"..."` is not a constant
expression.

`std.io` has `stdin()` (`read_line` keeps the `\n` and reads 0 bytes at the
end; `read_to_string`), `stdout()` (`write_str`, `flush`) and `stderr()`.
They share buffers with `print`/`eprint`, so output stays in order; input
that is not UTF-8 is an `EILSEQ` error. `std.process` has `exit` and
`Command` (`new`, `arg`, `status`, `output` with captured stdout and stderr
as `String`s, `ExitStatus` with `success`/`code`). Commands are found on
`PATH` (POSIX `posix_spawnp`; no Windows support in stage0), and there is no
`env`, `current_dir`, stdin piping or `spawn`/`wait` yet.

`@cfg(predicate)` on top-level items (functions, constants, types, impl
and `extern` blocks) keeps an item only when the predicate holds; excluded
items are removed after parsing, before imports are resolved, so
alternatives may share a name. Predicates: `target_os`, `target_arch`,
`target_family` (stage0 compiles for the host), `debug_assertions` (not
with `--release`), `test` (false until `andlang test`), and `all`, `any`,
`not`. Stage0 does not yet accept `@cfg` on fields, variants, statements or
methods inside an impl block.

Contracts: `requires`, `requires(safety)` and `ensures` clauses on
functions with a body are type-checked as `bool` expressions and checked at
run time. `result` and `old(expr)` work in `ensures` (E1105 elsewhere), and
`requires(safety)` needs an `unsafe fn` (E1103). Every normal return, including
`return` and `?`, reaches the postconditions after the function's defers.
A failed `requires` reports the caller's call site; a failed `ensures`
reports the clause. `--contracts=all|safety|none` picks the checks when the
final program is compiled; debug builds check all and `--release` only
safety clauses. Stage0 limits: `old` of integers, floats and `bool` only;
no contracts on functions without a body; a contract whose evaluation
panics reports that panic rather than a contract failure. `pure fn` and
contract clauses are free of effects (E1101): no output, no calls to
functions that are not `pure` or through function values, no `mut`/`take`
parameters, no `unsafe`. The standard library's query methods (`len`,
`is_empty`, `get`, `first`, `last`, `contains`, `contains_key`, `is_some`,
`is_none`, `is_ok`, `is_err`) are `pure`; its `pure` bodies are trusted.
Trait methods may declare contracts; each impl inherits them (checked on
direct calls and through generic bounds), may add `ensures`, and may not add
`requires` (E1104). Stage0 compares clauses by their text and needs an impl
to keep the trait's parameter names. A struct `invariant` may name the
struct's fields, `self` and `pure` functions (E1106); a `pub` or `pkg`
method checks it on `self` on entry, on `mut self` on exit, and on a
returned struct (constructors), while private helpers may break it
temporarily (stage0: non-generic structs; no enum invariants). A
`pub unsafe fn` without `requires(safety)` or `@safety_doc_only("reason")`
is W1102, and E1102 in `std` (which has no `pub unsafe fn` yet). Not yet:
`@assume_contracts`, loop `invariant`/`decreases`, `assert`/`debug_assert`
as contract statements ([contract.loop] is [full]).
C interop: `@link("name")` on an `extern "C"` block links the library
(`-lname`). A function defined as `extern "C" fn f(...) { ... }` uses the C
ABI; naming it gives an `extern "C" fn(...)` pointer, which C code can call
back (for example as a `qsort` comparator) and Andlang can call directly.
`@export("symbol")` gives such a function C linkage under that symbol.
`@repr(C)` structs have C layout and are FFI-safe when all their fields
are. Closures and ordinary functions are not C function pointers. Nullable
pointers (`extern "C" fn(...)?`), `@repr(C)` enums and `@repr(transparent)`
are not yet supported.
Other standard modules are not yet bundled. A standalone file
(`andlang run file.and`) can import these standard modules too, but no
modules of its own. The
prelude and existing intrinsic paths remain available. Unsupported: direct dependency
paths in expressions without an import, unused-import warnings, and types
qualified by a module alias (`h.Point`). Module aliases are not values and
only qualify functions declared in the imported module. Generic functions can
be called but cannot be used as function values, even with explicit type
arguments. Any module can declare constants, and selective imports bind them.
Statics and traits cannot be declared outside the entry module or imported,
and foreign functions are callable only in their declaring module; `@derive`
is limited to the entry module.

## v0.09: ready to self-host

**Features:** complete diagnostics (all core-profile error codes, secondary
spans, fix suggestions where defined), `--format=json`, `andlang explain`;
`andlang test` with `@test` and `@test(should_panic)`; `@unchecked`;
`@inline`; any remaining core-profile items in
[`../spec/core/README.md`](../spec/core/README.md).

**Exit criteria:**
- Every core-profile rule label has at least one passing conformance test,
  and every core error code has a compile-fail test.
- Programs: `lox_interpreter` (tree-walking interpreter for the Lox language
  from *Crafting Interpreters*, passing the Lox test suite's core sections),
  `andlang_lexer` (the Andlang lexer written in Andlang, producing
  token-for-token identical output to stage0's lexer on every file in
  `tests/` and `std/`).
- Stage0 compiles the full test suite in under 10 seconds on CI.
- LLM eval baseline recorded ([`../evals/llm.md`](../evals/llm.md)).

**Stage0 status:** `type Name[T] = Type` aliases are transparent: they can
name struct literals, struct patterns and associated calls (`Alias.new()`),
are imported like other items, and resolve where they are declared. Their
parameters cannot have bounds, and enum variants cannot be named through an
alias (`Alias.Variant`). A cycle of aliases is E0411. A `pub` or `pkg`
signature that mentions a less visible type is E0302, and using a place
while a live `mut ref` binding borrows it is E0602.

`@unchecked` on a function, a method or a block (`@unchecked { ... }`)
makes integer `+ - *`, negation and shifts wrap, with shift counts masked;
division, remainder and indexing are still checked, and so are the
function's contracts. `@inline`, `@inline(never)` and `@cold` on
functions and methods become C `inline`, `noinline` and `cold, noinline`
hints. Stage0 compiles whole programs, so `@inline` has no interface
effect. These four are the only attributes stage0 accepts on methods.

`andlang test FILE [-- FILTER]` compiles with `cfg(test)`, replaces the
entry module's `main` with a generated harness, and runs each `@test`
function of the entry module in its own process (`@test(should_panic)`
passes on a panic, a test returning `Result[(), E]` fails on `Err`).
`@test` functions are removed from other builds, and stage0 reports tests
outside the entry module (E0200) instead of running them. A malformed test
signature is E0921.

`andlang lex FILE` prints the token stream and lexical errors in a stable
text form (`stage0/src/lexer/dump.rs`). The `andlang_lexer` maturity program
reimplements the lexer in Andlang, and `stage0/tests/andlang_lexer.rs`
checks that its output is identical on every UTF-8 source in `tests/` and
`std/`.

`lox_interpreter` is jlox from *Crafting Interpreters* in Andlang. With the
book's test suite vendored (MIT, `tests/maturity/lox_interpreter/lox`),
`stage0/tests/lox.rs` applies the book's own jlox rules: 239 tests run, and
all pass. Lox numbers are parsed with C's `atof`, since stage0's library has
no float parsing.

`andlang explain CODE` prints the code's index entry and the specification
section of the rule it enforces; a unit test checks that every code in
`docs/spec/errors.md` has one.

`stage0/tests/compile_speed.rs` (run by CI with `--release`) compiles all
1,367 fixtures without the C compiler, in parallel, and requires under 10
seconds: 1.3 s on a 12-core M2 Max.

The LLM criterion holds. The MultiPL-E translator and the Rust arm are in
[`tools/llm_eval/`](../../tools/llm_eval/build_prompts.py), and the
baseline is recorded for the project's local open-weight model (the
project does not use hosted frontier models): on HumanEval, Andlang
73.8% zero-shot and 93.7% with compiler feedback, Rust 91.6% and 94.8%
([`../evals/results/v0.1.md`](../evals/results/v0.1.md#llm-eval)). The
repair pilot ([`../evals/results/repair-pilot-llama31-8b.md`](../evals/results/repair-pilot-llama31-8b.md))
was the earlier tooling smoke test.

Diagnostics carry secondary spans (`related` in JSON, `note:` lines) for
moves, unassigned locals, duplicate items and borrow conflicts, and the one
fix the core spec defines (E0108, `let`), which `andlang check --fix`
applies.

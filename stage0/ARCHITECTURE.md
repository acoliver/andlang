# stage0 architecture

stage0 is the bootstrap compiler: Rust, std only, emitting one C11
translation unit. It is thrown away once the self-hosted compiler builds
itself (v0.1, decision D001), but the self-hosted compiler will be modelled
on it, so stage0 is held to the same standard. Every phase has one job and
an explicit input and output. Semantics come from the specification, never
from special cases on names. The long-term pipeline is in
[`../docs/design/architecture.md`](../docs/design/architecture.md).

## Pipeline

```
source text
  │ lexer          tokens, each with `nl_before` for [lex.semi]
  ▼
  │ parser         AST (ast.rs), shaped after the grammar; no name resolution
  ▼
  │ resolve        bind selective package imports to original declarations
  │ derive         `@derive` → Andlang source text → lexer → parser
  ▼                (derived code obeys exactly the rules handwritten code does)
per-module ASTs and bindings + derived code + standard library (std/*.and)
  │ check          names, types, generics, traits → typed IR (ir/)
  ▼
typed IR           every expression has a resolved type and a source location;
  │                surface sugar (`for`, methods, closures, `?`) is lowered
  │ flow           definite initialization and moves; annotates drop flags
  │ borrow         origins of borrows; returns and stored borrows
  │ exhaust        match exhaustiveness (called by check, on IR patterns)
  ▼
  │ emit_c         C11 text plus the inlined runtime (runtime/andlang_rt.h)
  ▼
cc → executable    (driver.rs runs the phases, the C compiler and the cache)
```

The CLI's `check` stops before `emit_c`; `check --syntax-only` stops after
parsing the user's source. The library's `driver::compile` still emits C
unless called with `syntax_only`. `driver::compile_package` takes an
explicitly loaded `ModuleGraph` and returns checked IR for the executable,
with C emission optional. In directory mode, the CLI loads the manifest
DAG first; each module edge resolves `self` or a direct dependency alias in
its importing package. The loader keys modules by canonical package identity
and dotted module name. The resolver binds those edges to original AST
items. Both direct calls and function values keep the target's function ID
through C emission, regardless of the spelling of the import.

Module ASTs retain file-local offsets. Source IDs resolve primary and related
spans independently. Dependency diagnostics name the physical source file;
runtime locations use a relocatable package-qualified label with the original
`src/...` suffix, so generated C does not embed the checkout path. Individual
source-file arguments do not discover packages.
See the
[timing baseline](../docs/evals/compile-speed.md#stage0-timing-baseline).

## Rules

1. **One direction.** A phase reads only its input representation and
   the shared, read-only tables of earlier phases: AST → IR → C. No phase
   reaches back into the source text or into an earlier phase's internals.
   The emitter never sees the AST; the checker never formats C.
2. **The IR is the contract.** After `check`, everything later passes need
   is explicit in `ir::Program`: types, layouts, which call is which,
   which local is a hidden temporary, which value is moved. If a later pass
   needs to know something, `check` records it in the IR. A later pass
   does not work it out again from names.
3. **No meaning in names.** The compiler must not give an item special
   behaviour because of its spelling (`"Id"`, `"index_mut"`, `"(recv)"`,
   `"mem_take_out"`). A library item the compiler relies on is marked in
   the library source with an attribute (`@lang("...")`). Compiler-made
   locals carry a kind (`LocalKind::Hidden`), not a
   magic name. The standard library is ordinary Andlang. The checker
   applies the same rules to it as to user code, except for an explicit,
   documented list of capabilities (private items, phantom parameters).
4. **Spec first.** Behaviour follows `docs/spec`. Spec section labels
   (`[own.ref]`) in doc comments tie the code to the rule it implements. A
   stage0-only limitation is an E0200 diagnostic and a line in the ladder's
   status, not a silent divergence.
5. **Small units.** Clippy enforces a function length limit of 80 lines,
   cognitive complexity 25 and nesting depth 5 (`clippy.toml`).
   `tests/size_limits.rs` enforces 1,000 lines per file, and 60 lines per
   function in `std/*.and`. There are no exemptions: no `#[allow]` of
   the size lints and no oversized files, and the test keeps it so.
6. **Verified by references.** Behaviour is pinned by the conformance
   suite (`tests/`), whose expected outputs come from independent programs
   (Rust, C, Python), never from stage0's own output. Every change keeps
   the suite passing, also under ASan/UBSan and the debug allocation
   check.

## Modules and their boundaries

| Module | Input → output | Owns |
|---|---|---|
| `source`, `diag` | — | spans, diagnostics, error codes |
| `lexer/` | text → tokens | [lex.*] |
| `parser/`, `ast` | tokens → AST | [gram.*] |
| `package`, `resolve` | package sources → AST graph → import bindings | [mod.file], [mod.import], [mod.resolve] |
| `derive` | AST → Andlang text | [trait.derive] |
| `check/` | AST → `ir::Program` | names, types, inference, generics, traits, lowering |
| `consteval` | const AST → values | [ct.const] |
| `exhaust` | IR patterns → reports | [pat.exhaustive] |
| `flow/` | IR → IR (annotated) | [own.init], [own.move] |
| `borrow` | IR → reports | [own.ref.where], [own.ref.return] |
| `emit_c/` | IR → C text | layouts, drop glue, the C ABI |
| `driver`, `main` | files, flags → executables | the phase order, the build cache |

## Ownership CFG pilot

Supported jump operands with structured result plans lower to an acyclic
graph for backward borrow liveness. This includes match arm selection,
guards, nested conditionals, borrowed sequences, and forwarded results.
Blocks with supported exits through `if`, `match`, or nested block
statements also use the graph when an early exit can bypass later defer
registrations. The same planner handles reference-binding statements when
it can lower each exiting index. Indices are evaluated left to right, and
the reference is bound only after all indices complete normally. An exit
skips the remaining indices, the binding, and any later registrations.
Each jump uses the scopes and registrations active at its
source; normal completion of a discarded statement runs only its local
defers and keeps enclosing defers pending. Straight-line result evaluation
and cleanup still use the direct transfer without building a graph.

Successors are emitted before their predecessors, so one backward dataflow
pass suffices. At each join, the analysis unions the successor live sets.
A carried result is used beyond the cleanup nodes; a fresh borrow stops
being live when the analysis crosses its capture. Return and loop-exit
nodes seed their own continuation facts. Guaranteed entry reads can
provide a diagnostic witness to the preceding prefix; reads confined to a
branch do not become witnesses outside that branch. Individual expression
and block nodes still use the existing transfers. This does not change move
checking, loop fixed points, or C emission.

## Known debt (to be removed, tracked here)

The checker is where the structure has slipped. These items are the
cleanup plan, in order. Each one lands as its own commit, with the suite
unchanged.

1. **The checker is split by file but not by phase.** `check/` is now
   25 files, each under 1,000 lines:
   - `program`, `globals`, `gen` and `impls` hold the program-wide tables;
   - `infer` holds `FnChecker`'s state and unification;
   - `stmt`, `expr`, `ops`, `data`, `call`, `args`, `enums`, `pat`, `matching`,
     `option`, `index`, `for_loop`, `builtins`, `bounds`, `paths`,
     `closure` and `unsafe_` hold per-construct checking;
   - `finish` zonks and builds the IR;
   - `mod.rs` holds the shared types.

   At the program level the phases are explicit: `check::check` in
   `program.rs` reads as the list of them (collect items, resolve types
   and their rules, impls, signatures, `main`, constants, function
   bodies, lowering into `ir::Program`). Within a function, name
   resolution, inference and lowering still happen in one walk.
   Separating them into passes is the remaining work.
2. **Name-based special cases.** Already removed:
   - hidden temporaries carry a `hidden` flag, not a magic name;
   - `Id[T]` is copy because its fields are (a null `*mut T` marker uses
     `T`, as [gen.decl] requires), not because of its name, and std
     structs get no E0701 exemption.

   - library items the compiler relies on are marked `@lang("...")`
     ([attr.lang]) and found through `check/lang.rs`: the comparison,
     formatting, `Clone`/`Default`/`Hash` and iteration traits, `List`,
     `FmtError` and the function behind `std.mem.take_out`.

   - `m[k]` on a library type calls the private lang traits `Index` and
     `IndexMut` (`Map`, `Arena` implement them), and `impl Drop` names
     the prelude's lang trait `Drop`; a user trait called `Drop`
     shadows it like any prelude name.

   No compiler decision is keyed on a library item's spelling any more.
   `@derive` still reads trait names, since a derive list is written in
   names.
3. **`Option` and `Result` methods are built in.** The two enums are now
   declared in the prelude (`@lang("option")`, `@lang("result")`). The
   type names, variant names and order come from those declarations,
   and a user item may shadow them like any prelude name. Their
   instances still have their own table (`ir::Generic::Option`/`Result`),
   because `T?` and `?` refer to them. The methods `unwrap`, `expect`,
   `unwrap_or`, `is_some`/`is_none`/`is_ok`/`is_err` and `take_out` are
   still checked in `check/option.rs`. They panic at the caller's
   location ([err.panic]), and a library function cannot do that until
   the language has a way to pass the caller's location, which needs a
   spec decision.
4. **The law of exclusivity** ([own.excl]) is not checked: mutating a
   collection while a borrow into it is live is accepted. It is planned
   for v0.2 in the ladder. Returned borrows ([own.ref.return]) are
   checked, including borrows into a collection's buffer.
5. **Locations in generated derive bodies** are remapped to the attribute
   for diagnostics; the runtime does not yet remap their panic locations.
6. **Instances are re-checked** against concrete types rather than
   substituted. This is simple and gives good diagnostics, but it ties
   the checker to the emitter's needs. It will be revisited when the
   checker is split.

# Tooling and LLM-first workflow (long-term)

Most Andlang code is expected to be written by LLM agents and reviewed by
humans. The compiler's diagnostics and tools are the agent's interface, so
they are designed as carefully as the language.

## The `andlang` command

| Command | Purpose | Milestone |
|---|---|---|
| `andlang run FILE` | Compile and run | v0.01 |
| `andlang build` | Build the package | v0.01 (single file), v0.08 (packages) |
| `andlang check` | Type-check without code generation | v0.02 |
| `andlang test` | Run `@test` functions | v0.09 |
| `andlang lex FILE` | Print the tokens and lexical errors, one per line (for comparing lexers) | v0.09 |
| `andlang parse FILE` | Print the syntax tree (one node per line, with byte spans) and syntax errors (for comparing parsers) | v0.1 |
| `andlang ir FILE` | Print the typed IR the checker produces, before ownership analysis (for comparing checkers) | v0.1 |
| `andlang types FILE` | Print the struct and enum tables as the checker resolves them, before impls and signatures (the first slice of the checker comparison) | v0.1 |
| `andlang decls FILE` | Print the IR of the declarations only: type tables and function signatures, without bodies (the second slice of the checker comparison) | v0.1 |
| `andlang fmt [--check] FILE...` | Apply the canonical style or report which files would change | v0.2 |
| `andlang fmt --to-angle` | Preview [v0.2 generics](angle-package-preview.md) on files or package sources | v0.2 |
| `andlang interp FILE` | Execute Core, run contracts and [observe calls](observed-calls.md) | v0.2 |
| `andlang test --interp FILE` | Run tests with the interpreter | v0.2 |
| `andlang facts FILE` | Report [declarations and types](#checked-program-facts) | v0.2 |
| `andlang verify` | [Planned static verification](../roadmap/formal-plan.md) of user programs | v0.5 safety preview, v0.7 stable subset |
| `andlang emit-c --units FILE -o DIR` | Write the C as `build` compiles it, and how it compiles and links it, for another build driver. `DIR` holds `version` (`1`), `common.h`, the units listed in link order in `units`, `cflags` (the C compiler arguments for this profile and contract level, before `-c UNIT -o OBJECT`), `ldflags` (the arguments after the objects: `-l` for each `@link` library, then `-lm`) and `libraries`, one entry per line. A program built as one unit has an empty `common.h` and one unit, which is the C `emit-c` prints. `DIR` must not exist or must be empty; it is written as a new directory and renamed into place. With `--test` the units are the program `andlang test` builds, which lists its `@test` functions when run without arguments and runs one when given its name. In the self-hosted compiler only ([#29](https://github.com/acoliver/andlang/issues/29)) | v0.2 |
| `andlang doc` | Generate docs from `///` comments | after v0.1 |
| `andlang explain E0412` | Long-form explanation of an error code in stage0 | v0.09 |
| `andlang explain --costs FILE` | Show allocations, refcount operations, copies and dynamic dispatch per function | after v0.1 |
| `andlang mcp` | Proposed MCP server for compiler commands and documentation | after the v0.2 gates |

The compiler supplies [editor data](#editor-support). An LSP server
can consume it separately.

## Diagnostics

- Every diagnostic has a stable code (`E0412`), a primary span, optional
  secondary spans, and optional fixes.
- `--format=json` emits one JSON object per diagnostic. See the
  [stage0 schema](#stage0-check-and-json-diagnostics) for the implemented subset.
- Fixes are marked `machine-applicable` only when applying them is
  guaranteed to compile and preserve meaning. `andlang check --fix` applies
  them.
- Error code ranges:

| Range | Area |
|---|---|
| E00xx | Driver, I/O, manifest |
| E01xx | Lexical |
| E02xx | Syntax |
| E03xx | Name resolution, modules, visibility |
| E04xx | Types and inference |
| E05xx | Moves, copies, initialization |
| E06xx | Borrows, exclusivity, scoped types |
| E07xx | Generics and traits |
| E08xx | Patterns and exhaustiveness |
| E09xx | `unsafe`, FFI, attributes |
| E10xx | `comptime` |
| W0xxx | Warnings |

### Stage0 check and JSON diagnostics

`andlang explain CODE` prints the code's entry in
[`../spec/errors.md`](../spec/errors.md) and the section of the full
specification for each rule it cites (the chapter introduction for a
chapter-wide label such as `[attr]`), so explanations always match the
specification. It exits 2 for a code that is not in the index.

`andlang test FILE [-- FILTER]` prints `running N tests`, one
`test NAME ... ok` or `... FAILED` line per selected test, the output of
each failed test, and `test result: ok. P passed; F failed; S filtered out`.
It exits 0 if every selected test passed and 1 otherwise. On a library
package ([pkg.manifest]) it runs the tests of `src/lib.and`. The tests are
those of the package named: its dependencies are compiled as `build`
compiles them, without their `@test` functions and `@cfg(test)` items
([items.test]). A `FILTER` that
matches no test is an error (D029): it prints ``error: no test matches
`FILTER` `` on stderr and nothing on stdout, and exits 1, so a misspelled
name cannot pass by running nothing. With no filter, a program with no
tests prints `running 0 tests` and exits 0.

The self-hosted compiler also accepts `andlang test --interp FILE [-- FILTER]`.
It runs the same generated harness with the interpreter, in a separate
process per selected test, without invoking a C compiler. `--release`
and `--contracts` apply to the test program. An unsupported operation
stops the run with status 3 and names the test and the refusal, rather
than counting it as a test failure or an expected panic.

The self-hosted `test` command also accepts `--test-format=json` or
`--test-format=junit` with either runner. The existing `--format=json`
alias for `--error-format=json` continues to select diagnostics on stderr.
With no report option the transcript is unchanged.

- JSON emits one object per line with `version` 1. A `test` record has
  `name` and boolean `passed`. Failures include `reason`, `stdout` and
  `stderr`. The final `summary` record has integer `passed`, `failed` and
  `filtered_out`. The discriminator is `type`.
- JUnit emits one XML `testsuite` with counts for selected cases only.
  Each failing `testcase` includes a `failure` with its reason and captured
  output. XML 1.0 forbidden characters become U+FFFD.

A machine report is written to stdout only after all selected tests
finish. A failed test still produces a report and exit 1. A filter miss
or interpreter refusal has no machine report and keeps its usual status.
Run `./andlang3 run tools/test_reports/check.and -- ./andlang3` to exercise
both runners. Inspired by [Albite's test reporting](https://github.com/albite-lang/albite/blob/01d1024/CHANGELOG.md)
from Spinning Cat Studios.

The self-hosted `andlang interp --model=libc.abs.i32 FILE` assumes that
eligible direct calls resolve to ISO C `abs` with a 32-bit `int`.
`andlang core --model=libc.abs.i32 FILE` shows the named operation.
This [conditional model](executable-core.md) does not invoke the host
symbol. Omit the option to retain the default named refusal. Unknown or
duplicate models, other commands, `--test` and observation options are
usage errors (status 2) when selecting a model.

`andlang check FILE` runs the same front end as `emit-c`, including flow
and borrow checks, but does not emit C, invoke `CC`, or touch the build cache.
A library package ([pkg.manifest]) is checked from `src/lib.and` and needs
no `main`; `check` and `test` are the commands that take one.
`--syntax-only` stops after lexing and parsing the user file, or every
module of a package; only `check` takes it. `check` writes
nothing to stdout; it exits 0 on success (including warnings), 1 on a
compiler or I/O error, and 2 for invalid CLI usage.

`--format=json` (also `--error-format=json`) writes UTF-8 JSON Lines to
stderr: one object per compiler diagnostic, in report order, and no output
if there are no diagnostics. Version 1 fields:

| Field | Meaning |
|---|---|
| `version` | Integer schema version, currently `1` |
| `severity`, `code` | `error` or `warning`, and the diagnostic code |
| `message`, `help` | Message text and optional advisory text (`null` when absent); help is not an edit |
| `path` | Display path, not canonicalized; library diagnostics use their `std/…` path |
| `span` | `start` and `end` are zero-based UTF-8 byte offsets in a half-open range (after any stripped BOM); `line` and `column` locate its start, one-based with Unicode scalar columns. For invalid UTF-8 the range points to the first invalid byte. Driver errors with no source location use `null`. |

The self-hosted compiler accepts the same two options. On the 922
programs in `tests/compile_fail` and `tests/check` that apply to both
compilers, the exit statuses and all 1,909 JSON diagnostic lines match
stage0 byte for byte, including `help`, `borrow`, `related` and `fixes`.
`stage0/tests/module_parity.rs` compares the complete output and pins
both counts. It also checks a missing file (a driver error with a null
span) and a successful check with no diagnostics.

The fixture comparison does not cover every diagnostic. Nine of
stage0's advice texts are not in the self-hosted compiler. Seven belong to diagnostics it does not report yet; probes of
five of them (an unknown method of `str` or of a float, a float method
on an untyped literal, `*` of a value that is not a pointer, a pointer
converted with `as` to a number) stop with "not yet ported", status 3.
Two belong to rules v0.2 replaced: a loop body or an `if` block that
ends in a value is accepted since D024.

Live-borrow conflicts can add a `borrow` object. It contains the spec
`rule` (`own.excl`), `operation` (`move`, `assign`, or `mutable_argument`),
`owner` name, a display label `live_borrow`, and `binding` (the selected
local's name, or `null` for an implicit borrow such as an outgoing result).
When source locations are available, `owner_decl` and `binding_decl`
identify the declaration of each name. Each has its own `path`, `start`,
`end`, `line`, and `column`, with the same conventions as the primary
location. An implicit borrow does not have a `binding_decl`. A directly
captured outgoing result, argument, interpolation part, or aggregate
member can report `creation`, the location of its capture expression
(the initial slice in a chain of slices). For a captured argument,
interpolation part, or aggregate member, `later_use` points to the
call, formatting operation, or aggregate constructor that needs the
borrow after evaluating the other inputs. The location is omitted if an
input could jump or loop before reaching the operation. It does not
identify a last use inside a callee or a subsequent read of the
assembled aggregate. For a directly captured temporary slice, `creation`
marks the source capture and `later_use` marks the operation that still
needs the backing storage after evaluating an index, bound, or other
operand. The consumer span is omitted if evaluation could jump or loop
before reaching it. Both spans can point to the same expression when a
string slice captures its buffer before evaluating its own bounds.
For iterator-source conflicts, including split preparation,
`later_use` marks the enclosing loop whose iteration needs the storage;
it does not mark a particular iteration. `creation` is also available
when a string iterator directly captures its source view, or when split
preparation directly captures its text before evaluating the separator. During
preparation, the loop span is omitted if the separator can jump or loop
before iteration starts.
During split iteration, `creation` can point to either directly captured
input. It is omitted if both inputs borrow the conflicting owner.
A read of a previously bound view is not reported as a creation site.
For a named immutable binding, `creation` can instead point to the direct
borrow in its initializer. A direct copy of another immutable binding
can inherit its tracked creation location, as can a subview of an
existing string or slice view. A block can forward this
evidence from its tail. An `if` or `match` reports it only when all arms
trace to the same capture. A shared reference to an immutable
local string or slice view can also inherit the backing borrow’s capture.
Reading a view through a named immutable shared reference can preserve
that capture too. Other indirect copies do not yet carry this evidence.
When evaluating an input conflicts with a named view, `later_use` can
identify the operation that still needs the view: an index, slice,
query, call, formatting operation, or aggregate constructor. The location
is omitted if an input could jump or loop before reaching that operation.
A conflict in a straight-line expression statement, local initializer, or
simple or compound assignment to local storage can also point to the nearest
tracked read in a later statement of those kinds or the block tail.
Assignment targets can include inline fields and fixed-array elements
with straight-line indices. The location points to the right-hand side
or to the target index that reads the view, in evaluation order. A read
after an `if` or `match` can also be reported before it, including when
it initializes a local or supplies the right-hand side of an assignment
to a local place with straight-line indices. A branch, guard, or operand
that can jump past the read or contains an untracked loop blocks this
evidence.
A read in a straight-line `if` condition or `match` scrutinee can also
be reported before selection, even if an arm or guard exits early.
For short-circuit `&&` and `||`, a read in the first operand or after a
fallthrough join can supply the location, but a right-operand-only read
is not propagated before the expression. An `is` pattern test can
likewise supply the span of its tested operand, or preserve a later read
when the test falls through. A read in a straight-line `return`, `break`,
or `std.process.exit` operand can supply a location before the jump,
without carrying evidence from statements the jump bypasses. On a direct
jump with deferred cleanup, the operand can supply a location for
preceding statements in its block, including a jump arm lowered into
the cleanup CFG. For a terminal operand reached after conditional
exits, the location applies only to the statement segment after the last
exit check. A read in an exit check’s condition can supply a location
in the immediately preceding segment, but not across an earlier exit
check that can bypass it. Nested branch conditions can likewise supply a
location in their own prefix, but not before entry into the enclosing
arm. Arm tails can likewise supply a location on the arm’s
fallthrough path only, whether the tail returns a borrow or just reads one.
A tail forwarded through nested blocks can supply a location in the
innermost block after its last exit check.
These locations do not apply to cleanup or to sibling arms.
During cleanup, a defer with straight-line code or supported fallthrough
tests can point to the first tracked read
in the next defer’s straight-line prefix on the same cleanup path, even
across scopes. This includes straight-line local initializers and
assignments to whole locals, inline fields, and fixed-array elements with
straight-line indices. For those assignments, the right-hand side
precedes the target indices in evaluation order. An `if` or `while`
condition or `match` scrutinee at the end of the prefix can also supply
a location for its first straight-line operand. Reads only in an arm,
loop body, or skippable short-circuit operand do not. A deferred range
`for` can also supply a location in its bounds, in evaluation order,
when evaluation through that bound is straight-line. Deferred string
iterator inputs also follow evaluation order: `split` reads its text
before its separator. The scan can continue past fallthrough `if`, `match`,
`is`, `&&`, and `||` expressions without recording arm-specific reads or
reads in a skippable right operand.
Deferred element iterators can report the written
source place or a read in a straight-line local fixed-array index.
Inner scopes unwind first, and each scope runs its defers in reverse
registration order. An empty defer does not interrupt the witness search.
The search can enter an unconditional nested block and continue beyond
it only if all of its inputs have supported fallthrough.
The witness is omitted if the transfer is not tracked. A loop inside a
branch can also block witness propagation, even if it has no explicit
jump.
A panic message can also supply the first tracked read in its
straight-line interpolation prefix.
A straight-line `while` condition can likewise supply a location before
the loop, since the first condition check precedes the body. Range `for`
bounds and string iterator inputs can supply a location in source order
when evaluation through that input is straight-line. A split reads its
text before its separator. An index into a local fixed array used as an
element iterator source can also supply a location when all source indices
are straight-line. When the source place itself reads a named borrow,
`later_use` can point to the whole place, including its projections.
Reads only in an arm or loop body are not
propagated to the preceding code. Other control-flow boundaries still
stop this evidence.
The primary `span` marks the conflicting operation. This evidence comes
from the live-borrow checker, not from parsing diagnostic text. Locations without
tracked evidence are omitted; names are not unique symbol identifiers.
Other diagnostics may omit the whole object, even with the same error code.

Generated derive diagnostics use their remapped user location. Consumers
should key on version, severity, code and span rather than message wording
or JSON key order.

A diagnostic can have secondary spans and suggested fixes. In JSON they are
the optional arrays `related` (objects with `path`, `start`, `end`, `line`,
`column` and `message`) and `fixes` (the same location members, plus
`replacement` and `applicability`: `machine-applicable` or
`maybe-incorrect`); human output shows them as `= note:` and `= fix:`
lines, and the short format omits them. Stage0 gives secondary spans for a
use after a move (E0505, E0506: where it was moved), an unassigned local
(E0510: its declaration), a duplicate item (E0301: the first definition)
and borrow conflicts (where the borrow is created and used later), and the
machine-applicable fix for `let` (E0108: `const`, or `var` for `let mut`).
`andlang check --fix FILE` applies the machine-applicable fixes to `FILE`,
reports how many, and exits as the check did; run it again to confirm.
For a standalone file, the self-hosted compiler applies `let` fixes in
short, JSON and human modes (the default and explicit human formats).
The application count is a plain-text notice after the diagnostics,
even in JSON mode. An interpolation edit requires an exact location;
a multi-line string does not supply one.
Usage errors and a `run` program's own stderr are outside this
format; use `check` for a compiler-only stream. `--timings` cannot be
combined with JSON. The default human format and `--error-format=short`
are unchanged.

## The formatter (`andlang fmt`)

`andlang fmt` uses one fixed style and preserves the author's line breaks.
`--check` reports needed edits. `--language-version=v0.2` selects angle
generics. The [conversion preview](angle-package-preview.md) writes to
stdout and leaves source files unchanged.

**Why keep line breaks.** In Andlang a line break can end a statement
([lex.semi]), so line breaks are syntax, not layout. A formatter that
reflowed lines to a width would have to prove that every break it adds or
removes keeps the program's meaning. Keeping them removes that risk and the
need for a line-width rule. Long lines are the author's to break; the
formatter indents the result.

**The rules.**

- **Indentation:** four spaces per level, never tabs.
  - A line inside brackets is one level deeper than the line that opened
    the innermost bracket. Several brackets opened on one line add one
    level, not several.
  - A line that starts with closing brackets is at the level of the line
    that opened the first of them, so `})` and `} else {` line up with
    their opener.
  - A line that continues a statement is one level deeper than the
    statement's first line. Such a line starts with a continuation token
    ([lex.semi]) or follows a line that ends in a binary operator. The same
    applies to a signature's `requires`, `ensures` and `where` clauses. A
    line that starts an item, statement or match arm never continues one,
    even if it starts with `.` (`.Num(n)` after a `while` loop).
  - A block opened at the end of a condition continued by an operator is
    indented from the statement, so its body lines up with the `if`.
  - A comment on its own line is indented like the code that follows it,
    or like the lines inside a bracket when a closing bracket follows.
- **Spacing within a line:**
  - one space around binary operators, `=`, `->`, `=>`, `as`, `is` and
    `in`;
  - none after a prefix operator (`-x`, `!done`, `*p`, `~bits`);
  - none before `,`, `;`, `:`, `?`, `.`, `)` or `]`; one after `,`, `;`
    and `:`;
  - none between a callee, an indexed value or a generic name and its `(`
    or `[` (`f(x)`, `xs[0]`, `List[T]`, `impl[T]`, `ref(table)`);
  - none around `..` and `..=`;
  - braces have one space inside (`{ x }`, `Point { x: 1 }`, `{}` when
    empty), except an import group (`import a.{B, C}`).
- **Blank lines:** at most one in a row. None at the start or end of a
  file (which ends in one line break), just inside an opening bracket, or
  just before a closing one.
- **Comments** keep their text and position: on their own line (indented
  like the code that follows), or after code on the same line, separated by
  one space. Trailing comments are not aligned into columns, so an edit to
  one line never rewrites its neighbours.
- **Semicolons:** the canonical form has none where a line break already
  ends the statement. In braces, a `;` is removed when another `;` follows,
  or when the next token is on a new line, is not a continuation token and
  does not close the block. A tail `;` that makes a block `()` stays (#5);
  so does `a; b` on one line. A byte order mark is kept.
- **Literals** are kept exactly, including the inside of strings and their
  interpolations, and multiline strings.

**Safety.** The formatter only formats files that lex and parse without
errors. Before writing, it parses its own output and compares the syntax
tree to the original's, ignoring source positions and the `;` of
statements that are not last in their block (only the last takes its
meaning from it, [stmt.expr]), and compares the comments. If they differ
it writes nothing and reports an internal error. `andlang fmt --check`
exits 1 if any file would change, for CI.

**Implementation** (`compiler/src/fmt*.and`). The formatter prints the
token stream with the comments between tokens, and takes from the parser
what tokens alone do not say: whether a `(` or `[` belongs to what precedes
it (a call, index, generic arguments or parameters, or a loop label's
value: `break outer (x, y)`), whether an operator is a prefix (including
the `*` of a pointer type), and where items, statements and match arms
start. It is part of the self-hosted compiler; stage0 has no formatter.
`tests/fmt/NAME.in.and` formats to `NAME.out.and`, and the compiler's own
source must be formatted (both are checked in `stage0/tests/self_host.rs`).

**Measured on the corpus** (1,615 files: the tests, the compiler and
`std`). 31 are refused, all compile-fail fixtures with deliberate lexical
or syntax errors. 544 change: 947 lines lose a redundant `;` and 172 lose
the column alignment of a trailing comment; the compiler changes by one
blank line and three `std` files by a leading one. Formatting twice gives
the same text, and the 534 changed programs that are not packages compile
and run with the same results (output and exit status, or diagnostic
codes) as before. The test corpus is not reformatted: compile-fail
fixtures name the lines of their errors.

## LLM onboarding

- `llms.txt` and a compact core spec (target: under 30k tokens).
- An idiomatic example corpus, checked by CI to compile.
- A tree-sitter grammar so editors and GitHub highlight Andlang, and so
  model output can be constrained to the grammar.
- Language freeze discipline: after 1.0, changes only through editions.

## Checked program facts

The self-hosted compiler provides `andlang facts FILE` for a standalone
source, a program package or a library package (which, as for `check`,
needs no `main`). Add `--test` to configure the sources as `check --test`
does: the root package's `@test` functions are loaded and listed (and its
`main`, replaced by the generated test harness, is not). Add `--at BYTE`
to ask about one position. It defaults
to the entry file; `--source LABEL` selects a loaded user module by the
`source` label in the output. For example, for a package with an imported
`util` module:

```sh
andlang facts --error-format=json .
andlang facts --error-format=json --source u0:util --at 36 .
```

The command uses the same type, move and borrow checks as `check`,
including the choice of configuration with `--release`. It does not run
the program. Diagnostics go to stderr. On failure stdout is empty; an
invalid query is a usage error (exit 2). `--error-format` controls only
diagnostics. This command is not implemented in the Rust bootstrap.

On success stdout is one JSON object followed by a newline. Version 1:

- `version`: the integer `1`.
- `definitions`: an array of records with `source`, `path`, `package`,
  `kind`, `name`, `span` and `type`. `source` identifies a module within
  this invocation; `path` is its diagnostic display path; `package` is the
  name of the package the module belongs to (from its `andlang.toml`, or a
  standalone file's stem), so that a label such as `u1:lib` maps to a
  dependency's directory. Every declaration of every user module is listed,
  whether or not the program uses it, and dependencies' modules too. The span covers the
  name token, including a raw identifier's `r#` prefix; `name` omits the
  prefix. Generic definitions appear once, not per instantiation.
- `kind`: `fn`, `method`, `struct`, `enum`, `variant`, `field`, `const`,
  `static`, `trait`, `alias`, `type_parameter`, `associated_type`,
  `parameter`, `local` or `pattern`. These are source declarations and
  named bindings in the checked program, not imports, implicit temporaries,
  generated implementations or standard-library declarations.
- `type`: a display string from the checker, not an identity or a type
  grammar. It is `null` without a known type, including for type aliases,
  traits and generic parameter declarations.
- `query`: `null` without `--at`; otherwise an object with `source`,
  `path`, `offset`, `type` and `span`. The smallest enclosing definition
  name or retained function-body expression wins. Equal widths keep the
  first candidate visited (declarations before expressions in a body).
  No match gives `null` for both `type` and `span`. This is not a token
  index: not every syntactic position, such as an assignment target, has
  its own retained expression.

`BYTE`, `offset` and each `span`'s `start` and `end` are zero-based UTF-8
byte offsets after removing any leading BOM. Spans exclude `end`. Supply
`BYTE` in decimal on a character boundary, at most the file length. End
of file is valid and matches nothing. Consumers should use the module
label and span, not array indices, to identify a location.

## Editor support

Two layers, with different owners
([#106](https://github.com/acoliver/andlang/issues/106)):

- **The compiler provides the data**, as part of the pipeline: diagnostics
  in the versioned JSON format, definition spans and the type at a
  position for a checked program, the proof report vocabulary
  ([formal plan](../roadmap/formal-plan.md), 2.7), and identities that
  survive lowering. These are release deliverables, and the quality of a
  failure report is part of them: it is what an agent revising code reads.
- **Editor integration is allowed, not provided.** An LSP server, hover
  and go-to-definition in an editor, and interactive proof guidance can be
  built on those formats by anyone; none is a release gate.

A tree-sitter grammar is still ours: it covers highlighting in VS Code,
Neovim, Zed, Helix and GitHub, and constrained model output.

## Where requirements come from

Eliciting requirements and decomposing them from prose happen outside
the compiler, and no tool for either is built here
([#107](https://github.com/acoliver/andlang/issues/107)). What this
repository offers that work is an interface: a requirement written as
Andlang source, in the same logic as contracts, and the claim set that
protects it ([formal plan](../roadmap/formal-plan.md), 2.1, 2.2 and
2.6). Checking that the contracts, composed, imply a requirement is the
compiler's and the proof checker's work. A process that hands over only
`requires` and `ensures` clauses leaves that check with nothing
independent to compare against. Requirement modules are designed and
not yet implemented.

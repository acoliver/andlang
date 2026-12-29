# `<>` for generics: prototype result (#6)

**Approved as D026** on 2026-12-06 in [#6](https://github.com/acoliver/andlang/issues/6).
The self-hosted compiler accepts `--language-version=v0.2` for `<>` generics.
It defaults to v0.1 square brackets while stage0 still reads the compiler.
Use [`fmt --to-angle`](angle-package-preview.md) to preview conversion.
The [rehearsal](angle-migration-rehearsal.md) covers the compiler and its
loaded standard library sources. The corpus rewrite waits for
[v0.2 gate 7](../roadmap/v0.2-plan.md).

The original prototype at `30b5e6ea` on `proto/angle-brackets` tested
parsing without a turbofish or type-dependent ambiguity. The following
sections record that experiment, the corpus run and the LLM comparison.

## The rule

Generic parameters (`fn sort<T: Ord>`, `struct List<T>`, `impl<T>`) and
type arguments in type positions (`Map<String, List<i32>>`) are
unambiguous: a `<` there can only open generic arguments.

In an expression, `<` after a path (`List`, `parse`, `std.mem.take`) is
**tried** as generic arguments, C#-style:

1. Each argument must parse as an expression with the shape of a type: a
   path, generic arguments, `()`, a tuple of types, `[T]`, `[T; n]` or
   `T?`.
2. The list must close with `>`. A closing `>>`, `>=` or `>>=` token is
   split, so `Map<String, List<i32>>` closes both lists.
3. The token after the `>` must be one that cannot continue a comparison:
   `(` `)` `]` `}` `,` `.` `?` `;` `==` `!=` `&&` `||` `:` `=>`, a line
   end, or another closing `>` when nested.

If any step fails, the parser backtracks and `<` is a comparison. The
decision uses tokens only. It never asks whether a name is a type or a
generic function, so the formatter, a tree-sitter grammar and an LSP can
make the same decision. In angle mode, indexing (`xs[i]`) is never
generic; with `[]` it was, after name resolution, and that is the
ambiguity D005 moved rather than removed.

Chained comparisons are already an error (E0202), so `a < b > c` is not a
new ambiguity.

## Corpus result

The test corpus (run, maturity, compile-fail and check fixtures), the
standard library and the self-hosted compiler were converted
mechanically. The bracket-mode compiler reports every bracket that its
parser or checker treats as generic, and exactly those were rewritten.
That is 3,463 bracket pairs in 274 files, of which 165 nested closes
became `>>` and about 750 are expression-position uses such as
`List<i32>.new()` and `parse<T>(s)`.

Every program was then compiled both ways, the original with `[]` and the
converted one with `<>`, and the typed IR (or diagnostics) compared:

| | Programs |
|---|---|
| Identical `ir` dump or diagnostics | 1,451 of 1,452 |
| Different | 1 (an absolute path in the E0304 message: the converted copy lives in another directory) |

Three inputs needed hand edits:
- the generated `@derive` impls (two string templates in `derive.and`);
- two compile-fail fixtures whose syntax errors stop the compiler before
  it can report the brackets.

In the parser, `<` after a path was tried as generic arguments 40,739
times across the corpus, and 39,945 of those backtracked to a comparison.
For the compiler and standard library alone it was 832 tries and 113
backtracks. `check compiler` takes the same time in both modes, within
noise: 1.47–1.69 s against 1.49–1.60 s over five runs on the M2 Max.

**No construct in the corpus needs type information to decide.**

## The one known trap

`f(a < b, c > (d))` reads as a call of `f` with one argument, a generic
call `a<b, c>(d)`. This is C#'s documented case, and the rule keeps it:
the alternative is type-dependent parsing, which #6 rules out. It does not
occur in the corpus. It needs all of the following:
- a `<` and a `>` in the same argument list, separated by a comma;
- type-shaped operands between them;
- a `(` (or `.`) straight after the `>`.

When `a` is a non-generic value, the prototype reports a targeted error.
It can also report E0402 if `f` expects two arguments:

```text
error[E0204]: `<` after `a` starts generic arguments here, because `>(` follows; for comparisons, parenthesize them
```

`f((a < b), (c > (d)))` and `f(a < b, c > d)` both compile as
comparisons.

## The LLM A/B

Step 3 of the #6 decision process: the v0.1 eval's 154 HumanEval problems,
zero-shot, three samples each, in two arms that differ only in notation.
The **brackets** arm has the core reference and the problems as they are;
the **angles** arm has both with generic brackets rewritten to `<>`. The
model and settings are those of the v0.1 eval, and one compiler, the
prototype, built and ran both arms. Data:
[`evals/results/v0.2/llm/2026-12-06-qwen-r9700-humaneval-angle`](../../evals/results/v0.2/llm/2026-12-06-qwen-r9700-humaneval-angle/README.md).

| First answer, of 462 | `[]` | `<>` |
|---|---|---|
| Compiles | 400 (86.6%) | 400 (86.6%) |
| Passes the tests | 375 (81.2%) | 362 (78.4%) |

The pass rates differ by 2.8 points in favour of `[]`, with a 95% interval
of −7.4 to +1.5 points (bootstrap over problems). Taking the answers in
pairs, 58 passed only with `[]` and 45 only with `<>` (sign test,
p = 0.24). The answers are independent samples at temperature 1.0, so the
arms differ by sampling as well as by notation, and this run cannot tell a
small effect in either direction from none. For scale, two runs of the
unchanged bracket notation on other days gave 82.5% and 80.7%.

What the run does show:

- **The model writes whichever notation the reference shows.** Every answer
  that wrote a generic type used its own arm's brackets (288 and 291
  answers); none mixed them, and none fell back to Rust spellings such as
  `Vec<` or `::<`.
- **No answer failed on the notation.** No diagnostic in either arm is at a
  generic bracket, and E0204, the hint for `f(a < b, c > (d))`, never fired.
  About 205 answers in each arm apply a generic type in an expression
  (`List<i64>.new()`), where the disambiguation rule does its work, and
  about 27 nest one generic type in another.
- **The compiler treats the two notations alike.** Every answer was also
  rewritten into the other notation and run again; all 924 gave the same
  result.
- **The failures are the same kinds in both arms**: type mismatches (E0401),
  missing methods (E0403) and lossy conversions (E0420). Syntax errors were
  rarer with `<>` (5 first errors against 11), none of them about generics.

One limit of the setup: an answer that reaches a diagnostic the self-hosted
compiler has not ported is rebuilt by stage0, which cannot read `<>`. That
happened to 6 answers with `[]` and 7 with `<>`. None compiled in either
arm, and the 7 still fail when rewritten to brackets, so it does not move
the counts.

So the A/B finds no material problem with `<>` and no measurable benefit
from it either. The recommendation on #6 argued that the LLM target
favours `<>`; this eval does not support that. What remains of the case
is familiarity to people coming from Rust, Java and C#, easier porting,
and a parse that never depends on name resolution. The limits of the
evidence: one model, zero-shot only (the agent loop was not run), and a
reference that shows the notation in use, so it says nothing about a
writer with no reference to hand.

## From the prototype to v0.2

The [v0.2 grammar](../spec/full/02-grammar.md#generic-arguments-in-expressions-v02-d026)
is normative. In `30b5e6ea`, `parse_angle.and` tries type-shaped expressions
and checks the follower before committing. `check_ops.and` uses lookup
**after** the parse for E0204. The prototype is not the cutover patch:

- The bootstrap parsers and tree-sitter still allow comma lists in a
  bracket suffix. The prototype's `bracket_suffix` still builds an
  instantiation for `Map[K, V]` even inside `f<Map[K, V]>()`. D026 does
  not allow that fallback. Write `f<Map<K, V>>()`.
- The prototype rejects `Cell<i32> { value: 0 }`, consistent with the
  follower set. The old optional generic list in `struct_lit` cannot
  simply change delimiters. Put the type arguments in the annotation.
- The prototype suppresses `>>` as an operator even inside the length
  in `f<[i32; 8 >> 1]>()`. Delimiter depth matters for parsing; whether
  that length is permitted in a profile is a separate check.

## Not done yet

- **Examples and conformance:** migrate runnable examples and tree-sitter
  with the syntax switch. Pin the cases above, the comparison trap and
  its repair, split-token rollback and line breaks in parser and `fmt`
  round-trip fixtures. Formatting must preserve the chosen parse.
- **Moving main:** stage0 keeps `[]`. Only after gate 7, when stage0 no
  longer parses the self-hosted compiler, use `andlang fmt` to rewrite
  generic delimiters identified in the old syntax. Preserve indexing,
  slicing and arrays. Check generated sources and syntax-error fixtures
  separately where marks are missing.

## The standard library's own version

A std directory carries a `language-version` marker file, read by the
self-hosted loader from the selected std directory
(`ANDLANG_STD_DIR`, or the loader's default). #250 moves the std
directory out of `stage0/`, so this file names no specific default
path. The marker names the notation the prelude
and imported `std.*` modules are parsed in: `v0.1` or `v0.2`, with an
optional final newline. An absent marker means v0.1. A present marker
that cannot be read or names anything else is an error, not a silent
v0.1.

The marker is independent of the caller's selection. A standalone
file's `--language-version` and a package's manifest
`language-version` choose only the caller's notation; std always
follows its own marker, so a v0.1 program can import a v0.2 std and a
v0.2 program can import a v0.1 std. The checked-in std carries no
marker until the flip, so it stays v0.1.

To migrate a std copy, rewrite its generics to `<>` and then write
`v0.2` to the marker. The compiler then parses the prelude and
imported modules with angle generics, and the bracket forms are
rejected. The rewrite must be done on the copy as a whole: a single
file is not a program the loader can check on its own.

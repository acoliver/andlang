# `<>` for generics: prototype result (#6)

Status: **prototype done; no language change yet.** Andrew agreed on
[#6](https://github.com/acoliver/andlang/issues/6) to move generic
arguments from `[]` (D005) to `<>`, without a turbofish and without
type-dependent ambiguity, provided a parser prototype, a corpus run and an
evaluation show no material problem. This file records the prototype and
its corpus result. The prototype is on the `proto/angle-brackets` branch
(30b5e6ea), not on main.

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

The prototype reports it with a targeted error rather than a confusing
call error:

```text
error[E0204]: `<` after `a` starts generic arguments here, because `>(` follows; for comparisons, parenthesize them
```

`f((a < b), (c > (d)))` and `f(a < b, c > d)` both compile as
comparisons.

## Not done yet

- **The LLM A/B** (step 3 of the #6 decision process): the same eval with
  the core reference and prompts in each notation. This needs the core
  reference and the HumanEval prompts converted too.
- **The specification text:** [gram.ambiguity] and every example.
- **Moving main:** stage0 keeps `[]`. The switch can only happen once the
  self-hosted compiler no longer has to be built by stage0, with `fmt`
  rewriting the corpus by the same marks.

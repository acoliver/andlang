# Solver search with interpreter replay

From the repository root with the self-hosted compiler and Z3 4.14.0 on PATH,
run `ANDC="$PWD/andlang" sh formal/z3/check.sh`. The compiler must support
[observed calls](../../docs/design/observed-calls.md). This optional experiment
uses a local executable. It does not affect ordinary builds.

* The first query checks domain satisfiability. The exact postcondition cannot
  admit two different outcomes. Ask for an arbitrary alternative under the
  weak postcondition, then constrain the alternative to the waived-fee case.
  The interpreter must accept both real and proposed results on the original
  fixture, then reject each alternative on a temporary strengthened fixture.
  This demonstrates a weakness for one input. It does not prove adequacy.
* The independent unsigned queries use a carry bit to distinguish wrapping
  from the mathematical sum. A guard admits legal inputs and excludes carry.
  Removing it admits a wrapping sum. Changing a strict bound admits an index
  equal to the length. These are solver-only regression checks.
* Input formulas are hand encodings. Only the withdrawal witnesses are
  replayed against Andlang. No solver answer is proof credit. Missing results,
  timeouts, unknown, changed output shapes and unexpected observations fail.
  The fixed schema deliberately fails closed on serialization changes.

See [#224](https://github.com/acoliver/andlang/issues/224) for the next
step of deriving formulas from actual typed obligations.

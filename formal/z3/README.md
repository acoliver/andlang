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

## Derive queries from Lexer.byte_is

For the compiler-backed experiment, use Python 3 with the z3-solver
4.14.0 bindings installed. Run from the repository root.

```sh
export ANDC=/absolute/path/to/andlang
python3 -B formal/z3/byte_is.py "$ANDC"
python3 -B formal/z3/test_byte_is.py
```

This separate runner reuses formal/pilot/export_byte_is.py to validate the
typed acyclic Core and resolve the linked postcondition. It follows both
branches with path conditions, keeping loads, stores, contract mode, byte
bounds and failures explicit. The input consists of a 64-bit length and
index, a byte array, an 8-bit sought value and symbolic Booleans. Bounds
are checked before reading. The array includes arbitrary bytes, which
overapproximates valid source text. The model checks return coverage,
both possible outcomes, lookup semantics, acceptance of the actual result
and whether two different results could both pass. Unsupported operations,
excess paths, unrecognized evidence and unknown answers fail the run.

A temporary copy of compiler/src gets one deliberately weaker clause.
It also accepts any result when the index equals the length. The driver
re-exports the compiler, requires the body to stay identical and asks Z3
where the predicate admits both results. It then restricts the witness
to an existing six-byte lexer fixture and one of its two delimiters.
The clause is independent of byte contents at the end position. Both
interpreter runs must actually reach the solver's exact argument tuple.
The original must reject the alternative, and only the mutant may accept it.

At 8a35923 the solver picked byte 47, at cebaa8cf byte 42, both at index 6 in
`/**/ /`. Both runs returned false. Only the mutant also admitted true.
The regression tests cover reversed control flow, inverted equality, an
unsupported instruction and unknown solver responses. This is an opt-in
diagnostic experiment. It does not authorize eliding checks or accepting
a proof. The translation and hand-written reference expression remain
subject to review.

## Search the loop and recursive calls

Run `python3 -B formal/z3/bytes_at.py "$ANDC"` with the same bindings.
The shared executor in symbolic.py follows the checked call links and
recursive calls. It separates requires and ensures failures, byte bounds
and unsigned overflow. Paths exceeding a budget abort the experiment.

The search fixes pattern lengths at zero through four. Source length and
start remain symbolic unsigned 64-bit values, and both byte arrays are
symbolic. For each length it checks both contract modes, the returned
bit, predicate exactness for either result, every legal recursive cursor
and the distinction between precondition failure and unchecked overflow.
The runner first checks that legal matches and misses exist. It inverts
one comparison on a copied graph and requires a failure for the one-byte
match A/A. It also removes a call link and requires the executor to fail.
These are bounded solver checks. The general proofs in formal/lean do
not depend on Z3. The deliberately changed loop is an in-memory Core
mutation, separate from the interpreter replay in byte_is.py.

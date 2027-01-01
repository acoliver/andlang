# Payment bounds from an executable clause

The [batch pilot](../batch/README.md) assumed that every payment is between
1 and 100, because its executable precondition checked only the opening
balance and the length. This experiment for
[#273](https://github.com/acoliver/andlang/issues/273) and
[#274](https://github.com/acoliver/andlang/issues/274) removes that
assumption. [The source](amounts.and) adds `requires payable(xs)`, where
`payable` is an ordinary `pure fn` that loops over the slice. It needs no
quantifier, ghost clause or other proposed syntax.

With contracts on, the interpreter returned 376 for `[30]` and 364 for
`[30, 10]` from 408. Replacing 10 with 101 or with 0 stopped the second
call with `precondition failed: payable(xs)` and exit 101.

## What is proved

| Theorem | Statement |
| --- | --- |
| `Amounts.scanned` | For any bounds and length, the predicate loop returns true exactly when every element is within the bounds. |
| `Amounts.admitted` | Both executable clauses together imply the batch pilot's `Domain`, including `1 ≤ xs[j] ≤ 100`. |
| `Amounts.result` | For every admitted input the loop returns `opening - total - 2*n`. It composes `initHeader`, `preserve` and `leave` from the batch proofs by induction. |
| `Amounts.looseCap` | With an upper bound of 200 the admission claim is false. A single payment of 150 is the counterexample. |

[The model](AmountsModel.lean) names the Core blocks each definition follows.

## What connects the proof to Core

[Reconstruction](reconstruct.py) pins two source and Core pairs, inlines the
typed literals and compares every remaining line with [one shape](shape.core).
The only two holes are the bounds in `payable`. They select the goal
`Admit low high`. The shape was taken from the current listing and then read
against the model by hand. That reading is trusted.

The same script checks that `post` and `payable` take no address, store only
to their own locals and call nothing except `payable`.

## Remaining premises

- `front` is open: no proof connects the resolved source to this Core.
- Snapshot agreement is no longer a proof hypothesis, because the model has
  one immutable slice. The script's scan finds no write through `xs` in these
  two functions. That no other code writes the elements during the call rests
  on the language's shared borrow rule, which is trusted here.
- The Core validator, the shape reading and the model of checked arithmetic,
  indexing, calls and control flow are trusted. Indices are 64-bit.
- The bounds hold only where the clauses run. The proof assumes contracts on.

This is not the proposed `[verify]` profile, and the clause has a runtime cost
that the ghost version in the guide would not have.

## Replay

[The checker](replay.py) reads the bounds from the selected listing.
[A separate Lean process](AmountsReplay.lean) replays the locally built
declarations over `Std` and checks six exact theorem types. They depend only on
`propext`, `Quot.sound` and `Classical.choice`.

| Selected input | Evidence | Observed exit |
| --- | --- | --- |
| Cap 100 | Original | 0, conditional |
| Cap 200 | Original | 1, uncovered: stale source or Core |
| Cap 200 | Original proof with both new input hashes | 3, expected `Admit 1 200`, supplied `Admit 1 100` |

[Controls](controls.py) reject eleven damaged listings below the byte pins,
including a store to `xs`, an address taken from it, a skipped clause and a
predicate that starts at index 1.

To reproduce, follow the [batch steps](../batch/README.md#reproduction) with
`amounts.and` and `amounts.core`. Make the second input by changing `100` to
`200` in `payable`. Build `Model`, `Proofs`, `AmountsModel` and `AmountsProofs`
in that order in the replay directory, copying the first two from `../batch`.

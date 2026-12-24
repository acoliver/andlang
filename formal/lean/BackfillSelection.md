# Selection and Usize (#268)

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Selection.v` | `e5f6941e8107d119d448c5dab51fbe2350fcbe80` | `196a9f32d0c2415358b01d74498c3ec5812a3546b76bfd578ef0af983e0cc847` |
| `formal/theories/Usize.v` | `13ad422a176c3938d96f4aa7d721f095d0817657` | `9c1623dfc5aadd1d09b9d2464913bee666ba16352746426cbee71c36d45153b1` |

## Declaration map

### `Core0.Selection` (14)

```text
Core0.Selection.element_int -> Core0.Selection.elementInt
Core0.Selection.selection_for -> Core0.Selection.selectionFor
Core0.Selection.selection_exact -> Core0.Selection.selectionExact
Core0.Selection.first -> Core0.Selection.first
Core0.Selection.first_checks -> Core0.Selection.firstChecks
Core0.Selection.conflict -> Core0.Selection.conflict
Core0.Selection.indexed_bad -> Core0.Selection.indexedBad
Core0.Selection.dynamic -> Core0.Selection.dynamic
Core0.Selection.input -> Core0.Selection.input
Core0.Selection.moved -> Core0.Selection.moved
Core0.Selection.selects_second -> Core0.Selection.selectsSecond
Core0.Selection.at_length -> Core0.Selection.atLength
Core0.Selection.malformed_signed -> Core0.Selection.malformedSigned
Core0.Selection.converted_max -> Core0.Selection.convertedMax
```

### `Core0.Usize` (1)

```text
Core0.Usize.bounds_iff -> Core0.Usize.boundsIff
```

## Proof scope

[Selection](Pilot/BackfillSelection.lean) checks the path, integer type and next
control for any binder and continuation. [Usize](Pilot/BackfillUsize.lean)
proves both directions of the bounds test on [CallGraph.select](Pilot/BackfillCallGraphDecoder.lean).
Lean uses `Nat` for Rocq's `N` and `nat`. No word size limits the index.

`firstChecks` uses the source's 40 steps to establish a certificate.
`indexedBad` uses `graphSafety` and a run to `wrong` to rule out every
postcondition. The four dynamic runs distinguish normal cleanup, an index
at the length, a raw negative input and the converted 64-bit maximum.

[Statement checks](Pilot/BackfillSelectionStatements.lean) cover all ten proofs.
[SelectionAssumptions](../theories/SelectionAssumptions.v) names seven of them.
[UsizeAssumptions](../theories/UsizeAssumptions.v) names `boundsIff` and repeats
three Selection claims. The table records a manual translation. It does not
establish equivalence between proof assistants.

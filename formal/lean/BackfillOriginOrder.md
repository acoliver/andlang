# OriginOrder backfill (compiler-3, #268)

Base `200a79c0a1bf89d30ada032baa6808b7ae6ac68f`. Lean `4.10.0`, Rocq `9.3.1`.
The OriginOrder sources have the same blobs at main `7454445e3151b590c0cdc0de87cd08564b36e027`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/OriginOrder.v` | `14b0c28477b532bbf5a1f0d85f6891a6d0a2237a` | `26cda93ab179adb3313eed4abd62fa4b913af08821b866d07c0fc40f2a630df5` |
Audit source `formal/theories/OriginOrderAssumptions.v` has Git blob `e72063fcf4e5b7fc845f9fe0f07e820c5d42afa2` and SHA-256 `d878c9e613df70fd582a76b8119056f0cec0a93809c010e619189ce8546f3163`.

Status: every declaration in `OriginOrder.v` has a Lean counterpart. The audit
file's five members are mapped in `port.py`; its `Print Assumptions` results
are replayed through the roots listed below. `Pilot.OriginOrderStatements`
restates the five audited propositions and both unsafe-transfer examples.

## Modules and dependencies

| Lean module | Rocq source | Imports |
|---|---|---|
| `Pilot.OriginOrder` | `OriginOrder.v` | `Pilot.Witness` |
| `Pilot.OriginOrderStatements` | statement contracts | `Pilot.OriginOrder` |

`Pilot.OriginOrder` reuses `Pilot.Origins`, `Pilot.Witness`, and
`Pilot.Ownership` for the environment, graph, transfer, place, and origin
definitions. `Pilot.Loans` is generated from `Syntax.v` by
`lean --run Port.lean`, which compares the generated text to the tracked module.

## Statement contracts and replay roots

`Pilot.OriginOrderStatements` gives independently stated contracts for
`reflexive`, `transitive`, `monotone`, `compressed`, and
`Cases.no_common_state`. It also restates `Cases.dropping_is_unsafe` and
`Cases.inventing_is_unsafe`. These are Lean `example` declarations, so they do
not add theorem names. Replay requires all fifteen translated statements, including
`OriginOrder.reflexive`, `OriginOrder.transitive`, `OriginOrder.monotone`,
`OriginOrder.compressed`, `OriginOrder.Cases.noCommonState`,
`OriginOrder.Cases.droppingIsUnsafe`, and
`OriginOrder.Cases.inventingIsUnsafe`.

The port follows the Rocq statements. Identifiers use Lean lower camel case,
and Rocq's `below` is Lean's `Below`. `covers o a` preserves the premise
`excludes p a = true` and conclusion `excludes p o = true`. `noCommonState`
case-splits its two `Below.slot` proofs, applies `protectsRoot` to the two
head coverage proofs, then eliminates the impossible equality of the resulting
loan origins. It does not use `lookupBelow`.

## Checks and limits

The port does not establish a correspondence between the Lean and Rocq proof
terms. The statement contracts check proposition shape, while the source and
declaration maps record the manual name correspondence. The two unsafe
examples concern the displayed `Write` and `Use` operations only.

## Declaration map

### `Core0.OriginOrder` (21)

```text
Core0.OriginOrder.covers -> OriginOrder.covers
Core0.OriginOrder.below -> OriginOrder.Below
 constructors: Empty=empty Slot=slot
Core0.OriginOrder.reflexive -> OriginOrder.reflexive
Core0.OriginOrder.transitive -> OriginOrder.transitive
Core0.OriginOrder.forget_below -> OriginOrder.forgetBelow
Core0.OriginOrder.insert_below -> OriginOrder.insertBelow
Core0.OriginOrder.bind_below -> OriginOrder.bindBelow
Core0.OriginOrder.lookup_below -> OriginOrder.lookupBelow
Core0.OriginOrder.write_below -> OriginOrder.writeBelow
Core0.OriginOrder.monotone -> OriginOrder.monotone
Core0.OriginOrder.represented -> OriginOrder.represented
Core0.OriginOrder.compressed -> OriginOrder.compressed
Core0.OriginOrder.Cases.x -> OriginOrder.Cases.x
Core0.OriginOrder.Cases.y -> OriginOrder.Cases.y
Core0.OriginOrder.Cases.slot -> OriginOrder.Cases.slot
Core0.OriginOrder.Cases.scalar_into_loan -> OriginOrder.Cases.scalarIntoLoan
Core0.OriginOrder.Cases.reverse_fails -> OriginOrder.Cases.reverseFails
Core0.OriginOrder.Cases.protects_root -> OriginOrder.Cases.protectsRoot
Core0.OriginOrder.Cases.no_common_state -> OriginOrder.Cases.noCommonState
Core0.OriginOrder.Cases.dropping_is_unsafe -> OriginOrder.Cases.droppingIsUnsafe
Core0.OriginOrder.Cases.inventing_is_unsafe -> OriginOrder.Cases.inventingIsUnsafe
```

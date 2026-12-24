# NestedLoans backfill (#268)

Base `110b57f2760f278610dd6b93ab4e5e05b228bb92`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/NestedLoans.v` | `a44de1daaa94634aeca202f8bcedc78c317eaea8` | `21925ce61ed6c6104ba8a5373a9b507390953569e56ba4afe995886565e9e56f` |

## Declaration map

### `Core0.NestedLoans` (24)

```text
Core0.NestedLoans.contains_call -> Core0.NestedLoans.ContainsCall
  constructors: here_call=hereCall below_call=belowCall
Core0.NestedLoans.atom_continuation -> Core0.NestedLoans.atomContinuation
Core0.NestedLoans.reaches_continuation -> Core0.NestedLoans.reachesContinuation
Core0.NestedLoans.checked_operand -> Core0.NestedLoans.checkedOperand
Core0.NestedLoans.checked_descendant -> Core0.NestedLoans.checkedDescendant
Core0.NestedLoans.descendant_compatible -> Core0.NestedLoans.descendantCompatible
Core0.NestedLoans.ThreeSlots.read -> Core0.NestedLoans.ThreeSlots.read
Core0.NestedLoans.ThreeSlots.change_one -> Core0.NestedLoans.ThreeSlots.changeOne
Core0.NestedLoans.ThreeSlots.pass -> Core0.NestedLoans.ThreeSlots.pass
Core0.NestedLoans.ThreeSlots.x -> Core0.NestedLoans.ThreeSlots.x
Core0.NestedLoans.ThreeSlots.y -> Core0.NestedLoans.ThreeSlots.y
Core0.NestedLoans.ThreeSlots.write -> Core0.NestedLoans.ThreeSlots.write
Core0.NestedLoans.ThreeSlots.wrap -> Core0.NestedLoans.ThreeSlots.wrap
Core0.NestedLoans.ThreeSlots.graph -> Core0.NestedLoans.ThreeSlots.graph
Core0.NestedLoans.ThreeSlots.live -> Core0.NestedLoans.ThreeSlots.live
Core0.NestedLoans.ThreeSlots.no_table -> Core0.NestedLoans.ThreeSlots.noTable
Core0.NestedLoans.ThreeSlots.tables -> Core0.NestedLoans.ThreeSlots.tables
Core0.NestedLoans.ThreeSlots.wrapped -> Core0.NestedLoans.ThreeSlots.wrapped
Core0.NestedLoans.ThreeSlots.same_root -> Core0.NestedLoans.ThreeSlots.sameRoot
Core0.NestedLoans.ThreeSlots.disjoint_operand -> Core0.NestedLoans.ThreeSlots.disjointOperand
Core0.NestedLoans.ThreeSlots.good -> Core0.NestedLoans.ThreeSlots.good
Core0.NestedLoans.ThreeSlots.accepted -> Core0.NestedLoans.ThreeSlots.accepted
Core0.NestedLoans.ThreeSlots.safe -> Core0.NestedLoans.ThreeSlots.safe
Core0.NestedLoans.ThreeSlots.result -> Core0.NestedLoans.ThreeSlots.result
```

## Semantics and limits

The private `argsFinish` lemma factors the argument induction out of `reachesContinuation`. Paths follow owned expression operands only. `noTable` and `sameRoot` quantify over all evidence and main rows. The disjoint proof allows any number of empty layers.

The map pairs declarations by name. It does not prove equivalence across proof assistants.

`Pilot.BackfillNestedLoansStatements` checks the translated contracts. Replay requires all 11 named proof roots.

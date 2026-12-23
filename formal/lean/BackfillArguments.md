# Argument loan backfill (compiler-3, #268)

Base `4d858d67196d1075cb34e83f14b65ee525b42ada`. Lean `4.10.0`, Rocq `9.3.1`.
The four sources below have the same blobs at main
`7454445e3151b590c0cdc0de87cd08564b36e027`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/ArgumentLoan.v` | `35c1bfa44ccb718bcd7b7a4d98bd9485a670a522` | `347e4cda810ad0b71c974b8e270bb6caa0979859fb0798c96e6b09e5e8ec83d0` |
| `formal/theories/ArgumentArity.v` | `806e47041b3797acc4aab338382a5c1d21840b54` | `179d715583e515ac8eefb1062184e82aec7dcca55c7008a74ae9841997474b38` |
| `formal/theories/NestedTake.v` | `5cfe3da7835dbd2e02578176920010fbfa46b072` | `2c86dd3d67f20c506ccbc3d0860875408fb7238d92e76e00a846ae7de250fdfc` |
| `formal/theories/ArgumentThird.v` | `111922199a22867ccb0bd2021f2e2a16bb53e1e1` | `546ab54b54d862724ad78d36bb0dbcf26870b4d7b107ec6c00d566d46aed1f34` |

Status: all 69 `Theorem`, `Lemma`, `Example` and `Definition` declarations in
the four proof files have a Lean counterpart. The four `Assumptions` files hold
the `audited` tuples and their `Print Assumptions` commands. Those tuples have no
pairs; `port.py` maps each member to its Lean theorem.

These are the historical proofs that a planned lend protects its target while
later owned operands, including nested calls, are typed. The sources follow
`Core2Assumptions.v` in `_CoqProject` and need only the Core2 development.

## Modules and dependencies

| Lean module | Rocq source | Imports |
|---|---|---|
| `Pilot.BackfillArgumentLoan` | `ArgumentLoan.v` | `Pilot.BackfillCore2Examples` |
| `Pilot.BackfillArgumentArity` | `ArgumentArity.v` | `Pilot.BackfillArgumentLoan` |
| `Pilot.BackfillNestedTake` | `NestedTake.v` | `Pilot.BackfillArgumentLoan` |
| `Pilot.BackfillArgumentThird` | `ArgumentThird.v` | the previous two |

The proofs reuse `Core2.reserveFootprints`, `authorizedPendingDisjoint`,
`movingPendingDisjoint`, `authorizeParts`, `authorizedViaField`,
`freshPending`, `readyAtAppend` and the typed `len` and `writer` of
`Core2.Examples`. `Pilot.Loans` is the generated port of the `Syntax.v` loan
definitions. No definition is duplicated from it or from Core0, Core1 or Core2.

## Correspondence limits and divergences

The correspondence was checked by reading both sources and the types that Rocq
`Check` and Lean `#check` print for all 69 names. No tool proves that the
statements mean the same.

1. `NestedTake.example` is `exampleProgram`, because `example` is a Lean
   keyword. Other names change from snake case to lower camel case.
2. `read_typed` and `read_slot` take their table implicitly in Rocq. `readTyped`
   and `readSlot` take it explicitly. The other statements keep the source binder
   order.
3. `In` is list membership, `combine` is `List.zip`, `nth_error xs n` is
   `xs[n]?`, `int_val` is `.int` and `Z.eqb` is `Int` `BEq`.
4. Proof scripts are new. The tactics `expose_second`, `open_call` and
   `open_arg` are not ported. Rejection theorems use direct case analysis.
5. The divergences in `BackfillCore1.md` and `BackfillCore2.md` carry over,
   including the split `StmtType.refCall` premise and the indexed `ExprType`.
6. The result theorems hold for every `Int`. `differentRootResult` and
   `thirdDisjointResult` split on the sign of `a`, as `destruct a` does in Rocq.

These theorems are about the typing and replay of this model. They say nothing
about the compiler, the interpreter or `.and` source. The rejection theorems
reject the stated programs, not every aliasing program.

## Remaining loan obligations

`NestedLoans.v` covers arbitrary call depth over `CallGraph`. It depends on
`CallGraph.v`, `GraphCheck.v`, `GraphCall.v`, `GraphForward.v`,
`GraphNested.v`, `Effects.v` and `CallCases.v`, which have no complete Lean
declaration map. `OriginOrder.v` (the order on origin environments) depends on
`Origins.v` and `Witness.v`; `Pilot.Origins` and `Pilot.Witness` port parts of
those. Its port and declaration map are in
[`BackfillOriginOrder.md`](BackfillOriginOrder.md).

## Checks

`Pilot.lean` imports the four modules and `Replay.lean` requires their theorems
by name. `Pilot.BackfillStatements` restates six of them from the Rocq source,
so a same-name weakening of those six fails `lake build`. The other new roots
have no statement contract. `port.py` maps the four `audited` tuples member by
member and `inputs.sha256` pins the four proof files and four audit files.

On 2026-12-23, `#print axioms` on the 38 new theorem roots reported only
`propext` and `Quot.sound`, or nothing. Six one-time mutations of a scratch
copy failed to build: a reading callee in place of the writer in `mutate`, a
swapped caller result, a shared lend in place of a mutable one, an overlapping
root claimed disjoint, a same-name weakening of `sameRootRejected`, and a
reservation that ignores earlier lends. They are not part of `negative.sh`.

## Declaration map

### `Core0.ArgumentLoan` (16)

```text
Core0.ArgumentLoan.argument_protected -> Core2.ArgumentLoan.argumentProtected
Core0.ArgumentLoan.operands -> Core2.ArgumentLoan.operands
Core0.ArgumentLoan.borrowed -> Core2.ArgumentLoan.borrowed
Core0.ArgumentLoan.mutate -> Core2.ArgumentLoan.mutate
Core0.ArgumentLoan.snapshot -> Core2.ArgumentLoan.snapshot
Core0.ArgumentLoan.shared_then_read -> Core2.ArgumentLoan.sharedThenRead
Core0.ArgumentLoan.writer_inputs -> Core2.ArgumentLoan.writerInputs
Core0.ArgumentLoan.copy_then_write -> Core2.ArgumentLoan.copyThenWrite
Core0.ArgumentLoan.shared_then_write_rejected -> Core2.ArgumentLoan.sharedThenWriteRejected
Core0.ArgumentLoan.two_pairs -> Core2.ArgumentLoan.twoPairs
Core0.ArgumentLoan.borrow_take -> Core2.ArgumentLoan.borrowTake
Core0.ArgumentLoan.disjoint_move -> Core2.ArgumentLoan.disjointMove
Core0.ArgumentLoan.shared_then_move_rejected -> Core2.ArgumentLoan.sharedThenMoveRejected
Core0.ArgumentLoan.keep_first -> Core2.ArgumentLoan.keepFirst
Core0.ArgumentLoan.copy_program -> Core2.ArgumentLoan.copyProgram
Core0.ArgumentLoan.copy_result -> Core2.ArgumentLoan.copyResult
```

### `Core0.ArgumentArity` (14)

```text
Core0.ArgumentArity.planned_lend -> Core2.ArgumentArity.plannedLend
Core0.ArgumentArity.owned_operand_typed -> Core2.ArgumentArity.ownedOperandTyped
Core0.ArgumentArity.operand_reservation -> Core2.ArgumentArity.operandReservation
Core0.ArgumentArity.nested_mut_disjoint -> Core2.ArgumentArity.nestedMutDisjoint
Core0.ArgumentArity.shared_writer_any_arity -> Core2.ArgumentArity.sharedWriterAnyArity
Core0.ArgumentArity.three_slots -> Core2.ArgumentArity.threeSlots
Core0.ArgumentArity.extra -> Core2.ArgumentArity.extra
Core0.ArgumentArity.three_slot_writer -> Core2.ArgumentArity.threeSlotWriter
Core0.ArgumentArity.three_slot_reader -> Core2.ArgumentArity.threeSlotReader
Core0.ArgumentArity.middle_args -> Core2.ArgumentArity.middleArgs
Core0.ArgumentArity.middle_slots -> Core2.ArgumentArity.middleSlots
Core0.ArgumentArity.middle_call -> Core2.ArgumentArity.middleCall
Core0.ArgumentArity.middle_conflict -> Core2.ArgumentArity.middleConflict
Core0.ArgumentArity.middle_disjoint -> Core2.ArgumentArity.middleDisjoint
```

### `Core0.NestedTake` (17)

```text
Core0.NestedTake.read_int -> Core2.NestedTake.readInt
Core0.NestedTake.consume -> Core2.NestedTake.consume
Core0.NestedTake.select_value -> Core2.NestedTake.selectValue
Core0.NestedTake.functions2 -> Core2.NestedTake.functions2
Core0.NestedTake.second -> Core2.NestedTake.second
Core0.NestedTake.nested_arg -> Core2.NestedTake.nestedArg
Core0.NestedTake.example -> Core2.NestedTake.exampleProgram
Core0.NestedTake.read_typed -> Core2.NestedTake.readTyped
Core0.NestedTake.read_slot -> Core2.NestedTake.readSlot
Core0.NestedTake.functions_typed -> Core2.NestedTake.functionsTyped
Core0.NestedTake.after_move -> Core2.NestedTake.afterMove
Core0.NestedTake.outer_grants -> Core2.NestedTake.outerGrants
Core0.NestedTake.outer_inputs -> Core2.NestedTake.outerInputs
Core0.NestedTake.inner_inputs -> Core2.NestedTake.innerInputs
Core0.NestedTake.different_root_typed -> Core2.NestedTake.differentRootTyped
Core0.NestedTake.same_root_rejected -> Core2.NestedTake.sameRootRejected
Core0.NestedTake.different_root_result -> Core2.NestedTake.differentRootResult
```

### `Core0.ArgumentThird` (22)

```text
Core0.ArgumentThird.nested_change_disjoint -> Core2.ArgumentThird.nestedChangeDisjoint
Core0.ArgumentThird.third_outer -> Core2.ArgumentThird.thirdOuter
Core0.ArgumentThird.third_functions -> Core2.ArgumentThird.thirdFunctions
Core0.ArgumentThird.second_root -> Core2.ArgumentThird.secondRoot
Core0.ArgumentThird.third_grants -> Core2.ArgumentThird.thirdGrants
Core0.ArgumentThird.third_writer -> Core2.ArgumentThird.thirdWriter
Core0.ArgumentThird.store_third -> Core2.ArgumentThird.storeThird
Core0.ArgumentThird.third_example -> Core2.ArgumentThird.thirdExample
Core0.ArgumentThird.third_outer_typed -> Core2.ArgumentThird.thirdOuterTyped
Core0.ArgumentThird.third_functions_typed -> Core2.ArgumentThird.thirdFunctionsTyped
Core0.ArgumentThird.third_outer_inputs -> Core2.ArgumentThird.thirdOuterInputs
Core0.ArgumentThird.second_writer_inputs -> Core2.ArgumentThird.secondWriterInputs
Core0.ArgumentThird.second_writer_typed -> Core2.ArgumentThird.secondWriterTyped
Core0.ArgumentThird.store_third_typed -> Core2.ArgumentThird.storeThirdTyped
Core0.ArgumentThird.third_disjoint_typed -> Core2.ArgumentThird.thirdDisjointTyped
Core0.ArgumentThird.third_disjoint_result -> Core2.ArgumentThird.thirdDisjointResult
Core0.ArgumentThird.third_plan -> Core2.ArgumentThird.thirdPlan
Core0.ArgumentThird.third_same_root_rejected -> Core2.ArgumentThird.thirdSameRootRejected
Core0.ArgumentThird.saved -> Core2.ArgumentThird.saved
Core0.ArgumentThird.sequenced -> Core2.ArgumentThird.sequenced
Core0.ArgumentThird.sequenced_typed -> Core2.ArgumentThird.sequencedTyped
Core0.ArgumentThird.sequenced_result -> Core2.ArgumentThird.sequencedResult
```

# LastCases (#268)

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

[Graphs](Pilot/BackfillLastCasesGraphs.lean), [proofs](Pilot/BackfillLastCasesProofs.lean)
and [contract checks](Pilot/BackfillLastCasesStatements.lean) cover 21 definitions
and 19 statements. The four local Rocq tactics expand into proof steps.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/LastCases.v` | `34da511f587442b37347938c2e8f6336f82e440d` | `616cba6d2993f61e367016cca6ee3bd6006ce13a0b5ada5bd4dc4dd8ee6625f1` |

## Declaration map

### `Core0.LastCases` (40)

```text
Core0.LastCases.watch -> Core0.LastCases.watch
Core0.LastCases.clear -> Core0.LastCases.clear
Core0.LastCases.ret -> Core0.LastCases.ret
Core0.LastCases.graph -> Core0.LastCases.graph
Core0.LastCases.last_use -> Core0.LastCases.lastUse
Core0.LastCases.lies -> Core0.LastCases.lies
Core0.LastCases.no_end -> Core0.LastCases.noEnd
Core0.LastCases.restored -> Core0.LastCases.restored
Core0.LastCases.last_use_checks -> Core0.LastCases.lastUseChecks
Core0.LastCases.cleanup_changes_slot -> Core0.LastCases.cleanupChangesSlot
Core0.LastCases.forged_last -> Core0.LastCases.forgedLast
Core0.LastCases.still_live -> Core0.LastCases.stillLive
Core0.LastCases.chain -> Core0.LastCases.chain
Core0.LastCases.reassigned -> Core0.LastCases.reassigned
Core0.LastCases.saved -> Core0.LastCases.saved
Core0.LastCases.join -> Core0.LastCases.join
Core0.LastCases.cross_call -> Core0.LastCases.crossCall
Core0.LastCases.reassignment_bad -> Core0.LastCases.reassignmentBad
Core0.LastCases.overwritten_slot -> Core0.LastCases.overwrittenSlot
Core0.LastCases.one_arm_bad -> Core0.LastCases.oneArmBad
Core0.LastCases.saved_fall_bad -> Core0.LastCases.savedFallBad
Core0.LastCases.saved_break_bad -> Core0.LastCases.savedBreakBad
Core0.LastCases.cannot_delegate_writer -> Core0.LastCases.cannotDelegateWriter
Core0.LastCases.pair -> Core0.LastCases.pair
Core0.LastCases.pair_value -> Core0.LastCases.pairValue
Core0.LastCases.pair_facts -> Core0.LastCases.pairFacts
Core0.LastCases.pair_store -> Core0.LastCases.pairStore
Core0.LastCases.field -> Core0.LastCases.fieldPlace
Core0.LastCases.replace_pair -> Core0.LastCases.replacePair
Core0.LastCases.change_other -> Core0.LastCases.changeOther
Core0.LastCases.pair_bad -> Core0.LastCases.pairBad
Core0.LastCases.discriminant -> Core0.LastCases.discriminant
Core0.LastCases.indexed_sibling -> Core0.LastCases.indexedSibling
Core0.LastCases.field_sibling -> Core0.LastCases.fieldSibling
Core0.LastCases.pending_write -> Core0.LastCases.pendingWrite
Core0.LastCases.write_projects -> Core0.LastCases.writeProjects
Core0.LastCases.move_projects -> Core0.LastCases.moveProjects
Core0.LastCases.read_projects -> Core0.LastCases.readProjects
Core0.LastCases.owned_exit -> Core0.LastCases.ownedExit
Core0.LastCases.owned_exit_checks -> Core0.LastCases.ownedExitChecks
```

## Proof scope

The certificates use `CallCases.finiteEntry` at bounds 32, 40 and 40.
The rejection proofs use `CallGraph.graphSafety` on the 80-step observations,
through `CallCases.noCertificate` for the integer store and `pairBad` for the
record store. They quantify over every postcondition. Watching the whole
record with a suffix protects both fields. Watching the first field directly
allows a write to its sibling.

`pendingWrite` extracts the live locks from the actual protected scope.
The three projection theorems quantify over arbitrary activations. The
contract checks include the inherited `Live.erasedLast` and `Live.maskExact`
audit roots. The table records a manual translation, not a proof of equivalence.

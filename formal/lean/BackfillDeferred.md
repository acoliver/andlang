# Deferred cleanup backfill

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Source revision `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Deferred.v` | `c812d88b779f53307edfe42721413c2b6bd82ff0` | `d81512476236d5afc62860372f376d7950a1fd6d1a2d330eabaf2d5afe5095b9` |

The definitions and safety proof bodies are reused from inherited `Pilot.Deferred`. `Pilot.BackfillDeferredExamples` ports all ten source examples. `Pilot.BackfillDeferredStatements` independently checks the theorem contracts and is the build target. This map records declaration correspondence; it is not a claim of mechanically checked Rocq-to-Lean equivalence.

## Dependencies

| Lean module | Rocq source | Imports |
|---|---|---|
| `Pilot.Deferred` | `theories/Deferred.v` | `Pilot.Exit` |
| `Pilot.BackfillDeferredExamples` | `theories/Deferred.v` | `Pilot.Deferred` |
| `Pilot.BackfillDeferredStatements` | `theories/Deferred.v` | `Pilot.BackfillDeferredExamples` |

The port reuses `Pilot.Memory`, `Pilot.Ownership`, `Pilot.Exit`, their existing transfer and soundness results, and their store and control-flow definitions.

## Declaration map

### `Core0.Deferred` (26)

```text
Core0.Deferred.action -> Core0.Deferred.Action
    constructors: ReadAt=readAt TakeAt=takeAt SetInt=setInt
Core0.Deferred.register -> Core0.Deferred.register
Core0.Deferred.build -> Core0.Deferred.build
Core0.Deferred.lifo -> Core0.Deferred.lifo
Core0.Deferred.perform -> Core0.Deferred.perform
Core0.Deferred.enabled -> Core0.Deferred.Enabled
    constructors: ReadOK=readOK TakeOK=takeOK SetOK=setOK
Core0.Deferred.checked -> Core0.Deferred.Checked
    constructors: Empty=empty Cons=cons
Core0.Deferred.execute -> Core0.Deferred.execute
Core0.Deferred.action_sound -> Core0.Deferred.actionSound
Core0.Deferred.execute_sound -> Core0.Deferred.executeSound
Core0.Deferred.leave -> Core0.Deferred.leave
Core0.Deferred.defer_safety -> Core0.Deferred.deferSafety
Core0.Deferred.Examples.p -> Core0.Deferred.Examples.p
Core0.Deferred.Examples.M -> Core0.Deferred.Examples.M
Core0.Deferred.Examples.r -> Core0.Deferred.Examples.r
Core0.Deferred.Examples.reverse_on_break -> Core0.Deferred.Examples.reverseOnBreak
Core0.Deferred.Examples.current_store -> Core0.Deferred.Examples.currentStore
Core0.Deferred.Examples.protects_return -> Core0.Deferred.Examples.protectsReturn
Core0.Deferred.Examples.no_derivation -> Core0.Deferred.Examples.noDerivation
Core0.Deferred.Examples.checked_write -> Core0.Deferred.Examples.checkedWrite
Core0.Deferred.Examples.read_before_move -> Core0.Deferred.Examples.readBeforeMove
Core0.Deferred.Examples.move_before_read -> Core0.Deferred.Examples.moveBeforeRead
Core0.Deferred.Examples.writes -> Core0.Deferred.Examples.writes
Core0.Deferred.Examples.own_loan -> Core0.Deferred.Examples.ownLoan
Core0.Deferred.Examples.outer_loan -> Core0.Deferred.Examples.outerLoan
Core0.Deferred.Examples.no_loan -> Core0.Deferred.Examples.noLoan
```

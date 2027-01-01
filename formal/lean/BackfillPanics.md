# Panic and abort backfill (#268)

Base `a8975bf79a3a300b960ae67e142b5640afc2c364`. Lean `4.10.0`.

This ports all 30 declarations in `theories/Panics.v`. The existing
`Core2.IndexSoundness.checkedRun` proves the index control case, while
`Core0.IndexExamples` supplies the five shared fixtures from the separate
IndexExamples port. Panics has no duplicate definitions of those fixtures.

## Pinned source

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Panics.v` | `db8ef6b625c5b46b89d8eeaccdd5018dd0c36aa2` | `2f431c521b0cd31dab59e3dd384d3cb58282639852bd39329918d9ed2d1130f9` |

## Modules and audit mapping

| Lean module | Rocq source | Imports |
|---|---|---|
| `Pilot.BackfillPanics` | machine, types, fixtures and fault specification | `Pilot.Destruction`, `Pilot.BackfillIndex`, `Pilot.BackfillIndexExamples` |
| `Pilot.BackfillPanicsProofs` | seven lemmas/theorems and eight examples | `Pilot.BackfillPanics`, `Pilot.BackfillIndexSoundness` |
| `Pilot.BackfillPanicsStatements` | statement contracts | `Pilot.BackfillPanicsProofs` |

`formal/port.py` maps both members of the existing
`theories/PanicsAssumptions.v` `audited` tuple to `Core0.Panics.abortSafety`
and `Core0.Panics.panicExact`. `Replay.lean` explicitly requires both names
and all other Panics proof declarations.

## Declaration map

### `Core0.Panics` (30)

```text
Core0.Panics.reason -> Core0.Panics.Reason
  constructors: Explicit=explicit Assertion=assertion BadIndex=badIndex HookPanic=hookPanic
Core0.Panics.instruction -> Core0.Panics.Instruction
  constructors: Raise=raise Assert=assert CheckIndex=checkIndex Cleanup=cleanup DropEvent=dropEvent
Core0.Panics.result -> Core0.Panics.Result
  constructors: Resume=resume Aborted=aborted Stuck=stuck
Core0.Panics.one -> Core0.Panics.one
Core0.Panics.execute -> Core0.Panics.execute
Core0.Panics.typed -> Core0.Panics.Typed
  constructors: TRaise=tRaise TAssert=tAssert TIndex=tIndex TDrop=tDrop TCleanup=tCleanup
Core0.Panics.path -> Core0.Panics.Path
  constructors: Stop=stop Next=next
Core0.Panics.defined -> Core0.Panics.defined
Core0.Panics.safe -> Core0.Panics.safe
Core0.Panics.one_safe -> Core0.Panics.oneSafe
Core0.Panics.path_safe -> Core0.Panics.pathSafe
Core0.Panics.append_run -> Core0.Panics.appendRun
Core0.Panics.abort_stops -> Core0.Panics.abortStops
Core0.Panics.index_exit -> Core0.Panics.indexExit
Core0.Panics.index_defined -> Core0.Panics.indexDefined
Core0.Panics.abort_safety -> Core0.Panics.abortSafety
Core0.Panics.Examples.start -> Core0.Panics.Examples.start
Core0.Panics.Examples.pending -> Core0.Panics.Examples.pending
Core0.Panics.Examples.bad_cleanup_is_stuck -> Core0.Panics.Examples.badCleanupIsStuck
Core0.Panics.Examples.no_unwind -> Core0.Panics.Examples.noUnwind
Core0.Panics.Examples.exact_boundary -> Core0.Panics.Examples.exactBoundary
Core0.Panics.Examples.slots -> Core0.Panics.Examples.slots
Core0.Panics.Examples.clean -> Core0.Panics.Examples.clean
Core0.Panics.Examples.abort_in_drop -> Core0.Panics.Examples.abortInDrop
Core0.Panics.Examples.normal_cleanup -> Core0.Panics.Examples.normalCleanup
Core0.Panics.stale_projects_to_stuck -> Core0.Panics.staleProjectsToStuck
Core0.Panics.bounds_projects_to_abort -> Core0.Panics.boundsProjectsToAbort
Core0.Panics.out_of_fuel_is_stuck -> Core0.Panics.outOfFuelIsStuck
Core0.Panics.fault -> Core0.Panics.fault
Core0.Panics.panic_exact -> Core0.Panics.panicExact
```

## Scope

The proof ports use no additional premise, axiom, projection, `sorry`, or
unsafe evaluation. They reason over the model and imported, independently
replayed index soundness theorem, not compiler execution. The separate
IndexExamples table carries its own one-to-one source map and source pin.

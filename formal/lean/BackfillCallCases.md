# CallCases backfill (#268)

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

[Fixtures](Pilot/BackfillCallCases.lean), [proofs](Pilot/BackfillCallCasesProofs.lean)
and [signature checks](Pilot/BackfillCallCasesStatements.lean) cover 21 definitions
and 18 lemmas and examples from [CallCases.v](../theories/CallCases.v).

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/CallCases.v` | `a43d0d45623f963237b2bbc903a4670f9f3810a5` | `5e7109493d2ad96bce6850e4deb772e939a4194b633d519abeffbb91b48a4009` |

## Declaration map

### `Core0.CallCases` (39)

```text
Core0.CallCases.unit -> Core0.CallCases.unit
Core0.CallCases.descriptor -> Core0.CallCases.descriptor
Core0.CallCases.plain -> Core0.CallCases.plain
Core0.CallCases.no_inputs -> Core0.CallCases.noInputs
Core0.CallCases.nested -> Core0.CallCases.nested
Core0.CallCases.seven -> Core0.CallCases.seven
Core0.CallCases.finite_entry -> Core0.CallCases.finiteEntry
Core0.CallCases.nested_checks -> Core0.CallCases.nestedChecks
Core0.CallCases.never -> Core0.CallCases.never
Core0.CallCases.run -> Core0.CallCases.run
Core0.CallCases.callee_first -> Core0.CallCases.calleeFirst
Core0.CallCases.no_unwinding -> Core0.CallCases.noUnwinding
Core0.CallCases.x -> Core0.CallCases.x
Core0.CallCases.initial -> Core0.CallCases.initial
Core0.CallCases.full -> Core0.CallCases.full
Core0.CallCases.view -> Core0.CallCases.view
Core0.CallCases.via -> Core0.CallCases.via
Core0.CallCases.lend -> Core0.CallCases.lend
Core0.CallCases.returning -> Core0.CallCases.returning
Core0.CallCases.gs -> Core0.CallCases.gs
Core0.CallCases.view_inputs -> Core0.CallCases.viewInputs
Core0.CallCases.int_result -> Core0.CallCases.intResult
Core0.CallCases.returned_view_checks -> Core0.CallCases.returnedViewChecks
Core0.CallCases.view_after_cleanup -> Core0.CallCases.viewAfterCleanup
Core0.CallCases.overwrite -> Core0.CallCases.overwrite
Core0.CallCases.saved_origin_protected -> Core0.CallCases.savedOriginProtected
Core0.CallCases.matches_initial -> Core0.CallCases.matchesInitial
Core0.CallCases.no_certificate -> Core0.CallCases.noCertificate
Core0.CallCases.cannot_write_returned_origin -> Core0.CallCases.cannotWriteReturnedOrigin
Core0.CallCases.receiver -> Core0.CallCases.receiver
Core0.CallCases.argument_reader -> Core0.CallCases.argumentReader
Core0.CallCases.two_phase -> Core0.CallCases.twoPhase
Core0.CallCases.nested_read -> Core0.CallCases.nestedRead
Core0.CallCases.nested_writer -> Core0.CallCases.nestedWriter
Core0.CallCases.receiver_inputs -> Core0.CallCases.receiverInputs
Core0.CallCases.reader_inputs -> Core0.CallCases.readerInputs
Core0.CallCases.nested_read_checks -> Core0.CallCases.nestedReadChecks
Core0.CallCases.loops -> Core0.CallCases.loops
Core0.CallCases.loop_trace -> Core0.CallCases.loopTrace
```

## Proofs and scope

`run` observes `CallGraph.decode` for 80 steps. The positive certificates use
`Effects.pre` with the source bounds 36, 32 and 42. Lean reduces the decoder
and `Effects.checks` by definitional equality in place of the Rocq proof tactics
`tick` and `steps`. `Effects.finiteClosed` supplies the invariant for arbitrary
programs, postconditions, entry points, facts and bounds. Both rejection
proofs apply `CallGraph.graphSafety` through `noCertificate` for every
postcondition. The declaration map records a manual translation. It does not
prove equivalence across proof assistants.

## Verification and integration

`lake build Pilot.BackfillCallGraphStatements Pilot.BackfillCallCasesStatements`
checks both imports. A separate kernel replay over `Std` checked both module
closures and required the 18 CallCases theorems and `Core0.CallGraph.graphSafety`.
The transitive assumptions were `propext`, `Quot.sound` and `Classical.choice`.

`Pilot.lean` imports both statement modules. `Replay.lean` requires the proof
roots. `port.py` maps all nine members of `CallCasesAssumptions.v`: three
from [Effects](BackfillEffects.md), one from [CallGraph](BackfillCallGraph.md)
and five from CallCases. `inputs.sha256` pins the source inputs.

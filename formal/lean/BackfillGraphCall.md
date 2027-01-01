# GraphCall backfill (#268)

Base `110b57f2760f278610dd6b93ab4e5e05b228bb92`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphCall.v` | `a009e08c9f3157aec245468c8517660dd2c52505` | `ec25deaf6cac4c7175eae91842ffa60f84970d0bfc77b1fe8008111ef57f25db` |

## Declaration map

### `Core0.GraphCall` (72)

```text
Core0.GraphCall.shiftL -> Core0.GraphCall.shiftL
Core0.GraphCall.overlaps_local -> Core0.GraphCall.overlapsLocal
Core0.GraphCall.clear_shift -> Core0.GraphCall.clearShift
Core0.GraphCall.clear_app -> Core0.GraphCall.clearApp
Core0.GraphCall.somes -> Core0.GraphCall.somes
Core0.GraphCall.install_live -> Core0.GraphCall.installLive
Core0.GraphCall.install_name -> Core0.GraphCall.installName
Core0.GraphCall.somes_map -> Core0.GraphCall.somesMap
Core0.GraphCall.exclusions_app -> Core0.GraphCall.exclusionsApp
Core0.GraphCall.exclusions_skip -> Core0.GraphCall.exclusionsSkip
Core0.GraphCall.shiftg -> Core0.GraphCall.shiftg
Core0.GraphCall.shiftG -> Core0.GraphCall.shiftG
Core0.GraphCall.sym_reserve -> Core0.GraphCall.symReserve
Core0.GraphCall.reserve_shift -> Core0.GraphCall.reserveShift
Core0.GraphCall.somes_nth -> Core0.GraphCall.somesNth
Core0.GraphCall.compat -> Core0.GraphCall.compat
Core0.GraphCall.pairwise -> Core0.GraphCall.pairwise
Core0.GraphCall.pairwise_spec -> Core0.GraphCall.pairwiseSpec
Core0.GraphCall.ready_b -> Core0.GraphCall.readyB
Core0.GraphCall.mode_eqb -> Core0.GraphCall.modeEqB
Core0.GraphCall.aligned -> Core0.GraphCall.aligned
Core0.GraphCall.aligned_spec -> Core0.GraphCall.alignedSpec
Core0.GraphCall.sym_inputs -> Core0.GraphCall.symInputs
Core0.GraphCall.subplace_nil -> Core0.GraphCall.subplaceNil
Core0.GraphCall.may_use_own -> Core0.GraphCall.mayUseOwn
Core0.GraphCall.sym_inputs_sound -> Core0.GraphCall.symInputsSound
Core0.GraphCall.arg_atom -> Core0.GraphCall.argAtom
Core0.GraphCall.arg_atom_sound -> Core0.GraphCall.argAtomSound
Core0.GraphCall.gather_ok -> Core0.GraphCall.gatherOk
Core0.GraphCall.sinkG -> Core0.GraphCall.sinkG
Core0.GraphCall.call_ok -> Core0.GraphCall.callOk
Core0.GraphCall.node2_ok -> Core0.GraphCall.node2Ok
Core0.GraphCall.sinkG_public -> Core0.GraphCall.sinkGPublic
Core0.GraphCall.I0 -> Core0.GraphCall.I0
Core0.GraphCall.C0 -> Core0.GraphCall.C0
Core0.GraphCall.fr -> Core0.GraphCall.fr
Core0.GraphCall.hold -> Core0.GraphCall.hold
Core0.GraphCall.final -> Core0.GraphCall.final
Core0.GraphCall.inv -> Core0.GraphCall.Inv
  constructors: IAt=iAt IAtom=iAtom IDeliver=iDeliver IReturn=iReturn ICall=iCall IGather=iGather IArg=iArg IArgVal=iArgVal
Core0.GraphCall.J -> Core0.GraphCall.J
Core0.GraphCall.I -> Core0.GraphCall.I
Core0.GraphCall.C -> Core0.GraphCall.C
Core0.GraphCall.frame_stable -> Core0.GraphCall.frameStable
Core0.GraphCall.give_fn -> Core0.GraphCall.giveFn
Core0.GraphCall.validate_fn2 -> Core0.GraphCall.validateFn2
Core0.GraphCall.validated_fn2 -> Core0.GraphCall.validatedFn2
Core0.GraphCall.give_main -> Core0.GraphCall.giveMain
Core0.GraphCall.validate2 -> Core0.GraphCall.validate2
Core0.GraphCall.validated2_certified -> Core0.GraphCall.validated2Certified
Core0.GraphCall.Controls.bump -> Core0.GraphCall.Controls.bump
Core0.GraphCall.Controls.pair -> Core0.GraphCall.Controls.pair
Core0.GraphCall.Controls.x -> Core0.GraphCall.Controls.x
Core0.GraphCall.Controls.y -> Core0.GraphCall.Controls.y
Core0.GraphCall.Controls.call0 -> Core0.GraphCall.Controls.call0
Core0.GraphCall.Controls.body -> Core0.GraphCall.Controls.body
Core0.GraphCall.Controls.graph_with -> Core0.GraphCall.Controls.graphWith
Core0.GraphCall.Controls.fns -> Core0.GraphCall.Controls.fns
Core0.GraphCall.Controls.graph -> Core0.GraphCall.Controls.graph
Core0.GraphCall.Controls.evidence -> Core0.GraphCall.Controls.evidence
Core0.GraphCall.Controls.main_rows -> Core0.GraphCall.Controls.mainRows
Core0.GraphCall.Controls.check -> Core0.GraphCall.Controls.check
Core0.GraphCall.Controls.accepted -> Core0.GraphCall.Controls.accepted
Core0.GraphCall.Controls.certified_graph -> Core0.GraphCall.Controls.certifiedGraph
Core0.GraphCall.Controls.runs -> Core0.GraphCall.Controls.runs
Core0.GraphCall.Controls.move_while_lent -> Core0.GraphCall.Controls.moveWhileLent
Core0.GraphCall.Controls.lend_uninitialized -> Core0.GraphCall.Controls.lendUninitialized
Core0.GraphCall.Controls.aliased_exclusive -> Core0.GraphCall.Controls.aliasedExclusive
Core0.GraphCall.Controls.rows_y -> Core0.GraphCall.Controls.rowsY
Core0.GraphCall.Controls.check_y -> Core0.GraphCall.Controls.checkY
Core0.GraphCall.Controls.alias_boundary -> Core0.GraphCall.Controls.aliasBoundary
Core0.GraphCall.Controls.move_boundary -> Core0.GraphCall.Controls.moveBoundary
Core0.GraphCall.Controls.shared_callee_write -> Core0.GraphCall.Controls.sharedCalleeWrite
```

## Scope

`Pilot.BackfillGraphCallCore` proves the reservation and loan lemmas on
`Core1.Layout` and `Core2.reserve`. `Pilot.BackfillGraphCallInputs` checks
activation before and after gathering, using `GraphCheck` inference and the
inherited access rules. `Pilot.BackfillGraphCallFrame` covers the eight
invariant cases against `CallGraph.decode` and `Modular.route`. The three
Stable section abbreviations take their section variables as arguments.

`Pilot.BackfillGraphCallMain` links validated functions and main. Acceptance
alone implies `CallGraph.certified` with the specified result shape and final
facts. The controls include both sides of the alias and move boundaries.
`Pilot.BackfillGraphCallStatements` restates all 29 propositions independently.
`Replay.lean` requires all 29 theorem names, including the 15 members of
`GraphCallAssumptions.audited`. The table records manual correspondences.
Replay checks Lean proofs and does not establish cross-language equivalence.

`somesMap` uses independent universes for its input and output. `somes`,
`somesMap` and `somesNth` accept types such as `Prop` but cannot use a
proposition such as `True` as the element type. The same restriction applies
to `somesIndex`, `somesIn` and `inSomes` in the dependent validators.

## Verification

Run in `formal/lean` with Lean 4.10.0:

```sh
lean --run Port.lean ../pilot
lake build Pilot.BackfillGraphCallStatements Pilot
lake env lean --run Replay.lean
```

# GraphView backfill (#268)

Base `71c27a9b5ff18f0db47d7d0cf92dcb939c5cdbd2`. Lean `4.10.0`.
The source first appeared in `ddcefac45b9fb0b8bcd12412968557815fd704b6`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphView.v` | `fa62b4ff788c063ed88a8d99933772d70531f20e` | `1c8fe99be81ddaf5ad95816d4d04f020c456a7b7706d7b689f857d72f45cc853` |

## Declaration map

### `Core0.GraphView` (58)

```text
Core0.GraphView.paths_of -> Core0.GraphView.pathsOf
Core0.GraphView.paths_of_complete -> Core0.GraphView.pathsOfComplete
Core0.GraphView.selectorb -> Core0.GraphView.selectorB
Core0.GraphView.existsb_nat -> Core0.GraphView.existsbNat
Core0.GraphView.selectorb_spec -> Core0.GraphView.selectorBSpec
Core0.GraphView.nodupb -> Core0.GraphView.noDupB
Core0.GraphView.nodupb_spec -> Core0.GraphView.noDupBSpec
Core0.GraphView.borrowed_with -> Core0.GraphView.borrowedWith
Core0.GraphView.valid_originb -> Core0.GraphView.validOriginB
Core0.GraphView.valid_originb_spec -> Core0.GraphView.validOriginBSpec
Core0.GraphView.vfp -> Core0.GraphView.viewFootprint
Core0.GraphView.origin_locks_real -> Core0.GraphView.originLocksReal
Core0.GraphView.origin_locks_some -> Core0.GraphView.originLocksSome
Core0.GraphView.view_ok -> Core0.GraphView.viewOk
Core0.GraphView.view_cont -> Core0.GraphView.viewCont
Core0.GraphView.view_back -> Core0.GraphView.viewBack
Core0.GraphView.callee_grants -> Core0.GraphView.calleeGrants
Core0.GraphView.callee_view -> Core0.GraphView.calleeView
Core0.GraphView.finV -> Core0.GraphView.finV
Core0.GraphView.view_call -> Core0.GraphView.viewCall
Core0.GraphView.node6_ok -> Core0.GraphView.node6Ok
Core0.GraphView.FR [section=Frame6; byte=12879] -> Core0.GraphView.Frame6.FR
Core0.GraphView.I [section=Frame6; byte=12931] -> Core0.GraphView.Frame6.I
Core0.GraphView.C [section=Frame6; byte=12960] -> Core0.GraphView.Frame6.C
Core0.GraphView.FR#2 [section=Stable6; byte=18236] -> Core0.GraphView.Stable6.FR
Core0.GraphView.I#2 [section=Stable6; byte=18288] -> Core0.GraphView.Stable6.I
Core0.GraphView.C#2 [section=Stable6; byte=18317] -> Core0.GraphView.Stable6.C
Core0.GraphView.ctx6 -> Core0.GraphView.Ctx6
  constructors: CTop6=cTop6 CArg6=cArg6 CArgV6=cArgV6
Core0.GraphView.inv6 -> Core0.GraphView.Inv6
  constructors: SAt=sAt SCompute=sCompute SComputeV=sComputeV SDeliver=sDeliver SReturn=sReturn SView=sView SFall=sFall SGather=sGather SGatherV=sGatherV
Core0.GraphView.ctx6_settled -> Core0.GraphView.ctx6Settled
Core0.GraphView.J -> Core0.GraphView.Stable6.J
Core0.GraphView.CU -> Core0.GraphView.Stable6.CU
Core0.GraphView.SAt' -> Core0.GraphView.Stable6.SAt'
Core0.GraphView.CArg' -> Core0.GraphView.Stable6.CArg'
Core0.GraphView.CArgV' -> Core0.GraphView.Stable6.CArgV'
Core0.GraphView.call_reserve -> Core0.GraphView.callReserve
Core0.GraphView.frame6_stable -> Core0.GraphView.frame6Stable
Core0.GraphView.validate6_fn -> Core0.GraphView.validate6Fn
Core0.GraphView.validated6_fn -> Core0.GraphView.validated6Fn
Core0.GraphView.validate6 -> Core0.GraphView.validate6
Core0.GraphView.validated6_certified -> Core0.GraphView.validated6Certified
Core0.GraphView.Controls.pair_ty -> Core0.GraphView.Controls.pairTy
Core0.GraphView.Controls.pick -> Core0.GraphView.Controls.pick
Core0.GraphView.Controls.x -> Core0.GraphView.Controls.x
Core0.GraphView.Controls.body -> Core0.GraphView.Controls.body
Core0.GraphView.Controls.graph_with -> Core0.GraphView.Controls.graphWith
Core0.GraphView.Controls.graph -> Core0.GraphView.Controls.graph
Core0.GraphView.Controls.view -> Core0.GraphView.Controls.view
Core0.GraphView.Controls.evidence -> Core0.GraphView.Controls.evidence
Core0.GraphView.Controls.init -> Core0.GraphView.Controls.init
Core0.GraphView.Controls.main_rows -> Core0.GraphView.Controls.mainRows
Core0.GraphView.Controls.check -> Core0.GraphView.Controls.check
Core0.GraphView.Controls.accepted -> Core0.GraphView.Controls.accepted
Core0.GraphView.Controls.certified_graph -> Core0.GraphView.Controls.certifiedGraph
Core0.GraphView.Controls.runs -> Core0.GraphView.Controls.runs
Core0.GraphView.Controls.view_boundary -> Core0.GraphView.Controls.viewBoundary
Core0.GraphView.Controls.every_selection -> Core0.GraphView.Controls.everySelection
Core0.GraphView.Controls.needs_views -> Core0.GraphView.Controls.needsViews
```

## Repeated section abbreviations

The source has 58 entries: 21 definitions, 3 fixpoints, 2 inductives, 11 abbreviations, 12 lemmas, 4 theorems and 5 examples. `Frame6` and `Stable6` each declare `FR`, `I` and `C`. The six declaration-map entries retain the scanner's existing `#2` identities and add the source section and the UTF-8 name offset. Rocq omits the section in the glob. The scanner resolves uses inside the declaring section, after the abbreviation and before its `End`. Linked verification requires each offset to identify the named declaration in the real glob; swaps and omissions therefore fail instead of silently pairing by name.

## Semantics and limits

Import `Pilot.BackfillGraphViewMain` for the validator, certification theorem and controls. `viewCall` checks the declared origins, reserves the plain arguments and checks readiness before and after evaluating the original arguments. `finV` requires a caller row for every legal selection. `viewBack` uses `GraphScope.rplaceSext` to relate the selected path to the actual grant target. The footprint still protects every origin. `calleeView` supplies the locks and a return scope for any caller scope.

`Ctx6` keeps nested owned calls separate from the single reservation layer of a view binding. `Inv6` uses `GraphRegion.frame5`, `GraphScope.Level` and `GraphNested.Layers`. `frame6Stable` handles all nine states. It quantifies over the stack, postcondition and exit predicate, with independent value and view return hypotheses for every continuation `X` and a separate lock hypothesis. `validated6Fn` discharges these hypotheses using the saved caller. `validated6Certified` derives `CallGraph.certified` for `GraphCheck.specOf` from successful validation alone via `Modular.link` and `GraphForward.disj`.

The declaration map records a manual translation. It does not establish equivalence between proof assistants. Global imports, replay roots, coverage tooling and manifests are outside the GraphView files.

## Verification

| File in `formal/lean/Pilot/` | Scope |
|---|---|
| `BackfillGraphView.lean` | Selector, origins, footprint, continuations, call and node checks |
| `BackfillGraphViewProofs.lean` | 10 proofs through caller restoration and callee projection |
| `BackfillGraphViewFrame.lean` | Both inductives, section abbreviations, settlement, reservation and stability |
| `BackfillGraphViewMain.lean` | Function and program validators, certification and all 6 controls |
| `BackfillGraphViewStatements.lean` | 21 independently stated proof contracts and 29 additional checks |

From `formal/lean`:

```sh
export PATH=$HOME/.elan/bin:$PATH
lean --version
lake build Pilot.BackfillModular Pilot.BackfillCallGraphStatements Pilot.BackfillGraphNestedStatements \
  Pilot.BackfillGraphScopeStatements Pilot.BackfillGraphRegionMain Pilot.BackfillGraphRegionStatements \
  Pilot.BackfillGraphView Pilot.BackfillGraphViewProofs Pilot.BackfillGraphViewFrame \
  Pilot.BackfillGraphViewMain Pilot.BackfillGraphViewStatements
```

The focused build passed with warnings treated as errors. `#print axioms` on all 21 proofs reported only `propext` and `Quot.sound` where axioms were used. The source pin, all 58 declaration names and kinds, and both constructor lists matched the repository scanners. This check did not run the global replay gate.

The controls check the complete execution result: return value 7, one record holding 3 and 7, and an empty trace. They reject an owner write through a live loan, removal of the unchosen first-field rows, a wrong result path and use of the region-only validator.

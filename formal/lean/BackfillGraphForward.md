# GraphForward backfill (#268)

Base `110b57f2760f278610dd6b93ab4e5e05b228bb92`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphForward.v` | `e77296e3fae276da74626a38f8eede11482b45e3` | `adfb2e5e209d3a1427ae5f1bc96822781954b708a7b60623333b426be7fbb3b4` |

## Declaration map

### `Core0.GraphForward` (89)

```text
Core0.GraphForward.grant_compat -> Core0.GraphForward.grantCompat
Core0.GraphForward.disjoint_grants -> Core0.GraphForward.disjointGrants
Core0.GraphForward.path_overlap_sym -> Core0.GraphForward.pathOverlapSym
Core0.GraphForward.overlaps_sym -> Core0.GraphForward.overlapsSym
Core0.GraphForward.compat_sym -> Core0.GraphForward.compatSym
Core0.GraphForward.reserve_compat -> Core0.GraphForward.reserveCompat
Core0.GraphForward.reserve_disjoint -> Core0.GraphForward.reserveDisjoint
Core0.GraphForward.lookup_installed -> Core0.GraphForward.lookupInstalled
Core0.GraphForward.param_grant -> Core0.GraphForward.paramGrant
Core0.GraphForward.compat_value -> Core0.GraphForward.compatValue
Core0.GraphForward.no_overlap_sub -> Core0.GraphForward.noOverlapSub
Core0.GraphForward.path_overlap_app -> Core0.GraphForward.pathOverlapApp
Core0.GraphForward.overlaps_sub -> Core0.GraphForward.overlapsSub
Core0.GraphForward.overlaps_apart -> Core0.GraphForward.overlapsApart
Core0.GraphForward.src -> Core0.GraphForward.Source
    constructors: Loc=loc Par=param
Core0.GraphForward.rplace -> Core0.GraphForward.rplace
Core0.GraphForward.rvia -> Core0.GraphForward.rvia
Core0.GraphForward.rgrant -> Core0.GraphForward.rgrant
Core0.GraphForward.realG -> Core0.GraphForward.realG
Core0.GraphForward.realL -> Core0.GraphForward.realL
Core0.GraphForward.valid -> Core0.GraphForward.valid
Core0.GraphForward.compat_src -> Core0.GraphForward.compatSource
Core0.GraphForward.valid_par -> Core0.GraphForward.validPar
Core0.GraphForward.par_place -> Core0.GraphForward.parPlace
Core0.GraphForward.local_place -> Core0.GraphForward.localPlaceBound
Core0.GraphForward.compat_real -> Core0.GraphForward.compatReal
Core0.GraphForward.source -> Core0.GraphForward.sourceOf
Core0.GraphForward.lend_ok -> Core0.GraphForward.lendOk
Core0.GraphForward.sym_reserve2 -> Core0.GraphForward.symReserve2
Core0.GraphForward.clear_each -> Core0.GraphForward.clearEach
Core0.GraphForward.valid_pending -> Core0.GraphForward.validPending
Core0.GraphForward.lend_real -> Core0.GraphForward.lendReal
Core0.GraphForward.reserve_real -> Core0.GraphForward.reserveReal
Core0.GraphForward.exclusions_more -> Core0.GraphForward.exclusionsMore
Core0.GraphForward.exclusions_skip_in -> Core0.GraphForward.exclusionsSkipIn
Core0.GraphForward.somes_index -> Core0.GraphForward.somesIndex
Core0.GraphForward.disjoint_somes -> Core0.GraphForward.disjointSomes
Core0.GraphForward.auth_permit -> Core0.GraphForward.authPermit
Core0.GraphForward.ready_src -> Core0.GraphForward.readySrc
Core0.GraphForward.aligned2 -> Core0.GraphForward.aligned2
Core0.GraphForward.aligned2_spec -> Core0.GraphForward.aligned2Spec
Core0.GraphForward.somes_in -> Core0.GraphForward.somesIn
Core0.GraphForward.aligned2_in -> Core0.GraphForward.aligned2In
Core0.GraphForward.ready_b_bound -> Core0.GraphForward.readyBBound
Core0.GraphForward.rplace_bound -> Core0.GraphForward.rplaceBound
Core0.GraphForward.source_clear -> Core0.GraphForward.sourceClear
Core0.GraphForward.sym_inputs2_sound -> Core0.GraphForward.symInputs2Sound
Core0.GraphForward.locs -> Core0.GraphForward.locs
Core0.GraphForward.arg_atom2 -> Core0.GraphForward.argAtom2
Core0.GraphForward.clear_real_local -> Core0.GraphForward.clearRealLocal
Core0.GraphForward.arg_atom2_sound -> Core0.GraphForward.argAtom2Sound
Core0.GraphForward.gather_ok2 -> Core0.GraphForward.gatherOk2
Core0.GraphForward.disj -> Core0.GraphForward.disj
Core0.GraphForward.call3_ok -> Core0.GraphForward.call3Ok
Core0.GraphForward.node3_ok -> Core0.GraphForward.node3Ok
Core0.GraphForward.I3 -> Core0.GraphForward.I3
Core0.GraphForward.C3 -> Core0.GraphForward.C3
Core0.GraphForward.fr3 -> Core0.GraphForward.fr3
Core0.GraphForward.hold3 -> Core0.GraphForward.hold3
Core0.GraphForward.final3 -> Core0.GraphForward.final3
Core0.GraphForward.inv3 -> Core0.GraphForward.Inv3
    constructors: JAt=jAt JAtom=jAtom JDeliver=jDeliver JReturn=jReturn JCall=jCall JGather=jGather JArg=jArg JArgVal=jArgVal
Core0.GraphForward.J -> Core0.GraphForward.J
Core0.GraphForward.I -> Core0.GraphForward.I
Core0.GraphForward.C -> Core0.GraphForward.C
Core0.GraphForward.frame3_stable -> Core0.GraphForward.frame3Stable
Core0.GraphForward.give3_fn -> Core0.GraphForward.give3Fn
Core0.GraphForward.validate3_fn -> Core0.GraphForward.validate3Fn
Core0.GraphForward.validated3_fn -> Core0.GraphForward.validated3Fn
Core0.GraphForward.give3_main -> Core0.GraphForward.give3Main
Core0.GraphForward.validate3 -> Core0.GraphForward.validate3
Core0.GraphForward.validated3_certified -> Core0.GraphForward.validated3Certified
Core0.GraphForward.Controls.two -> Core0.GraphForward.Controls.two
Core0.GraphForward.Controls.x -> Core0.GraphForward.Controls.x
Core0.GraphForward.Controls.y -> Core0.GraphForward.Controls.y
Core0.GraphForward.Controls.z -> Core0.GraphForward.Controls.z
Core0.GraphForward.Controls.body -> Core0.GraphForward.Controls.body
Core0.GraphForward.Controls.graph_with -> Core0.GraphForward.Controls.graphWith
Core0.GraphForward.Controls.forward_to -> Core0.GraphForward.Controls.forwardTo
Core0.GraphForward.Controls.graph -> Core0.GraphForward.Controls.graph
Core0.GraphForward.Controls.two_rows -> Core0.GraphForward.Controls.twoRows
Core0.GraphForward.Controls.evidence -> Core0.GraphForward.Controls.evidence
Core0.GraphForward.Controls.main_rows -> Core0.GraphForward.Controls.mainRows
Core0.GraphForward.Controls.check -> Core0.GraphForward.Controls.check
Core0.GraphForward.Controls.accepted -> Core0.GraphForward.Controls.accepted
Core0.GraphForward.Controls.certified_graph -> Core0.GraphForward.Controls.certifiedGraph
Core0.GraphForward.Controls.runs -> Core0.GraphForward.Controls.runs
Core0.GraphForward.Controls.alias_boundary -> Core0.GraphForward.Controls.aliasBoundary
Core0.GraphForward.Controls.upgrade_boundary -> Core0.GraphForward.Controls.upgradeBoundary
Core0.GraphForward.Controls.caller_alias -> Core0.GraphForward.Controls.callerAlias
```

## Source contracts

The map pairs 46 definitions, inductives, fixpoints and abbreviations with
43 propositions (29 lemmas, 9 theorems and 5 examples). The two inductives
have 10 constructors. `BackfillGraphForwardStatements` restates all 43
propositions and checks 19 additional contracts. All 14 members of
`GraphForwardAssumptions.audited` are among the mapped propositions.
The correspondence is manual. Lean checks the proofs and examples, not
equivalence between languages.

Lean-only declarations: `Core0.GraphForward.getBound`, `Core0.GraphForward.realGrant`, `Core0.GraphForward.realGrants`, `Core0.GraphForward.realLoans`, `Core0.GraphForward.resolvePlace`, `Core0.GraphForward.resolveVia`, `Core0.GraphForward.validSource`.

`rplace`, `rvia`, `rgrant`, `realG` and `realL` accept the full Core2 scope.
They pass its granted component to the existing resolution functions.
Missing grants resolve to `(0, [])` and an empty chain. Validity and
actual authorization are separate checks. `valid` takes a mode/source pair.
The two generic list results use the universe-polymorphic `GraphCall.somes`.
Proof payloads use `PLift` since Lean lists and options take types, not proofs
as element types. The statements exercise both forms.

`reserveCompat` covers every successful `Core2.reserve`, including expression
takes. `symReserve2` rejects expression takes, mismatched lists, invalid
sources and conflicts. The first pending loan may be shared while its grant
retains the requested mode. `aligned2` checks readiness before and after
argument gathering. `symInputs2Sound` requires disjoint realized grants,
without adding a disjointness premise on the outer inputs.

`disj` is the full six-argument modular domain defined by disjoint grants.
`frame3Stable` checks the eight invariant cases against `CallGraph.decode`
with arbitrary return obligations. `validated3Fn` uses that same domain.
`validated3Certified` requires only acceptance. Validation compares the
evidence and function counts before zipping. The postcondition fixes the
result shape and all final facts. The controls check the result 7, the
store 7, 8, 1, the empty trace, both alias and upgrade outcomes and the
caller rejection.

`Pilot` imports the independent contracts. `Replay.lean` requires all 43 proof roots.

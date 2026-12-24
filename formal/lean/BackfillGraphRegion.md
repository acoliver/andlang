# GraphRegion backfill (#268)

Base `110b57f2760f278610dd6b93ab4e5e05b228bb92`. Lean `4.10.0`.
The source first appeared in `2bd53d3352220c85aa4ea350e7e06f3300e18f0d`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphRegion.v` | `4529c6365e859f961f3d2914c2d7782f50eaec87` | `61eb4f45a1292e0c6b4e251470a80780fed5a17fd8d78993bce3774b165401e2` |

## Declaration map

### `Core0.GraphRegion` (67)

```text
Core0.GraphRegion.list_eqb -> Core0.GraphRegion.listEqb
Core0.GraphRegion.list_eqb_spec -> Core0.GraphRegion.listEqbSpec
Core0.GraphRegion.field_eqb -> Core0.GraphRegion.fieldEqb
Core0.GraphRegion.field_eqb_spec -> Core0.GraphRegion.fieldEqbSpec
Core0.GraphRegion.path_eqb -> Core0.GraphRegion.pathEqb
Core0.GraphRegion.path_eqb_spec -> Core0.GraphRegion.pathEqbSpec
Core0.GraphRegion.src_eqb -> Core0.GraphRegion.srcEqb
Core0.GraphRegion.src_eqb_spec -> Core0.GraphRegion.srcEqbSpec
Core0.GraphRegion.mode_eqb_spec -> Core0.GraphRegion.modeEqBSpec
Core0.GraphRegion.ms_eqb -> Core0.GraphRegion.msEqb
Core0.GraphRegion.ms_eqb_spec -> Core0.GraphRegion.msEqbSpec
Core0.GraphRegion.chain_eqb -> Core0.GraphRegion.chainEqb
Core0.GraphRegion.chain_eqb_spec -> Core0.GraphRegion.chainEqbSpec
Core0.GraphRegion.boundary_eqb -> Core0.GraphRegion.boundaryEqb
Core0.GraphRegion.boundary_eqb_spec -> Core0.GraphRegion.boundaryEqbSpec
Core0.GraphRegion.level_eqb -> Core0.GraphRegion.levelEqb
Core0.GraphRegion.level_eqb_spec -> Core0.GraphRegion.levelEqbSpec
Core0.GraphRegion.row5 -> Core0.GraphRegion.Row5
Core0.GraphRegion.present5 -> Core0.GraphRegion.present5
Core0.GraphRegion.present5_in -> Core0.GraphRegion.present5In
Core0.GraphRegion.same_rootb -> Core0.GraphRegion.sameRootB
Core0.GraphRegion.wflb -> Core0.GraphRegion.wflb
Core0.GraphRegion.wflb_spec -> Core0.GraphRegion.wflbSpec
Core0.GraphRegion.atom_in5 -> Core0.GraphRegion.atomIn5
Core0.GraphRegion.atomK5 -> Core0.GraphRegion.atomK5
Core0.GraphRegion.args5 -> Core0.GraphRegion.args5
Core0.GraphRegion.eval5 -> Core0.GraphRegion.eval5
Core0.GraphRegion.sink5 -> Core0.GraphRegion.sink5
Core0.GraphRegion.node5_ok -> Core0.GraphRegion.node5Ok
Core0.GraphRegion.I5 -> Core0.GraphRegion.I5
Core0.GraphRegion.C5 -> Core0.GraphRegion.C5
Core0.GraphRegion.frame5 -> Core0.GraphRegion.frame5
Core0.GraphRegion.finK5 -> Core0.GraphRegion.finK5
Core0.GraphRegion.ctx5 -> Core0.GraphRegion.Ctx5
  constructors: CTop5=cTop5 CArg5=cArg5
Core0.GraphRegion.inv5 -> Core0.GraphRegion.Inv5
  constructors: RAt=rAt RCompute=rCompute RDeliver=rDeliver RReturn=rReturn RFall=rFall RGather=rGather
Core0.GraphRegion.J -> Core0.GraphRegion.Stable5.J
Core0.GraphRegion.FR -> Core0.GraphRegion.Stable5.FR
Core0.GraphRegion.I -> Core0.GraphRegion.Stable5.I
Core0.GraphRegion.C -> Core0.GraphRegion.Stable5.C
Core0.GraphRegion.CU -> Core0.GraphRegion.Stable5.CU
Core0.GraphRegion.RAt' -> Core0.GraphRegion.Stable5.RAt'
Core0.GraphRegion.CArg' -> Core0.GraphRegion.Stable5.CArg'
Core0.GraphRegion.eff5 -> Core0.GraphRegion.eff5
Core0.GraphRegion.guarded5 -> Core0.GraphRegion.guarded5
Core0.GraphRegion.end_child5 -> Core0.GraphRegion.endChild5
Core0.GraphRegion.ctx5_settled -> Core0.GraphRegion.ctx5Settled
Core0.GraphRegion.frame5_stable -> Core0.GraphRegion.frame5Stable
Core0.GraphRegion.validate5_fn -> Core0.GraphRegion.validate5Fn
Core0.GraphRegion.validated5_fn -> Core0.GraphRegion.validated5Fn
Core0.GraphRegion.validate5 -> Core0.GraphRegion.validate5
Core0.GraphRegion.validated5_certified -> Core0.GraphRegion.validated5Certified
Core0.GraphRegion.Controls.inc -> Core0.GraphRegion.Controls.inc
Core0.GraphRegion.Controls.x -> Core0.GraphRegion.Controls.x
Core0.GraphRegion.Controls.y -> Core0.GraphRegion.Controls.y
Core0.GraphRegion.Controls.body -> Core0.GraphRegion.Controls.body
Core0.GraphRegion.Controls.graph_with -> Core0.GraphRegion.Controls.graphWith
Core0.GraphRegion.Controls.graph -> Core0.GraphRegion.Controls.graph
Core0.GraphRegion.Controls.child -> Core0.GraphRegion.Controls.child
Core0.GraphRegion.Controls.evidence -> Core0.GraphRegion.Controls.evidence
Core0.GraphRegion.Controls.main_rows -> Core0.GraphRegion.Controls.mainRows
Core0.GraphRegion.Controls.check -> Core0.GraphRegion.Controls.check
Core0.GraphRegion.Controls.accepted -> Core0.GraphRegion.Controls.accepted
Core0.GraphRegion.Controls.certified_graph -> Core0.GraphRegion.Controls.certifiedGraph
Core0.GraphRegion.Controls.runs -> Core0.GraphRegion.Controls.runs
Core0.GraphRegion.Controls.borrow_boundary -> Core0.GraphRegion.Controls.borrowBoundary
Core0.GraphRegion.Controls.levels_checked -> Core0.GraphRegion.Controls.levelsChecked
Core0.GraphRegion.Controls.needs_regions -> Core0.GraphRegion.Controls.needsRegions
```

## Semantics and limits

The argument callback is factored into the named helper `Core0.GraphRegion.argK5`. It is a Lean-only declaration; no parser exception is used.

`Core0.GraphRegion.eval5Atom` and `Core0.GraphRegion.eval5Call` are Lean-only declarations.

The 67 rows include 60 ordinary declarations and seven `Stable5` abbreviations.
The latter pair local proof notation with Lean abbreviations, not exported Rocq constants.

`listEqb` and `listEqbSpec` accept element types in `Type u`. Rocq accepts
`@list_eqb True` and `@list_eqb_spec True`. Lean accepts `Prop` as a type
but cannot instantiate these declarations with `True`. The concrete validator
uses data types. Its field, path, source, chain and level comparisons must
accept equal inputs, including a child with a nonempty field path.

`Row5` pairs `(pc, facts)` with the full `GraphScope.Level` stack. `EndChild` replaces the child with a hidden level. `FallTo` pops one level. Returns unwind all levels before using the return hypothesis. `frame5Stable` quantifies over the caller stack, postcondition, exit predicate and the return continuation `X`.

The checker uses `GraphCall.modeEqB` for the imported `GraphCall.mode_eqb`. `argsLoop5` uses membership of `takeExpr` operands to prove termination. `eval5Atom` and `eval5Call` expose the two equations without adding premises to the checker. Reservation uses `GraphNested.plain`; evaluation uses the original arguments and checks `GraphScope.ready5` before and after them.

Import `Pilot.BackfillGraphRegionMain` for `Core0.GraphRegion.validate5` and `validated5Certified`. The latter uses `Modular.link` with `GraphForward.disj` to derive `CallGraph.certified` for the requested `GraphCheck.specOf` from validation alone. The map records the translation; it does not prove equivalence between proof assistants.

## Verification

| File in `formal/lean/Pilot/` | Verified scope |
|---|---|
| `BackfillGraphRegion.lean` | Row checks, evaluator and nodes, 11 source proofs, 2 evaluator equations, 3 reduction checks |
| `BackfillGraphRegionFrame.lean` | Context, invariant and 5 proofs including stability |
| `BackfillGraphRegionMain.lean` | Function and whole-program validators, 2 certification proofs and 6 controls |
| `BackfillGraphRegionStatements.lean` | 24 source proof contracts, equality reflexivity and reduction checks |

Run from `formal/lean`:

```sh
export PATH=$HOME/.elan/bin:$PATH
lean --version
lake build Pilot.BackfillModular Pilot.BackfillCallGraphStatements Pilot.BackfillGraphNestedStatements Pilot.BackfillGraphScopeStatements \
  Pilot.BackfillGraphRegion Pilot.BackfillGraphRegionFrame Pilot.BackfillGraphRegionMain Pilot.BackfillGraphRegionStatements
```

The focused build passed with warnings treated as errors. `#print axioms` on all 26 named proofs reported only `propext` and `Quot.sound` where axioms were used. The controls cover execution with result 4 and both slots occupied by 4, owner versus child access, two incorrect level tables and rejection by `GraphNested.validate4` after projecting away levels.

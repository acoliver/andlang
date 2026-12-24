# GraphScope backfill (#268)

Base `110b57f2760f278610dd6b93ab4e5e05b228bb92`. Lean `4.10.0`.
The source first appeared in `2bd53d3352220c85aa4ea350e7e06f3300e18f0d`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphScope.v` | `d4d7e5e4049a5183b4d2b9fb0ea39dc2207ecfc4` | `45ca0cbd2eab6555b1457c71127d7a155f681cabb9323899db0c887402581dee` |

## Declaration map

### `Core0.GraphScope` (67)

```text
Core0.GraphScope.chain -> Core0.GraphScope.Chain
  constructors: Chain=mk
  fields: kids=kids root=root
Core0.GraphScope.level -> Core0.GraphScope.Level
  constructors: LOpen=lOpen LChild=lChild LHidden=lHidden
Core0.GraphScope.live -> Core0.GraphScope.live
Core0.GraphScope.rvia_chain -> Core0.GraphScope.rviaChain
Core0.GraphScope.kid_grant -> Core0.GraphScope.kidGrant
Core0.GraphScope.rscope -> Core0.GraphScope.rscope
Core0.GraphScope.rregions -> Core0.GraphScope.rregions
Core0.GraphScope.kidlist -> Core0.GraphScope.kidlist
Core0.GraphScope.kidlist_length -> Core0.GraphScope.kidlistLength
Core0.GraphScope.rscope_shape -> Core0.GraphScope.rscopeShape
Core0.GraphScope.sname -> Core0.GraphScope.SName
  constructors: SPar=sPar SKid=sKid
Core0.GraphScope.slook -> Core0.GraphScope.slook
Core0.GraphScope.lookup_extend -> Core0.GraphScope.lookupExtend
Core0.GraphScope.slook_par -> Core0.GraphScope.slookPar
Core0.GraphScope.slook_kid -> Core0.GraphScope.slookKid
Core0.GraphScope.sext -> Core0.GraphScope.sext
Core0.GraphScope.found -> Core0.GraphScope.found
Core0.GraphScope.rplace_sext -> Core0.GraphScope.rplaceSext
Core0.GraphScope.rvia_sext -> Core0.GraphScope.rviaSext
Core0.GraphScope.may_use_trans -> Core0.GraphScope.mayUseTrans
Core0.GraphScope.valid_sext -> Core0.GraphScope.validSext
Core0.GraphScope.same_root -> Core0.GraphScope.sameRoot
Core0.GraphScope.same_root_rvia -> Core0.GraphScope.sameRootRvia
Core0.GraphScope.same_root_sext -> Core0.GraphScope.sameRootSext
Core0.GraphScope.wfl -> Core0.GraphScope.wfl
Core0.GraphScope.kclear -> Core0.GraphScope.kclear
Core0.GraphScope.sres -> Core0.GraphScope.sres
Core0.GraphScope.owner_ok -> Core0.GraphScope.ownerOk
Core0.GraphScope.sauth -> Core0.GraphScope.sauth
Core0.GraphScope.exclusions_sub -> Core0.GraphScope.exclusionsSub
Core0.GraphScope.existsb_shift -> Core0.GraphScope.existsbShift
Core0.GraphScope.slook_wf -> Core0.GraphScope.slookWf
Core0.GraphScope.kclear_sound -> Core0.GraphScope.kclearSound
Core0.GraphScope.permit_rscope -> Core0.GraphScope.permitRscope
Core0.GraphScope.found_valid -> Core0.GraphScope.foundValid
Core0.GraphScope.sauth_sound -> Core0.GraphScope.sauthSound
Core0.GraphScope.plan -> Core0.GraphScope.Plan
Core0.GraphScope.rg3 -> Core0.GraphScope.rg3
Core0.GraphScope.realG3 -> Core0.GraphScope.realG3
Core0.GraphScope.proj -> Core0.GraphScope.proj
Core0.GraphScope.sym_reserve3 -> Core0.GraphScope.symReserve3
Core0.GraphScope.entry_ok -> Core0.GraphScope.entryOk
Core0.GraphScope.kfps -> Core0.GraphScope.kfps
Core0.GraphScope.wfl_fps -> Core0.GraphScope.wflFps
Core0.GraphScope.kidlist_fps -> Core0.GraphScope.kidlistFps
Core0.GraphScope.reserve_real3 -> Core0.GraphScope.reserveReal3
Core0.GraphScope.proj_nth -> Core0.GraphScope.projNth
Core0.GraphScope.proj_in -> Core0.GraphScope.projIn
Core0.GraphScope.sym_inputs3_sound -> Core0.GraphScope.symInputs3Sound
Core0.GraphScope.src_ready -> Core0.GraphScope.srcReady
Core0.GraphScope.sym_atom3 -> Core0.GraphScope.symAtom3
Core0.GraphScope.sym_write3 -> Core0.GraphScope.symWrite3
Core0.GraphScope.arg_atom3 -> Core0.GraphScope.argAtom3
Core0.GraphScope.ready_src_sound -> Core0.GraphScope.readySrcSound
Core0.GraphScope.src_ready_sound -> Core0.GraphScope.srcReadySound
Core0.GraphScope.sym_atom3_sound -> Core0.GraphScope.symAtom3Sound
Core0.GraphScope.sym_write3_sound -> Core0.GraphScope.symWrite3Sound
Core0.GraphScope.arg_atom3_sound -> Core0.GraphScope.argAtom3Sound
Core0.GraphScope.cur -> Core0.GraphScope.cur
Core0.GraphScope.cur_flat -> Core0.GraphScope.curFlat
Core0.GraphScope.guarded_empty -> Core0.GraphScope.guardedEmpty
Core0.GraphScope.ready5 -> Core0.GraphScope.ready5
Core0.GraphScope.realG3_entry -> Core0.GraphScope.realG3Entry
Core0.GraphScope.plan_clear -> Core0.GraphScope.planClear
Core0.GraphScope.nested_reserve5 -> Core0.GraphScope.nestedReserve5
Core0.GraphScope.nested_inputs5 -> Core0.GraphScope.nestedInputs5
Core0.GraphScope.nested_atom5 -> Core0.GraphScope.nestedAtom5
```

## Semantics and limits

The source has 1 record, 2 inductives, 19 definitions, 9 fixpoints, 27 lemmas and 9 theorems. Lean uses 1 structure, 2 inductives, 27 `def`s, 1 `abbrev` and 36 theorems. Counts exclude constructors, projections, generated declarations and anonymous checks.

`BackfillGraphScope` imports `Pilot.BackfillGraphNestedMain` and uses the inherited GraphNested, Modular, CallGraph and Core2 definitions. Levels run from the innermost region out. Hidden levels consume a name but add no active grant. Child indices count live children from the bottom. Resolving a child extends its source path and prepends its index to the chain. Authorization skips those ancestors and checks every other child footprint.

`Plan` keeps the source product `((mode × Source) × Chain)`. Projection drops the chain only for alignment and pending compatibility. `symReserve3` accepts owned expressions, uses the original mode for conflicts and applies `pendingMode` only to pending loans. It rejects arity and passing-mode mismatches. `ready5` checks pending bounds and child footprint bounds separately. `nestedAtom5` distinguishes no layers from one empty layer, where even a successful top-level copy is ineligible as an owned argument.

Rocq `Forall` uses universal membership in Lean. `place_ready` is `Core0.available`. The two readiness lemmas and `foundValid` require inputs without adding disjointness. `planClear` retains the premise `entryOk d0 [] x ∨ True`. The proofs establish the translated implications. The map and checks do not prove equivalence between proof assistants or extend the inherited validator with a new whole-program certification theorem.

## Verification

| File in `formal/lean/Pilot/` | Verified declarations or checks |
|---|---:|
| `BackfillGraphScope.lean` | 31 types and definitions |
| `BackfillGraphScopeLook.lean` | 14 proofs |
| `BackfillGraphScopeAuth.lean` | 4 proofs |
| `BackfillGraphScopeReserve.lean` | 5 proofs |
| `BackfillGraphScopeAtoms.lean` | 5 proofs |
| `BackfillGraphScopeInputs.lean` | 1 proof |
| `BackfillGraphScopeNested.lean` | 7 proofs |
| `BackfillGraphScopeStatements.lean` | 36 independently stated proof contracts and 36 reduction checks |

Run from `formal/lean`:

```sh
export PATH=$HOME/.elan/bin:$PATH
lean --version
lake build Pilot.BackfillModular Pilot.BackfillGraphNestedStatements Pilot.BackfillGraphScopeStatements
```

The focused build passed with warnings treated as errors. `#print axioms` on all 36 proofs reported only `propext` and `Quot.sound` where axioms were used. No proofs were skipped.

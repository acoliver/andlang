# GraphJobs backfill

Base `1e8f763de6e7faac02646c1a67286c14ac99aef1`. Lean `4.10.0`.
The source first appeared in `23523dd1e8334661f4b5d0f69c1de26a87a6bc07`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphJobs.v` | `dd0cd9300efb53bd0b1ced8932d0baf3808050b3` | `a96acf9c42c7f533df29261a6c23d70cdeae33ec38928a40cfde1cd7d3d78f0a` |

## Declaration map

### `Core0.GraphJobs` (35)

```text
Core0.GraphJobs.lj -> Core0.GraphJobs.LJ
Core0.GraphJobs.bnd -> Core0.GraphJobs.bnd
Core0.GraphJobs.attach -> Core0.GraphJobs.attach
Core0.GraphJobs.frame7 -> Core0.GraphJobs.frame7
Core0.GraphJobs.frame7_cons -> Core0.GraphJobs.frame7_cons
Core0.GraphJobs.protect_nil -> Core0.GraphJobs.protect_nil
Core0.GraphJobs.eff7 -> Core0.GraphJobs.eff7
Core0.GraphJobs.guarded7 -> Core0.GraphJobs.guarded7
Core0.GraphJobs.value_eqb -> Core0.GraphJobs.valueEqb
Core0.GraphJobs.value_eqb_spec -> Core0.GraphJobs.valueEqbSpec
Core0.GraphJobs.access_eqb -> Core0.GraphJobs.accessEqb
Core0.GraphJobs.access_eqb_spec -> Core0.GraphJobs.accessEqbSpec
Core0.GraphJobs.expr_eqb -> Core0.GraphJobs.exprEqb
Core0.GraphJobs.expr_eqb_spec -> Core0.GraphJobs.exprEqbSpec
Core0.GraphJobs.job_eqb -> Core0.GraphJobs.jobEqb
Core0.GraphJobs.job_eqb_spec -> Core0.GraphJobs.jobEqbSpec
Core0.GraphJobs.lj_eqb -> Core0.GraphJobs.ljEqb
Core0.GraphJobs.lj_eqb_spec -> Core0.GraphJobs.ljEqbSpec
Core0.GraphJobs.row7 -> Core0.GraphJobs.Row7
Core0.GraphJobs.present7 -> Core0.GraphJobs.present7
Core0.GraphJobs.present7_in -> Core0.GraphJobs.present7In
Core0.GraphJobs.jobs_ok -> Core0.GraphJobs.jobsOk
Core0.GraphJobs.swhy -> Core0.GraphJobs.SWhy
  constructors: WFall=wFall WAgain=wAgain WBreak=wBreak WReturn=wReturn WView=wView
Core0.GraphJobs.sym_why -> Core0.GraphJobs.symWhy
Core0.GraphJobs.is_view -> Core0.GraphJobs.isView
Core0.GraphJobs.unw -> Core0.GraphJobs.unw
Core0.GraphJobs.jobs_ok_cons -> Core0.GraphJobs.jobsOkCons
Core0.GraphJobs.sauth_owner -> Core0.GraphJobs.sauthOwner
Core0.GraphJobs.retire_sound -> Core0.GraphJobs.retireSound
Core0.GraphJobs.view_cont7 -> Core0.GraphJobs.viewCont7
Core0.GraphJobs.view_back7 -> Core0.GraphJobs.viewBack7
Core0.GraphJobs.sink7 -> Core0.GraphJobs.sink7
Core0.GraphJobs.finV7 -> Core0.GraphJobs.finV7
Core0.GraphJobs.view_call7 -> Core0.GraphJobs.viewCall7
Core0.GraphJobs.node7_ok -> Core0.GraphJobs.node7Ok
```

## Semantics and limits

The 35 rows cover 21 data and checker declarations and 14 proofs. The section-local `I` and `C` in `Back7` use `IL` and `CS` for `GraphRegion.I5` and `GraphRegion.C5`. The map records the translation, not a proof of equivalence between proof assistants.

`Row7` pairs `(pc, facts)` with a stack of `GraphScope.Level` and `CallGraph.Job` lists. Projecting levels suffices for authorization, but row lookup compares every pending job in order. `attach` preserves the remaining regions if the job lists run out. Unsupported jobs fail comparison even against themselves. Shared-name jobs compare but cannot execute through `jobsOk`.

`unw` checks jobs before popping their level. A failed assertion or a raise ends the path without checking the continuation. A pending view forbids memory jobs. `retireSound` proves authorization and clearing under the same arbitrary caller prefix. A break writes through the receiver using only the surviving levels. `viewBack7` requires the selected row with an empty child job list and all caller jobs intact. It uses `GraphView.viewFootprint` for the entire origin set.

Import `Pilot.BackfillGraphJobs` for `node7Ok`. The source ends at this node checker; it does not state a whole-program certification theorem.

## Verification

| File in `formal/lean/Pilot/` | Verified scope |
|---|---|
| `BackfillGraphJobs.lean` | All 35 source declarations, including 14 proofs |
| `BackfillGraphJobsStatements.lean` | 14 independently stated proof contracts and 46 reduction checks |

Run from `formal/lean`:

```sh
export PATH=$HOME/.elan/bin:$PATH
lean --version
lake build Pilot.BackfillGraphScopeStatements Pilot.BackfillGraphRegionStatements \
  Pilot.BackfillGraphViewStatements Pilot.BackfillGraphJobs Pilot.BackfillGraphJobsStatements
```

The focused build passed with warnings treated as errors. `#print axioms` on all 14 proofs reported only `propext` and `Quot.sound` where axioms were used. The checks cover unequal job stacks, protected retirement, panic paths, loop receivers including an owner protected by a surviving child, both view selections, and rejection of an early child close with jobs pending.

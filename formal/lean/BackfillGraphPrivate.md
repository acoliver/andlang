# GraphPrivate: private access and frame stability

Base `613b8522a2a37f48561a5deb4823bc64ef835664`. The map pairs the declarations in the historical source below. The constructor lists describe members, not additional declarations. Section-local abbreviations use the section and zero-based UTF-8 name offset in that file.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphPrivate.v` | `d46af5ff96a99c783952e2d6d8f50c5b7779b4b9` | `1911a41c520cc636d73c4fc7b5cd47b16ccd8659c0df62fe1c17d542b002a69f` |

The frame keeps the supplied names, levels, pending jobs and layers. The invariant ranges over arbitrary caller stacks and facts. Its two argument continuations keep the named locks after the pending layers. A failed write returns false for both install and break. A missing break receiver yields Bad. A non-view unwind needs empty locks. Successful private access removes the selected writer from the protecting locks and retains the other writers.

The node obligation requires only its own successful check. Stability additionally uses all row checks, valid inputs, disjoint grants, both return obligations for arbitrary continuations and the view lock witness. It proves closure under decode, not initial membership or termination. Lean uses left-nested row products, list membership for Forall, explicit section arguments and implicit constructor parameters. Contracts check the original types, including the continuations before factoring. The ordered assumptions tuple in port.py references existing proofs, with no second pair for the audit wrapper. The map records manual correspondence, not a proof of cross-prover equivalence.

Lean-only declarations (transparent continuation and write helpers): `Core0.GraphPrivate.argumentKont8`, `Core0.GraphPrivate.unwindKont8`, `Core0.GraphPrivate.atKont8`, `Core0.GraphPrivate.installWrite8`, `Core0.GraphPrivate.breakWrite8`.

Lean-only declarations (type and equation checks): `Core0.GraphPrivate.Contracts.ctx8_top`, `Core0.GraphPrivate.Contracts.ctx8_argument`, `Core0.GraphPrivate.Contracts.ctx8_argumentView`, `Core0.GraphPrivate.Contracts.aft8_unwind`, `Core0.GraphPrivate.Contracts.aft8_atPc`, `Core0.GraphPrivate.Contracts.inv8_atPc`, `Core0.GraphPrivate.Contracts.inv8_compute`, `Core0.GraphPrivate.Contracts.inv8_computeI`.

Lean-only declarations (type and equation checks): `Core0.GraphPrivate.Contracts.inv8_computeView`, `Core0.GraphPrivate.Contracts.inv8_deliver`, `Core0.GraphPrivate.Contracts.inv8_deliverI`, `Core0.GraphPrivate.Contracts.inv8_select`, `Core0.GraphPrivate.Contracts.inv8_unwind`, `Core0.GraphPrivate.Contracts.inv8_jobs`, `Core0.GraphPrivate.Contracts.inv8_check`, `Core0.GraphPrivate.Contracts.inv8_install`.

Lean-only declarations (type and equation checks): `Core0.GraphPrivate.Contracts.inv8_breaking`, `Core0.GraphPrivate.Contracts.inv8_gather`, `Core0.GraphPrivate.Contracts.inv8_gatherView`, `Core0.GraphPrivate.Contracts.steps_frame`, `Core0.GraphPrivate.Contracts.Frame8_frame`, `Core0.GraphPrivate.Contracts.Frame8_layout`, `Core0.GraphPrivate.Contracts.Frame8_scope`, `Core0.GraphPrivate.Contracts.Frame8_current`.

Lean-only declarations (type and equation checks): `Core0.GraphPrivate.Contracts.Stable8_frame`, `Core0.GraphPrivate.Contracts.Stable8_layout`, `Core0.GraphPrivate.Contracts.Stable8_scope`, `Core0.GraphPrivate.Contracts.Stable8_current`, `Core0.GraphPrivate.Contracts.invariant`, `Core0.GraphPrivate.Contracts.obligation_type`, `Core0.GraphPrivate.Contracts.atPc_type`, `Core0.GraphPrivate.Contracts.ob_jobs8_type`.

Lean-only declarations (type and equation checks): `Core0.GraphPrivate.Contracts.ob_gather8_type`, `Core0.GraphPrivate.Contracts.ob_gatherV8_type`, `Core0.GraphPrivate.Contracts.ob_at8_type`, `Core0.GraphPrivate.Contracts.frame8_stable_type`, `Core0.GraphPrivate.Contracts.frame8_eq`, `Core0.GraphPrivate.Contracts.tail`, `Core0.GraphPrivate.Contracts.local_path`, `Core0.GraphPrivate.Contracts.empty_queue`.

Lean-only declaration: `Core0.GraphPrivate.Contracts.dec_job_type`.
Lean-only declarations (type and equation checks): `Core0.GraphPrivate.Contracts.dispatch`, `Core0.GraphPrivate.Contracts.empty_unwind`, `Core0.GraphPrivate.Contracts.schedule`, `Core0.GraphPrivate.Contracts.pop`, `Core0.GraphPrivate.Contracts.close_child`, `Core0.GraphPrivate.Contracts.declare_slot`, `Core0.GraphPrivate.Contracts.defer_jobs`, `Core0.GraphPrivate.Contracts.reserve_call`.

Lean-only declarations (type and equation checks): `Core0.GraphPrivate.Contracts.index_eq`, `Core0.GraphPrivate.Contracts.settled_eq`, `Core0.GraphPrivate.Contracts.aft8_free_type`, `Core0.GraphPrivate.Contracts.ctx8_settled_type`, `Core0.GraphPrivate.Contracts.VS_names_type`, `Core0.GraphPrivate.Contracts.eff8_type`, `Core0.GraphPrivate.Contracts.eff8t_type`, `Core0.GraphPrivate.Contracts.named8_type`.

Lean-only declarations (type and equation checks): `Core0.GraphPrivate.Contracts.guarded8_type`, `Core0.GraphPrivate.Contracts.private8_type`, `Core0.GraphPrivate.Contracts.VN_type`, `Core0.GraphPrivate.Contracts.ready5_nil_type`, `Core0.GraphPrivate.Contracts.atom8_type`, `Core0.GraphPrivate.Contracts.pushed_inputs_type`, `Core0.GraphPrivate.Contracts.ob_after_type`, `Core0.GraphPrivate.Contracts.ob_check_type`.

Lean-only declarations (type and equation checks): `Core0.GraphPrivate.Contracts.ob_install8_type`, `Core0.GraphPrivate.Contracts.ob_break8_type`, `Core0.GraphPrivate.Contracts.call8_type`, `Core0.GraphPrivate.Contracts.ob_compute8_type`, `Core0.GraphPrivate.Contracts.ob_computeI_type`, `Core0.GraphPrivate.Contracts.ob_deliverI_type`, `Core0.GraphPrivate.Contracts.ob_select_type`, `Core0.GraphPrivate.Contracts.view_back8_type`.

Lean-only declarations (type and equation checks): `Core0.GraphPrivate.Contracts.ob_computeV8_type`, `Core0.GraphPrivate.Contracts.ob_unwind8_type`, `Core0.GraphPrivate.Contracts.deliver`.

## Declaration map

### `Core0.GraphPrivate` (59)

```text
Core0.GraphPrivate.frame8 -> Core0.GraphPrivate.frame8
Core0.GraphPrivate.wfl_tail8 -> Core0.GraphPrivate.wfl_tail8
Core0.GraphPrivate.subplace_local -> Core0.GraphPrivate.subplace_local
Core0.GraphPrivate.dec_jobs_nil -> Core0.GraphPrivate.dec_jobs_nil
Core0.GraphPrivate.dec_job -> Core0.GraphPrivate.dec_job
Core0.GraphPrivate.FR [section=Steps; byte=3884] -> Core0.GraphPrivate.Steps.FR
Core0.GraphPrivate.unwind_none8 -> Core0.GraphPrivate.unwind_none8
Core0.GraphPrivate.unwind_job8 -> Core0.GraphPrivate.unwind_job8
Core0.GraphPrivate.unwind_pop8 -> Core0.GraphPrivate.unwind_pop8
Core0.GraphPrivate.end_child8 -> Core0.GraphPrivate.end_child8
Core0.GraphPrivate.declare8 -> Core0.GraphPrivate.declare8
Core0.GraphPrivate.defer8 -> Core0.GraphPrivate.defer8
Core0.GraphPrivate.call_reserve8 -> Core0.GraphPrivate.call_reserve8
Core0.GraphPrivate.idx8 -> Core0.GraphPrivate.idx8
Core0.GraphPrivate.FR#2 [section=Frame8; byte=7607] -> Core0.GraphPrivate.Frame8.FR
Core0.GraphPrivate.I [section=Frame8; byte=7665] -> Core0.GraphPrivate.Frame8.I
Core0.GraphPrivate.C [section=Frame8; byte=7694] -> Core0.GraphPrivate.Frame8.C
Core0.GraphPrivate.CU [section=Frame8; byte=7724] -> Core0.GraphPrivate.Frame8.CU
Core0.GraphPrivate.ctx8 -> Core0.GraphPrivate.ctx8
  constructors: CTop8=top CArg8=argument CArgV8=argumentView
Core0.GraphPrivate.aft8 -> Core0.GraphPrivate.aft8
  constructors: AUn8=unwind AAt8=atPc
Core0.GraphPrivate.inv8 -> Core0.GraphPrivate.inv8
  constructors: SAt=atPc SCompute=compute SComputeI=computeI SComputeV=computeView SDeliver=deliver SDeliverI=deliverI SSelect=select SUnwind=unwind SJobs=jobs SCheck=check SInstall=install SBreak=breaking SGather=gather SGatherV=gatherView
Core0.GraphPrivate.aft8_free -> Core0.GraphPrivate.aft8_free
Core0.GraphPrivate.settled8 -> Core0.GraphPrivate.settled8
Core0.GraphPrivate.ctx8_settled -> Core0.GraphPrivate.ctx8_settled
Core0.GraphPrivate.VS_names -> Core0.GraphPrivate.VS_names
Core0.GraphPrivate.J [section=Stable8; byte=16108] -> Core0.GraphPrivate.Stable8.J
Core0.GraphPrivate.FR#3 [section=Stable8; byte=16163] -> Core0.GraphPrivate.Stable8.FR
Core0.GraphPrivate.I#2 [section=Stable8; byte=16221] -> Core0.GraphPrivate.Stable8.I
Core0.GraphPrivate.C#2 [section=Stable8; byte=16250] -> Core0.GraphPrivate.Stable8.C
Core0.GraphPrivate.CU#2 [section=Stable8; byte=16280] -> Core0.GraphPrivate.Stable8.CU
Core0.GraphPrivate.OB [section=Stable8; byte=16349] -> Core0.GraphPrivate.Stable8.OB
Core0.GraphPrivate.eff8 -> Core0.GraphPrivate.eff8
Core0.GraphPrivate.eff8t -> Core0.GraphPrivate.eff8t
Core0.GraphPrivate.named8 -> Core0.GraphPrivate.named8
Core0.GraphPrivate.guarded8 -> Core0.GraphPrivate.guarded8
Core0.GraphPrivate.private8 -> Core0.GraphPrivate.private8
Core0.GraphPrivate.VN -> Core0.GraphPrivate.VN
Core0.GraphPrivate.ob_unwind8 -> Core0.GraphPrivate.ob_unwind8
Core0.GraphPrivate.ob_after -> Core0.GraphPrivate.ob_after
Core0.GraphPrivate.ob_jobs8 -> Core0.GraphPrivate.ob_jobs8
Core0.GraphPrivate.ob_check -> Core0.GraphPrivate.ob_check
Core0.GraphPrivate.ob_install8 -> Core0.GraphPrivate.ob_install8
Core0.GraphPrivate.ob_break8 -> Core0.GraphPrivate.ob_break8
Core0.GraphPrivate.ready5_nil -> Core0.GraphPrivate.ready5_nil
Core0.GraphPrivate.atom8 -> Core0.GraphPrivate.atom8
Core0.GraphPrivate.call8 -> Core0.GraphPrivate.call8
Core0.GraphPrivate.view_back8 -> Core0.GraphPrivate.view_back8
Core0.GraphPrivate.ob_compute8 -> Core0.GraphPrivate.ob_compute8
Core0.GraphPrivate.ob_computeI -> Core0.GraphPrivate.ob_computeI
Core0.GraphPrivate.ob_deliverI -> Core0.GraphPrivate.ob_deliverI
Core0.GraphPrivate.ob_select -> Core0.GraphPrivate.ob_select
Core0.GraphPrivate.ob_deliver8 -> Core0.GraphPrivate.ob_deliver8
Core0.GraphPrivate.pushed_inputs -> Core0.GraphPrivate.pushed_inputs
Core0.GraphPrivate.ob_gather8 -> Core0.GraphPrivate.ob_gather8
Core0.GraphPrivate.ob_gatherV8 -> Core0.GraphPrivate.ob_gatherV8
Core0.GraphPrivate.ob_computeV8 -> Core0.GraphPrivate.ob_computeV8
Core0.GraphPrivate.SAt' [section=Stable8; byte=55689] -> Core0.GraphPrivate.Stable8.SAt'
Core0.GraphPrivate.ob_at8 -> Core0.GraphPrivate.ob_at8
Core0.GraphPrivate.frame8_stable -> Core0.GraphPrivate.frame8_stable
```

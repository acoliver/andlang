# GraphClosure: stability during nonescaping calls

Base `613b8522a2a37f48561a5deb4823bc64ef835664`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphClosure.v` | `3498311ecdf66770102e4442e45ffa464720e060` | `b8bad13106bf21615981330ac13ee728da4f1990bfed6f2c304cd3889cba93e3` |

The frame extends the current scope with children in reverse capture traversal, without adding regions. It retains names, job lists and the caller stack. Validation checks changes before copying, even without a call. Each assignment checks the write against the facts after its read. Restoration requires the original levels and symbolic names in the successor row.

Stability lifts the fourteen predecessor cases individually. Only the current row needs its node check at dispatch. The full theorem takes all row checks, valid inputs, disjoint grants, both return obligations for arbitrary continuations and names, and a lock witness. It proves closure under decode. It does not establish termination, initial membership or an equivalence between provers.

Offsets below identify abbreviation names in the UTF-8 source. Lean uses list membership for Forall and right-nested triples for closure parts. The two earlier proofs retain their original names. The assumptions tuple reuses nine proofs in source order. Constructor and contract checks receive no additional Rocq credit.

Lean-only declarations (continuation and install branch factored for constructor indexing): `Core0.GraphClosure.afterCaps`, `Core0.GraphClosure.install9`.

Lean-only declaration (two-way inclusion): `Core0.GraphClosure.Contracts.obligation_weaken_recover`.

Lean-only declarations (statement checks): `Core0.GraphClosure.Contracts.mono_type`, `Core0.GraphClosure.Contracts.parts_type`, `Core0.GraphClosure.Contracts.frame_type`, `Core0.GraphClosure.Contracts.VN9_type`, `Core0.GraphClosure.Contracts.effc_type`, `Core0.GraphClosure.Contracts.rest_type`, `Core0.GraphClosure.Contracts.jobs_type`, `Core0.GraphClosure.Contracts.inst_type`, `Core0.GraphClosure.Contracts.val_type`, `Core0.GraphClosure.Contracts.cap_type`, `Core0.GraphClosure.Contracts.clo_type`, `Core0.GraphClosure.Contracts.stable_type`.

Lean-only declarations (constructor checks): `Core0.GraphClosure.Contracts.inv_e8`, `Core0.GraphClosure.Contracts.inv_cap`, `Core0.GraphClosure.Contracts.inv_val`, `Core0.GraphClosure.Contracts.inv_jobs`, `Core0.GraphClosure.Contracts.inv_inst`, `Core0.GraphClosure.Contracts.inv_rest`.

Lean-only declarations (controls): `Core0.GraphClosure.Controls.order_recovery`, `Core0.GraphClosure.Controls.name_recovery`, `Core0.GraphClosure.Controls.validation_recovery`, `Core0.GraphClosure.Controls.dispatch_recovery`, `Core0.GraphClosure.Controls.job_recovery`, `Core0.GraphClosure.Controls.panic_distinct`.

## Declaration map

### `Core0.GraphClosure` (33)

```text
Core0.GraphClosure.obligation_mono -> Core0.GraphClosure.Contracts.obligation_mono
Core0.GraphClosure.framec -> Core0.GraphClosure.framec
Core0.GraphClosure.clo_parts -> Core0.GraphClosure.clo_parts
Core0.GraphClosure.caps9 -> Core0.GraphClosure.caps9
Core0.GraphClosure.val9 -> Core0.GraphClosure.val9
Core0.GraphClosure.cj9 -> Core0.GraphClosure.cj9
Core0.GraphClosure.clo_ok -> Core0.GraphClosure.clo_ok
Core0.GraphClosure.node9_ok -> Core0.GraphClosure.node9_ok
Core0.GraphClosure.I [section=Frame9; byte=3708] -> Core0.GraphClosure.Frame9.I
Core0.GraphClosure.C [section=Frame9; byte=3737] -> Core0.GraphClosure.Frame9.C
Core0.GraphClosure.FC [section=Frame9; byte=3767] -> Core0.GraphClosure.Frame9.FC
Core0.GraphClosure.OUT [section=Frame9; byte=3825] -> Core0.GraphClosure.Frame9.OUT
Core0.GraphClosure.N [section=Frame9; byte=3892] -> Core0.GraphClosure.Frame9.N
Core0.GraphClosure.LV [section=Frame9; byte=3922] -> Core0.GraphClosure.Frame9.LV
Core0.GraphClosure.KJ [section=Frame9; byte=3967] -> Core0.GraphClosure.Frame9.KJ
Core0.GraphClosure.inv9 -> Core0.GraphClosure.inv9
  constructors: E8=e8 ECap=cap EVal=val EJobs=jobs EInst=inst ERest=rest
Core0.GraphClosure.closure_parts -> Core0.GraphClosure.Contracts.closure_parts
Core0.GraphClosure.J [section=Stable9; byte=7023] -> Core0.GraphClosure.Stable9.J
Core0.GraphClosure.J8 [section=Stable9; byte=7078] -> Core0.GraphClosure.Stable9.J8
Core0.GraphClosure.I#2 [section=Stable9; byte=7134] -> Core0.GraphClosure.Stable9.I
Core0.GraphClosure.C#2 [section=Stable9; byte=7163] -> Core0.GraphClosure.Stable9.C
Core0.GraphClosure.FC#2 [section=Stable9; byte=7193] -> Core0.GraphClosure.Stable9.FC
Core0.GraphClosure.OUT#2 [section=Stable9; byte=7251] -> Core0.GraphClosure.Stable9.OUT
Core0.GraphClosure.OB [section=Stable9; byte=7318] -> Core0.GraphClosure.Stable9.OB
Core0.GraphClosure.VN9 -> Core0.GraphClosure.VN9
Core0.GraphClosure.effc -> Core0.GraphClosure.effc
Core0.GraphClosure.ob_rest -> Core0.GraphClosure.ob_rest
Core0.GraphClosure.ob_jobsc -> Core0.GraphClosure.ob_jobsc
Core0.GraphClosure.ob_inst -> Core0.GraphClosure.ob_inst
Core0.GraphClosure.ob_val -> Core0.GraphClosure.ob_val
Core0.GraphClosure.ob_cap -> Core0.GraphClosure.ob_cap
Core0.GraphClosure.ob_clo -> Core0.GraphClosure.ob_clo
Core0.GraphClosure.frame9_stable -> Core0.GraphClosure.frame9_stable
```

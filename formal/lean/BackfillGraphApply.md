# GraphApply

Base `613b8522a2a37f48561a5deb4823bc64ef835664`. Lean 4.10.0.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphApply.v` | `bcf3831e87dc370cd07cd9214b97799b887ebc9c` | `14fad7f452086ed3dfe8b5f6cf110fca44c9d7f3954f0fb21275304664422d2d` |

Audit tuple source, Git blob and SHA-256: `formal/theories/GraphApplyAssumptions.v`, `d6cabd8a2bc59ef15c233b6d6aeaf971c0b534d9`, `fb690b0f44424725afa848e478a365d4bcbf0734b88a155f33100eddd60cb90c`.

Step relates the two decoders. It checks rows at the instantiated PC and reads the incoming callback from the original caller stack. The frame proof keeps the entire saved tail, compatible caller, return destination, grants and prefix. Link uses D10 for the original graph. Certification quantifies over the whole machine invariant, independently of the fuel in the examples.

Controls uses CallCases.descriptor for Def and CleanupRuns.emitted for Program. The graph equality proof checks the receive function even beyond the last instruction. Callback arguments keep their order. The target writes 7 through the capture and the program returns 9 with an empty trace. Both rejected graphs reach Wrong. The generated acceptance and run equations add no source claims.

The module declares no constructors or fields. It uses the inherited inv9, RPhase and ResultAt constructors. Row tuples associate to the left. The interface triple associates to the right in Lean. The local graph notation introduces no declaration.

The assumptions file supplies the audit tuple only. Its members in order are `inv9_shape`, `step_rel`, `lifted_stable`, `frame9_fn`, `validated10_fn`, `validated10_certified`, `Controls.callback_accepted`, `Controls.callback_certified`, `Controls.callback_runs`, `Controls.callback_boundaries`, `Controls.callback_needs_slice4c`. The pairs below are manual correspondence claims.

Lean-only declarations (typed contracts): `Core0.GraphApply.Contracts.graph_eq`, `Core0.GraphApply.Contracts.shape_type`, `Core0.GraphApply.Contracts.step_type`, `Core0.GraphApply.Contracts.rows_eq`, `Core0.GraphApply.Contracts.row_type`, `Core0.GraphApply.Contracts.stable_type`, `Core0.GraphApply.Contracts.frame_type`, `Core0.GraphApply.Contracts.fn_type`, `Core0.GraphApply.Contracts.validate_eq`, `Core0.GraphApply.Contracts.certified_type`, `Core0.GraphApply.Contracts.accepted_type`, `Core0.GraphApply.Contracts.certificate_type`, `Core0.GraphApply.Contracts.runs_type`, `Core0.GraphApply.Contracts.boundaries_type`, `Core0.GraphApply.Contracts.slice_type`.

Lean-only declarations (weakening and recovery): `Core0.GraphApply.Controls.rowRecovery`, `Core0.GraphApply.Controls.callerRecovery`.

## Lexical identities

Offsets count UTF-8 bytes from the start of the source to the first byte of the name.

| Name | Section | Byte |
|---|---|---:|
| `inv9_shape` | file | 603 |
| `step_rel` | Step | 1190 |
| `rows_cb` | Step | 2188 |
| `rows_cb_at` | Step | 2306 |
| `lifted_stable` | Step | 2643 |
| `frame9_fn` | file | 3456 |
| `validated10_fn` | Link | 5939 |
| `validate10` | Link | 6855 |
| `validated10_certified` | Link | 7492 |
| `Controls.x` | file | 9331 |
| `Controls.F0` | file | 9363 |
| `Controls.store0` | file | 9400 |
| `Controls.def` | file | 9453 |
| `Controls.recv` | file | 9542 |
| `Controls.tgt` | file | 9583 |
| `Controls.graph` | file | 9640 |
| `Controls.pass` | file | 9885 |
| `Controls.ifc` | file | 9948 |
| `Controls.own` | file | 10042 |
| `Controls.evidence` | file | 10109 |
| `Controls.main_rows` | file | 10261 |
| `Controls.v10` | file | 10319 |
| `Controls.callback_accepted` | file | 10396 |
| `Controls.callback_certified` | file | 10490 |
| `Controls.callback_runs` | file | 10697 |
| `Controls.callback_boundaries` | file | 11049 |
| `Controls.callback_needs_slice4c` | file | 11434 |

## Declaration map

### `Core0.GraphApply` (27)

```text
Core0.GraphApply.inv9_shape -> Core0.GraphApply.inv9Shape
Core0.GraphApply.step_rel -> Core0.GraphApply.stepRel
Core0.GraphApply.rows_cb -> Core0.GraphApply.rowsCb
Core0.GraphApply.rows_cb_at -> Core0.GraphApply.rowsCbAt
Core0.GraphApply.lifted_stable -> Core0.GraphApply.liftedStable
Core0.GraphApply.frame9_fn -> Core0.GraphApply.frame9Fn
Core0.GraphApply.validated10_fn -> Core0.GraphApply.validated10Fn
Core0.GraphApply.validate10 -> Core0.GraphApply.validate10
Core0.GraphApply.validated10_certified -> Core0.GraphApply.validated10Certified
Core0.GraphApply.Controls.x -> Core0.GraphApply.Controls.x
Core0.GraphApply.Controls.F0 -> Core0.GraphApply.Controls.F0
Core0.GraphApply.Controls.store0 -> Core0.GraphApply.Controls.store0
Core0.GraphApply.Controls.def -> Core0.GraphApply.Controls.descriptor
Core0.GraphApply.Controls.recv -> Core0.GraphApply.Controls.recv
Core0.GraphApply.Controls.tgt -> Core0.GraphApply.Controls.tgt
Core0.GraphApply.Controls.graph -> Core0.GraphApply.Controls.graph
Core0.GraphApply.Controls.pass -> Core0.GraphApply.Controls.pass
Core0.GraphApply.Controls.ifc -> Core0.GraphApply.Controls.ifc
Core0.GraphApply.Controls.own -> Core0.GraphApply.Controls.own
Core0.GraphApply.Controls.evidence -> Core0.GraphApply.Controls.evidence
Core0.GraphApply.Controls.main_rows -> Core0.GraphApply.Controls.mainRows
Core0.GraphApply.Controls.v10 -> Core0.GraphApply.Controls.v10
Core0.GraphApply.Controls.callback_accepted -> Core0.GraphApply.Controls.callbackAccepted
Core0.GraphApply.Controls.callback_certified -> Core0.GraphApply.Controls.callbackCertified
Core0.GraphApply.Controls.callback_runs -> Core0.GraphApply.Controls.callbackRuns
Core0.GraphApply.Controls.callback_boundaries -> Core0.GraphApply.Controls.callbackBoundaries
Core0.GraphApply.Controls.callback_needs_slice4c -> Core0.GraphApply.Controls.callbackNeedsSlice4c
```

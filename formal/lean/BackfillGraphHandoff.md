# GraphHandoff correspondence

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphHandoff.v` | `f7d4ee2c7bc7e067caa759bd6f28c41be1802fe5` | `295474c5e5e15f537d5cfbb23fc32f38355323cdf49f6d27a59f549dc691cfa1` |

The callee locks every declared origin during cleanup. The first origin selects the grant, with an empty path. The caller writes to a vacant whole local before pinning it. EndChild ends the grant before the parent runs the retirements. An ordinary job in that queue prevents this transition. The model leaves view provenance and the restriction on copying view parts to the builder.

The frame proof covers every predecessor and handoff state. The link proof uses function evidence and callback checks to derive certification. Conservativity carries acceptance from validate10. It does not prove certification on its own. The occupied slot in stale fails validation but runs to completion. The other failure controls state Wrong where the source requires it.

The generated validator and extracted runs below retain their own replay checks. Only the manual proofs receive historical credit. Section offsets count UTF-8 bytes from zero.

## Declaration map

### `Core0.GraphHandoff` (115)

```text
Core0.GraphHandoff.scopedb -> Core0.GraphHandoff.scopedb
Core0.GraphHandoff.scoped_ret11 -> Core0.GraphHandoff.scoped_ret11
Core0.GraphHandoff.unwH -> Core0.GraphHandoff.unwH
Core0.GraphHandoff.hand11 -> Core0.GraphHandoff.hand11
Core0.GraphHandoff.idle -> Core0.GraphHandoff.idle
Core0.GraphHandoff.vacant -> Core0.GraphHandoff.vacant
Core0.GraphHandoff.pin -> Core0.GraphHandoff.pin
Core0.GraphHandoff.scoped_cont11 -> Core0.GraphHandoff.scoped_cont11
Core0.GraphHandoff.finS11 -> Core0.GraphHandoff.finS11
Core0.GraphHandoff.atom_ev -> Core0.GraphHandoff.atom_ev
Core0.GraphHandoff.scoped_call11 -> Core0.GraphHandoff.scoped_call11
Core0.GraphHandoff.end11 -> Core0.GraphHandoff.end11
Core0.GraphHandoff.node11_ok -> Core0.GraphHandoff.node11_ok
Core0.GraphHandoff.validate11_fn -> Core0.GraphHandoff.validate11_fn
Core0.GraphHandoff.FR [section=Frame11; byte=7221] -> Core0.GraphHandoff.Frame11.FR
Core0.GraphHandoff.I [section=Frame11; byte=7279] -> Core0.GraphHandoff.Frame11.I
Core0.GraphHandoff.C [section=Frame11; byte=7308] -> Core0.GraphHandoff.Frame11.C
Core0.GraphHandoff.CU [section=Frame11; byte=7338] -> Core0.GraphHandoff.Frame11.CU
Core0.GraphHandoff.inv11 -> Core0.GraphHandoff.inv11
  constructors: E9=e9 SComputeS=computeS SGatherS=gatherS SArgS=argS SArgD=argD SHandC=handC SHandD=handD SUnwH=unwH SJobsH=jobsH SBind=bind SPin=pin
Core0.GraphHandoff.callee_scoped -> Core0.GraphHandoff.callee_scoped
Core0.GraphHandoff.J [section=Stable11; byte=15231] -> Core0.GraphHandoff.Stable11.J
Core0.GraphHandoff.J8 [section=Stable11; byte=15287] -> Core0.GraphHandoff.Stable11.J8
Core0.GraphHandoff.J9 [section=Stable11; byte=15343] -> Core0.GraphHandoff.Stable11.J9
Core0.GraphHandoff.FR#2 [section=Stable11; byte=15399] -> Core0.GraphHandoff.Stable11.FR
Core0.GraphHandoff.I#2 [section=Stable11; byte=15457] -> Core0.GraphHandoff.Stable11.I
Core0.GraphHandoff.C#2 [section=Stable11; byte=15486] -> Core0.GraphHandoff.Stable11.C
Core0.GraphHandoff.CU#2 [section=Stable11; byte=15516] -> Core0.GraphHandoff.Stable11.CU
Core0.GraphHandoff.OB [section=Stable11; byte=15585] -> Core0.GraphHandoff.Stable11.OB
Core0.GraphHandoff.up8 -> Core0.GraphHandoff.up8
Core0.GraphHandoff.up9 -> Core0.GraphHandoff.up9
Core0.GraphHandoff.VN11 -> Core0.GraphHandoff.VN11
Core0.GraphHandoff.eff11 -> Core0.GraphHandoff.eff11
Core0.GraphHandoff.ob_unwH -> Core0.GraphHandoff.ob_unwH
Core0.GraphHandoff.ob_jobsH -> Core0.GraphHandoff.ob_jobsH
Core0.GraphHandoff.ob_handD -> Core0.GraphHandoff.ob_handD
Core0.GraphHandoff.ob_handC -> Core0.GraphHandoff.ob_handC
Core0.GraphHandoff.ob_computeS -> Core0.GraphHandoff.ob_computeS
Core0.GraphHandoff.cont_store -> Core0.GraphHandoff.cont_store
Core0.GraphHandoff.scoped_back11 -> Core0.GraphHandoff.scoped_back11
Core0.GraphHandoff.seal_last_app -> Core0.GraphHandoff.seal_last_app
Core0.GraphHandoff.seal_kid -> Core0.GraphHandoff.seal_kid
Core0.GraphHandoff.ob_pin -> Core0.GraphHandoff.ob_pin
Core0.GraphHandoff.ob_bind -> Core0.GraphHandoff.ob_bind
Core0.GraphHandoff.end_block11 -> Core0.GraphHandoff.end_block11
Core0.GraphHandoff.ob_end -> Core0.GraphHandoff.ob_end
Core0.GraphHandoff.VL11 -> Core0.GraphHandoff.VL11
Core0.GraphHandoff.ob_argD -> Core0.GraphHandoff.ob_argD
Core0.GraphHandoff.ob_argS -> Core0.GraphHandoff.ob_argS
Core0.GraphHandoff.ob_gatherS -> Core0.GraphHandoff.ob_gatherS
Core0.GraphHandoff.ob_atS -> Core0.GraphHandoff.ob_atS
Core0.GraphHandoff.frame11_stable -> Core0.GraphHandoff.frame11_stable
Core0.GraphHandoff.frame11_fn -> Core0.GraphHandoff.frame11_fn
Core0.GraphHandoff.validated11_fn -> Core0.GraphHandoff.validated11_fn
Core0.GraphHandoff.inv11_shape -> Core0.GraphHandoff.inv11_shape
Core0.GraphHandoff.lifted_stable11 -> Core0.GraphHandoff.lifted_stable11
Core0.GraphHandoff.validated11_fn_cb -> Core0.GraphHandoff.validated11_fn_cb
Core0.GraphHandoff.validate11 -> Core0.GraphHandoff.validate11
Core0.GraphHandoff.validated11_certified -> Core0.GraphHandoff.validated11_certified
Core0.GraphHandoff.validate11_fn_conservative -> Core0.GraphHandoff.validate11_fn_conservative
Core0.GraphHandoff.validate11_conservative -> Core0.GraphHandoff.validate11_conservative
Core0.GraphHandoff.Controls.copy -> Core0.GraphHandoff.Controls.copy
Core0.GraphHandoff.Controls.x -> Core0.GraphHandoff.Controls.x
Core0.GraphHandoff.Controls.y -> Core0.GraphHandoff.Controls.y
Core0.GraphHandoff.Controls.z -> Core0.GraphHandoff.Controls.z
Core0.GraphHandoff.Controls.graphs -> Core0.GraphHandoff.Controls.graphs
Core0.GraphHandoff.Controls.graph -> Core0.GraphHandoff.Controls.graph
Core0.GraphHandoff.Controls.bind_to -> Core0.GraphHandoff.Controls.bind_to
Core0.GraphHandoff.Controls.call -> Core0.GraphHandoff.Controls.call
Core0.GraphHandoff.Controls.read -> Core0.GraphHandoff.Controls.read
Core0.GraphHandoff.Controls.put -> Core0.GraphHandoff.Controls.put
Core0.GraphHandoff.Controls.good -> Core0.GraphHandoff.Controls.good
Core0.GraphHandoff.Controls.F0 -> Core0.GraphHandoff.Controls.F0
Core0.GraphHandoff.Controls.F3 -> Core0.GraphHandoff.Controls.F3
Core0.GraphHandoff.Controls.store0 -> Core0.GraphHandoff.Controls.store0
Core0.GraphHandoff.Controls.final -> Core0.GraphHandoff.Controls.final
Core0.GraphHandoff.Controls.child_of -> Core0.GraphHandoff.Controls.child_of
Core0.GraphHandoff.Controls.bound -> Core0.GraphHandoff.Controls.bound
Core0.GraphHandoff.Controls.ended -> Core0.GraphHandoff.Controls.ended
Core0.GraphHandoff.Controls.evidence -> Core0.GraphHandoff.Controls.evidence
Core0.GraphHandoff.Controls.rows -> Core0.GraphHandoff.Controls.rows
Core0.GraphHandoff.Controls.main_rows -> Core0.GraphHandoff.Controls.main_rows
Core0.GraphHandoff.Controls.v11r -> Core0.GraphHandoff.Controls.v11r
Core0.GraphHandoff.Controls.v11 -> Core0.GraphHandoff.Controls.v11
Core0.GraphHandoff.Controls.accepted -> Core0.GraphHandoff.Controls.accepted
Core0.GraphHandoff.Controls.certified_good -> Core0.GraphHandoff.Controls.certified_good
Core0.GraphHandoff.Controls.runs -> Core0.GraphHandoff.Controls.runs
Core0.GraphHandoff.Controls.wrong -> Core0.GraphHandoff.Controls.wrong
Core0.GraphHandoff.Controls.late -> Core0.GraphHandoff.Controls.late
Core0.GraphHandoff.Controls.leave -> Core0.GraphHandoff.Controls.leave
Core0.GraphHandoff.Controls.via -> Core0.GraphHandoff.Controls.via
Core0.GraphHandoff.Controls.after_end -> Core0.GraphHandoff.Controls.after_end
Core0.GraphHandoff.Controls.esc -> Core0.GraphHandoff.Controls.esc
Core0.GraphHandoff.Controls.stale -> Core0.GraphHandoff.Controls.stale
Core0.GraphHandoff.Controls.onto -> Core0.GraphHandoff.Controls.onto
Core0.GraphHandoff.Controls.escape -> Core0.GraphHandoff.Controls.escape
Core0.GraphHandoff.Controls.inside -> Core0.GraphHandoff.Controls.inside
Core0.GraphHandoff.Controls.lend_origin -> Core0.GraphHandoff.Controls.lend_origin
Core0.GraphHandoff.Controls.move_origin -> Core0.GraphHandoff.Controls.move_origin
Core0.GraphHandoff.Controls.write_bound -> Core0.GraphHandoff.Controls.write_bound
Core0.GraphHandoff.Controls.move_bound -> Core0.GraphHandoff.Controls.move_bound
Core0.GraphHandoff.Controls.inside_rows -> Core0.GraphHandoff.Controls.inside_rows
Core0.GraphHandoff.Controls.frozen_inside -> Core0.GraphHandoff.Controls.frozen_inside
Core0.GraphHandoff.Controls.pair -> Core0.GraphHandoff.Controls.pair
Core0.GraphHandoff.Controls.both -> Core0.GraphHandoff.Controls.both
Core0.GraphHandoff.Controls.call2 -> Core0.GraphHandoff.Controls.call2
Core0.GraphHandoff.Controls.bound2 -> Core0.GraphHandoff.Controls.bound2
Core0.GraphHandoff.Controls.evidence2 -> Core0.GraphHandoff.Controls.evidence2
Core0.GraphHandoff.Controls.both_good -> Core0.GraphHandoff.Controls.both_good
Core0.GraphHandoff.Controls.both_bad -> Core0.GraphHandoff.Controls.both_bad
Core0.GraphHandoff.Controls.two_origins -> Core0.GraphHandoff.Controls.two_origins
Core0.GraphHandoff.Controls.plain_give -> Core0.GraphHandoff.Controls.plain_give
Core0.GraphHandoff.Controls.rejected -> Core0.GraphHandoff.Controls.rejected
Core0.GraphHandoff.Controls.cleanup -> Core0.GraphHandoff.Controls.cleanup
Core0.GraphHandoff.Controls.mutcopy -> Core0.GraphHandoff.Controls.mutcopy
Core0.GraphHandoff.Controls.frozen -> Core0.GraphHandoff.Controls.frozen
```

## Supporting proofs

Lean-only declarations:
- `Core0.GraphHandoff.Controls.stale_runs`
- `Core0.GraphHandoff.Controls.queue_recovery`
- `Core0.GraphHandoff.Contracts.callee_scoped_type`
- `Core0.GraphHandoff.Contracts.validate11_fn_conservative_type`
- `Core0.GraphHandoff.Contracts.validate11_conservative_type`
- `Core0.GraphHandoff.Contracts.e9_constructor`
- `Core0.GraphHandoff.Contracts.computeS_constructor`
- `Core0.GraphHandoff.Contracts.gatherS_constructor`
- `Core0.GraphHandoff.Contracts.argS_constructor`
- `Core0.GraphHandoff.Contracts.argD_constructor`
- `Core0.GraphHandoff.Contracts.handC_constructor`
- `Core0.GraphHandoff.Contracts.handD_constructor`
- `Core0.GraphHandoff.Contracts.unwH_constructor`
- `Core0.GraphHandoff.Contracts.jobsH_constructor`
- `Core0.GraphHandoff.Contracts.bind_constructor`
- `Core0.GraphHandoff.Contracts.pin_constructor`
- `Core0.GraphHandoff.Contracts.up8_type`
- `Core0.GraphHandoff.Contracts.up9_type`
- `Core0.GraphHandoff.Contracts.VN11_type`
- `Core0.GraphHandoff.Contracts.eff11_type`
- `Core0.GraphHandoff.Contracts.VL11_type`
- `Core0.GraphHandoff.Contracts.inv11_shape_type`
- `Core0.GraphHandoff.Contracts.ob_unwH_type`
- `Core0.GraphHandoff.Contracts.ob_jobsH_type`
- `Core0.GraphHandoff.Contracts.ob_handD_type`
- `Core0.GraphHandoff.Contracts.ob_handC_type`
- `Core0.GraphHandoff.Contracts.ob_computeS_type`
- `Core0.GraphHandoff.Contracts.cont_store_type`
- `Core0.GraphHandoff.Contracts.scoped_back11_type`
- `Core0.GraphHandoff.Contracts.seal_last_app_type`
- `Core0.GraphHandoff.Contracts.seal_kid_type`
- `Core0.GraphHandoff.Contracts.ob_pin_type`
- `Core0.GraphHandoff.Contracts.ob_bind_type`
- `Core0.GraphHandoff.Contracts.end_block11_type`
- `Core0.GraphHandoff.Contracts.ob_end_type`
- `Core0.GraphHandoff.Contracts.ob_argD_type`
- `Core0.GraphHandoff.Contracts.ob_argS_type`
- `Core0.GraphHandoff.Contracts.ob_gatherS_type`
- `Core0.GraphHandoff.Contracts.ob_atS_type`
- `Core0.GraphHandoff.Contracts.frame11_stable_type`
- `Core0.GraphHandoff.Contracts.frame11_fn_type`
- `Core0.GraphHandoff.Contracts.validated11_fn_type`
- `Core0.GraphHandoff.Contracts.lifted_stable11_type`
- `Core0.GraphHandoff.Contracts.validated11_fn_cb_type`
- `Core0.GraphHandoff.Contracts.validated11_certified_type`
- `Core0.GraphHandoff.Contracts.accepted_type`
- `Core0.GraphHandoff.Contracts.certified_good_type`
- `Core0.GraphHandoff.Contracts.runs_type`
- `Core0.GraphHandoff.Contracts.after_end_type`
- `Core0.GraphHandoff.Contracts.escape_type`
- `Core0.GraphHandoff.Contracts.frozen_inside_type`
- `Core0.GraphHandoff.Contracts.two_origins_type`
- `Core0.GraphHandoff.Contracts.rejected_type`
- `Core0.GraphHandoff.Contracts.frozen_type`
- `Core0.GraphHandoff.Contracts.stale_runs_type`
- `Core0.GraphHandoff.Contracts.queue_recovery_type`
- `Core0.GraphHandoff.argKont11`
- `Core0.GraphHandoff.unwindKont11`
- `Validator.Handoff.node11_conservative`
- `Validator.Handoff.validate11_fn_conservative`
- `Validator.Handoff.validate11_conservative`
- `HandoffRuns.runs`
- `HandoffRuns.two_origins`
- `HandoffRuns.late`
- `HandoffRuns.leave`
- `HandoffRuns.via`
- `HandoffRuns.esc`
- `HandoffRuns.onto`
- `HandoffRuns.lend_origin`
- `HandoffRuns.move_origin`
- `HandoffRuns.write_bound`
- `HandoffRuns.move_bound`
- `HandoffRuns.both_bad`
- `HandoffRuns.plain_give`
- `HandoffRuns.frozen_hand`
- `HandoffRuns.frozen_give`

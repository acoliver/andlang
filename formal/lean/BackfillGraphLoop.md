# GraphLoop scratch results

Lean-only declarations: `Core0.GraphLoop.Controls.intVal` wraps the integer constructor. `Core0.GraphLoop.Steps.frame` applies the section abbreviation.

Base `613b8522a2a37f48561a5deb4823bc64ef835664`. The detached overlay covers the 42 proofs and examples in `formal/theories/GraphLoop.v` (SHA-256 `6974138af434d495535b5d41b5117930c0f145903a80a969c32d3f98c99646e0`). The research topic and its published baseline have not changed.

## What the proofs establish

`frame7Stable` handles all ten cases of the job-bearing invariant. It requires valid inputs, disjoint grants, successful node checks, value and view returns for arbitrary continuations, and construction of view locks. Unwinding preserves remaining jobs. A view gather restores the caller for every permitted selection.

`validated7Fn` discharges the return and lock obligations for an arbitrary compatible caller and tail. `validated7Certified` uses the evidence length check and paired function rows to link the functions with main. Its conclusion supplies an invariant containing the initial state and closed under the actual decoder. `Controls.loop_certified` applies this result to the accepted rows with hook 42. `Controls.loop_runs` separately checks the returned value, slots and two hook events. Certification does not imply termination, correctness of lowering or equivalence between provers.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphLoop.v` | `6c5ef743913bbb8482d26be345d2d1cc78941623` | `6974138af434d495535b5d41b5117930c0f145903a80a969c32d3f98c99646e0` |

## Declaration map

### `Core0.GraphLoop` (80)

```text
Core0.GraphLoop.wfl_tail -> Core0.GraphLoop.Steps.wflTail
Core0.GraphLoop.FR [section=Steps; byte=660] -> Core0.GraphLoop.Steps.FR
Core0.GraphLoop.unwind_none -> Core0.GraphLoop.Steps.unwindNone
Core0.GraphLoop.unwind_job -> Core0.GraphLoop.Steps.unwindJob
Core0.GraphLoop.unwind_pop -> Core0.GraphLoop.Steps.unwindPop
Core0.GraphLoop.jobs_nil -> Core0.GraphLoop.Steps.jobsNil
Core0.GraphLoop.jobs_hook -> Core0.GraphLoop.Steps.jobsHook
Core0.GraphLoop.jobs_assert -> Core0.GraphLoop.Steps.jobsAssert
Core0.GraphLoop.jobs_raise -> Core0.GraphLoop.Steps.jobsRaise
Core0.GraphLoop.jobs_inspect -> Core0.GraphLoop.Steps.jobsInspect
Core0.GraphLoop.jobs_assign -> Core0.GraphLoop.Steps.jobsAssign
Core0.GraphLoop.jobs_retire -> Core0.GraphLoop.Steps.jobsRetire
Core0.GraphLoop.install_step -> Core0.GraphLoop.Steps.installStep
Core0.GraphLoop.breaking_step -> Core0.GraphLoop.Steps.breakingStep
Core0.GraphLoop.declare7 -> Core0.GraphLoop.Steps.declareStep
Core0.GraphLoop.defer7 -> Core0.GraphLoop.Steps.deferStep
Core0.GraphLoop.end_child7 -> Core0.GraphLoop.Steps.endChild7
Core0.GraphLoop.settled7 -> Core0.GraphLoop.settled7
Core0.GraphLoop.FR#2 [section=Frame7; byte=6027] -> Core0.GraphLoop.Frame7.FR
Core0.GraphLoop.I [section=Frame7; byte=6079] -> Core0.GraphLoop.Frame7.I
Core0.GraphLoop.C [section=Frame7; byte=6108] -> Core0.GraphLoop.Frame7.C
Core0.GraphLoop.CU [section=Frame7; byte=6138] -> Core0.GraphLoop.Frame7.CU
Core0.GraphLoop.ctx7 -> Core0.GraphLoop.Frame7.ctx7
  constructors: CTop7=top CArg7=argument CArgV7=argumentView
Core0.GraphLoop.aft -> Core0.GraphLoop.Frame7.aft
  constructors: AUn=unwind AAt=atPc
Core0.GraphLoop.inv7 -> Core0.GraphLoop.Frame7.inv7
  constructors: TAt=atPc TCompute=compute TComputeV=computeView TDeliver=deliver TUnwind=unwind TJobs=jobs TInstall=install TBreak=breaking TGather=gather TGatherV=gatherView
Core0.GraphLoop.aft_free -> Core0.GraphLoop.aft_free
Core0.GraphLoop.ctx7_settled -> Core0.GraphLoop.ctx7_settled
Core0.GraphLoop.J [section=Stable7; byte=12845] -> Core0.GraphLoop.Stable7.J
Core0.GraphLoop.FR#3 [section=Stable7; byte=12900] -> Core0.GraphLoop.Stable7.FR
Core0.GraphLoop.I#2 [section=Stable7; byte=12952] -> Core0.GraphLoop.Stable7.I
Core0.GraphLoop.C#2 [section=Stable7; byte=12981] -> Core0.GraphLoop.Stable7.C
Core0.GraphLoop.CU#2 [section=Stable7; byte=13011] -> Core0.GraphLoop.Stable7.CU
Core0.GraphLoop.OB [section=Stable7; byte=13080] -> Core0.GraphLoop.Stable7.OB
Core0.GraphLoop.ob_unwind -> Core0.GraphLoop.obUnwind
Core0.GraphLoop.ob_jobs -> Core0.GraphLoop.obJobs
Core0.GraphLoop.ob_install -> Core0.GraphLoop.obInstall
Core0.GraphLoop.ob_break -> Core0.GraphLoop.obBreak
Core0.GraphLoop.call_reserve7 -> Core0.GraphLoop.call_reserve7
Core0.GraphLoop.rescope7 -> Core0.GraphLoop.rescope7
Core0.GraphLoop.rescope7_back -> Core0.GraphLoop.rescope7_back
Core0.GraphLoop.TAt' [section=Stable7; byte=19602] -> Core0.GraphLoop.Stable7.TAt'
Core0.GraphLoop.CArg' [section=Stable7; byte=19659] -> Core0.GraphLoop.Stable7.CArg'
Core0.GraphLoop.CArgV' [section=Stable7; byte=19713] -> Core0.GraphLoop.Stable7.CArgV'
Core0.GraphLoop.ob_at -> Core0.GraphLoop.ob_at
Core0.GraphLoop.ob_compute -> Core0.GraphLoop.ob_compute
Core0.GraphLoop.ob_computeV -> Core0.GraphLoop.ob_computeV
Core0.GraphLoop.ob_deliver -> Core0.GraphLoop.obDeliver
Core0.GraphLoop.ob_gather -> Core0.GraphLoop.obGather
Core0.GraphLoop.ob_gatherV -> Core0.GraphLoop.obGatherView
Core0.GraphLoop.frame7_stable -> Core0.GraphLoop.frame7Stable
Core0.GraphLoop.validate7_fn -> Core0.GraphLoop.validate7Fn
Core0.GraphLoop.validated7_fn -> Core0.GraphLoop.validated7Fn
Core0.GraphLoop.validate7 -> Core0.GraphLoop.validate7
Core0.GraphLoop.validated7_certified -> Core0.GraphLoop.validated7Certified
Core0.GraphLoop.Controls.x -> Core0.GraphLoop.Controls.x
Core0.GraphLoop.Controls.y -> Core0.GraphLoop.Controls.y
Core0.GraphLoop.Controls.loop_body -> Core0.GraphLoop.Controls.loopBody
Core0.GraphLoop.Controls.loop -> Core0.GraphLoop.Controls.loop
Core0.GraphLoop.Controls.it -> Core0.GraphLoop.Controls.it
Core0.GraphLoop.Controls.F0 -> Core0.GraphLoop.Controls.F0
Core0.GraphLoop.Controls.A -> Core0.GraphLoop.Controls.A
Core0.GraphLoop.Controls.B -> Core0.GraphLoop.Controls.B
Core0.GraphLoop.Controls.loop_rows -> Core0.GraphLoop.Controls.loopRows
Core0.GraphLoop.Controls.loop_accepted -> Core0.GraphLoop.Controls.loop_accepted
Core0.GraphLoop.Controls.loop_certified -> Core0.GraphLoop.Controls.loop_certified
Core0.GraphLoop.Controls.loop_runs -> Core0.GraphLoop.Controls.loop_runs
Core0.GraphLoop.Controls.loop_needs_jobs -> Core0.GraphLoop.Controls.loop_needs_jobs
Core0.GraphLoop.Controls.decl_body -> Core0.GraphLoop.Controls.declBody
Core0.GraphLoop.Controls.decl -> Core0.GraphLoop.Controls.decl
Core0.GraphLoop.Controls.C0 -> Core0.GraphLoop.Controls.C0
Core0.GraphLoop.Controls.blk -> Core0.GraphLoop.Controls.blk
Core0.GraphLoop.Controls.decl_rows -> Core0.GraphLoop.Controls.declRows
Core0.GraphLoop.Controls.retire_boundary -> Core0.GraphLoop.Controls.retire_boundary
Core0.GraphLoop.Controls.retire_runs -> Core0.GraphLoop.Controls.retire_runs
Core0.GraphLoop.Controls.kid -> Core0.GraphLoop.Controls.kid
Core0.GraphLoop.Controls.perform_body -> Core0.GraphLoop.Controls.performBody
Core0.GraphLoop.Controls.perform -> Core0.GraphLoop.Controls.perform
Core0.GraphLoop.Controls.perform_rows -> Core0.GraphLoop.Controls.performRows
Core0.GraphLoop.Controls.job_boundary -> Core0.GraphLoop.Controls.job_boundary
Core0.GraphLoop.Controls.perform_runs -> Core0.GraphLoop.Controls.perform_runs
```

## Scope

The section aliases retain distinct identities. The mapping does not establish equivalence between provers.

## Supporting declarations

The statement modules check the translated terms. The 15 constructor checks give explicit types with the original continuations and failed-write branches. They and the supplementary results receive no historical proof credit.

Lean-only declarations in BackfillGraphLoopFrame name the argument, unwind and row continuations and the two symbolic write checks:
- `Core0.GraphLoop.Frame7.argumentKont7`
- `Core0.GraphLoop.Frame7.unwindKont7`
- `Core0.GraphLoop.Frame7.atKont7`
- `Core0.GraphLoop.Frame7.installWrite7`
- `Core0.GraphLoop.Frame7.breakingWrite7`

Lean-only declarations in BackfillGraphLoop:
- `Core0.GraphLoop.Supplementary.LoopLevel`
- `Core0.GraphLoop.Supplementary.LoopRow`
- `Core0.GraphLoop.Supplementary.loopFrame`
- `Core0.GraphLoop.Supplementary.loopPresent`
- `Core0.GraphLoop.Supplementary.loopJobsOk`
- `Core0.GraphLoop.Supplementary.loopUnwind`
- `Core0.GraphLoop.Supplementary.loopNodeOk`
- `Core0.GraphLoop.Supplementary.wflTail`
- `Core0.GraphLoop.Supplementary.jobsOkCons`
- `Core0.GraphLoop.Supplementary.loopRowAccepted`
- `Core0.GraphLoop.Supplementary.loopRowAccepted_present`
- `Core0.GraphLoop.Supplementary.Controls.x`
- `Core0.GraphLoop.Supplementary.Controls.y`
- `Core0.GraphLoop.Supplementary.Controls.intVal`
- `Core0.GraphLoop.Supplementary.Controls.orderedJobTrace`
- `Core0.GraphLoop.Supplementary.Controls.retireThenReadRejected`
- `Core0.GraphLoop.Supplementary.Controls.childLevel`
- `Core0.GraphLoop.Supplementary.Controls.ownerWriteWhileExclusivelyBorrowedRejected`
- `Core0.GraphLoop.Supplementary.Controls.panicJobDoesNotInvokeContinuation`

Lean-only declarations in BackfillGraphLoopAtStatements and BackfillGraphLoopReserveStatements (four named statement contracts):
- `Core0.GraphLoop.AtContracts.obAtStatement`
- `Core0.GraphLoop.Reserve7Statements.callReserve7Statement`
- `Core0.GraphLoop.Reserve7Statements.rescope7Statement`
- `Core0.GraphLoop.Reserve7Statements.rescope7BackStatement`

These are Lean-only statement contracts. Their types and proof terms match the previously anonymous examples; they add no historical proof credit.

Lean-only declarations in BackfillGraphLoopComputeStatements (two):
- `Core0.GraphLoop.ComputeStatements.compute`
- `Core0.GraphLoop.ComputeStatements.computeView`

Lean-only declarations in BackfillGraphLoopControlStatements:
- `Core0.GraphLoop.ControlStatements.validate7Fn_statement`
- `Core0.GraphLoop.ControlStatements.validate7_statement`
- `Core0.GraphLoop.ControlStatements.unequal_evidence_length_rejected`
- `Core0.GraphLoop.ControlStatements.loop_accepted_statement`
- `Core0.GraphLoop.ControlStatements.loop_run_full_state_and_hook_trace`
- `Core0.GraphLoop.ControlStatements.loop_requires_job_and_region_evidence`
- `Core0.GraphLoop.ControlStatements.retire_boundary_statement`
- `Core0.GraphLoop.ControlStatements.retire_run_full_state`
- `Core0.GraphLoop.ControlStatements.perform_boundary_statement`
- `Core0.GraphLoop.ControlStatements.perform_run_full_state`

Lean-only declarations in BackfillGraphLoopDeliverStatements:
- `Core0.GraphLoop.Deliver7Statements.obDeliverStatement`

Lean-only declarations in BackfillGraphLoopFrameStatements:
- `Core0.GraphLoop.Frame7Statements.ctx7_top_contract`
- `Core0.GraphLoop.Frame7Statements.ctx7_argument_contract`
- `Core0.GraphLoop.Frame7Statements.ctx7_argumentView_contract`
- `Core0.GraphLoop.Frame7Statements.aft_unwind_contract`
- `Core0.GraphLoop.Frame7Statements.aft_atPc_contract`
- `Core0.GraphLoop.Frame7Statements.inv7_atPc_contract`
- `Core0.GraphLoop.Frame7Statements.inv7_compute_contract`
- `Core0.GraphLoop.Frame7Statements.inv7_computeView_contract`
- `Core0.GraphLoop.Frame7Statements.inv7_deliver_contract`
- `Core0.GraphLoop.Frame7Statements.inv7_unwind_contract`
- `Core0.GraphLoop.Frame7Statements.inv7_jobs_contract`
- `Core0.GraphLoop.Frame7Statements.inv7_install_contract`
- `Core0.GraphLoop.Frame7Statements.inv7_breaking_contract`
- `Core0.GraphLoop.Frame7Statements.inv7_gather_contract`
- `Core0.GraphLoop.Frame7Statements.inv7_gatherView_contract`
- `Core0.GraphLoop.Frame7Statements.aft_free_contract`
- `Core0.GraphLoop.Frame7Statements.ctx7_settled_contract`

Lean-only declarations in BackfillGraphLoopGatherStatements:
- `Core0.GraphLoop.Gather7Statements.obGatherStatement`
- `Core0.GraphLoop.Gather7Statements.obGatherViewStatement`

Lean-only declarations in BackfillGraphLoopJobsStatements:
- `Core0.GraphLoop.JobsStatements.jobs`
- `Core0.GraphLoop.JobsStatements.install`
- `Core0.GraphLoop.JobsStatements.breaking`
- `Core0.GraphLoop.JobsStatements.unwind`

Lean-only declarations in BackfillGraphLoopMainStatements:
- `Core0.GraphLoop.MainStatements.functionContract`
- `Core0.GraphLoop.MainStatements.programContract`
- `Core0.GraphLoop.MainStatements.loopContract`

Lean-only declarations in BackfillGraphLoopStableStatements:
- `Core0.GraphLoop.StableContracts.stable`

Lean-only declarations in BackfillGraphLoopStepStatements:
- `Core0.GraphLoop.StepContracts.FR`
- `Core0.GraphLoop.StepContracts.wflTail`
- `Core0.GraphLoop.StepContracts.unwindNone`
- `Core0.GraphLoop.StepContracts.unwindJob`
- `Core0.GraphLoop.StepContracts.unwindPop`
- `Core0.GraphLoop.StepContracts.jobsNil`
- `Core0.GraphLoop.StepContracts.jobsHook`
- `Core0.GraphLoop.StepContracts.jobsAssert`
- `Core0.GraphLoop.StepContracts.jobsRaise`
- `Core0.GraphLoop.StepContracts.jobsInspect`
- `Core0.GraphLoop.StepContracts.jobsAssign`
- `Core0.GraphLoop.StepContracts.jobsRetire`
- `Core0.GraphLoop.StepContracts.installStep`
- `Core0.GraphLoop.StepContracts.breakingStep`
- `Core0.GraphLoop.StepContracts.declareStep`
- `Core0.GraphLoop.StepContracts.deferStep`
- `Core0.GraphLoop.StepContracts.endChild7`

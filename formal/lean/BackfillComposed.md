# Composed correspondence

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Composed.v` | `b882249a275eadafb84c76591b049c3603b39fa1` | `55aa7e5b243d3bd98e44d00374a08ae7062b44d07fa6bc13814b0b7e34a6f6a7` |

The graph must cover both branch targets and every jump result of the right shape.
Cleanup runs after the operand moves. A loop writes its saved value with the loans
that survive cleanup. A failed access produces `Wrong`. A failing hook records its
entry and aborts with the current store. Only normal returns owe the postcondition.

`progress_preservation` applies to any typed state of a closed graph. Starting with
an empty log and stack, `composed_safety` gives both typing and safety of the next
step after any finite sequence of `More` steps. Neither theorem requires fuel.
The examples use `observe`, which returns no outcome when the fuel runs out.

Lean passes the retained stack before the outgoing stack to `Exit.drain`.
`pending` keeps the Rocq argument order. Lean uses `Nat` for both the index and
its bound. Rocq converts the index to `N` for the panic reason.

## Declaration map

### `Core0.Composed` (85)

```text
Core0.Composed.job -> Core0.Composed.Job
  constructors: OwnerOp=ownerOp Fail=fail Assert=assert Bounds=bounds Hook=hook
Core0.Composed.frames -> Core0.Composed.Frames
Core0.Composed.instruction -> Core0.Composed.instruction
Core0.Composed.pending -> Core0.Composed.pending
Core0.Composed.edge -> Core0.Composed.Edge
  constructors: FallTo=fallTo Again=again Give=give StopLoop=stopLoop
Core0.Composed.operand -> Core0.Composed.operand
Core0.Composed.signal -> Core0.Composed.signal
Core0.Composed.node -> Core0.Composed.Node
  constructors: Discard=discard StoreAt=storeAt Branch=branch Enter=enter Lend=lend Defer=defer Perform=perform Jump=jump
Core0.Composed.program -> Core0.Composed.Program
  constructors: Program=mk
  fields: code=code receive=receive
Core0.Composed.push -> Core0.Composed.push
Core0.Composed.trace -> Core0.Composed.Trace
Core0.Composed.control -> Core0.Composed.Control
  constructors: At=at Drain=drain
Core0.Composed.state -> Core0.Composed.State
  constructors: State=mk
  fields: cells=cells events=events point=point
Core0.Composed.outcome -> Core0.Composed.Outcome
  constructors: More=more Done=done Abort=abort Wrong=wrong
Core0.Composed.resume_job -> Core0.Composed.resumeJob
Core0.Composed.deliver -> Core0.Composed.deliver
Core0.Composed.dispatch -> Core0.Composed.dispatch
Core0.Composed.advance -> Core0.Composed.advance
Core0.Composed.current -> Core0.Composed.current
Core0.Composed.cause -> Core0.Composed.cause
Core0.Composed.aborted -> Core0.Composed.aborted
Core0.Composed.report -> Core0.Composed.report
Core0.Composed.job_abort -> Core0.Composed.job_abort
Core0.Composed.abort_exact -> Core0.Composed.abort_exact
Core0.Composed.invariant -> Core0.Composed.Invariant
Core0.Composed.writes -> Core0.Composed.writes
Core0.Composed.lands -> Core0.Composed.lands
Core0.Composed.checks -> Core0.Composed.Checks
  constructors: DiscardOK=discardOK SetOK=setOK BranchOK=branchOK EnterOK=enterOK LendOK=lendOK DeferOK=deferOK PerformOK=performOK JumpOK=jumpOK Weaken=weaken
Core0.Composed.closed -> Core0.Composed.closed
Core0.Composed.ready -> Core0.Composed.ready
Core0.Composed.typed -> Core0.Composed.typed
Core0.Composed.safe -> Core0.Composed.safe
Core0.Composed.writes_sound -> Core0.Composed.writes_sound
Core0.Composed.job_sound -> Core0.Composed.job_sound
Core0.Composed.deliver_sound -> Core0.Composed.deliver_sound
Core0.Composed.dispatch_sound -> Core0.Composed.dispatch_sound
Core0.Composed.progress_preservation -> Core0.Composed.progress_preservation
Core0.Composed.reaches -> Core0.Composed.Reaches
  constructors: Here=here Step=step
Core0.Composed.composed_safety -> Core0.Composed.composed_safety
Core0.Composed.observe -> Core0.Composed.observe
Core0.Composed.observed_safe -> Core0.Composed.observed_safe
Core0.Composed.no_wrong -> Core0.Composed.no_wrong
Core0.Composed.Examples.p -> Core0.Composed.Examples.p
Core0.Composed.Examples.owner -> Core0.Composed.Examples.owner
Core0.Composed.Examples.view -> Core0.Composed.Examples.view
Core0.Composed.Examples.set_to -> Core0.Composed.Examples.set_to
Core0.Composed.Examples.read -> Core0.Composed.Examples.read
Core0.Composed.Examples.loop -> Core0.Composed.Examples.loop
Core0.Composed.Examples.sample -> Core0.Composed.Examples.sample
Core0.Composed.Examples.full -> Core0.Composed.Examples.full
Core0.Composed.Examples.empty -> Core0.Composed.Examples.empty
Core0.Composed.Examples.iter -> Core0.Composed.Examples.iter
Core0.Composed.Examples.outer -> Core0.Composed.Examples.outer
Core0.Composed.Examples.loan -> Core0.Composed.Examples.loan
Core0.Composed.Examples.inner -> Core0.Composed.Examples.inner
Core0.Composed.Examples.block -> Core0.Composed.Examples.block
Core0.Composed.Examples.restore -> Core0.Composed.Examples.restore
Core0.Composed.Examples.final -> Core0.Composed.Examples.final
Core0.Composed.Examples.inv -> Core0.Composed.Examples.Inv
  constructors: P0=p0 P1=p1 P2=p2 P3=p3 P4=p4 P5=p5 P6=p6 P7=p7 P8=p8 P9=p9 P10=p10
Core0.Composed.Examples.restored -> Core0.Composed.Examples.restored
Core0.Composed.Examples.view_ok -> Core0.Composed.Examples.view_ok
Core0.Composed.Examples.loop_cleanup -> Core0.Composed.Examples.loop_cleanup
Core0.Composed.Examples.final_cleanup -> Core0.Composed.Examples.final_cleanup
Core0.Composed.Examples.graph_checks -> Core0.Composed.Examples.graph_checks
Core0.Composed.Examples.cell -> Core0.Composed.Examples.cell
Core0.Composed.Examples.start -> Core0.Composed.Examples.start
Core0.Composed.Examples.initial -> Core0.Composed.Examples.initial
Core0.Composed.Examples.every_input -> Core0.Composed.Examples.every_input
Core0.Composed.Examples.goes_around_once -> Core0.Composed.Examples.goes_around_once
Core0.Composed.Examples.saved_before_cleanup -> Core0.Composed.Examples.saved_before_cleanup
Core0.Composed.Examples.abort_skips_restore -> Core0.Composed.Examples.abort_skips_restore
Core0.Composed.Examples.bad_cleanup -> Core0.Composed.Examples.bad_cleanup
Core0.Composed.Examples.cannot_certify -> Core0.Composed.Examples.cannot_certify
Core0.Composed.Examples.cannot_hide_return -> Core0.Composed.Examples.cannot_hide_return
Core0.Composed.Examples.conditional -> Core0.Composed.Examples.conditional
Core0.Composed.Examples.skipped -> Core0.Composed.Examples.skipped
Core0.Composed.Examples.reached -> Core0.Composed.Examples.reached
Core0.Composed.Examples.stale -> Core0.Composed.Examples.stale
Core0.Composed.Examples.stale_is_wrong -> Core0.Composed.Examples.stale_is_wrong
Core0.Composed.Examples.stale_has_no_typing -> Core0.Composed.Examples.stale_has_no_typing
Core0.Composed.Examples.none -> Core0.Composed.Examples.none
Core0.Composed.Examples.prog -> Core0.Composed.Examples.prog
Core0.Composed.Examples.falling_to_a_node_with_no_code -> Core0.Composed.Examples.falling_to_a_node_with_no_code
Core0.Composed.Examples.defer_outside_any_frame -> Core0.Composed.Examples.defer_outside_any_frame
Core0.Composed.Examples.break_outside_any_loop -> Core0.Composed.Examples.break_outside_any_loop
```

## Supporting proofs

Lean-only declarations:
- `Core0.Composed.Contracts.p_eq`
- `Core0.Composed.Contracts.owner_eq`
- `Core0.Composed.Contracts.view_eq`
- `Core0.Composed.Contracts.set_to_eq`
- `Core0.Composed.Contracts.read_eq`
- `Core0.Composed.Contracts.loop_eq`
- `Core0.Composed.Contracts.full_eq`
- `Core0.Composed.Contracts.empty_eq`
- `Core0.Composed.Contracts.iter_eq`
- `Core0.Composed.Contracts.outer_eq`
- `Core0.Composed.Contracts.loan_eq`
- `Core0.Composed.Contracts.inner_eq`
- `Core0.Composed.Contracts.block_eq`
- `Core0.Composed.Contracts.restore_eq`
- `Core0.Composed.Contracts.final_eq`
- `Core0.Composed.Contracts.cell_eq`
- `Core0.Composed.Contracts.p0_type`
- `Core0.Composed.Contracts.p1_type`
- `Core0.Composed.Contracts.p2_type`
- `Core0.Composed.Contracts.p3_type`
- `Core0.Composed.Contracts.p4_type`
- `Core0.Composed.Contracts.p5_type`
- `Core0.Composed.Contracts.p6_type`
- `Core0.Composed.Contracts.p7_type`
- `Core0.Composed.Contracts.p8_type`
- `Core0.Composed.Contracts.p9_type`
- `Core0.Composed.Contracts.p10_type`
- `Core0.Composed.pending_actions`
- `Core0.Composed.Contracts.instruction_eq`
- `Core0.Composed.Contracts.pending_eq`
- `Core0.Composed.Contracts.operand_eq`
- `Core0.Composed.Contracts.signal_eq`
- `Core0.Composed.Contracts.push_eq`
- `Core0.Composed.Contracts.resume_eq`
- `Core0.Composed.Contracts.deliver_eq`
- `Core0.Composed.Contracts.dispatch_eq`
- `Core0.Composed.Contracts.advance_eq`
- `Core0.Composed.Contracts.progress_preservation_type`
- `Core0.Composed.Contracts.composed_safety_type`
- `Core0.Composed.Contracts.here_type`
- `Core0.Composed.Contracts.step_type`
- `Core0.Composed.Contracts.abort_exact_type`
- `Core0.Composed.Contracts.job_abort_type`
- `Core0.Composed.Contracts.current_eq`
- `Core0.Composed.Contracts.cause_eq`
- `Core0.Composed.Contracts.aborted_eq`
- `Core0.Composed.Contracts.report_eq`
- `Core0.Composed.Contracts.writes_eq`
- `Core0.Composed.Contracts.writes_sound_type`
- `Core0.Composed.Contracts.lands_eq`
- `Core0.Composed.Contracts.discard_type`
- `Core0.Composed.Contracts.set_type`
- `Core0.Composed.Contracts.branch_type`
- `Core0.Composed.Contracts.enter_type`
- `Core0.Composed.Contracts.lend_type`
- `Core0.Composed.Contracts.defer_type`
- `Core0.Composed.Contracts.perform_type`
- `Core0.Composed.Contracts.jump_type`
- `Core0.Composed.Contracts.weaken_type`
- `Core0.Composed.Contracts.closed_eq`
- `Core0.Composed.Contracts.ready_eq`
- `Core0.Composed.Contracts.typed_eq`
- `Core0.Composed.Contracts.safe_eq`
- `Core0.Composed.Contracts.job_sound_type`
- `Core0.Composed.Contracts.deliver_sound_type`
- `Core0.Composed.Contracts.dispatch_sound_type`
- `Core0.Composed.Contracts.observed_safe_type`
- `Core0.Composed.Contracts.no_wrong_type`
- `Core0.Composed.Contracts.observe_zero`
- `Core0.Composed.Contracts.observe_step`
- `Core0.Composed.Contracts.start_eq`
- `Core0.Composed.Contracts.sample_eq`
- `Core0.Composed.Contracts.conditional_eq`
- `Core0.Composed.Contracts.stale_eq`
- `Core0.Composed.Contracts.restored_eq`
- `Core0.Composed.Contracts.prog_eq`
- `Core0.Composed.Contracts.none_eq`
- `Core0.Composed.Contracts.view_ok_type`
- `Core0.Composed.Contracts.loop_cleanup_type`
- `Core0.Composed.Contracts.final_cleanup_type`
- `Core0.Composed.Contracts.graph_checks_type`
- `Core0.Composed.Contracts.initial_type`
- `Core0.Composed.Contracts.every_input_type`
- `Core0.Composed.Contracts.goes_around_once_type`
- `Core0.Composed.Contracts.saved_before_cleanup_type`
- `Core0.Composed.Contracts.abort_skips_restore_type`
- `Core0.Composed.Contracts.bad_cleanup_type`
- `Core0.Composed.Contracts.cannot_certify_type`
- `Core0.Composed.Contracts.cannot_hide_return_type`
- `Core0.Composed.Contracts.skipped_type`
- `Core0.Composed.Contracts.reached_type`
- `Core0.Composed.Contracts.stale_is_wrong_type`
- `Core0.Composed.Contracts.stale_has_no_typing_type`
- `Core0.Composed.Contracts.falling_to_a_node_with_no_code_type`
- `Core0.Composed.Contracts.defer_outside_any_frame_type`
- `Core0.Composed.Contracts.break_outside_any_loop_type`

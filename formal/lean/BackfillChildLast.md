# Child grants and release

Base `37def6313a4660525d64c6c041490587424bed4c`.

EndChild leaves a hole at Via 0. The parent stays at Via 1. Fallthrough runs the queued jobs before it restores the parent at Via 0. A panic at hook 7 keeps the child write and the frame. Hook 8 never runs in that case.

The capture order determines which cell receives 99. Reservation rejects an aliased shared argument before the receiver starts. The receiver installs a grant for each capture and keeps its ancestry when it forwards the grant. A move can change readiness outside the caller prefix.

A nested move can clear the sibling of a protected field. It cannot clear the protected field. The callback proof uses the graph’s own table. Passage checks the listed code. Reaching Gather still leaves the literal type to check.

The branch proof checks both successors. The loop proof closes the cut on the whole frame and reconstructs the live prefix for any number of back edges. The contracts spell out the graph nodes and the ordered audits. Replay checks Lean. The correspondence to Rocq is manual.

| Source | Git blob | SHA-256 |
| --- | --- | --- |
| `formal/theories/ChildLast.v` | `2de7448ee6e9fdff1bcb668fcfa021897bcb7f88` | `887697b8315090c4d8e7e05836cfece31db9bdd4e9a73231a83312e2a747d94e` |
| `formal/theories/ChildLastAssumptions.v` | `82f9aac5b5fbe1459c228b331350e23e93e64ebb` | `c51d4142d34ccfce9bee9b4c575f487c635b6c66c17e6cdeef865670c1cd3847` |
| `formal/theories/ChildBranch.v` | `082bb90802936d8c84c22392365bd10b9d43fb38` | `1cd032f0e09149f9b19e0187443245ba7b06e7def6739bb4ea164f21cc436588` |
| `formal/theories/ChildBranchAssumptions.v` | `b1627a209a459d736473aa26f1c06c0023da85fd` | `a55eef4deb6b9da12cfeff80a8c94e5e4d885554c9ca6a4d58868e9133cf6434` |
| `formal/theories/ChildLoop.v` | `bc3c443901be09f5b4c89d0baf10a5c130b661dd` | `889668be43328242fd86b6c983810b56d30b7bfe468bc762b18836845586da33` |
| `formal/theories/ChildLoopAssumptions.v` | `5a48f855984f564d8f77b8f0dac55a711621af42` | `480ca1b48f1ab0fd1a3ba61d5dba8b62661982096d2c6388cc14b4a79fc578e2` |
| `formal/theories/ChildCleanup.v` | `a969c66558f928e18de82d46d4b2a53d96e791e5` | `ddca1f717c74c53dd875817a8a50b2337518be8c5718cbe9b71ed52cc09f4fdd` |
| `formal/theories/ChildCleanupAssumptions.v` | `6565dc94dda7b56a863b75832cea24d8abd355de` | `068036a4d324f39b6aeac72d324d15fd737e93e565c4474550119b4e227f8a1c` |
| `formal/theories/CaptureOrder.v` | `6ae6002d96a5f5e244963a92f0111f5c278e8759` | `4b771733d0f77150fe639de93eca801ef26d9c242a8adc31c8d803cc58b5d3c9` |
| `formal/theories/CaptureOrderAssumptions.v` | `ecfa46efd6075a34180b4d4927b5cfc0700e6f20` | `164ff6f6a067c71cbdc5f8c63a74ea05694fd332e8d30977311950796b1091ce` |
| `formal/theories/ArgumentClosure.v` | `75da1a4c892186a273de33a4e1d4ee89bdf3fc1c` | `c97dd169aeb5ed1fa9a78506e7df2f50754f6c407b03c2364a6c57b5603330a3` |
| `formal/theories/ArgumentClosureAssumptions.v` | `acb349653b7bf802017b49b62029fc7f920f370c` | `5823c3deb98b50c527281d566d3dcaa158b8df1ce649f4e83e3473e5e8f1d507` |
| `formal/theories/CaptureGrants.v` | `ebd0e4c4b1aaeaa4c47ed627fb061829342f1906` | `55bfa331475f0caaec7f4a47e0fb2c6372947289fd03d52ff500d6646b4c517c` |
| `formal/theories/CaptureGrantsAssumptions.v` | `f959491064247b1abcd2769d26c5de4fc690d800` | `65dd05911cb1cb874a19914bc97b9348f162c21a07fba8dba3c6e33004f5a641` |
| `formal/theories/CaptureReady.v` | `9973f310e7ddc11890f3a2cd011897110d6aed61` | `f514c874d4e13680fed638615a14ce6fe614874adae69793d9668fb5feb41e16` |
| `formal/theories/CaptureReadyAssumptions.v` | `792459053a4dd7dc0c50f26f030c99ae4d479d28` | `896be35cc0ac29b6dde8d39ac233a6d71bc61eb797770e16717529476f3602bb` |
| `formal/theories/OperandFrame.v` | `358b70ccb1b1e6cb684b1d235e23e62134b7d8d1` | `cacb865771739a6294662a49b7797f0df305d4616c30a7a2345b00f4d74338c2` |
| `formal/theories/OperandFrameAssumptions.v` | `c5536424f5ca48af290e5109ea7dc155cb9729a9` | `4cb2249204d1729e044324b99f4823bc4d881e9e9ec07f279458f93cff38ab84` |
| `formal/theories/CaptureTyped.v` | `6a6abbe7df3a3135a0090cade7a4e6a13b28b96f` | `ed572324c5da0b9b12faf92c059d2a6a95003ac519cce5a9bb410823784e61a5` |
| `formal/theories/CaptureTypedAssumptions.v` | `5c9380e50954cb5953345c0975954fcd2b88ea6e` | `2e2dc77031d123697c40fdf741e4864909568add0e9d20a47affe2fc01244a18` |
| `formal/theories/CaptureSuffix.v` | `d5b4492e194587ea5241ecbece90cc388fbd5306` | `f8eaba7764eb5636aa85381eb19fabb9e1c8407ce8ee4f2447de0bd8ea683a86` |
| `formal/theories/CaptureSuffixAssumptions.v` | `ec806fe115575c0270603bfd3903be698324b77e` | `6eeed5a7e8a23f2ea317bdef8ecc394bdcc47a12392d0011d0197c14dd6444e5` |
| `formal/theories/CallbackBridge.v` | `f8f1789a2e36a6ba82128678557ef4c40cd1f0e6` | `bd623a09523fd7bdf07e37fa7cb6f046b572620be18de37d4ef1023e057c2fa3` |
| `formal/theories/CallbackBridgeAssumptions.v` | `c7548bdb2bd27b4695a9cfded0fdfe12568f83ea` | `5942fe4e1a66d8f4270f054ee139f8ba022008afb26174c0904213de9641a227` |

Lean-only declarations check contracts or split the certificate proofs.
`Core0.ChildLast.Contracts.release_fresh_type`
`Core0.ChildLast.Contracts.dead_name_type`
`Core0.ChildLast.Contracts.parent_exact_type`
`Core0.ChildLast.Contracts.name_distinct`
`Core0.ChildLast.Contracts.parent_eq`
`Core0.ChildLast.Contracts.assign_eq`
`Core0.ChildLast.Contracts.read_eq`
`Core0.ChildLast.Contracts.receiver0_eq`
`Core0.ChildLast.Contracts.source_eq`
`Core0.ChildLast.Contracts.drive_zero`
`Core0.ChildLast.Contracts.drive_succ`
`Core0.ChildLast.Contracts.put_int_eq`
`Core0.ChildLast.Contracts.lower_eq`
`Core0.ChildLast.Contracts.agrees_type`
`Core0.ChildLast.Contracts.accepted_type`
`Core0.ChildLast.Contracts.rejected_type`
`Core0.ChildLast.Contracts.retirement_eq`
`Core0.ChildLast.Contracts.live_retirement_type`
`Core0.ChildLast.Contracts.released_retirement_type`
`Core0.ChildLast.Contracts.retirement_checks_type`
`Core0.ChildLast.Contracts.outer_eq`
`Core0.ChildLast.Contracts.base_eq`
`Core0.ChildLast.Contracts.inner_eq`
`Core0.ChildLast.Contracts.after_eq`
`Core0.ChildLast.Contracts.projected_write_blocked_type`
`Core0.ChildLast.Contracts.projected_write_restored_type`
`Core0.ChildLast.Contracts.projected_eq`
`Core0.ChildLast.Contracts.projected_pair_type`
`Core0.ChildLast.Contracts.stale_child_type`
`Core0.ChildLast.Contracts.pending_cleanup_type`
`Core0.ChildLast.Contracts.certificate_iff_type`
`Core0.ChildLast.Contracts.audited_eq`
`Core0.ChildBranch.continuePrefix`
`Core0.ChildBranch.observePrefix`
`Core0.ChildBranch.Contracts.receiver_eq`
`Core0.ChildBranch.Contracts.lexical_eq`
`Core0.ChildBranch.Contracts.edge_eq`
`Core0.ChildBranch.Contracts.branch_eq`
`Core0.ChildBranch.Contracts.branch_certified_type`
`Core0.ChildBranch.Contracts.outcomes_type`
`Core0.ChildBranch.Contracts.integer_matches_type`
`Core0.ChildBranch.Contracts.releases_required_type`
`Core0.ChildBranch.Contracts.certificate_iff_both_type`
`Core0.ChildBranch.Contracts.prefix_zero`
`Core0.ChildBranch.Contracts.prefix_succ`
`Core0.ChildBranch.Contracts.prefix_reached_type`
`Core0.ChildBranch.Contracts.join_write_type`
`Core0.ChildBranch.Contracts.audited_eq`
`Core0.ChildLoop.Contracts.loop_receiver_eq`
`Core0.ChildLoop.Contracts.loop_grants_eq`
`Core0.ChildLoop.Contracts.loop_domain_eq`
`Core0.ChildLoop.Contracts.child_loop_eq`
`Core0.ChildLoop.Contracts.loop_inputs_type`
`Core0.ChildLoop.Contracts.loop_header_eq`
`Core0.ChildLoop.Contracts.loop_cut_eq`
`Core0.ChildLoop.Contracts.child_loop_body_type`
`Core0.ChildLoop.Contracts.loop_slots_type`
`Core0.ChildLoop.Contracts.child_loop_certified_type`
`Core0.ChildLoop.Contracts.zero_exit_type`
`Core0.ChildLoop.Contracts.zero_parent_exit_type`
`Core0.ChildLoop.Contracts.loop_certificate_iff_type`
`Core0.ChildLoop.Contracts.at_header_eq`
`Core0.ChildLoop.Contracts.slots_eq`
`Core0.ChildLoop.Contracts.enter_header_type`
`Core0.ChildLoop.Contracts.one_back_edge_type`
`Core0.ChildLoop.Contracts.prefix_append_type`
`Core0.ChildLoop.Contracts.repeat_header_type`
`Core0.ChildLoop.Contracts.header_reachable_type`
`Core0.ChildLoop.Contracts.audited_eq`
`Core0.ChildCleanup.Contracts.child_receiver_eq`
`Core0.ChildCleanup.Contracts.queued_child_type`
`Core0.ChildCleanup.Contracts.drain_job_type`
`Core0.ChildCleanup.Contracts.restore_parent_type`
`Core0.ChildCleanup.Contracts.child_cleanup_eq`
`Core0.ChildCleanup.Contracts.inside_eq`
`Core0.ChildCleanup.Contracts.both_hooks_eq`
`Core0.ChildCleanup.Contracts.receiver_scope_eq`
`Core0.ChildCleanup.Contracts.receiver_frame_eq`
`Core0.ChildCleanup.Contracts.child_frame_eq`
`Core0.ChildCleanup.Contracts.stack0_eq`
`Core0.ChildCleanup.Contracts.hook_at_eq`
`Core0.ChildCleanup.Contracts.after_hook_eq`
`Core0.ChildCleanup.nextPre`
`Core0.ChildCleanup.emitPre`
`Core0.ChildCleanup.parentReturn`
`Core0.ChildCleanup.Contracts.child_cleanup_certified_type`
`Core0.ChildCleanup.Contracts.observe_hook_type`
`Core0.ChildCleanup.Contracts.child_cleanup_outcomes_type`
`Core0.ChildCleanup.Contracts.early_site_type`
`Core0.ChildCleanup.Contracts.early_child_release_uncertified_type`
`Core0.ChildCleanup.Contracts.release_boundary_type`
`Core0.ChildCleanup.Contracts.audited_eq`
`Core0.CaptureOrder.Contracts.captures_eq`
`Core0.CaptureOrder.Contracts.receiver_eq`
`Core0.CaptureOrder.Contracts.callback_eq`
`Core0.CaptureOrder.Contracts.left_owner_eq`
`Core0.CaptureOrder.Contracts.right_owner_eq`
`Core0.CaptureOrder.Contracts.capture_pair_eq`
`Core0.CaptureOrder.Contracts.argument_eq`
`Core0.CaptureOrder.Contracts.graph_eq`
`Core0.CaptureOrder.Contracts.cells_eq`
`Core0.CaptureOrder.Contracts.ordered_type`
`Core0.CaptureOrder.Contracts.permuted_type`
`Core0.CaptureOrder.Contracts.vacant_eq`
`Core0.CaptureOrder.Contracts.args_facts_eq`
`Core0.CaptureOrder.Contracts.prefix_facts_eq`
`Core0.CaptureOrder.Contracts.result0_eq`
`Core0.CaptureOrder.first`
`Core0.CaptureOrder.second`
`Core0.CaptureOrder.grants`
`Core0.CaptureOrder.passed`
`Core0.CaptureOrder.initialInputs`
`Core0.CaptureOrder.callbackInputs`
`Core0.CaptureOrder.outer`
`Core0.CaptureOrder.site`
`Core0.CaptureOrder.callee`
`Core0.CaptureOrder.runBody`
`Core0.CaptureOrder.invoke1`
`Core0.CaptureOrder.invoke2`
`Core0.CaptureOrder.discard`
`Core0.CaptureOrder.Contracts.both_certified_type`
`Core0.CaptureOrder.Contracts.audited_eq`
`Core0.ArgumentClosure.Contracts.capture_compatibility_type`
`Core0.ArgumentClosure.Contracts.signature2_eq`
`Core0.ArgumentClosure.Contracts.invoke_eq`
`Core0.ArgumentClosure.Contracts.alias_at_reservation_type`
`Core0.ArgumentClosure.Contracts.call_state_eq`
`Core0.ArgumentClosure.Contracts.dispatch_type`
`Core0.ArgumentClosure.Contracts.alias_rejected_type`
`Core0.ArgumentClosure.Contracts.separate_result_type`
`Core0.ArgumentClosure.direct`
`Core0.ArgumentClosure.forwarded`
`Core0.ArgumentClosure.directInputs`
`Core0.ArgumentClosure.nestedInputs`
`Core0.ArgumentClosure.Contracts.separate_certified_type`
`Core0.ArgumentClosure.Contracts.audited_eq`
`Core0.CaptureGrants.Contracts.reserved_lend_type`
`Core0.CaptureGrants.Contracts.install_prefix_type`
`Core0.CaptureGrants.Contracts.lookup_prefix_type`
`Core0.CaptureGrants.Contracts.receiver_slot_type`
`Core0.CaptureGrants.Contracts.reborrow_path_type`
`Core0.CaptureGrants.Contracts.forwarded_grant_type`
`Core0.CaptureGrants.Contracts.Controls_x_eq`
`Core0.CaptureGrants.Contracts.Controls_y_eq`
`Core0.CaptureGrants.Contracts.Controls_outer_eq`
`Core0.CaptureGrants.Contracts.Controls_caps_eq`
`Core0.CaptureGrants.Contracts.Controls_ps_eq`
`Core0.CaptureGrants.Contracts.Controls_qs_eq`
`Core0.CaptureGrants.Contracts.Controls_gs_eq`
`Core0.CaptureGrants.Contracts.Controls_inner_eq`
`Core0.CaptureGrants.Contracts.Controls_args_eq`
`Core0.CaptureGrants.Contracts.Controls_locks_eq`
`Core0.CaptureGrants.Contracts.Controls_offset_and_ancestry_type`
`Core0.CaptureGrants.Contracts.Controls_pending_blocks_forwarding_type`
`Core0.CaptureGrants.Contracts.Controls_first_exclusive_type`
`Core0.CaptureGrants.Contracts.audited_eq`
`Core0.CaptureReady.Contracts.forwarded_ready_type`
`Core0.CaptureReady.Contracts.recheck_inputs_type`
`Core0.CaptureReady.Contracts.Controls_move_owned_type`
`Core0.CaptureReady.Contracts.Controls_borrowed_eq`
`Core0.CaptureReady.Contracts.Controls_local_grant_eq`
`Core0.CaptureReady.Contracts.Controls_both_eq`
`Core0.CaptureReady.Contracts.Controls_before_borrow_type`
`Core0.CaptureReady.Contracts.Controls_borrowed_slot_iff_type`
`Core0.CaptureReady.Contracts.audited_eq`
`Core0.OperandFrame.Contracts.other_fields_type`
`Core0.OperandFrame.Contracts.replace_frame_type`
`Core0.OperandFrame.Contracts.put_frame_type`
`Core0.OperandFrame.Contracts.preserves_eq`
`Core0.OperandFrame.Contracts.atom_frame_type`
`Core0.OperandFrame.Contracts.operands_preserve_type`
`Core0.OperandFrame.Contracts.activation_inputs_type`
`Core0.OperandFrame.Contracts.typed_owned_call_type`
`Core0.OperandFrame.Contracts.audited_eq`
`Core0.CaptureTyped.Contracts.Controls_frame_eq`
`Core0.CaptureTyped.Contracts.Controls_move_args_eq`
`Core0.CaptureTyped.Contracts.Controls_lend_args_eq`
`Core0.CaptureTyped.Contracts.Controls_move_mask_eq`
`Core0.CaptureTyped.Contracts.Controls_lend_mask_eq`
`Core0.CaptureTyped.Contracts.Controls_owned_typed_type`
`Core0.CaptureTyped.Contracts.Controls_shared_plan_type`
`Core0.CaptureTyped.Contracts.Controls_shared_typed_type`
`Core0.CaptureTyped.Contracts.Controls_shared_cannot_clear_type`
`Core0.CaptureTyped.Contracts.Siblings_left_eq`
`Core0.CaptureTyped.Contracts.Siblings_right_eq`
`Core0.CaptureTyped.Contracts.Siblings_start_facts_eq`
`Core0.CaptureTyped.Contracts.Siblings_after_move_eq`
`Core0.CaptureTyped.Contracts.Siblings_consume_eq`
`Core0.CaptureTyped.Contracts.Siblings_table0_eq`
`Core0.CaptureTyped.Contracts.Siblings_operands_eq`
`Core0.CaptureTyped.Contracts.Siblings_grants0_eq`
`Core0.CaptureTyped.Contracts.Siblings_mask_eq`
`Core0.CaptureTyped.Contracts.Siblings_outer_plan_type`
`Core0.CaptureTyped.Contracts.Siblings_nested_sibling_type`
`Core0.CaptureTyped.Contracts.Siblings_nested_overlap_rejected_type`
`Core0.CaptureTyped.Contracts.audited_eq`
`Core0.CaptureSuffix.Contracts.lend_cons_type`
`Core0.CaptureSuffix.Contracts.lend_prefix_type`
`Core0.CaptureSuffix.Contracts.forward_arguments_type`
`Core0.CaptureSuffix.Contracts.forwarded_call_iff_type`
`Core0.CaptureSuffix.Contracts.Controls_lifted_eq`
`Core0.CaptureSuffix.Contracts.Controls_frame_eq`
`Core0.CaptureSuffix.Contracts.Controls_caller_eq`
`Core0.CaptureSuffix.Contracts.Controls_holes_eq`
`Core0.CaptureSuffix.Contracts.Controls_grants0_eq`
`Core0.CaptureSuffix.Contracts.Controls_checked_type`
`Core0.CaptureSuffix.Contracts.Controls_literal_plan_type`
`Core0.CaptureSuffix.Contracts.Controls_mixed_call_type`
`Core0.CaptureSuffix.Contracts.Controls_wrong_literal_type`
`Core0.CaptureSuffix.Contracts.audited_eq`
`Core0.CallbackBridge.Contracts.listed_invocation_type`
`Core0.CallbackBridge.Contracts.invocation_eq`
`Core0.CallbackBridge.Contracts.decode_invocation_type`
`Core0.CallbackBridge.Contracts.gathering_eq`
`Core0.CallbackBridge.Contracts.reserve_invocation_type`
`Core0.CallbackBridge.Contracts.typed_invocation_type`
`Core0.CallbackBridge.Contracts.passed_invocation_type`
`Core0.CallbackBridge.Contracts.Controls_recv_eq`
`Core0.CallbackBridge.Contracts.Controls_pass_eq`
`Core0.CallbackBridge.Contracts.Controls_graph_eq`
`Core0.CallbackBridge.Contracts.Controls_sender_eq`
`Core0.CallbackBridge.Contracts.Controls_saved0_eq`
`Core0.CallbackBridge.Contracts.Controls_active_frame_eq`
`Core0.CallbackBridge.Contracts.Controls_site_eq`
`Core0.CallbackBridge.Contracts.Controls_call_at_eq`
`Core0.CallbackBridge.Contracts.Controls_next_at_eq`
`Core0.CallbackBridge.Contracts.Controls_accepted_type`
`Core0.CallbackBridge.Contracts.Controls_reserved_type`
`Core0.CallbackBridge.Contracts.Controls_cells_eq`
`Core0.CallbackBridge.Contracts.Controls_at_site_eq`
`Core0.CallbackBridge.Contracts.Controls_site_reached_type`
`Core0.CallbackBridge.Contracts.Controls_site_matches_type`
`Core0.CallbackBridge.Contracts.Controls_gather_reached_type`
`Core0.CallbackBridge.Contracts.Controls_blocked_type`
`Core0.CallbackBridge.Contracts.Controls_no_edge_type`
`Core0.CallbackBridge.Contracts.Controls_literal_typed_iff_type`
`Core0.CallbackBridge.Contracts.audited_eq`

The [OperandFrame schemes](OperandFramePremiseOrder.md) generate two induction principles outside the declaration map. The inventory counts their interfaces and contracts as Lean-only declarations:
`Core0.OperandFrame.expr_frame_ind`
`Core0.OperandFrame.Contracts.expr_frame_ind_type`
`Core0.OperandFrame.args_frame_ind`
`Core0.OperandFrame.Contracts.args_frame_ind_type`

The four replay roots add no historical theorem pairs.

## Declaration map

### `Core0.ChildLast` (30)

```text
Core0.ChildLast.release_fresh -> Core0.ChildLast.release_fresh
Core0.ChildLast.dead_name -> Core0.ChildLast.dead_name
Core0.ChildLast.parent_exact -> Core0.ChildLast.parent_exact
Core0.ChildLast.name -> Core0.ChildLast.name
  constructors: Child=Child Parent=Parent
Core0.ChildLast.parent -> Core0.ChildLast.parent
Core0.ChildLast.assign -> Core0.ChildLast.assign
Core0.ChildLast.read -> Core0.ChildLast.read
Core0.ChildLast.receiver0 -> Core0.ChildLast.receiver0
Core0.ChildLast.source -> Core0.ChildLast.source
Core0.ChildLast.drive -> Core0.ChildLast.drive
Core0.ChildLast.put_int -> Core0.ChildLast.put_int
Core0.ChildLast.lower -> Core0.ChildLast.lower
Core0.ChildLast.agrees -> Core0.ChildLast.agrees
Core0.ChildLast.accepted -> Core0.ChildLast.accepted
Core0.ChildLast.rejected -> Core0.ChildLast.rejected
Core0.ChildLast.retirement -> Core0.ChildLast.retirement
Core0.ChildLast.live_retirement -> Core0.ChildLast.live_retirement
Core0.ChildLast.released_retirement -> Core0.ChildLast.released_retirement
Core0.ChildLast.retirement_checks -> Core0.ChildLast.retirement_checks
Core0.ChildLast.outer -> Core0.ChildLast.outer
Core0.ChildLast.base -> Core0.ChildLast.base
Core0.ChildLast.inner -> Core0.ChildLast.inner
Core0.ChildLast.after -> Core0.ChildLast.after
Core0.ChildLast.projected_write_blocked -> Core0.ChildLast.projected_write_blocked
Core0.ChildLast.projected_write_restored -> Core0.ChildLast.projected_write_restored
Core0.ChildLast.projected -> Core0.ChildLast.projected
Core0.ChildLast.projected_pair -> Core0.ChildLast.projected_pair
Core0.ChildLast.stale_child -> Core0.ChildLast.stale_child
Core0.ChildLast.pending_cleanup -> Core0.ChildLast.pending_cleanup
Core0.ChildLast.certificate_iff -> Core0.ChildLast.certificate_iff
```

### `Core0.ChildLastAssumptions` (1)

```text
Core0.ChildLastAssumptions.audited -> Core0.ChildLastAssumptions.audited
```

### `Core0.ChildBranch` (12)

```text
Core0.ChildBranch.receiver -> Core0.ChildBranch.receiver
Core0.ChildBranch.lexical -> Core0.ChildBranch.lexical
Core0.ChildBranch.edge -> Core0.ChildBranch.edge
Core0.ChildBranch.branch -> Core0.ChildBranch.branch
Core0.ChildBranch.branch_certified -> Core0.ChildBranch.branch_certified
Core0.ChildBranch.outcomes -> Core0.ChildBranch.outcomes
Core0.ChildBranch.integer_matches -> Core0.ChildBranch.integer_matches
Core0.ChildBranch.releases_required -> Core0.ChildBranch.releases_required
Core0.ChildBranch.certificate_iff_both -> Core0.ChildBranch.certificate_iff_both
Core0.ChildBranch.prefix -> Core0.ChildBranch.livePrefix
Core0.ChildBranch.prefix_reached -> Core0.ChildBranch.prefix_reached
Core0.ChildBranch.join_write -> Core0.ChildBranch.join_write
```

### `Core0.ChildBranchAssumptions` (1)

```text
Core0.ChildBranchAssumptions.audited -> Core0.ChildBranchAssumptions.audited
```

### `Core0.ChildLoop` (20)

```text
Core0.ChildLoop.loop_receiver -> Core0.ChildLoop.loop_receiver
Core0.ChildLoop.loop_grants -> Core0.ChildLoop.loop_grants
Core0.ChildLoop.loop_domain -> Core0.ChildLoop.loop_domain
Core0.ChildLoop.child_loop -> Core0.ChildLoop.child_loop
Core0.ChildLoop.loop_inputs -> Core0.ChildLoop.loop_inputs
Core0.ChildLoop.loop_header -> Core0.ChildLoop.loop_header
Core0.ChildLoop.loop_cut -> Core0.ChildLoop.loop_cut
Core0.ChildLoop.child_loop_body -> Core0.ChildLoop.child_loop_body
Core0.ChildLoop.loop_slots -> Core0.ChildLoop.loop_slots
Core0.ChildLoop.child_loop_certified -> Core0.ChildLoop.child_loop_certified
Core0.ChildLoop.zero_exit -> Core0.ChildLoop.zero_exit
Core0.ChildLoop.zero_parent_exit -> Core0.ChildLoop.zero_parent_exit
Core0.ChildLoop.loop_certificate_iff -> Core0.ChildLoop.loop_certificate_iff
Core0.ChildLoop.at_header -> Core0.ChildLoop.at_header
Core0.ChildLoop.slots -> Core0.ChildLoop.slots
Core0.ChildLoop.enter_header -> Core0.ChildLoop.enter_header
Core0.ChildLoop.one_back_edge -> Core0.ChildLoop.one_back_edge
Core0.ChildLoop.prefix_append -> Core0.ChildLoop.prefix_append
Core0.ChildLoop.repeat_header -> Core0.ChildLoop.repeat_header
Core0.ChildLoop.header_reachable -> Core0.ChildLoop.header_reachable
```

### `Core0.ChildLoopAssumptions` (1)

```text
Core0.ChildLoopAssumptions.audited -> Core0.ChildLoopAssumptions.audited
```

### `Core0.ChildCleanup` (19)

```text
Core0.ChildCleanup.child_receiver -> Core0.ChildCleanup.child_receiver
Core0.ChildCleanup.queued_child -> Core0.ChildCleanup.queued_child
Core0.ChildCleanup.drain_job -> Core0.ChildCleanup.drain_job
Core0.ChildCleanup.restore_parent -> Core0.ChildCleanup.restore_parent
Core0.ChildCleanup.child_cleanup -> Core0.ChildCleanup.child_cleanup
Core0.ChildCleanup.child_cleanup_certified -> Core0.ChildCleanup.child_cleanup_certified
Core0.ChildCleanup.inside -> Core0.ChildCleanup.inside
Core0.ChildCleanup.both_hooks -> Core0.ChildCleanup.both_hooks
Core0.ChildCleanup.receiver_scope -> Core0.ChildCleanup.receiver_scope
Core0.ChildCleanup.receiver_frame -> Core0.ChildCleanup.receiver_frame
Core0.ChildCleanup.child_frame -> Core0.ChildCleanup.child_frame
Core0.ChildCleanup.stack0 -> Core0.ChildCleanup.stack0
Core0.ChildCleanup.hook_at -> Core0.ChildCleanup.hook_at
Core0.ChildCleanup.after_hook -> Core0.ChildCleanup.after_hook
Core0.ChildCleanup.observe_hook -> Core0.ChildCleanup.observe_hook
Core0.ChildCleanup.child_cleanup_outcomes -> Core0.ChildCleanup.child_cleanup_outcomes
Core0.ChildCleanup.early_site -> Core0.ChildCleanup.early_site
Core0.ChildCleanup.early_child_release_uncertified -> Core0.ChildCleanup.early_child_release_uncertified
Core0.ChildCleanup.release_boundary -> Core0.ChildCleanup.release_boundary
```

### `Core0.ChildCleanupAssumptions` (1)

```text
Core0.ChildCleanupAssumptions.audited -> Core0.ChildCleanupAssumptions.audited
```

### `Core0.CaptureOrder` (16)

```text
Core0.CaptureOrder.captures -> Core0.CaptureOrder.captures
Core0.CaptureOrder.receiver -> Core0.CaptureOrder.receiver
Core0.CaptureOrder.callback -> Core0.CaptureOrder.callback
Core0.CaptureOrder.left_owner -> Core0.CaptureOrder.left_owner
Core0.CaptureOrder.right_owner -> Core0.CaptureOrder.right_owner
Core0.CaptureOrder.capture_pair -> Core0.CaptureOrder.capture_pair
Core0.CaptureOrder.argument -> Core0.CaptureOrder.argument
Core0.CaptureOrder.graph -> Core0.CaptureOrder.graph
Core0.CaptureOrder.cells -> Core0.CaptureOrder.cells
Core0.CaptureOrder.ordered -> Core0.CaptureOrder.ordered
Core0.CaptureOrder.permuted -> Core0.CaptureOrder.permuted
Core0.CaptureOrder.vacant -> Core0.CaptureOrder.vacant
Core0.CaptureOrder.args_facts -> Core0.CaptureOrder.args_facts
Core0.CaptureOrder.prefix_facts -> Core0.CaptureOrder.prefix_facts
Core0.CaptureOrder.result0 -> Core0.CaptureOrder.result0
Core0.CaptureOrder.both_certified -> Core0.CaptureOrder.both_certified
```

### `Core0.CaptureOrderAssumptions` (1)

```text
Core0.CaptureOrderAssumptions.audited -> Core0.CaptureOrderAssumptions.audited
```

### `Core0.ArgumentClosure` (9)

```text
Core0.ArgumentClosure.capture_compatibility -> Core0.ArgumentClosure.capture_compatibility
Core0.ArgumentClosure.signature2 -> Core0.ArgumentClosure.signature2
Core0.ArgumentClosure.invoke -> Core0.ArgumentClosure.invoke
Core0.ArgumentClosure.alias_at_reservation -> Core0.ArgumentClosure.alias_at_reservation
Core0.ArgumentClosure.call_state -> Core0.ArgumentClosure.call_state
Core0.ArgumentClosure.dispatch -> Core0.ArgumentClosure.dispatch
Core0.ArgumentClosure.alias_rejected -> Core0.ArgumentClosure.alias_rejected
Core0.ArgumentClosure.separate_result -> Core0.ArgumentClosure.separate_result
Core0.ArgumentClosure.separate_certified -> Core0.ArgumentClosure.separate_certified
```

### `Core0.ArgumentClosureAssumptions` (1)

```text
Core0.ArgumentClosureAssumptions.audited -> Core0.ArgumentClosureAssumptions.audited
```

### `Core0.CaptureGrants` (19)

```text
Core0.CaptureGrants.reserved_lend -> Core0.CaptureGrants.reserved_lend
Core0.CaptureGrants.install_prefix -> Core0.CaptureGrants.install_prefix
Core0.CaptureGrants.lookup_prefix -> Core0.CaptureGrants.lookup_prefix
Core0.CaptureGrants.receiver_slot -> Core0.CaptureGrants.receiver_slot
Core0.CaptureGrants.reborrow_path -> Core0.CaptureGrants.reborrow_path
Core0.CaptureGrants.forwarded_grant -> Core0.CaptureGrants.forwarded_grant
Core0.CaptureGrants.Controls.x -> Core0.CaptureGrants.Controls.x
Core0.CaptureGrants.Controls.y -> Core0.CaptureGrants.Controls.y
Core0.CaptureGrants.Controls.outer -> Core0.CaptureGrants.Controls.outer
Core0.CaptureGrants.Controls.caps -> Core0.CaptureGrants.Controls.caps
Core0.CaptureGrants.Controls.ps -> Core0.CaptureGrants.Controls.ps
Core0.CaptureGrants.Controls.qs -> Core0.CaptureGrants.Controls.qs
Core0.CaptureGrants.Controls.gs -> Core0.CaptureGrants.Controls.gs
Core0.CaptureGrants.Controls.inner -> Core0.CaptureGrants.Controls.inner
Core0.CaptureGrants.Controls.args -> Core0.CaptureGrants.Controls.args
Core0.CaptureGrants.Controls.locks -> Core0.CaptureGrants.Controls.locks
Core0.CaptureGrants.Controls.offset_and_ancestry -> Core0.CaptureGrants.Controls.offset_and_ancestry
Core0.CaptureGrants.Controls.pending_blocks_forwarding -> Core0.CaptureGrants.Controls.pending_blocks_forwarding
Core0.CaptureGrants.Controls.first_exclusive -> Core0.CaptureGrants.Controls.first_exclusive
```

### `Core0.CaptureGrantsAssumptions` (1)

```text
Core0.CaptureGrantsAssumptions.audited -> Core0.CaptureGrantsAssumptions.audited
```

### `Core0.CaptureReady` (8)

```text
Core0.CaptureReady.forwarded_ready -> Core0.CaptureReady.forwarded_ready
Core0.CaptureReady.recheck_inputs -> Core0.CaptureReady.recheck_inputs
Core0.CaptureReady.Controls.move_owned -> Core0.CaptureReady.Controls.move_owned
Core0.CaptureReady.Controls.borrowed -> Core0.CaptureReady.Controls.borrowed
Core0.CaptureReady.Controls.local_grant -> Core0.CaptureReady.Controls.local_grant
Core0.CaptureReady.Controls.both -> Core0.CaptureReady.Controls.both
Core0.CaptureReady.Controls.before_borrow -> Core0.CaptureReady.Controls.before_borrow
Core0.CaptureReady.Controls.borrowed_slot_iff -> Core0.CaptureReady.Controls.borrowed_slot_iff
```

### `Core0.CaptureReadyAssumptions` (1)

```text
Core0.CaptureReadyAssumptions.audited -> Core0.CaptureReadyAssumptions.audited
```

### `Core0.OperandFrame` (8)

```text
Core0.OperandFrame.other_fields -> Core0.OperandFrame.other_fields
Core0.OperandFrame.replace_frame -> Core0.OperandFrame.replace_frame
Core0.OperandFrame.put_frame -> Core0.OperandFrame.put_frame
Core0.OperandFrame.preserves -> Core0.OperandFrame.preserves
Core0.OperandFrame.atom_frame -> Core0.OperandFrame.atom_frame
Core0.OperandFrame.operands_preserve -> Core0.OperandFrame.operands_preserve
Core0.OperandFrame.activation_inputs -> Core0.OperandFrame.activation_inputs
Core0.OperandFrame.typed_owned_call -> Core0.OperandFrame.typed_owned_call
```

### `Core0.OperandFrameAssumptions` (1)

```text
Core0.OperandFrameAssumptions.audited -> Core0.OperandFrameAssumptions.audited
```

### `Core0.CaptureTyped` (21)

```text
Core0.CaptureTyped.Controls.frame -> Core0.CaptureTyped.Controls.frame
Core0.CaptureTyped.Controls.move_args -> Core0.CaptureTyped.Controls.move_args
Core0.CaptureTyped.Controls.lend_args -> Core0.CaptureTyped.Controls.lend_args
Core0.CaptureTyped.Controls.move_mask -> Core0.CaptureTyped.Controls.move_mask
Core0.CaptureTyped.Controls.lend_mask -> Core0.CaptureTyped.Controls.lend_mask
Core0.CaptureTyped.Controls.owned_typed -> Core0.CaptureTyped.Controls.owned_typed
Core0.CaptureTyped.Controls.shared_plan -> Core0.CaptureTyped.Controls.shared_plan
Core0.CaptureTyped.Controls.shared_typed -> Core0.CaptureTyped.Controls.shared_typed
Core0.CaptureTyped.Controls.shared_cannot_clear -> Core0.CaptureTyped.Controls.shared_cannot_clear
Core0.CaptureTyped.Siblings.left -> Core0.CaptureTyped.Siblings.left
Core0.CaptureTyped.Siblings.right -> Core0.CaptureTyped.Siblings.right
Core0.CaptureTyped.Siblings.start_facts -> Core0.CaptureTyped.Siblings.start_facts
Core0.CaptureTyped.Siblings.after_move -> Core0.CaptureTyped.Siblings.after_move
Core0.CaptureTyped.Siblings.consume -> Core0.CaptureTyped.Siblings.consume
Core0.CaptureTyped.Siblings.table0 -> Core0.CaptureTyped.Siblings.table0
Core0.CaptureTyped.Siblings.operands -> Core0.CaptureTyped.Siblings.operands
Core0.CaptureTyped.Siblings.grants0 -> Core0.CaptureTyped.Siblings.grants0
Core0.CaptureTyped.Siblings.mask -> Core0.CaptureTyped.Siblings.mask
Core0.CaptureTyped.Siblings.outer_plan -> Core0.CaptureTyped.Siblings.outer_plan
Core0.CaptureTyped.Siblings.nested_sibling -> Core0.CaptureTyped.Siblings.nested_sibling
Core0.CaptureTyped.Siblings.nested_overlap_rejected -> Core0.CaptureTyped.Siblings.nested_overlap_rejected
```

### `Core0.CaptureTypedAssumptions` (1)

```text
Core0.CaptureTypedAssumptions.audited -> Core0.CaptureTypedAssumptions.audited
```

### `Core0.CaptureSuffix` (13)

```text
Core0.CaptureSuffix.lend_cons -> Core0.CaptureSuffix.lend_cons
Core0.CaptureSuffix.lend_prefix -> Core0.CaptureSuffix.lend_prefix
Core0.CaptureSuffix.forward_arguments -> Core0.CaptureSuffix.forward_arguments
Core0.CaptureSuffix.forwarded_call_iff -> Core0.CaptureSuffix.forwarded_call_iff
Core0.CaptureSuffix.Controls.lifted -> Core0.CaptureSuffix.Controls.lifted
Core0.CaptureSuffix.Controls.frame -> Core0.CaptureSuffix.Controls.frame
Core0.CaptureSuffix.Controls.caller -> Core0.CaptureSuffix.Controls.caller
Core0.CaptureSuffix.Controls.holes -> Core0.CaptureSuffix.Controls.holes
Core0.CaptureSuffix.Controls.grants0 -> Core0.CaptureSuffix.Controls.grants0
Core0.CaptureSuffix.Controls.checked -> Core0.CaptureSuffix.Controls.checked
Core0.CaptureSuffix.Controls.literal_plan -> Core0.CaptureSuffix.Controls.literal_plan
Core0.CaptureSuffix.Controls.mixed_call -> Core0.CaptureSuffix.Controls.mixed_call
Core0.CaptureSuffix.Controls.wrong_literal -> Core0.CaptureSuffix.Controls.wrong_literal
```

### `Core0.CaptureSuffixAssumptions` (1)

```text
Core0.CaptureSuffixAssumptions.audited -> Core0.CaptureSuffixAssumptions.audited
```

### `Core0.CallbackBridge` (26)

```text
Core0.CallbackBridge.listed_invocation -> Core0.CallbackBridge.listed_invocation
Core0.CallbackBridge.invocation -> Core0.CallbackBridge.invocation
Core0.CallbackBridge.decode_invocation -> Core0.CallbackBridge.decode_invocation
Core0.CallbackBridge.gathering -> Core0.CallbackBridge.gathering
Core0.CallbackBridge.reserve_invocation -> Core0.CallbackBridge.reserve_invocation
Core0.CallbackBridge.typed_invocation -> Core0.CallbackBridge.typed_invocation
Core0.CallbackBridge.passed_invocation -> Core0.CallbackBridge.passed_invocation
Core0.CallbackBridge.Controls.recv -> Core0.CallbackBridge.Controls.recv
Core0.CallbackBridge.Controls.pass -> Core0.CallbackBridge.Controls.pass
Core0.CallbackBridge.Controls.graph -> Core0.CallbackBridge.Controls.graph
Core0.CallbackBridge.Controls.sender -> Core0.CallbackBridge.Controls.sender
Core0.CallbackBridge.Controls.saved0 -> Core0.CallbackBridge.Controls.saved0
Core0.CallbackBridge.Controls.active_frame -> Core0.CallbackBridge.Controls.active_frame
Core0.CallbackBridge.Controls.site -> Core0.CallbackBridge.Controls.site
Core0.CallbackBridge.Controls.call_at -> Core0.CallbackBridge.Controls.call_at
Core0.CallbackBridge.Controls.next_at -> Core0.CallbackBridge.Controls.next_at
Core0.CallbackBridge.Controls.accepted -> Core0.CallbackBridge.Controls.accepted
Core0.CallbackBridge.Controls.reserved -> Core0.CallbackBridge.Controls.reserved
Core0.CallbackBridge.Controls.cells -> Core0.CallbackBridge.Controls.cells
Core0.CallbackBridge.Controls.at_site -> Core0.CallbackBridge.Controls.at_site
Core0.CallbackBridge.Controls.site_reached -> Core0.CallbackBridge.Controls.site_reached
Core0.CallbackBridge.Controls.site_matches -> Core0.CallbackBridge.Controls.site_matches
Core0.CallbackBridge.Controls.gather_reached -> Core0.CallbackBridge.Controls.gather_reached
Core0.CallbackBridge.Controls.blocked -> Core0.CallbackBridge.Controls.blocked
Core0.CallbackBridge.Controls.no_edge -> Core0.CallbackBridge.Controls.no_edge
Core0.CallbackBridge.Controls.literal_typed_iff -> Core0.CallbackBridge.Controls.literal_typed_iff
```

### `Core0.CallbackBridgeAssumptions` (1)

```text
Core0.CallbackBridgeAssumptions.audited -> Core0.CallbackBridgeAssumptions.audited
```

# GraphJoin

Base `613b8522a2a37f48561a5deb4823bc64ef835664`. Lean 4.10.0.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphJoin.v` | `15e12e7bd3bd722b405a5f89121b0c0f2b23cc95` | `0dbf475d253afad50b6aee9172caba6d4c90d2996026b80197e82f07231858a3` |

Audit tuple source, Git blob and SHA-256: `formal/theories/GraphJoinAssumptions.v`, `0262ce79a9e0ae9d8cc2658bb3562781f64b070a`, `9645ce39e34f39723e77262462af92a244015bca46f2d9a8cc175c79f273e315`.

The Core0 proof follows the entry row through both arms of Test. At PC 4 it needs each exact pending job list even when the table contains extra rows. Equal hooks can share a row. CallCases.run preserves the input store and emits User 1 for the nonzero input and User 2 for zero. The two generated trace equations give no additional source credit.

The module declares no constructors or fields. LastCases.graph builds Program with no functions and no receive entries. The block level uses lOpen block. Each pending row keeps a singleton hook list. Trace outcomes use the inherited Done and User constructors.

Lean-only declarations (earlier extracted validator checks): `Validator.Join.bothRequired`, `Validator.Join.distinctJobs`, `Validator.Join.identicalJobs`.

The assumptions file supplies the audit tuple only. Its members in order are `both_required`, `distinct_jobs`, `identical_jobs`, `branch_traces`. The pairs below are manual correspondence claims.

Lean-only declarations (typed contracts): `Core0.GraphJoin.Contracts.both_type`, `Core0.GraphJoin.Contracts.distinct_type`, `Core0.GraphJoin.Contracts.identical_type`, `Core0.GraphJoin.Contracts.branches_type`.

Lean-only declarations (weakening and recovery): `Core0.GraphJoin.jobsRecovery`, `Core0.GraphJoin.Contracts.traceRecovery`.

## Lexical identities

Offsets count UTF-8 bytes from the start of the source to the first byte of the name.

| Name | Section | Byte |
|---|---|---:|
| `graph` | file | 520 |
| `F` | file | 759 |
| `outside` | file | 795 |
| `inside` | file | 847 |
| `pending` | file | 922 |
| `both_required` | file | 1087 |
| `table` | file | 2340 |
| `check` | file | 2444 |
| `distinct_jobs` | file | 2563 |
| `identical_jobs` | file | 2869 |
| `branch_traces` | file | 2950 |

## Declaration map

### `Core0.GraphJoin` (11)

```text
Core0.GraphJoin.graph -> Core0.GraphJoin.graph
Core0.GraphJoin.F -> Core0.GraphJoin.F
Core0.GraphJoin.outside -> Core0.GraphJoin.outside
Core0.GraphJoin.inside -> Core0.GraphJoin.inside
Core0.GraphJoin.pending -> Core0.GraphJoin.pending
Core0.GraphJoin.both_required -> Core0.GraphJoin.bothRequired
Core0.GraphJoin.table -> Core0.GraphJoin.table
Core0.GraphJoin.check -> Core0.GraphJoin.check
Core0.GraphJoin.distinct_jobs -> Core0.GraphJoin.distinctJobs
Core0.GraphJoin.identical_jobs -> Core0.GraphJoin.identicalJobs
Core0.GraphJoin.branch_traces -> Core0.GraphJoin.branchTraces
```

## Generated support outside the declaration map

The two branch traces used to share one audit entry. The manual proof
now covers both outcomes. Replay keeps both generated checks. The
inventory requires a classification for the whole module once it sees
one declaration, so this section lists all of Pilot/Equations.lean.
None of these checks adds a historical pair or an audit target.

With Rocq 9.3.1 and Lean 4.10.0, transfer/examples.py reproduced the
checked-in model and equations byte for byte. Its wrappers yielded 365
equalities from 298 of 489 Examples. Each suffix counts emitted comparisons
from zero within one wrapper. A skipped proposition consumes no index.
Lean proves the translated equalities by reflexivity. They do not establish
that extraction preserves the source propositions. Replay lists 16 of
these theorems as explicit roots and checks the entire module.

### formal/theories/Examples.v

Lean-only declaration: `Machine.test_Examples_partial_move_read_is_wrong_0`.

Lean-only declaration: `Machine.test_Examples_expired_loan_is_wrong_0`.

Lean-only declaration: `Machine.test_Examples_uninitialized_anchor_is_wrong_0`.

Lean-only declaration: `Machine.test_Examples_conflicting_write_is_wrong_0`.

### formal/theories/Core1Examples.v

Lean-only declaration: `Machine.test_Core1Examples_lookup_executes_0`.

Lean-only declaration: `Machine.test_Core1Examples_take_and_return_executes_0`.

### formal/theories/Core2Examples.v

Lean-only declaration: `Machine.test_Core2Examples_push_len_executes_0`.

Lean-only declaration: `Machine.test_Core2Examples_set_copy_executes_0`.

### formal/theories/IndexExamples.v

Lean-only declaration: `Machine.test_IndexExamples_both_shared_0`.

Lean-only declaration: `Machine.test_IndexExamples_at_length_0`.

Lean-only declaration: `Machine.test_IndexExamples_empty_collection_0`.

Lean-only declaration: `Machine.test_IndexExamples_empty_collection_1`.

Lean-only declaration: `Machine.test_IndexExamples_shared_then_writer_0`.

Lean-only declaration: `Machine.test_IndexExamples_writer_then_reader_0`.

Lean-only declaration: `Machine.test_IndexExamples_two_writers_0`.

Lean-only declaration: `Machine.test_IndexExamples_shared_is_read_only_0`.

Lean-only declaration: `Machine.test_IndexExamples_reject_stale_0`.

Lean-only declaration: `Machine.test_IndexExamples_stale_is_wrong_0`.

Lean-only declaration: `Machine.test_IndexExamples_after_end_0`.

Lean-only declaration: `Machine.test_IndexExamples_expired_name_0`.

Lean-only declaration: `Machine.test_IndexExamples_sibling_allowed_0`.

Lean-only declaration: `Machine.test_IndexExamples_ambient_parent_blocks_index_0`.

Lean-only declaration: `Machine.test_IndexExamples_pending_reader_blocks_index_write_0`.

Lean-only declaration: `Machine.test_IndexExamples_indexed_blocks_parent_0`.

Lean-only declaration: `Machine.test_IndexExamples_indexed_allows_sibling_0`.

Lean-only declaration: `Machine.test_IndexExamples_older_name_cannot_bypass_mask_0`.

Lean-only declaration: `Machine.test_IndexExamples_receiver_cannot_activate_over_index_0`.

Lean-only declaration: `Machine.test_IndexExamples_undeclared_bind_0`.

Lean-only declaration: `Machine.test_IndexExamples_undeclared_replace_0`.

### formal/theories/Exit.v

Lean-only declaration: `Machine.test_Exit_Examples_returned_0`.

Lean-only declaration: `Machine.test_Exit_Examples_broken_0`.

Lean-only declaration: `Machine.test_Exit_Examples_continued_0`.

Lean-only declaration: `Machine.test_Exit_Examples_normal_0`.

Lean-only declaration: `Machine.test_Exit_Examples_stray_0`.

Lean-only declaration: `Machine.test_Exit_fall_iteration_0`.

### formal/theories/Deferred.v

Lean-only declaration: `Machine.test_Deferred_Examples_reverse_on_break_0`.

Lean-only declaration: `Machine.test_Deferred_Examples_current_store_0`.

Lean-only declaration: `Machine.test_Deferred_Examples_protects_return_0`.

Lean-only declaration: `Machine.test_Deferred_Examples_read_before_move_0`.

Lean-only declaration: `Machine.test_Deferred_Examples_move_before_read_0`.

Lean-only declaration: `Machine.test_Deferred_Examples_own_loan_0`.

Lean-only declaration: `Machine.test_Deferred_Examples_outer_loan_0`.

Lean-only declaration: `Machine.test_Deferred_Examples_no_loan_0`.

### formal/theories/Destruction.v

Lean-only declaration: `Machine.test_Destruction_Examples_reverse_bindings_forward_fields_0`.

Lean-only declaration: `Machine.test_Destruction_Examples_moved_by_rhs_0`.

Lean-only declaration: `Machine.test_Destruction_Examples_overwrite_0`.

Lean-only declaration: `Machine.test_Destruction_Examples_incomplete_receiver_0`.

Lean-only declaration: `Machine.test_Destruction_Examples_failed_rhs_0`.

Lean-only declaration: `Machine.test_Destruction_Examples_deferred_move_0`.

Lean-only declaration: `Machine.test_Destruction_Examples_no_deferred_move_0`.

### formal/theories/Captures.v

Lean-only declaration: `Machine.test_Captures_Examples_released_after_last_call_0`.

### formal/theories/Panics.v

Lean-only declaration: `Machine.test_Panics_Examples_bad_cleanup_is_stuck_0`.

Lean-only declaration: `Machine.test_Panics_Examples_no_unwind_0`.

Lean-only declaration: `Machine.test_Panics_Examples_exact_boundary_0`.

Lean-only declaration: `Machine.test_Panics_Examples_abort_in_drop_0`.

Lean-only declaration: `Machine.test_Panics_Examples_normal_cleanup_0`.

Lean-only declaration: `Machine.test_Panics_stale_projects_to_stuck_0`.

Lean-only declaration: `Machine.test_Panics_bounds_projects_to_abort_0`.

Lean-only declaration: `Machine.test_Panics_out_of_fuel_is_stuck_0`.

### formal/theories/Composed.v

Lean-only declaration: `Machine.test_Composed_Examples_goes_around_once_0`.

Lean-only declaration: `Machine.test_Composed_Examples_saved_before_cleanup_0`.

Lean-only declaration: `Machine.test_Composed_Examples_abort_skips_restore_0`.

Lean-only declaration: `Machine.test_Composed_Examples_bad_cleanup_0`.

Lean-only declaration: `Machine.test_Composed_Examples_skipped_0`.

Lean-only declaration: `Machine.test_Composed_Examples_reached_0`.

Lean-only declaration: `Machine.test_Composed_Examples_stale_is_wrong_0`.

Lean-only declaration: `Machine.test_Composed_Examples_falling_to_a_node_with_no_code_0`.

Lean-only declaration: `Machine.test_Composed_Examples_defer_outside_any_frame_0`.

Lean-only declaration: `Machine.test_Composed_Examples_break_outside_any_loop_0`.

### formal/theories/Origins.v

Lean-only declaration: `Machine.test_Origins_Examples_pattern_stale_0`.

Lean-only declaration: `Machine.test_Origins_Examples_stale_copy_0`.

Lean-only declaration: `Machine.test_Origins_Patterns_parent_write_stales_field_view_0`.

Lean-only declaration: `Machine.test_Origins_Patterns_field_write_stales_whole_view_0`.

### formal/theories/OriginOrder.v

Lean-only declaration: `Machine.test_OriginOrder_Cases_reverse_fails_0`.

Lean-only declaration: `Machine.test_OriginOrder_Cases_reverse_fails_1`.

Lean-only declaration: `Machine.test_OriginOrder_Cases_dropping_is_unsafe_0`.

Lean-only declaration: `Machine.test_OriginOrder_Cases_dropping_is_unsafe_1`.

Lean-only declaration: `Machine.test_OriginOrder_Cases_inventing_is_unsafe_0`.

Lean-only declaration: `Machine.test_OriginOrder_Cases_inventing_is_unsafe_1`.

### formal/theories/Validator.v

Lean-only declaration: `Machine.test_Validator_Cases_loop_join_0`.

Lean-only declaration: `Machine.test_Validator_Cases_omitted_predecessor_0`.

Lean-only declaration: `Machine.test_Validator_Cases_missing_back_state_0`.

Lean-only declaration: `Machine.test_Validator_Cases_wrong_exit_0`.

Lean-only declaration: `Machine.test_Validator_Cases_dangling_0`.

Lean-only declaration: `Machine.test_Validator_Cases_unknown_0`.

Lean-only declaration: `Machine.test_Validator_Cases_empty_forgery_0`.

### formal/theories/Generate.v

Lean-only declaration: `Machine.test_Generate_Tests_budget_is_unknown_0`.

Lean-only declaration: `Machine.test_Generate_Tests_closed_self_loop_0`.

Lean-only declaration: `Machine.test_Generate_Tests_unreachable_unknown_0`.

Lean-only declaration: `Machine.test_Generate_Tests_reachable_unknown_0`.

Lean-only declaration: `Machine.test_Generate_Tests_missing_node_0`.

Lean-only declaration: `Machine.test_Generate_Tests_failed_exit_0`.

Lean-only declaration: `Machine.test_Generate_Tests_one_bad_arm_0`.

### formal/theories/Canonical.v

Lean-only declaration: `Machine.test_Canonical_shared_rows_0`.

### formal/theories/OwnedReturn.v

Lean-only declaration: `Machine.test_OwnedReturn_graph_refuses_0`.

Lean-only declaration: `Machine.test_OwnedReturn_graph_accepts_0`.

### formal/theories/CallCases.v

Lean-only declaration: `Machine.test_CallCases_callee_first_0`.

Lean-only declaration: `Machine.test_CallCases_no_unwinding_0`.

Lean-only declaration: `Machine.test_CallCases_view_after_cleanup_0`.

Lean-only declaration: `Machine.test_CallCases_saved_origin_protected_0`.

Lean-only declaration: `Machine.test_CallCases_nested_read_0`.

Lean-only declaration: `Machine.test_CallCases_loop_trace_0`.

### formal/theories/ViewReturn.v

Lean-only declaration: `Machine.test_ViewReturn_Cases_callee_only_0`.

Lean-only declaration: `Machine.test_ViewReturn_Cases_callee_only_1`.

Lean-only declaration: `Machine.test_ViewReturn_Cases_missing_other_origin_0`.

Lean-only declaration: `Machine.test_ViewReturn_Cases_missing_other_origin_1`.

Lean-only declaration: `Machine.test_ViewReturn_Cases_extra_cleanup_0`.

### formal/theories/CallEntry.v

Lean-only declaration: `Machine.test_CallEntry_Cases_exact_index_0`.

Lean-only declaration: `Machine.test_CallEntry_Cases_exact_index_1`.

Lean-only declaration: `Machine.test_CallEntry_Cases_stale_0`.

Lean-only declaration: `Machine.test_CallEntry_Cases_stale_1`.

Lean-only declaration: `Machine.test_CallEntry_Cases_wrong_channel_0`.

Lean-only declaration: `Machine.test_CallEntry_Cases_wrong_channel_1`.

### formal/theories/LastCases.v

Lean-only declaration: `Machine.test_LastCases_cleanup_changes_slot_0`.

Lean-only declaration: `Machine.test_LastCases_field_sibling_0`.

### formal/theories/PatternLowering.v

Lean-only declaration: `Machine.test_PatternLowering_identical_replacement_invalidates_0`.

Lean-only declaration: `Machine.test_PatternLowering_tag_protected_0`.

Lean-only declaration: `Machine.test_PatternLowering_narrow_anchor_misses_tag_0`.

Lean-only declaration: `Machine.test_PatternLowering_mut_after_last_0`.

### formal/theories/BridgeCases.v

Lean-only declaration: `Machine.test_BridgeCases_unsupported_call_0`.

Lean-only declaration: `Machine.test_BridgeCases_unsupported_view_0`.

Lean-only declaration: `Machine.test_BridgeCases_empty_loop_back_edge_0`.

Lean-only declaration: `Machine.test_BridgeCases_emitted_0`.

### formal/theories/ReflectCore.v

Lean-only declaration: `Machine.test_ReflectCore_spin_lower_0`.

### formal/theories/DropCases.v

Lean-only declaration: `Machine.test_DropCases_block_order_0`.

Lean-only declaration: `Machine.test_DropCases_after_rhs_0`.

Lean-only declaration: `Machine.test_DropCases_replacement_order_0`.

Lean-only declaration: `Machine.test_DropCases_failed_hook_no_install_0`.

Lean-only declaration: `Machine.test_DropCases_skip_moved_0`.

Lean-only declaration: `Machine.test_DropCases_hooked_partial_forbidden_0`.

Lean-only declaration: `Machine.test_DropCases_pop_after_defer_0`.

Lean-only declaration: `Machine.test_DropCases_callee_abort_skips_both_0`.

### formal/theories/Selection.v

Lean-only declaration: `Machine.test_Selection_selects_second_0`.

Lean-only declaration: `Machine.test_Selection_at_length_0`.

Lean-only declaration: `Machine.test_Selection_malformed_signed_0`.

Lean-only declaration: `Machine.test_Selection_converted_max_0`.

### formal/theories/ClosureCases.v

Lean-only declaration: `Machine.test_ClosureCases_twice_runs_0`.

Lean-only declaration: `Machine.test_ClosureCases_combined_order_0`.

### formal/theories/Neighbors.v

Lean-only declaration: `Machine.test_Neighbors_copy_preserved_0`.

Lean-only declaration: `Machine.test_Neighbors_break_preserved_0`.

Lean-only declaration: `Machine.test_Neighbors_fall_preserved_0`.

### formal/theories/Modules.v

Lean-only declaration: `Machine.test_Modules_recursive_returns_0`.

### formal/theories/MissingBody.v

Lean-only declaration: `Machine.test_MissingBody_reaches_missing_entry_0`.

### formal/theories/FlagCases.v

Lean-only declaration: `Machine.test_FlagCases_moved_skips_hook_0`.

Lean-only declaration: `Machine.test_FlagCases_retained_runs_hook_0`.

Lean-only declaration: `Machine.test_FlagCases_retained_can_abort_0`.

### formal/theories/ReviewCalls.v

Lean-only declaration: `Machine.test_ReviewCalls_borrow_then_read_0`.

Lean-only declaration: `Machine.test_ReviewCalls_borrow_blocks_owner_write_0`.

Lean-only declaration: `Machine.test_ReviewCalls_borrow_of_an_empty_place_0`.

Lean-only declaration: `Machine.test_ReviewCalls_later_defers_run_first_0`.

Lean-only declaration: `Machine.test_ReviewCalls_raise_aborts_0`.

Lean-only declaration: `Machine.test_ReviewCalls_failed_assertion_aborts_0`.

Lean-only declaration: `Machine.test_ReviewCalls_wrong_result_shape_0`.

Lean-only declaration: `Machine.test_ReviewCalls_argument_sink_in_a_node_0`.

Lean-only declaration: `Machine.test_ReviewCalls_defer_outside_any_region_0`.

Lean-only declaration: `Machine.test_ReviewCalls_no_code_at_entry_0`.

Lean-only declaration: `Machine.test_ReviewCalls_reserve_checks_live_0`.

Lean-only declaration: `Machine.test_ReviewCalls_reserve_live_neighbor_0`.

Lean-only declaration: `Machine.test_ReviewCalls_project_checks_live_0`.

Lean-only declaration: `Machine.test_ReviewCalls_project_live_neighbor_0`.

### formal/theories/ReviewViews.v

Lean-only declaration: `Machine.test_ReviewViews_a_view_reads_its_projection_0`.

Lean-only declaration: `Machine.test_ReviewViews_an_alias_copies_the_projection_0`.

Lean-only declaration: `Machine.test_ReviewViews_a_store_respects_a_live_view_0`.

Lean-only declaration: `Machine.test_ReviewViews_an_exclusive_borrow_under_a_live_view_0`.

Lean-only declaration: `Machine.test_ReviewViews_an_alias_of_nothing_0`.

Lean-only declaration: `Machine.test_ReviewViews_a_view_outlives_its_block_0`.

Lean-only declaration: `Machine.test_ReviewViews_and_still_protects_0`.

Lean-only declaration: `Machine.test_ReviewViews_absent_projection_0`.

Lean-only declaration: `Machine.test_ReviewViews_last_is_idempotent_0`.

Lean-only declaration: `Machine.test_ReviewViews_named_offset_0`.

Lean-only declaration: `Machine.test_ReviewViews_private_names_0`.

### formal/theories/ReviewDrops.v

Lean-only declaration: `Machine.test_ReviewDrops_defers_run_before_locals_are_destroyed_0`.

Lean-only declaration: `Machine.test_ReviewDrops_a_local_cannot_retire_under_a_live_view_0`.

Lean-only declaration: `Machine.test_ReviewDrops_it_retires_once_the_view_has_ended_0`.

Lean-only declaration: `Machine.test_ReviewDrops_no_retirement_in_a_deferred_body_0`.

Lean-only declaration: `Machine.test_ReviewDrops_no_retirement_as_a_statement_0`.

Lean-only declaration: `Machine.test_ReviewDrops_a_hooked_record_keeps_its_fields_0`.

Lean-only declaration: `Machine.test_ReviewDrops_a_failing_hook_stops_the_rest_0`.

Lean-only declaration: `Machine.test_ReviewDrops_yet_the_run_is_defined_0`.

### formal/theories/ReviewIndex.v

Lean-only declaration: `Machine.test_ReviewIndex_an_index_beside_a_shared_view_0`.

Lean-only declaration: `Machine.test_ReviewIndex_the_indexed_element_is_protected_0`.

Lean-only declaration: `Machine.test_ReviewIndex_the_collection_is_free_after_the_last_use_0`.

Lean-only declaration: `Machine.test_ReviewIndex_an_index_must_be_an_integer_0`.

Lean-only declaration: `Machine.test_ReviewIndex_exclusive_in_range_0`.

Lean-only declaration: `Machine.test_ReviewIndex_exclusive_before_bounds_0`.

Lean-only declaration: `Machine.test_ReviewIndex_authorized_pair_bounds_0`.

Lean-only declaration: `Machine.test_ReviewIndex_missing_in_range_0`.

Lean-only declaration: `Machine.test_ReviewIndex_missing_before_bounds_0`.

Lean-only declaration: `Machine.test_ReviewIndex_present_integer_bounds_0`.

### formal/theories/ReviewClosures.v

Lean-only declaration: `Machine.test_ReviewClosures_captures_are_numbered_in_order_0`.

Lean-only declaration: `Machine.test_ReviewClosures_a_shared_capture_cannot_be_written_0`.

Lean-only declaration: `Machine.test_ReviewClosures_no_exclusive_capture_under_a_live_view_0`.

Lean-only declaration: `Machine.test_ReviewClosures_an_exclusive_capture_after_the_view_has_ended_0`.

Lean-only declaration: `Machine.test_ReviewClosures_capture_bad_0`.

Lean-only declaration: `Machine.test_ReviewClosures_capture_good_0`.

Lean-only declaration: `Machine.test_ReviewClosures_an_owner_read_beside_a_shared_capture_0`.

### formal/theories/ReviewReads.v

Lean-only declaration: `Machine.test_ReviewReads_a_named_read_keeps_the_view_0`.

Lean-only declaration: `Machine.test_ReviewReads_and_keeps_its_protection_0`.

### formal/theories/ExclusiveLast.v

Lean-only declaration: `Machine.test_ExclusiveLast_writes_selected_0`.

Lean-only declaration: `Machine.test_ExclusiveLast_indexed_conflict_0`.

Lean-only declaration: `Machine.test_ExclusiveLast_two_disjoint_0`.

Lean-only declaration: `Machine.test_ExclusiveLast_duplicate_key_0`.

Lean-only declaration: `Machine.test_ExclusiveLast_reused_0`.

### formal/theories/Callbacks.v

Lean-only declaration: `Machine.test_Callbacks_writes_capture_0`.

Lean-only declaration: `Machine.test_Callbacks_different_target_0`.

Lean-only declaration: `Machine.test_Callbacks_callback_abort_0`.

### formal/theories/CallbackLink.v

Lean-only declaration: `Machine.test_CallbackLink_compare_less_0`.

Lean-only declaration: `Machine.test_CallbackLink_compare_equal_0`.

Lean-only declaration: `Machine.test_CallbackLink_compare_greater_0`.

### formal/theories/FlagTransfer.v

Lean-only declaration: `Machine.test_FlagTransfer_once_0`.

Lean-only declaration: `Machine.test_FlagTransfer_abort_0`.

### formal/theories/ChildLast.v

Lean-only declaration: `Machine.test_ChildLast_released_retirement_0`.

Lean-only declaration: `Machine.test_ChildLast_projected_write_blocked_0`.

Lean-only declaration: `Machine.test_ChildLast_projected_write_restored_0`.

Lean-only declaration: `Machine.test_ChildLast_projected_write_restored_1`.

Lean-only declaration: `Machine.test_ChildLast_projected_write_restored_2`.

Lean-only declaration: `Machine.test_ChildLast_projected_write_restored_3`.

Lean-only declaration: `Machine.test_ChildLast_projected_pair_0`.

Lean-only declaration: `Machine.test_ChildLast_projected_pair_1`.

### formal/theories/CapturePrefix.v

Lean-only declaration: `Machine.test_CapturePrefix_mixed_suffixes_0`.

Lean-only declaration: `Machine.test_CapturePrefix_boundary_cases_0`.

Lean-only declaration: `Machine.test_CapturePrefix_boundary_cases_1`.

Lean-only declaration: `Machine.test_CapturePrefix_boundary_cases_2`.

Lean-only declaration: `Machine.test_CapturePrefix_boundary_cases_3`.

Lean-only declaration: `Machine.test_CapturePrefix_boundary_cases_4`.

### formal/theories/CaptureGrants.v

Lean-only declaration: `Machine.test_CaptureGrants_Controls_offset_and_ancestry_0`.

Lean-only declaration: `Machine.test_CaptureGrants_Controls_offset_and_ancestry_1`.

Lean-only declaration: `Machine.test_CaptureGrants_Controls_offset_and_ancestry_2`.

### formal/theories/GraphCheck.v

Lean-only declaration: `Machine.test_GraphCheck_Controls_accepted_0`.

Lean-only declaration: `Machine.test_GraphCheck_Controls_runs_0`.

Lean-only declaration: `Machine.test_GraphCheck_Controls_read_before_write_0`.

Lean-only declaration: `Machine.test_GraphCheck_Controls_shared_write_0`.

Lean-only declaration: `Machine.test_GraphCheck_Controls_missing_table_0`.

Lean-only declaration: `Machine.test_GraphCheck_Controls_wrong_final_facts_0`.

Lean-only declaration: `Machine.test_GraphCheck_Controls_wrong_result_shape_0`.

### formal/theories/GraphCall.v

Lean-only declaration: `Machine.test_GraphCall_Controls_accepted_0`.

Lean-only declaration: `Machine.test_GraphCall_Controls_runs_0`.

Lean-only declaration: `Machine.test_GraphCall_Controls_move_while_lent_0`.

Lean-only declaration: `Machine.test_GraphCall_Controls_lend_uninitialized_0`.

Lean-only declaration: `Machine.test_GraphCall_Controls_aliased_exclusive_0`.

Lean-only declaration: `Machine.test_GraphCall_Controls_alias_boundary_0`.

Lean-only declaration: `Machine.test_GraphCall_Controls_alias_boundary_1`.

Lean-only declaration: `Machine.test_GraphCall_Controls_move_boundary_0`.

Lean-only declaration: `Machine.test_GraphCall_Controls_move_boundary_1`.

Lean-only declaration: `Machine.test_GraphCall_Controls_shared_callee_write_0`.

### formal/theories/GraphForward.v

Lean-only declaration: `Machine.test_GraphForward_Controls_accepted_0`.

Lean-only declaration: `Machine.test_GraphForward_Controls_runs_0`.

Lean-only declaration: `Machine.test_GraphForward_Controls_alias_boundary_0`.

Lean-only declaration: `Machine.test_GraphForward_Controls_alias_boundary_1`.

Lean-only declaration: `Machine.test_GraphForward_Controls_upgrade_boundary_0`.

Lean-only declaration: `Machine.test_GraphForward_Controls_upgrade_boundary_1`.

Lean-only declaration: `Machine.test_GraphForward_Controls_caller_alias_0`.

### formal/theories/GraphNested.v

Lean-only declaration: `Machine.test_GraphNested_Controls_accepted_0`.

Lean-only declaration: `Machine.test_GraphNested_Controls_runs_0`.

Lean-only declaration: `Machine.test_GraphNested_Controls_pending_boundary_0`.

Lean-only declaration: `Machine.test_GraphNested_Controls_pending_boundary_1`.

Lean-only declaration: `Machine.test_GraphNested_Controls_needs_nesting_0`.

### formal/theories/GraphRegion.v

Lean-only declaration: `Machine.test_GraphRegion_Controls_accepted_0`.

Lean-only declaration: `Machine.test_GraphRegion_Controls_runs_0`.

Lean-only declaration: `Machine.test_GraphRegion_Controls_borrow_boundary_0`.

Lean-only declaration: `Machine.test_GraphRegion_Controls_borrow_boundary_1`.

Lean-only declaration: `Machine.test_GraphRegion_Controls_levels_checked_0`.

Lean-only declaration: `Machine.test_GraphRegion_Controls_levels_checked_1`.

Lean-only declaration: `Machine.test_GraphRegion_Controls_needs_regions_0`.

### formal/theories/GraphView.v

Lean-only declaration: `Machine.test_GraphView_Controls_accepted_0`.

Lean-only declaration: `Machine.test_GraphView_Controls_runs_0`.

Lean-only declaration: `Machine.test_GraphView_Controls_view_boundary_0`.

Lean-only declaration: `Machine.test_GraphView_Controls_view_boundary_1`.

Lean-only declaration: `Machine.test_GraphView_Controls_every_selection_0`.

Lean-only declaration: `Machine.test_GraphView_Controls_every_selection_1`.

Lean-only declaration: `Machine.test_GraphView_Controls_needs_views_0`.

### formal/theories/GraphLoop.v

Lean-only declaration: `Machine.test_GraphLoop_Controls_loop_accepted_0`.

Lean-only declaration: `Machine.test_GraphLoop_Controls_loop_runs_0`.

Lean-only declaration: `Machine.test_GraphLoop_Controls_loop_needs_jobs_0`.

Lean-only declaration: `Machine.test_GraphLoop_Controls_loop_needs_jobs_1`.

Lean-only declaration: `Machine.test_GraphLoop_Controls_retire_boundary_0`.

Lean-only declaration: `Machine.test_GraphLoop_Controls_retire_boundary_1`.

Lean-only declaration: `Machine.test_GraphLoop_Controls_retire_runs_0`.

Lean-only declaration: `Machine.test_GraphLoop_Controls_job_boundary_0`.

Lean-only declaration: `Machine.test_GraphLoop_Controls_job_boundary_1`.

Lean-only declaration: `Machine.test_GraphLoop_Controls_perform_runs_0`.

### formal/theories/ReturnedOrigin.v

Lean-only declaration: `Machine.test_ReturnedOrigin_accepted_0`.

### formal/theories/GraphSelect.v

Lean-only declaration: `Machine.test_GraphSelect_Controls_shared_accepted_0`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_shared_runs_0`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_shared_late_rejected_0`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_shared_late_runs_0`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_shared_needs_names_0`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_shared_protects_0`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_shared_protects_1`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_shared_protects_2`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_private_accepted_0`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_private_runs_0`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_private_direct_rejected_0`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_private_direct_runs_0`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_index_bounds_0`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_index_bounds_1`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_index_bounds_2`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_index_bounds_3`.

Lean-only declaration: `Machine.test_GraphSelect_Controls_index_needs_slice4_0`.

### formal/theories/GraphCapture.v

Lean-only declaration: `Machine.test_GraphCapture_Controls_closure_accepted_0`.

Lean-only declaration: `Machine.test_GraphCapture_Controls_closure_runs_0`.

Lean-only declaration: `Machine.test_GraphCapture_Controls_closure_boundaries_0`.

Lean-only declaration: `Machine.test_GraphCapture_Controls_closure_boundaries_1`.

Lean-only declaration: `Machine.test_GraphCapture_Controls_closure_boundaries_2`.

Lean-only declaration: `Machine.test_GraphCapture_Controls_closure_boundaries_3`.

Lean-only declaration: `Machine.test_GraphCapture_Controls_capture_order_0`.

Lean-only declaration: `Machine.test_GraphCapture_Controls_capture_order_1`.

Lean-only declaration: `Machine.test_GraphCapture_Controls_capture_order_2`.

Lean-only declaration: `Machine.test_GraphCapture_Controls_capture_order_3`.

Lean-only declaration: `Machine.test_GraphCapture_Controls_closure_needs_slice4b_0`.

### formal/theories/GraphApply.v

Lean-only declaration: `Machine.test_GraphApply_Controls_callback_accepted_0`.

Lean-only declaration: `Machine.test_GraphApply_Controls_callback_runs_0`.

Lean-only declaration: `Machine.test_GraphApply_Controls_callback_boundaries_0`.

Lean-only declaration: `Machine.test_GraphApply_Controls_callback_boundaries_1`.

Lean-only declaration: `Machine.test_GraphApply_Controls_callback_boundaries_2`.

Lean-only declaration: `Machine.test_GraphApply_Controls_callback_boundaries_3`.

Lean-only declaration: `Machine.test_GraphApply_Controls_callback_needs_slice4c_0`.

### formal/theories/GraphJoin.v

Lean-only declaration: `Machine.test_GraphJoin_distinct_jobs_0`.

Lean-only declaration: `Machine.test_GraphJoin_distinct_jobs_1`.

Lean-only declaration: `Machine.test_GraphJoin_distinct_jobs_2`.

Lean-only declaration: `Machine.test_GraphJoin_distinct_jobs_3`.

Lean-only declaration: `Machine.test_GraphJoin_distinct_jobs_4`.

Lean-only declaration: `Machine.test_GraphJoin_distinct_jobs_5`.

Lean-only declaration: `Machine.test_GraphJoin_identical_jobs_0`.

Lean-only declaration: `Machine.test_GraphJoin_branch_traces_0`.

Lean-only declaration: `Machine.test_GraphJoin_branch_traces_1`.

### formal/theories/GraphScoped.v

Lean-only declaration: `Machine.test_GraphScoped_Controls_accepts_0`.

Lean-only declaration: `Machine.test_GraphScoped_Controls_cannot_mix_rows_0`.

Lean-only declaration: `Machine.test_GraphScoped_Controls_needs_initialized_result_0`.

Lean-only declaration: `Machine.test_GraphScoped_Controls_restricted_0`.

Lean-only declaration: `Machine.test_GraphScoped_Controls_restricted_1`.

Lean-only declaration: `Machine.test_GraphScoped_Controls_restricted_2`.

Lean-only declaration: `Machine.test_GraphScoped_Controls_restricted_3`.

Lean-only declaration: `Machine.test_GraphScoped_Controls_restricted_4`.

Lean-only declaration: `Machine.test_GraphScoped_Controls_restricted_5`.

Lean-only declaration: `Machine.test_GraphScoped_Controls_handoff_0`.

Lean-only declaration: `Machine.test_GraphScoped_Controls_malformed_0`.

Lean-only declaration: `Machine.test_GraphScoped_Controls_malformed_1`.

Lean-only declaration: `Machine.test_GraphScoped_Controls_malformed_2`.

### formal/theories/GraphHandoff.v

Lean-only declaration: `Machine.test_GraphHandoff_Controls_accepted_0`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_after_end_0`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_after_end_1`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_after_end_2`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_escape_0`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_escape_1`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_escape_2`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_frozen_inside_0`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_frozen_inside_1`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_frozen_inside_2`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_frozen_inside_3`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_two_origins_0`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_two_origins_1`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_rejected_0`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_rejected_1`.

Lean-only declaration: `Machine.test_GraphHandoff_Controls_frozen_0`.

### formal/theories/GraphWatch.v

Lean-only declaration: `Machine.test_GraphWatch_Controls_named_is_the_parameter_part_0`.

Lean-only declaration: `Machine.test_GraphWatch_Controls_accepted_0`.

Lean-only declaration: `Machine.test_GraphWatch_Controls_runs_0`.

Lean-only declaration: `Machine.test_GraphWatch_Controls_late_rejected_0`.

Lean-only declaration: `Machine.test_GraphWatch_Controls_late_runs_0`.

Lean-only declaration: `Machine.test_GraphWatch_Controls_stale_rejected_0`.

Lean-only declaration: `Machine.test_GraphWatch_Controls_stale_runs_0`.

### formal/theories/CleanupRuns.v

Lean-only declaration: `Machine.test_CleanupRuns_read_first_0`.

Lean-only declaration: `Machine.test_CleanupRuns_write_first_0`.

Lean-only declaration: `Machine.test_CleanupRuns_Loop_printed_0`.

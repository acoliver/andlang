# ReviewSuite correspondence

Base `54466e2304f08435e47837808ab0547609e516c1`

The six case files use the same Core0 machine as CallCases and DropCases. CallCases.run observes 80 steps. The reservation pair stops at step 3. DropCases.run observes 100 steps with the supplied layout. The good defer order has a certificate at bound 44. The bad order rules out every postcondition.

The audit names ReviewSuite.regressions directly. Its 58 proofs form one left-associated product in source order. The leaf registrations follow that order. The extracted equations remain separate and receive no additional pairs.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/ReviewCalls.v` | `890798e46a90e18ed94a710d7eff412aac619102` | `917bc3b1a190b72f924fc5d055e8a3e9f4688797e274b1b6a6dd9dfa5c0d696b` |
| `formal/theories/ReviewViews.v` | `d2f4015461bc248278997fa8d2732a23ccaa56bf` | `c221092522e444d9bff5d1a47f9d59b24508ca31481333851f161021717d11e0` |
| `formal/theories/ReviewDrops.v` | `d842c8f4005a92de78329a4f5afe6f117ffd5b86` | `afe3c3fce146085c2db34e7da106318418e2f61db2ba7cb3a4684d6651a506b8` |
| `formal/theories/ReviewIndex.v` | `90e9e67e804d9a487050d66041c77367e59065a1` | `dab5ecd39e2ffef722a8630e45d4b2832971278ef75e250e3221dd8bb8cb24e1` |
| `formal/theories/ReviewClosures.v` | `73d5c5f6f9e9b9612e96b667270aee4e96d88406` | `167430d38d60d7d2f96b821a56e783060af3ad6a0ea4a427db7dcb13c7716b47` |
| `formal/theories/ReviewReads.v` | `efa27dbe9360fcdc20e604a0811c77c523e838df` | `ad3ba6367ee23df79d04f3b19f3f331d066f2e4a2f8021ed57aed29a24d6e872` |
| `formal/theories/ReviewSuite.v` | `0c2bece634888bd2e806311e013d0cc94038d573` | `cdbd4e3dc9962534217a29081bea38ced1757c6016567f4b0f01a28aa4d15c56` |
| `formal/theories/ReviewSuiteAssumptions.v` | `3e3cde9d3218a3e943606f432cf3bf551c9866a4` | `21b09b1d2586b924e364278aea15f8245616a2d25c7ab659ebb3c6c81240a3d7` |

## Declaration map

### `Core0.ReviewCalls` (18)

```text
Core0.ReviewCalls.lit -> Core0.ReviewCalls.lit
Core0.ReviewCalls.only -> Core0.ReviewCalls.only
Core0.ReviewCalls.borrow_then_read -> Core0.ReviewCalls.borrow_then_read
Core0.ReviewCalls.borrow_blocks_owner_write -> Core0.ReviewCalls.borrow_blocks_owner_write
Core0.ReviewCalls.borrow_of_an_empty_place -> Core0.ReviewCalls.borrow_of_an_empty_place
Core0.ReviewCalls.later_defers_run_first -> Core0.ReviewCalls.later_defers_run_first
Core0.ReviewCalls.raise_aborts -> Core0.ReviewCalls.raise_aborts
Core0.ReviewCalls.failed_assertion_aborts -> Core0.ReviewCalls.failed_assertion_aborts
Core0.ReviewCalls.wrong_result_shape -> Core0.ReviewCalls.wrong_result_shape
Core0.ReviewCalls.argument_sink_in_a_node -> Core0.ReviewCalls.argument_sink_in_a_node
Core0.ReviewCalls.defer_outside_any_region -> Core0.ReviewCalls.defer_outside_any_region
Core0.ReviewCalls.no_code_at_entry -> Core0.ReviewCalls.no_code_at_entry
Core0.ReviewCalls.reserve_checks_live -> Core0.ReviewCalls.reserve_checks_live
Core0.ReviewCalls.reserve_live_neighbor -> Core0.ReviewCalls.reserve_live_neighbor
Core0.ReviewCalls.projection -> Core0.ReviewCalls.projection
Core0.ReviewCalls.project_checks_live -> Core0.ReviewCalls.project_checks_live
Core0.ReviewCalls.project_live_neighbor -> Core0.ReviewCalls.project_live_neighbor
Core0.ReviewCalls.scope_alone_accepts_path -> Core0.ReviewCalls.scope_alone_accepts_path
```

### `Core0.ReviewViews` (17)

```text
Core0.ReviewViews.defer_good -> Core0.ReviewViews.defer_good
Core0.ReviewViews.defer_order_good_certified -> Core0.ReviewViews.defer_order_good_certified
Core0.ReviewViews.defer_bad -> Core0.ReviewViews.defer_bad
Core0.ReviewViews.defer_order_bad -> Core0.ReviewViews.defer_order_bad
Core0.ReviewViews.a_view_reads_its_projection -> Core0.ReviewViews.a_view_reads_its_projection
Core0.ReviewViews.an_alias_copies_the_projection -> Core0.ReviewViews.an_alias_copies_the_projection
Core0.ReviewViews.a_store_respects_a_live_view -> Core0.ReviewViews.a_store_respects_a_live_view
Core0.ReviewViews.an_exclusive_borrow_under_a_live_view -> Core0.ReviewViews.an_exclusive_borrow_under_a_live_view
Core0.ReviewViews.an_alias_of_nothing -> Core0.ReviewViews.an_alias_of_nothing
Core0.ReviewViews.a_view_outlives_its_block -> Core0.ReviewViews.a_view_outlives_its_block
Core0.ReviewViews.and_still_protects -> Core0.ReviewViews.and_still_protects
Core0.ReviewViews.absent_projection -> Core0.ReviewViews.absent_projection
Core0.ReviewViews.last_is_idempotent -> Core0.ReviewViews.last_is_idempotent
Core0.ReviewViews.child -> Core0.ReviewViews.child
Core0.ReviewViews.frame_case -> Core0.ReviewViews.frame_case
Core0.ReviewViews.named_offset -> Core0.ReviewViews.named_offset
Core0.ReviewViews.private_names -> Core0.ReviewViews.private_names
```

### `Core0.ReviewDrops` (13)

```text
Core0.ReviewDrops.defers_run_before_locals_are_destroyed -> Core0.ReviewDrops.defers_run_before_locals_are_destroyed
Core0.ReviewDrops.a_local_cannot_retire_under_a_live_view -> Core0.ReviewDrops.a_local_cannot_retire_under_a_live_view
Core0.ReviewDrops.it_retires_once_the_view_has_ended -> Core0.ReviewDrops.it_retires_once_the_view_has_ended
Core0.ReviewDrops.no_retirement_in_a_deferred_body -> Core0.ReviewDrops.no_retirement_in_a_deferred_body
Core0.ReviewDrops.no_retirement_as_a_statement -> Core0.ReviewDrops.no_retirement_as_a_statement
Core0.ReviewDrops.a_hooked_record_keeps_its_fields -> Core0.ReviewDrops.a_hooked_record_keeps_its_fields
Core0.ReviewDrops.a_failing_hook_stops_the_rest -> Core0.ReviewDrops.a_failing_hook_stops_the_rest
Core0.ReviewDrops.unknown -> Core0.ReviewDrops.unknown
Core0.ReviewDrops.half -> Core0.ReviewDrops.half
Core0.ReviewDrops.unknown_matches_a_half_empty_record -> Core0.ReviewDrops.unknown_matches_a_half_empty_record
Core0.ReviewDrops.and_its_destruction_is_not_permitted -> Core0.ReviewDrops.and_its_destruction_is_not_permitted
Core0.ReviewDrops.no_obligation_after_a_whole_move -> Core0.ReviewDrops.no_obligation_after_a_whole_move
Core0.ReviewDrops.yet_the_run_is_defined -> Core0.ReviewDrops.yet_the_run_is_defined
```

### `Core0.ReviewIndex` (14)

```text
Core0.ReviewIndex.zero -> Core0.ReviewIndex.zero
Core0.ReviewIndex.an_index_beside_a_shared_view -> Core0.ReviewIndex.an_index_beside_a_shared_view
Core0.ReviewIndex.the_indexed_element_is_protected -> Core0.ReviewIndex.the_indexed_element_is_protected
Core0.ReviewIndex.the_collection_is_free_after_the_last_use -> Core0.ReviewIndex.the_collection_is_free_after_the_last_use
Core0.ReviewIndex.an_index_must_be_an_integer -> Core0.ReviewIndex.an_index_must_be_an_integer
Core0.ReviewIndex.index_at -> Core0.ReviewIndex.index_at
Core0.ReviewIndex.borrowed -> Core0.ReviewIndex.borrowed
Core0.ReviewIndex.direct -> Core0.ReviewIndex.direct
Core0.ReviewIndex.exclusive_in_range -> Core0.ReviewIndex.exclusive_in_range
Core0.ReviewIndex.exclusive_before_bounds -> Core0.ReviewIndex.exclusive_before_bounds
Core0.ReviewIndex.authorized_pair_bounds -> Core0.ReviewIndex.authorized_pair_bounds
Core0.ReviewIndex.missing_in_range -> Core0.ReviewIndex.missing_in_range
Core0.ReviewIndex.missing_before_bounds -> Core0.ReviewIndex.missing_before_bounds
Core0.ReviewIndex.present_integer_bounds -> Core0.ReviewIndex.present_integer_bounds
```

### `Core0.ReviewClosures` (9)

```text
Core0.ReviewClosures.look -> Core0.ReviewClosures.look
Core0.ReviewClosures.two_captures -> Core0.ReviewClosures.two_captures
Core0.ReviewClosures.captures_are_numbered_in_order -> Core0.ReviewClosures.captures_are_numbered_in_order
Core0.ReviewClosures.a_shared_capture_cannot_be_written -> Core0.ReviewClosures.a_shared_capture_cannot_be_written
Core0.ReviewClosures.no_exclusive_capture_under_a_live_view -> Core0.ReviewClosures.no_exclusive_capture_under_a_live_view
Core0.ReviewClosures.an_exclusive_capture_after_the_view_has_ended -> Core0.ReviewClosures.an_exclusive_capture_after_the_view_has_ended
Core0.ReviewClosures.capture_bad -> Core0.ReviewClosures.capture_bad
Core0.ReviewClosures.capture_good -> Core0.ReviewClosures.capture_good
Core0.ReviewClosures.an_owner_read_beside_a_shared_capture -> Core0.ReviewClosures.an_owner_read_beside_a_shared_capture
```

### `Core0.ReviewReads` (2)

```text
Core0.ReviewReads.a_named_read_keeps_the_view -> Core0.ReviewReads.a_named_read_keeps_the_view
Core0.ReviewReads.and_keeps_its_protection -> Core0.ReviewReads.and_keeps_its_protection
```

### `Core0.ReviewSuite` (1)

```text
Core0.ReviewSuite.regressions -> Core0.ReviewSuite.regressions
```

### `Core0.ReviewSuiteAssumptions` (1)

```text
Core0.ReviewSuiteAssumptions.audited -> Core0.ReviewSuiteAssumptions.audited
```

## Supporting proofs

Lean-only declarations:
- `Core0.ReviewCalls.Contracts.lit_eq`
- `Core0.ReviewCalls.Contracts.only_eq`
- `Core0.ReviewCalls.Contracts.borrow_then_read_type`
- `Core0.ReviewCalls.Contracts.borrow_blocks_owner_write_type`
- `Core0.ReviewCalls.Contracts.borrow_of_an_empty_place_type`
- `Core0.ReviewCalls.Contracts.later_defers_run_first_type`
- `Core0.ReviewCalls.Contracts.raise_aborts_type`
- `Core0.ReviewCalls.Contracts.failed_assertion_aborts_type`
- `Core0.ReviewCalls.Contracts.wrong_result_shape_type`
- `Core0.ReviewCalls.Contracts.argument_sink_in_a_node_type`
- `Core0.ReviewCalls.Contracts.defer_outside_any_region_type`
- `Core0.ReviewCalls.Contracts.no_code_at_entry_type`
- `Core0.ReviewCalls.Contracts.reserve_checks_live_type`
- `Core0.ReviewCalls.Contracts.reserve_live_neighbor_type`
- `Core0.ReviewCalls.Contracts.projection_eq`
- `Core0.ReviewCalls.Contracts.project_checks_live_type`
- `Core0.ReviewCalls.Contracts.project_live_neighbor_type`
- `Core0.ReviewCalls.Contracts.scope_alone_accepts_path_type`
- `Core0.ReviewViews.Contracts.defer_good_eq`
- `Core0.ReviewViews.Contracts.defer_order_good_certified_type`
- `Core0.ReviewViews.Contracts.defer_bad_eq`
- `Core0.ReviewViews.Contracts.defer_order_bad_type`
- `Core0.ReviewViews.Contracts.a_view_reads_its_projection_type`
- `Core0.ReviewViews.Contracts.an_alias_copies_the_projection_type`
- `Core0.ReviewViews.Contracts.a_store_respects_a_live_view_type`
- `Core0.ReviewViews.Contracts.an_exclusive_borrow_under_a_live_view_type`
- `Core0.ReviewViews.Contracts.an_alias_of_nothing_type`
- `Core0.ReviewViews.Contracts.a_view_outlives_its_block_type`
- `Core0.ReviewViews.Contracts.and_still_protects_type`
- `Core0.ReviewViews.Contracts.absent_projection_type`
- `Core0.ReviewViews.Contracts.last_is_idempotent_type`
- `Core0.ReviewViews.Contracts.child_eq`
- `Core0.ReviewViews.Contracts.frame_case_eq`
- `Core0.ReviewViews.Contracts.named_offset_type`
- `Core0.ReviewViews.Contracts.private_names_type`
- `Core0.ReviewDrops.Contracts.defers_run_before_locals_are_destroyed_type`
- `Core0.ReviewDrops.Contracts.a_local_cannot_retire_under_a_live_view_type`
- `Core0.ReviewDrops.Contracts.it_retires_once_the_view_has_ended_type`
- `Core0.ReviewDrops.Contracts.no_retirement_in_a_deferred_body_type`
- `Core0.ReviewDrops.Contracts.no_retirement_as_a_statement_type`
- `Core0.ReviewDrops.Contracts.a_hooked_record_keeps_its_fields_type`
- `Core0.ReviewDrops.Contracts.a_failing_hook_stops_the_rest_type`
- `Core0.ReviewDrops.Contracts.unknown_eq`
- `Core0.ReviewDrops.Contracts.half_eq`
- `Core0.ReviewDrops.Contracts.unknown_matches_a_half_empty_record_type`
- `Core0.ReviewDrops.Contracts.and_its_destruction_is_not_permitted_type`
- `Core0.ReviewDrops.Contracts.no_obligation_after_a_whole_move_type`
- `Core0.ReviewDrops.Contracts.yet_the_run_is_defined_type`
- `Core0.ReviewIndex.Contracts.zero_eq`
- `Core0.ReviewIndex.Contracts.an_index_beside_a_shared_view_type`
- `Core0.ReviewIndex.Contracts.the_indexed_element_is_protected_type`
- `Core0.ReviewIndex.Contracts.the_collection_is_free_after_the_last_use_type`
- `Core0.ReviewIndex.Contracts.an_index_must_be_an_integer_type`
- `Core0.ReviewIndex.Contracts.index_at_eq`
- `Core0.ReviewIndex.Contracts.borrowed_eq`
- `Core0.ReviewIndex.Contracts.direct_eq`
- `Core0.ReviewIndex.Contracts.exclusive_in_range_type`
- `Core0.ReviewIndex.Contracts.exclusive_before_bounds_type`
- `Core0.ReviewIndex.Contracts.authorized_pair_bounds_type`
- `Core0.ReviewIndex.Contracts.missing_in_range_type`
- `Core0.ReviewIndex.Contracts.missing_before_bounds_type`
- `Core0.ReviewIndex.Contracts.present_integer_bounds_type`
- `Core0.ReviewClosures.Contracts.look_eq`
- `Core0.ReviewClosures.Contracts.two_captures_eq`
- `Core0.ReviewClosures.Contracts.captures_are_numbered_in_order_type`
- `Core0.ReviewClosures.Contracts.a_shared_capture_cannot_be_written_type`
- `Core0.ReviewClosures.Contracts.no_exclusive_capture_under_a_live_view_type`
- `Core0.ReviewClosures.Contracts.an_exclusive_capture_after_the_view_has_ended_type`
- `Core0.ReviewClosures.Contracts.capture_bad_type`
- `Core0.ReviewClosures.Contracts.capture_good_type`
- `Core0.ReviewClosures.Contracts.an_owner_read_beside_a_shared_capture_type`
- `Core0.ReviewReads.Contracts.a_named_read_keeps_the_view_type`
- `Core0.ReviewReads.Contracts.and_keeps_its_protection_type`
- `Core0.ReviewSuite.Contracts.regressions_eq`
- `Core0.ReviewSuite.Contracts.audited_eq`

import Pilot.BackfillReviewCalls
import Pilot.BackfillReviewViews
import Pilot.BackfillReviewDrops
import Pilot.BackfillReviewIndex
import Pilot.BackfillReviewClosures
import Pilot.BackfillReviewReads

set_option autoImplicit false
namespace Core0.ReviewSuite
open ReviewCalls ReviewViews ReviewDrops ReviewIndex ReviewClosures ReviewReads

-- Rocq associates the tuple to the left, including across file boundaries.
def regressions :=
  PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (
  PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (
  PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (
  PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (
  PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (
  PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
  borrow_then_read borrow_blocks_owner_write) borrow_of_an_empty_place) later_defers_run_first)
  raise_aborts) failed_assertion_aborts) wrong_result_shape) argument_sink_in_a_node)
  defer_outside_any_region) no_code_at_entry) reserve_checks_live) reserve_live_neighbor)
  project_checks_live) project_live_neighbor) scope_alone_accepts_path)
  defer_order_good_certified) defer_order_bad) a_view_reads_its_projection)
  an_alias_copies_the_projection) a_store_respects_a_live_view) an_exclusive_borrow_under_a_live_view)
  an_alias_of_nothing) a_view_outlives_its_block) and_still_protects) absent_projection)
  last_is_idempotent) named_offset) private_names)
  defers_run_before_locals_are_destroyed) a_local_cannot_retire_under_a_live_view)
  it_retires_once_the_view_has_ended) no_retirement_in_a_deferred_body) no_retirement_as_a_statement)
  a_hooked_record_keeps_its_fields) a_failing_hook_stops_the_rest) unknown_matches_a_half_empty_record)
  and_its_destruction_is_not_permitted) no_obligation_after_a_whole_move) yet_the_run_is_defined)
  an_index_beside_a_shared_view) the_indexed_element_is_protected) the_collection_is_free_after_the_last_use)
  an_index_must_be_an_integer) exclusive_in_range) exclusive_before_bounds) authorized_pair_bounds)
  missing_in_range) missing_before_bounds) present_integer_bounds)
  captures_are_numbered_in_order) a_shared_capture_cannot_be_written) no_exclusive_capture_under_a_live_view)
  an_exclusive_capture_after_the_view_has_ended) capture_bad) capture_good) an_owner_read_beside_a_shared_capture)
  a_named_read_keeps_the_view) and_keeps_its_protection

end Core0.ReviewSuite

namespace Core0.ReviewSuiteAssumptions

def audited := ReviewSuite.regressions

end Core0.ReviewSuiteAssumptions

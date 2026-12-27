import Pilot.BackfillOgRejected
import Pilot.BackfillOgBindingLendCases
import Pilot.BackfillOgBranchPartBadCases
import Pilot.BackfillOgBuiltinTempCases
import Pilot.BackfillOgForeignCases
import Pilot.BackfillOgHeadLendCases
import Pilot.BackfillOgHoistBranchCases
import Pilot.BackfillOgHoldParamsBadCases
import Pilot.BackfillOgOrCopyCases
import Pilot.BackfillOgPrintHoldBadCases
import Pilot.BackfillOgReceiverReadCases
import Pilot.BackfillOgRefWideBadCases
import Pilot.BackfillOgStaticTextCases
import Pilot.BackfillOgTextIterCases
import Pilot.BackfillOgUnusedDerivedBadCases

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgRejected
open OgRows

theorem clear_unused_derived_0 : segment (rows OgUnusedDerivedBad.evidence 0) (outside OgUnusedDerivedBad.g OgUnusedDerivedBad.own OgUnusedDerivedBad.ph OgUnusedDerivedBad.evidence 0 (at_pc 25)) 0 7 = true := by rfl
theorem clear_unused_derived_7 : segment (rows OgUnusedDerivedBad.evidence 0) (outside OgUnusedDerivedBad.g OgUnusedDerivedBad.own OgUnusedDerivedBad.ph OgUnusedDerivedBad.evidence 0 (at_pc 25)) 7 7 = true := by rfl
theorem clear_unused_derived_14 : segment (rows OgUnusedDerivedBad.evidence 0) (outside OgUnusedDerivedBad.g OgUnusedDerivedBad.own OgUnusedDerivedBad.ph OgUnusedDerivedBad.evidence 0 (at_pc 25)) 14 7 = true := by rfl
theorem clear_unused_derived_21 : segment (rows OgUnusedDerivedBad.evidence 0) (outside OgUnusedDerivedBad.g OgUnusedDerivedBad.own OgUnusedDerivedBad.ph OgUnusedDerivedBad.evidence 0 (at_pc 25)) 21 7 = true := by rfl
theorem clear_unused_derived_28 : segment (rows OgUnusedDerivedBad.evidence 0) (outside OgUnusedDerivedBad.g OgUnusedDerivedBad.own OgUnusedDerivedBad.ph OgUnusedDerivedBad.evidence 0 (at_pc 25)) 28 7 = true := by rfl
theorem clear_unused_derived_35 : segment (rows OgUnusedDerivedBad.evidence 0) (outside OgUnusedDerivedBad.g OgUnusedDerivedBad.own OgUnusedDerivedBad.ph OgUnusedDerivedBad.evidence 0 (at_pc 25)) 35 7 = true := by rfl
theorem clear_unused_derived_42 : segment (rows OgUnusedDerivedBad.evidence 0) (outside OgUnusedDerivedBad.g OgUnusedDerivedBad.own OgUnusedDerivedBad.ph OgUnusedDerivedBad.evidence 0 (at_pc 25)) 42 4 = true := by rfl
theorem clear_unused_derived : (rows OgUnusedDerivedBad.evidence 0).all (outside OgUnusedDerivedBad.g OgUnusedDerivedBad.own OgUnusedDerivedBad.ph OgUnusedDerivedBad.evidence 0 (at_pc 25)) = true :=
  OgRows.advance clear_unused_derived_0 (
    OgRows.advance clear_unused_derived_7 (
    OgRows.advance clear_unused_derived_14 (
    OgRows.advance clear_unused_derived_21 (
    OgRows.advance clear_unused_derived_28 (
    OgRows.advance clear_unused_derived_35 (
    OgRows.advance clear_unused_derived_42 (by rfl)))))))

theorem unused_derived :
    only_at OgUnusedDerivedBad.g OgUnusedDerivedBad.own OgUnusedDerivedBad.ph OgUnusedDerivedBad.evidence 0 25 = true := by
  unfold only_at
  exact both clear_unused_derived (by rfl)

theorem clear_box_contents_0 : segment (rows OgBoxContentsBad.evidence 1) (outside OgBoxContentsBad.g OgBoxContentsBad.own OgBoxContentsBad.ph OgBoxContentsBad.evidence 1 (at_pc 23)) 0 7 = true := by rfl
theorem clear_box_contents_7 : segment (rows OgBoxContentsBad.evidence 1) (outside OgBoxContentsBad.g OgBoxContentsBad.own OgBoxContentsBad.ph OgBoxContentsBad.evidence 1 (at_pc 23)) 7 7 = true := by rfl
theorem clear_box_contents_14 : segment (rows OgBoxContentsBad.evidence 1) (outside OgBoxContentsBad.g OgBoxContentsBad.own OgBoxContentsBad.ph OgBoxContentsBad.evidence 1 (at_pc 23)) 14 7 = true := by rfl
theorem clear_box_contents_21 : segment (rows OgBoxContentsBad.evidence 1) (outside OgBoxContentsBad.g OgBoxContentsBad.own OgBoxContentsBad.ph OgBoxContentsBad.evidence 1 (at_pc 23)) 21 4 = true := by rfl
theorem clear_box_contents : (rows OgBoxContentsBad.evidence 1).all (outside OgBoxContentsBad.g OgBoxContentsBad.own OgBoxContentsBad.ph OgBoxContentsBad.evidence 1 (at_pc 23)) = true :=
  OgRows.advance clear_box_contents_0 (
    OgRows.advance clear_box_contents_7 (
    OgRows.advance clear_box_contents_14 (
    OgRows.advance clear_box_contents_21 (by rfl))))

theorem box_contents :
    only_at OgBoxContentsBad.g OgBoxContentsBad.own OgBoxContentsBad.ph OgBoxContentsBad.evidence 1 23 = true := by
  unfold only_at
  exact both clear_box_contents (by rfl)

theorem clear_hoist_branch_0 : segment (rows OgHoistBranchBad.evidence 1) (outside OgHoistBranchBad.g OgHoistBranchBad.own OgHoistBranchBad.ph OgHoistBranchBad.evidence 1 (at_pc 18)) 0 7 = true := by rfl
theorem clear_hoist_branch_7 : segment (rows OgHoistBranchBad.evidence 1) (outside OgHoistBranchBad.g OgHoistBranchBad.own OgHoistBranchBad.ph OgHoistBranchBad.evidence 1 (at_pc 18)) 7 7 = true := by rfl
theorem clear_hoist_branch_14 : segment (rows OgHoistBranchBad.evidence 1) (outside OgHoistBranchBad.g OgHoistBranchBad.own OgHoistBranchBad.ph OgHoistBranchBad.evidence 1 (at_pc 18)) 14 7 = true := by rfl
theorem clear_hoist_branch_21 : segment (rows OgHoistBranchBad.evidence 1) (outside OgHoistBranchBad.g OgHoistBranchBad.own OgHoistBranchBad.ph OgHoistBranchBad.evidence 1 (at_pc 18)) 21 4 = true := by rfl
theorem clear_hoist_branch : (rows OgHoistBranchBad.evidence 1).all (outside OgHoistBranchBad.g OgHoistBranchBad.own OgHoistBranchBad.ph OgHoistBranchBad.evidence 1 (at_pc 18)) = true :=
  OgRows.advance clear_hoist_branch_0 (
    OgRows.advance clear_hoist_branch_7 (
    OgRows.advance clear_hoist_branch_14 (
    OgRows.advance clear_hoist_branch_21 (by rfl))))

theorem hoist_branch :
    only_at OgHoistBranchBad.g OgHoistBranchBad.own OgHoistBranchBad.ph OgHoistBranchBad.evidence 1 18 = true := by
  unfold only_at
  exact both clear_hoist_branch (by rfl)

theorem clear_hoist_logic_0 : segment (rows OgHoistLogicBad.evidence 0) (outside OgHoistLogicBad.g OgHoistLogicBad.own OgHoistLogicBad.ph OgHoistLogicBad.evidence 0 (at_pc 27)) 0 7 = true := by rfl
theorem clear_hoist_logic_7 : segment (rows OgHoistLogicBad.evidence 0) (outside OgHoistLogicBad.g OgHoistLogicBad.own OgHoistLogicBad.ph OgHoistLogicBad.evidence 0 (at_pc 27)) 7 7 = true := by rfl
theorem clear_hoist_logic_14 : segment (rows OgHoistLogicBad.evidence 0) (outside OgHoistLogicBad.g OgHoistLogicBad.own OgHoistLogicBad.ph OgHoistLogicBad.evidence 0 (at_pc 27)) 14 7 = true := by rfl
theorem clear_hoist_logic_21 : segment (rows OgHoistLogicBad.evidence 0) (outside OgHoistLogicBad.g OgHoistLogicBad.own OgHoistLogicBad.ph OgHoistLogicBad.evidence 0 (at_pc 27)) 21 6 = true := by rfl
theorem clear_hoist_logic : (rows OgHoistLogicBad.evidence 0).all (outside OgHoistLogicBad.g OgHoistLogicBad.own OgHoistLogicBad.ph OgHoistLogicBad.evidence 0 (at_pc 27)) = true :=
  OgRows.advance clear_hoist_logic_0 (
    OgRows.advance clear_hoist_logic_7 (
    OgRows.advance clear_hoist_logic_14 (
    OgRows.advance clear_hoist_logic_21 (by rfl))))

theorem hoist_logic :
    only_at OgHoistLogicBad.g OgHoistLogicBad.own OgHoistLogicBad.ph OgHoistLogicBad.evidence 0 27 = true := by
  unfold only_at
  exact both clear_hoist_logic (by rfl)

theorem clear_built_lend_0 : segment (rows OgBuiltLendBad.evidence 2) (outside OgBuiltLendBad.g OgBuiltLendBad.own OgBuiltLendBad.ph OgBuiltLendBad.evidence 2 (at_pc 20)) 0 7 = true := by rfl
theorem clear_built_lend_7 : segment (rows OgBuiltLendBad.evidence 2) (outside OgBuiltLendBad.g OgBuiltLendBad.own OgBuiltLendBad.ph OgBuiltLendBad.evidence 2 (at_pc 20)) 7 2 = true := by rfl
theorem clear_built_lend : (rows OgBuiltLendBad.evidence 2).all (outside OgBuiltLendBad.g OgBuiltLendBad.own OgBuiltLendBad.ph OgBuiltLendBad.evidence 2 (at_pc 20)) = true :=
  OgRows.advance clear_built_lend_0 (
    OgRows.advance clear_built_lend_7 (by rfl))

theorem built_lend :
    only_at OgBuiltLendBad.g OgBuiltLendBad.own OgBuiltLendBad.ph OgBuiltLendBad.evidence 2 20 = true := by
  unfold only_at
  exact both clear_built_lend (by rfl)

theorem clear_settled_test_0 : segment (rows OgSettledTestBad.evidence 2) (outside OgSettledTestBad.g OgSettledTestBad.own OgSettledTestBad.ph OgSettledTestBad.evidence 2 (at_pc 18)) 0 7 = true := by rfl
theorem clear_settled_test : (rows OgSettledTestBad.evidence 2).all (outside OgSettledTestBad.g OgSettledTestBad.own OgSettledTestBad.ph OgSettledTestBad.evidence 2 (at_pc 18)) = true :=
  OgRows.advance clear_settled_test_0 (by rfl)

theorem settled_test :
    only_at OgSettledTestBad.g OgSettledTestBad.own OgSettledTestBad.ph OgSettledTestBad.evidence 2 18 = true := by
  unfold only_at
  exact both clear_settled_test (by rfl)

theorem clear_receiver_read_0 : segment (rows OgReceiverReadBad.evidence 0) (outside OgReceiverReadBad.g OgReceiverReadBad.own OgReceiverReadBad.ph OgReceiverReadBad.evidence 0 (at_pc 10)) 0 7 = true := by rfl
theorem clear_receiver_read_7 : segment (rows OgReceiverReadBad.evidence 0) (outside OgReceiverReadBad.g OgReceiverReadBad.own OgReceiverReadBad.ph OgReceiverReadBad.evidence 0 (at_pc 10)) 7 3 = true := by rfl
theorem clear_receiver_read : (rows OgReceiverReadBad.evidence 0).all (outside OgReceiverReadBad.g OgReceiverReadBad.own OgReceiverReadBad.ph OgReceiverReadBad.evidence 0 (at_pc 10)) = true :=
  OgRows.advance clear_receiver_read_0 (
    OgRows.advance clear_receiver_read_7 (by rfl))

theorem receiver_read :
    only_at OgReceiverReadBad.g OgReceiverReadBad.own OgReceiverReadBad.ph OgReceiverReadBad.evidence 0 10 = true := by
  unfold only_at
  exact both clear_receiver_read (by rfl)

theorem clear_foreign_pointer_0 : segment (rows OgForeignBad.evidence 0) (outside OgForeignBad.g OgForeignBad.own OgForeignBad.ph OgForeignBad.evidence 0 (at_pc 20)) 0 7 = true := by rfl
theorem clear_foreign_pointer_7 : segment (rows OgForeignBad.evidence 0) (outside OgForeignBad.g OgForeignBad.own OgForeignBad.ph OgForeignBad.evidence 0 (at_pc 20)) 7 7 = true := by rfl
theorem clear_foreign_pointer_14 : segment (rows OgForeignBad.evidence 0) (outside OgForeignBad.g OgForeignBad.own OgForeignBad.ph OgForeignBad.evidence 0 (at_pc 20)) 14 6 = true := by rfl
theorem clear_foreign_pointer : (rows OgForeignBad.evidence 0).all (outside OgForeignBad.g OgForeignBad.own OgForeignBad.ph OgForeignBad.evidence 0 (at_pc 20)) = true :=
  OgRows.advance clear_foreign_pointer_0 (
    OgRows.advance clear_foreign_pointer_7 (
    OgRows.advance clear_foreign_pointer_14 (by rfl)))

theorem foreign_pointer :
    only_at OgForeignBad.g OgForeignBad.own OgForeignBad.ph OgForeignBad.evidence 0 20 = true := by
  unfold only_at
  exact both clear_foreign_pointer (by rfl)

theorem clear_own_index_0 : segment (rows OgOwnIndexBad.evidence 0) (outside OgOwnIndexBad.g OgOwnIndexBad.own OgOwnIndexBad.ph OgOwnIndexBad.evidence 0 (at_pc 11)) 0 7 = true := by rfl
theorem clear_own_index_7 : segment (rows OgOwnIndexBad.evidence 0) (outside OgOwnIndexBad.g OgOwnIndexBad.own OgOwnIndexBad.ph OgOwnIndexBad.evidence 0 (at_pc 11)) 7 4 = true := by rfl
theorem clear_own_index : (rows OgOwnIndexBad.evidence 0).all (outside OgOwnIndexBad.g OgOwnIndexBad.own OgOwnIndexBad.ph OgOwnIndexBad.evidence 0 (at_pc 11)) = true :=
  OgRows.advance clear_own_index_0 (
    OgRows.advance clear_own_index_7 (by rfl))

theorem own_index :
    only_at OgOwnIndexBad.g OgOwnIndexBad.own OgOwnIndexBad.ph OgOwnIndexBad.evidence 0 11 = true := by
  unfold only_at
  exact both clear_own_index (by rfl)

theorem clear_text_iter_0 : segment (rows OgTextIterBad.evidence 0) (outside OgTextIterBad.g OgTextIterBad.own OgTextIterBad.ph OgTextIterBad.evidence 0 (at_pc 16)) 0 7 = true := by rfl
theorem clear_text_iter_7 : segment (rows OgTextIterBad.evidence 0) (outside OgTextIterBad.g OgTextIterBad.own OgTextIterBad.ph OgTextIterBad.evidence 0 (at_pc 16)) 7 7 = true := by rfl
theorem clear_text_iter_14 : segment (rows OgTextIterBad.evidence 0) (outside OgTextIterBad.g OgTextIterBad.own OgTextIterBad.ph OgTextIterBad.evidence 0 (at_pc 16)) 14 7 = true := by rfl
theorem clear_text_iter_21 : segment (rows OgTextIterBad.evidence 0) (outside OgTextIterBad.g OgTextIterBad.own OgTextIterBad.ph OgTextIterBad.evidence 0 (at_pc 16)) 21 1 = true := by rfl
theorem clear_text_iter : (rows OgTextIterBad.evidence 0).all (outside OgTextIterBad.g OgTextIterBad.own OgTextIterBad.ph OgTextIterBad.evidence 0 (at_pc 16)) = true :=
  OgRows.advance clear_text_iter_0 (
    OgRows.advance clear_text_iter_7 (
    OgRows.advance clear_text_iter_14 (
    OgRows.advance clear_text_iter_21 (by rfl))))

theorem text_iter :
    only_at OgTextIterBad.g OgTextIterBad.own OgTextIterBad.ph OgTextIterBad.evidence 0 16 = true := by
  unfold only_at
  exact both clear_text_iter (by rfl)

theorem clear_static_text_0 : segment (rows OgStaticTextBad.evidence 1) (outside OgStaticTextBad.g OgStaticTextBad.own OgStaticTextBad.ph OgStaticTextBad.evidence 1 (at_pc 16)) 0 7 = true := by rfl
theorem clear_static_text_7 : segment (rows OgStaticTextBad.evidence 1) (outside OgStaticTextBad.g OgStaticTextBad.own OgStaticTextBad.ph OgStaticTextBad.evidence 1 (at_pc 16)) 7 2 = true := by rfl
theorem clear_static_text : (rows OgStaticTextBad.evidence 1).all (outside OgStaticTextBad.g OgStaticTextBad.own OgStaticTextBad.ph OgStaticTextBad.evidence 1 (at_pc 16)) = true :=
  OgRows.advance clear_static_text_0 (
    OgRows.advance clear_static_text_7 (by rfl))

theorem static_text :
    only_at OgStaticTextBad.g OgStaticTextBad.own OgStaticTextBad.ph OgStaticTextBad.evidence 1 16 = true := by
  unfold only_at
  exact both clear_static_text (by rfl)

theorem clear_slice_bounds_0 : segment (rows OgSliceBoundsBad.evidence 1) (outside OgSliceBoundsBad.g OgSliceBoundsBad.own OgSliceBoundsBad.ph OgSliceBoundsBad.evidence 1 (at_pc 29)) 0 7 = true := by rfl
theorem clear_slice_bounds_7 : segment (rows OgSliceBoundsBad.evidence 1) (outside OgSliceBoundsBad.g OgSliceBoundsBad.own OgSliceBoundsBad.ph OgSliceBoundsBad.evidence 1 (at_pc 29)) 7 7 = true := by rfl
theorem clear_slice_bounds_14 : segment (rows OgSliceBoundsBad.evidence 1) (outside OgSliceBoundsBad.g OgSliceBoundsBad.own OgSliceBoundsBad.ph OgSliceBoundsBad.evidence 1 (at_pc 29)) 14 2 = true := by rfl
theorem clear_slice_bounds : (rows OgSliceBoundsBad.evidence 1).all (outside OgSliceBoundsBad.g OgSliceBoundsBad.own OgSliceBoundsBad.ph OgSliceBoundsBad.evidence 1 (at_pc 29)) = true :=
  OgRows.advance clear_slice_bounds_0 (
    OgRows.advance clear_slice_bounds_7 (
    OgRows.advance clear_slice_bounds_14 (by rfl)))

theorem slice_bounds :
    only_at OgSliceBoundsBad.g OgSliceBoundsBad.own OgSliceBoundsBad.ph OgSliceBoundsBad.evidence 1 29 = true := by
  unfold only_at
  exact both clear_slice_bounds (by rfl)

theorem clear_call_view_0 : segment (rows OgCallViewBad.evidence 2) (outside OgCallViewBad.g OgCallViewBad.own OgCallViewBad.ph OgCallViewBad.evidence 2 (at_pc 24)) 0 7 = true := by rfl
theorem clear_call_view_7 : segment (rows OgCallViewBad.evidence 2) (outside OgCallViewBad.g OgCallViewBad.own OgCallViewBad.ph OgCallViewBad.evidence 2 (at_pc 24)) 7 7 = true := by rfl
theorem clear_call_view_14 : segment (rows OgCallViewBad.evidence 2) (outside OgCallViewBad.g OgCallViewBad.own OgCallViewBad.ph OgCallViewBad.evidence 2 (at_pc 24)) 14 6 = true := by rfl
theorem clear_call_view : (rows OgCallViewBad.evidence 2).all (outside OgCallViewBad.g OgCallViewBad.own OgCallViewBad.ph OgCallViewBad.evidence 2 (at_pc 24)) = true :=
  OgRows.advance clear_call_view_0 (
    OgRows.advance clear_call_view_7 (
    OgRows.advance clear_call_view_14 (by rfl)))

theorem call_view :
    only_at OgCallViewBad.g OgCallViewBad.own OgCallViewBad.ph OgCallViewBad.evidence 2 24 = true := by
  unfold only_at
  exact both clear_call_view (by rfl)

theorem clear_call_view_hold_0 : segment (rows OgCallViewHoldBad.evidence 3) (outside OgCallViewHoldBad.g OgCallViewHoldBad.own OgCallViewHoldBad.ph OgCallViewHoldBad.evidence 3 (at_pc 28)) 0 7 = true := by rfl
theorem clear_call_view_hold_7 : segment (rows OgCallViewHoldBad.evidence 3) (outside OgCallViewHoldBad.g OgCallViewHoldBad.own OgCallViewHoldBad.ph OgCallViewHoldBad.evidence 3 (at_pc 28)) 7 6 = true := by rfl
theorem clear_call_view_hold : (rows OgCallViewHoldBad.evidence 3).all (outside OgCallViewHoldBad.g OgCallViewHoldBad.own OgCallViewHoldBad.ph OgCallViewHoldBad.evidence 3 (at_pc 28)) = true :=
  OgRows.advance clear_call_view_hold_0 (
    OgRows.advance clear_call_view_hold_7 (by rfl))

theorem call_view_hold :
    only_at OgCallViewHoldBad.g OgCallViewHoldBad.own OgCallViewHoldBad.ph OgCallViewHoldBad.evidence 3 28 = true := by
  unfold only_at
  exact both clear_call_view_hold (by rfl)

theorem clear_ref_later_0 : segment (rows OgRefLaterBad.evidence 1) (outside OgRefLaterBad.g OgRefLaterBad.own OgRefLaterBad.ph OgRefLaterBad.evidence 1 (at_pc 16)) 0 7 = true := by rfl
theorem clear_ref_later_7 : segment (rows OgRefLaterBad.evidence 1) (outside OgRefLaterBad.g OgRefLaterBad.own OgRefLaterBad.ph OgRefLaterBad.evidence 1 (at_pc 16)) 7 7 = true := by rfl
theorem clear_ref_later : (rows OgRefLaterBad.evidence 1).all (outside OgRefLaterBad.g OgRefLaterBad.own OgRefLaterBad.ph OgRefLaterBad.evidence 1 (at_pc 16)) = true :=
  OgRows.advance clear_ref_later_0 (
    OgRows.advance clear_ref_later_7 (by rfl))

theorem ref_later :
    only_at OgRefLaterBad.g OgRefLaterBad.own OgRefLaterBad.ph OgRefLaterBad.evidence 1 16 = true := by
  unfold only_at
  exact both clear_ref_later (by rfl)

theorem clear_ref_early_0 : segment (rows OgRefEarlyBad.evidence 2) (outside OgRefEarlyBad.g OgRefEarlyBad.own OgRefEarlyBad.ph OgRefEarlyBad.evidence 2 (at_pc 45)) 0 7 = true := by rfl
theorem clear_ref_early_7 : segment (rows OgRefEarlyBad.evidence 2) (outside OgRefEarlyBad.g OgRefEarlyBad.own OgRefEarlyBad.ph OgRefEarlyBad.evidence 2 (at_pc 45)) 7 7 = true := by rfl
theorem clear_ref_early_14 : segment (rows OgRefEarlyBad.evidence 2) (outside OgRefEarlyBad.g OgRefEarlyBad.own OgRefEarlyBad.ph OgRefEarlyBad.evidence 2 (at_pc 45)) 14 2 = true := by rfl
theorem clear_ref_early : (rows OgRefEarlyBad.evidence 2).all (outside OgRefEarlyBad.g OgRefEarlyBad.own OgRefEarlyBad.ph OgRefEarlyBad.evidence 2 (at_pc 45)) = true :=
  OgRows.advance clear_ref_early_0 (
    OgRows.advance clear_ref_early_7 (
    OgRows.advance clear_ref_early_14 (by rfl)))

theorem ref_early :
    only_at OgRefEarlyBad.g OgRefEarlyBad.own OgRefEarlyBad.ph OgRefEarlyBad.evidence 2 45 = true := by
  unfold only_at
  exact both clear_ref_early (by rfl)

theorem clear_if_branch_0 : segment (rows OgIfBranchBad.evidence 1) (outside OgIfBranchBad.g OgIfBranchBad.own OgIfBranchBad.ph OgIfBranchBad.evidence 1 (at_pc 34)) 0 7 = true := by rfl
theorem clear_if_branch_7 : segment (rows OgIfBranchBad.evidence 1) (outside OgIfBranchBad.g OgIfBranchBad.own OgIfBranchBad.ph OgIfBranchBad.evidence 1 (at_pc 34)) 7 7 = true := by rfl
theorem clear_if_branch_14 : segment (rows OgIfBranchBad.evidence 1) (outside OgIfBranchBad.g OgIfBranchBad.own OgIfBranchBad.ph OgIfBranchBad.evidence 1 (at_pc 34)) 14 7 = true := by rfl
theorem clear_if_branch : (rows OgIfBranchBad.evidence 1).all (outside OgIfBranchBad.g OgIfBranchBad.own OgIfBranchBad.ph OgIfBranchBad.evidence 1 (at_pc 34)) = true :=
  OgRows.advance clear_if_branch_0 (
    OgRows.advance clear_if_branch_7 (
    OgRows.advance clear_if_branch_14 (by rfl)))

theorem if_branch :
    only_at OgIfBranchBad.g OgIfBranchBad.own OgIfBranchBad.ph OgIfBranchBad.evidence 1 34 = true := by
  unfold only_at
  exact both clear_if_branch (by rfl)

theorem clear_if_keep_0 : segment (rows OgIfKeepBad.evidence 1) (outside OgIfKeepBad.g OgIfKeepBad.own OgIfKeepBad.ph OgIfKeepBad.evidence 1 (at_pc 38)) 0 7 = true := by rfl
theorem clear_if_keep_7 : segment (rows OgIfKeepBad.evidence 1) (outside OgIfKeepBad.g OgIfKeepBad.own OgIfKeepBad.ph OgIfKeepBad.evidence 1 (at_pc 38)) 7 7 = true := by rfl
theorem clear_if_keep_14 : segment (rows OgIfKeepBad.evidence 1) (outside OgIfKeepBad.g OgIfKeepBad.own OgIfKeepBad.ph OgIfKeepBad.evidence 1 (at_pc 38)) 14 7 = true := by rfl
theorem clear_if_keep_21 : segment (rows OgIfKeepBad.evidence 1) (outside OgIfKeepBad.g OgIfKeepBad.own OgIfKeepBad.ph OgIfKeepBad.evidence 1 (at_pc 38)) 21 7 = true := by rfl
theorem clear_if_keep_28 : segment (rows OgIfKeepBad.evidence 1) (outside OgIfKeepBad.g OgIfKeepBad.own OgIfKeepBad.ph OgIfKeepBad.evidence 1 (at_pc 38)) 28 4 = true := by rfl
theorem clear_if_keep : (rows OgIfKeepBad.evidence 1).all (outside OgIfKeepBad.g OgIfKeepBad.own OgIfKeepBad.ph OgIfKeepBad.evidence 1 (at_pc 38)) = true :=
  OgRows.advance clear_if_keep_0 (
    OgRows.advance clear_if_keep_7 (
    OgRows.advance clear_if_keep_14 (
    OgRows.advance clear_if_keep_21 (
    OgRows.advance clear_if_keep_28 (by rfl)))))

theorem if_keep :
    only_at OgIfKeepBad.g OgIfKeepBad.own OgIfKeepBad.ph OgIfKeepBad.evidence 1 38 = true := by
  unfold only_at
  exact both clear_if_keep (by rfl)

theorem clear_receiver_later_0 : segment (rows OgReceiverLaterBad.evidence 4) (outside OgReceiverLaterBad.g OgReceiverLaterBad.own OgReceiverLaterBad.ph OgReceiverLaterBad.evidence 4 (at_pc 38)) 0 7 = true := by rfl
theorem clear_receiver_later_7 : segment (rows OgReceiverLaterBad.evidence 4) (outside OgReceiverLaterBad.g OgReceiverLaterBad.own OgReceiverLaterBad.ph OgReceiverLaterBad.evidence 4 (at_pc 38)) 7 2 = true := by rfl
theorem clear_receiver_later : (rows OgReceiverLaterBad.evidence 4).all (outside OgReceiverLaterBad.g OgReceiverLaterBad.own OgReceiverLaterBad.ph OgReceiverLaterBad.evidence 4 (at_pc 38)) = true :=
  OgRows.advance clear_receiver_later_0 (
    OgRows.advance clear_receiver_later_7 (by rfl))

theorem receiver_later :
    only_at OgReceiverLaterBad.g OgReceiverLaterBad.own OgReceiverLaterBad.ph OgReceiverLaterBad.evidence 4 38 = true := by
  unfold only_at
  exact both clear_receiver_later (by rfl)

theorem clear_head_lend_0 : segment (rows OgHeadLendBad.evidence 4) (outside OgHeadLendBad.g OgHeadLendBad.own OgHeadLendBad.ph OgHeadLendBad.evidence 4 (at_pc 24)) 0 7 = true := by rfl
theorem clear_head_lend_7 : segment (rows OgHeadLendBad.evidence 4) (outside OgHeadLendBad.g OgHeadLendBad.own OgHeadLendBad.ph OgHeadLendBad.evidence 4 (at_pc 24)) 7 2 = true := by rfl
theorem clear_head_lend : (rows OgHeadLendBad.evidence 4).all (outside OgHeadLendBad.g OgHeadLendBad.own OgHeadLendBad.ph OgHeadLendBad.evidence 4 (at_pc 24)) = true :=
  OgRows.advance clear_head_lend_0 (
    OgRows.advance clear_head_lend_7 (by rfl))

theorem head_lend :
    only_at OgHeadLendBad.g OgHeadLendBad.own OgHeadLendBad.ph OgHeadLendBad.evidence 4 24 = true := by
  unfold only_at
  exact both clear_head_lend (by rfl)

theorem clear_ref_param_0 : segment (rows OgRefParamBad.evidence 2) (outside OgRefParamBad.g OgRefParamBad.own OgRefParamBad.ph OgRefParamBad.evidence 2 (at_pc 18)) 0 7 = true := by rfl
theorem clear_ref_param_7 : segment (rows OgRefParamBad.evidence 2) (outside OgRefParamBad.g OgRefParamBad.own OgRefParamBad.ph OgRefParamBad.evidence 2 (at_pc 18)) 7 3 = true := by rfl
theorem clear_ref_param : (rows OgRefParamBad.evidence 2).all (outside OgRefParamBad.g OgRefParamBad.own OgRefParamBad.ph OgRefParamBad.evidence 2 (at_pc 18)) = true :=
  OgRows.advance clear_ref_param_0 (
    OgRows.advance clear_ref_param_7 (by rfl))

theorem ref_param :
    only_at OgRefParamBad.g OgRefParamBad.own OgRefParamBad.ph OgRefParamBad.evidence 2 18 = true := by
  unfold only_at
  exact both clear_ref_param (by rfl)

theorem clear_owned_first_0 : segment (rows OgOwnedFirstBad.evidence 2) (outside OgOwnedFirstBad.g OgOwnedFirstBad.own OgOwnedFirstBad.ph OgOwnedFirstBad.evidence 2 (at_pc 30)) 0 7 = true := by rfl
theorem clear_owned_first_7 : segment (rows OgOwnedFirstBad.evidence 2) (outside OgOwnedFirstBad.g OgOwnedFirstBad.own OgOwnedFirstBad.ph OgOwnedFirstBad.evidence 2 (at_pc 30)) 7 7 = true := by rfl
theorem clear_owned_first_14 : segment (rows OgOwnedFirstBad.evidence 2) (outside OgOwnedFirstBad.g OgOwnedFirstBad.own OgOwnedFirstBad.ph OgOwnedFirstBad.evidence 2 (at_pc 30)) 14 4 = true := by rfl
theorem clear_owned_first : (rows OgOwnedFirstBad.evidence 2).all (outside OgOwnedFirstBad.g OgOwnedFirstBad.own OgOwnedFirstBad.ph OgOwnedFirstBad.evidence 2 (at_pc 30)) = true :=
  OgRows.advance clear_owned_first_0 (
    OgRows.advance clear_owned_first_7 (
    OgRows.advance clear_owned_first_14 (by rfl)))

theorem owned_first :
    only_at OgOwnedFirstBad.g OgOwnedFirstBad.own OgOwnedFirstBad.ph OgOwnedFirstBad.evidence 2 30 = true := by
  unfold only_at
  exact both clear_owned_first (by rfl)

end Core0.OgRejected

namespace Core0.OgRejected.Contracts

theorem unused_derived_type :
    only_at OgUnusedDerivedBad.g OgUnusedDerivedBad.own OgUnusedDerivedBad.ph OgUnusedDerivedBad.evidence 0 25 = true := OgRejected.unused_derived

theorem box_contents_type :
    only_at OgBoxContentsBad.g OgBoxContentsBad.own OgBoxContentsBad.ph OgBoxContentsBad.evidence 1 23 = true := OgRejected.box_contents

theorem hoist_branch_type :
    only_at OgHoistBranchBad.g OgHoistBranchBad.own OgHoistBranchBad.ph OgHoistBranchBad.evidence 1 18 = true := OgRejected.hoist_branch

theorem hoist_logic_type :
    only_at OgHoistLogicBad.g OgHoistLogicBad.own OgHoistLogicBad.ph OgHoistLogicBad.evidence 0 27 = true := OgRejected.hoist_logic

theorem built_lend_type :
    only_at OgBuiltLendBad.g OgBuiltLendBad.own OgBuiltLendBad.ph OgBuiltLendBad.evidence 2 20 = true := OgRejected.built_lend

theorem settled_test_type :
    only_at OgSettledTestBad.g OgSettledTestBad.own OgSettledTestBad.ph OgSettledTestBad.evidence 2 18 = true := OgRejected.settled_test

theorem receiver_read_type :
    only_at OgReceiverReadBad.g OgReceiverReadBad.own OgReceiverReadBad.ph OgReceiverReadBad.evidence 0 10 = true := OgRejected.receiver_read

theorem foreign_pointer_type :
    only_at OgForeignBad.g OgForeignBad.own OgForeignBad.ph OgForeignBad.evidence 0 20 = true := OgRejected.foreign_pointer

theorem own_index_type :
    only_at OgOwnIndexBad.g OgOwnIndexBad.own OgOwnIndexBad.ph OgOwnIndexBad.evidence 0 11 = true := OgRejected.own_index

theorem text_iter_type :
    only_at OgTextIterBad.g OgTextIterBad.own OgTextIterBad.ph OgTextIterBad.evidence 0 16 = true := OgRejected.text_iter

theorem static_text_type :
    only_at OgStaticTextBad.g OgStaticTextBad.own OgStaticTextBad.ph OgStaticTextBad.evidence 1 16 = true := OgRejected.static_text

theorem slice_bounds_type :
    only_at OgSliceBoundsBad.g OgSliceBoundsBad.own OgSliceBoundsBad.ph OgSliceBoundsBad.evidence 1 29 = true := OgRejected.slice_bounds

theorem call_view_type :
    only_at OgCallViewBad.g OgCallViewBad.own OgCallViewBad.ph OgCallViewBad.evidence 2 24 = true := OgRejected.call_view

theorem call_view_hold_type :
    only_at OgCallViewHoldBad.g OgCallViewHoldBad.own OgCallViewHoldBad.ph OgCallViewHoldBad.evidence 3 28 = true := OgRejected.call_view_hold

theorem ref_later_type :
    only_at OgRefLaterBad.g OgRefLaterBad.own OgRefLaterBad.ph OgRefLaterBad.evidence 1 16 = true := OgRejected.ref_later

theorem ref_early_type :
    only_at OgRefEarlyBad.g OgRefEarlyBad.own OgRefEarlyBad.ph OgRefEarlyBad.evidence 2 45 = true := OgRejected.ref_early

theorem if_branch_type :
    only_at OgIfBranchBad.g OgIfBranchBad.own OgIfBranchBad.ph OgIfBranchBad.evidence 1 34 = true := OgRejected.if_branch

theorem if_keep_type :
    only_at OgIfKeepBad.g OgIfKeepBad.own OgIfKeepBad.ph OgIfKeepBad.evidence 1 38 = true := OgRejected.if_keep

theorem receiver_later_type :
    only_at OgReceiverLaterBad.g OgReceiverLaterBad.own OgReceiverLaterBad.ph OgReceiverLaterBad.evidence 4 38 = true := OgRejected.receiver_later

theorem head_lend_type :
    only_at OgHeadLendBad.g OgHeadLendBad.own OgHeadLendBad.ph OgHeadLendBad.evidence 4 24 = true := OgRejected.head_lend

theorem ref_param_type :
    only_at OgRefParamBad.g OgRefParamBad.own OgRefParamBad.ph OgRefParamBad.evidence 2 18 = true := OgRejected.ref_param

theorem owned_first_type :
    only_at OgOwnedFirstBad.g OgOwnedFirstBad.own OgOwnedFirstBad.ph OgOwnedFirstBad.evidence 2 30 = true := OgRejected.owned_first

end Core0.OgRejected.Contracts

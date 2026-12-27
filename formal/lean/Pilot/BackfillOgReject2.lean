import Pilot.BackfillOgRejected
import Pilot.BackfillOgBindingLendCases
import Pilot.BackfillOgBranchPartBadCases
import Pilot.BackfillOgComputedIndexBadCases
import Pilot.BackfillOgCopyTakeCases
import Pilot.BackfillOgElementStoreBadCases
import Pilot.BackfillOgIsChainCases
import Pilot.BackfillOgMatchMoveCases
import Pilot.BackfillOgPairBranchGapCases
import Pilot.BackfillOgPairCopyPayloadCases
import Pilot.BackfillOgPairReassignCases
import Pilot.BackfillOgRefWideBadCases
import Pilot.BackfillOgStaticTextCases
import Pilot.BackfillOgTempIsCases
import Pilot.BackfillOgUnusedDerivedBadCases

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgRejected
open OgRows

theorem clear_pair_index_0 : segment (rows OgPairIndexBad.evidence 0) (outside OgPairIndexBad.g OgPairIndexBad.own OgPairIndexBad.ph OgPairIndexBad.evidence 0 (at_pc 10)) 0 7 = true := by rfl
theorem clear_pair_index_7 : segment (rows OgPairIndexBad.evidence 0) (outside OgPairIndexBad.g OgPairIndexBad.own OgPairIndexBad.ph OgPairIndexBad.evidence 0 (at_pc 10)) 7 3 = true := by rfl
theorem clear_pair_index : (rows OgPairIndexBad.evidence 0).all (outside OgPairIndexBad.g OgPairIndexBad.own OgPairIndexBad.ph OgPairIndexBad.evidence 0 (at_pc 10)) = true :=
  OgRows.advance clear_pair_index_0 (
    OgRows.advance clear_pair_index_7 (by rfl))

theorem pair_index :
    only_at OgPairIndexBad.g OgPairIndexBad.own OgPairIndexBad.ph OgPairIndexBad.evidence 0 10 = true := by
  unfold only_at
  exact both clear_pair_index (by rfl)

theorem clear_pair_saved_0 : segment (rows OgPairSavedBad.evidence 0) (outside OgPairSavedBad.g OgPairSavedBad.own OgPairSavedBad.ph OgPairSavedBad.evidence 0 (at_pc 10)) 0 7 = true := by rfl
theorem clear_pair_saved_7 : segment (rows OgPairSavedBad.evidence 0) (outside OgPairSavedBad.g OgPairSavedBad.own OgPairSavedBad.ph OgPairSavedBad.evidence 0 (at_pc 10)) 7 3 = true := by rfl
theorem clear_pair_saved : (rows OgPairSavedBad.evidence 0).all (outside OgPairSavedBad.g OgPairSavedBad.own OgPairSavedBad.ph OgPairSavedBad.evidence 0 (at_pc 10)) = true :=
  OgRows.advance clear_pair_saved_0 (
    OgRows.advance clear_pair_saved_7 (by rfl))

theorem pair_saved :
    only_at OgPairSavedBad.g OgPairSavedBad.own OgPairSavedBad.ph OgPairSavedBad.evidence 0 10 = true := by
  unfold only_at
  exact both clear_pair_saved (by rfl)

theorem clear_pair_break_value_0 : segment (rows OgPairBreakValueBad.evidence 0) (outside OgPairBreakValueBad.g OgPairBreakValueBad.own OgPairBreakValueBad.ph OgPairBreakValueBad.evidence 0 (at_pc 11)) 0 7 = true := by rfl
theorem clear_pair_break_value_7 : segment (rows OgPairBreakValueBad.evidence 0) (outside OgPairBreakValueBad.g OgPairBreakValueBad.own OgPairBreakValueBad.ph OgPairBreakValueBad.evidence 0 (at_pc 11)) 7 4 = true := by rfl
theorem clear_pair_break_value : (rows OgPairBreakValueBad.evidence 0).all (outside OgPairBreakValueBad.g OgPairBreakValueBad.own OgPairBreakValueBad.ph OgPairBreakValueBad.evidence 0 (at_pc 11)) = true :=
  OgRows.advance clear_pair_break_value_0 (
    OgRows.advance clear_pair_break_value_7 (by rfl))

theorem pair_break_value :
    only_at OgPairBreakValueBad.g OgPairBreakValueBad.own OgPairBreakValueBad.ph OgPairBreakValueBad.evidence 0 11 = true := by
  unfold only_at
  exact both clear_pair_break_value (by rfl)

theorem clear_view_list_alias_0 : segment (rows OgViewListAlias.evidence 0) (outside OgViewListAlias.g OgViewListAlias.own OgViewListAlias.ph OgViewListAlias.evidence 0 (at_pc 9)) 0 7 = true := by rfl
theorem clear_view_list_alias_7 : segment (rows OgViewListAlias.evidence 0) (outside OgViewListAlias.g OgViewListAlias.own OgViewListAlias.ph OgViewListAlias.evidence 0 (at_pc 9)) 7 2 = true := by rfl
theorem clear_view_list_alias : (rows OgViewListAlias.evidence 0).all (outside OgViewListAlias.g OgViewListAlias.own OgViewListAlias.ph OgViewListAlias.evidence 0 (at_pc 9)) = true :=
  OgRows.advance clear_view_list_alias_0 (
    OgRows.advance clear_view_list_alias_7 (by rfl))

theorem view_list_alias :
    only_at OgViewListAlias.g OgViewListAlias.own OgViewListAlias.ph OgViewListAlias.evidence 0 9 = true := by
  unfold only_at
  exact both clear_view_list_alias (by rfl)

theorem clear_pair_stored_0 : segment (rows OgPairStoredBad.evidence 0) (outside OgPairStoredBad.g OgPairStoredBad.own OgPairStoredBad.ph OgPairStoredBad.evidence 0 (at_pc 8)) 0 7 = true := by rfl
theorem clear_pair_stored_7 : segment (rows OgPairStoredBad.evidence 0) (outside OgPairStoredBad.g OgPairStoredBad.own OgPairStoredBad.ph OgPairStoredBad.evidence 0 (at_pc 8)) 7 1 = true := by rfl
theorem clear_pair_stored : (rows OgPairStoredBad.evidence 0).all (outside OgPairStoredBad.g OgPairStoredBad.own OgPairStoredBad.ph OgPairStoredBad.evidence 0 (at_pc 8)) = true :=
  OgRows.advance clear_pair_stored_0 (
    OgRows.advance clear_pair_stored_7 (by rfl))

theorem pair_stored :
    only_at OgPairStoredBad.g OgPairStoredBad.own OgPairStoredBad.ph OgPairStoredBad.evidence 0 8 = true := by
  unfold only_at
  exact both clear_pair_stored (by rfl)

theorem clear_view_list_sort_0 : segment (rows OgViewListSort.evidence 0) (outside OgViewListSort.g OgViewListSort.own OgViewListSort.ph OgViewListSort.evidence 0 (at_pc 11)) 0 7 = true := by rfl
theorem clear_view_list_sort_7 : segment (rows OgViewListSort.evidence 0) (outside OgViewListSort.g OgViewListSort.own OgViewListSort.ph OgViewListSort.evidence 0 (at_pc 11)) 7 4 = true := by rfl
theorem clear_view_list_sort : (rows OgViewListSort.evidence 0).all (outside OgViewListSort.g OgViewListSort.own OgViewListSort.ph OgViewListSort.evidence 0 (at_pc 11)) = true :=
  OgRows.advance clear_view_list_sort_0 (
    OgRows.advance clear_view_list_sort_7 (by rfl))

theorem view_list_sort :
    only_at OgViewListSort.g OgViewListSort.own OgViewListSort.ph OgViewListSort.evidence 0 11 = true := by
  unfold only_at
  exact both clear_view_list_sort (by rfl)

theorem clear_pair_returned_0 : segment (rows OgPairReturnedBad.evidence 0) (outside OgPairReturnedBad.g OgPairReturnedBad.own OgPairReturnedBad.ph OgPairReturnedBad.evidence 0 (at_pc 3)) 0 3 = true := by rfl
theorem clear_pair_returned : (rows OgPairReturnedBad.evidence 0).all (outside OgPairReturnedBad.g OgPairReturnedBad.own OgPairReturnedBad.ph OgPairReturnedBad.evidence 0 (at_pc 3)) = true :=
  OgRows.advance clear_pair_returned_0 (by rfl)

theorem pair_returned :
    only_at OgPairReturnedBad.g OgPairReturnedBad.own OgPairReturnedBad.ph OgPairReturnedBad.evidence 0 3 = true := by
  unfold only_at
  exact both clear_pair_returned (by rfl)

theorem clear_method_view_0 : segment (rows OgMethodView.evidence 1) (outside OgMethodView.g OgMethodView.own OgMethodView.ph OgMethodView.evidence 1 (at_pc 12)) 0 2 = true := by rfl
theorem clear_method_view : (rows OgMethodView.evidence 1).all (outside OgMethodView.g OgMethodView.own OgMethodView.ph OgMethodView.evidence 1 (at_pc 12)) = true :=
  OgRows.advance clear_method_view_0 (by rfl)

theorem method_view :
    only_at OgMethodView.g OgMethodView.own OgMethodView.ph OgMethodView.evidence 1 12 = true := by
  unfold only_at
  exact both clear_method_view (by rfl)

theorem clear_box_field_0 : segment (rows OgBoxField.evidence 1) (outside OgBoxField.g OgBoxField.own OgBoxField.ph OgBoxField.evidence 1 (at_pc 10)) 0 7 = true := by rfl
theorem clear_box_field : (rows OgBoxField.evidence 1).all (outside OgBoxField.g OgBoxField.own OgBoxField.ph OgBoxField.evidence 1 (at_pc 10)) = true :=
  OgRows.advance clear_box_field_0 (by rfl)

theorem box_field :
    only_at OgBoxField.g OgBoxField.own OgBoxField.ph OgBoxField.evidence 1 10 = true := by
  unfold only_at
  exact both clear_box_field (by rfl)

theorem clear_str_name_0 : segment (rows OgStrName.evidence 1) (outside OgStrName.g OgStrName.own OgStrName.ph OgStrName.evidence 1 (at_pc 11)) 0 7 = true := by rfl
theorem clear_str_name : (rows OgStrName.evidence 1).all (outside OgStrName.g OgStrName.own OgStrName.ph OgStrName.evidence 1 (at_pc 11)) = true :=
  OgRows.advance clear_str_name_0 (by rfl)

theorem str_name :
    only_at OgStrName.g OgStrName.own OgStrName.ph OgStrName.evidence 1 11 = true := by
  unfold only_at
  exact both clear_str_name (by rfl)

theorem clear_branch_value_0 : segment (rows OgBranchValueBad.evidence 1) (outside OgBranchValueBad.g OgBranchValueBad.own OgBranchValueBad.ph OgBranchValueBad.evidence 1 (at_pc 14)) 0 7 = true := by rfl
theorem clear_branch_value_7 : segment (rows OgBranchValueBad.evidence 1) (outside OgBranchValueBad.g OgBranchValueBad.own OgBranchValueBad.ph OgBranchValueBad.evidence 1 (at_pc 14)) 7 7 = true := by rfl
theorem clear_branch_value_14 : segment (rows OgBranchValueBad.evidence 1) (outside OgBranchValueBad.g OgBranchValueBad.own OgBranchValueBad.ph OgBranchValueBad.evidence 1 (at_pc 14)) 14 1 = true := by rfl
theorem clear_branch_value : (rows OgBranchValueBad.evidence 1).all (outside OgBranchValueBad.g OgBranchValueBad.own OgBranchValueBad.ph OgBranchValueBad.evidence 1 (at_pc 14)) = true :=
  OgRows.advance clear_branch_value_0 (
    OgRows.advance clear_branch_value_7 (
    OgRows.advance clear_branch_value_14 (by rfl)))

theorem branch_value :
    only_at OgBranchValueBad.g OgBranchValueBad.own OgBranchValueBad.ph OgBranchValueBad.evidence 1 14 = true := by
  unfold only_at
  exact both clear_branch_value (by rfl)

theorem clear_return_live_0 : segment (rows OgReturnLive.evidence 2) (outside OgReturnLive.g OgReturnLive.own OgReturnLive.ph OgReturnLive.evidence 2 (at_pc 16)) 0 7 = true := by rfl
theorem clear_return_live_7 : segment (rows OgReturnLive.evidence 2) (outside OgReturnLive.g OgReturnLive.own OgReturnLive.ph OgReturnLive.evidence 2 (at_pc 16)) 7 2 = true := by rfl
theorem clear_return_live : (rows OgReturnLive.evidence 2).all (outside OgReturnLive.g OgReturnLive.own OgReturnLive.ph OgReturnLive.evidence 2 (at_pc 16)) = true :=
  OgRows.advance clear_return_live_0 (
    OgRows.advance clear_return_live_7 (by rfl))

theorem return_live :
    only_at OgReturnLive.g OgReturnLive.own OgReturnLive.ph OgReturnLive.evidence 2 16 = true := by
  unfold only_at
  exact both clear_return_live (by rfl)

theorem clear_for_each_mut_0 : segment (rows OgForEachMut.evidence 1) (outside OgForEachMut.g OgForEachMut.own OgForEachMut.ph OgForEachMut.evidence 1 (at_pc 27)) 0 7 = true := by rfl
theorem clear_for_each_mut_7 : segment (rows OgForEachMut.evidence 1) (outside OgForEachMut.g OgForEachMut.own OgForEachMut.ph OgForEachMut.evidence 1 (at_pc 27)) 7 7 = true := by rfl
theorem clear_for_each_mut_14 : segment (rows OgForEachMut.evidence 1) (outside OgForEachMut.g OgForEachMut.own OgForEachMut.ph OgForEachMut.evidence 1 (at_pc 27)) 14 7 = true := by rfl
theorem clear_for_each_mut_21 : segment (rows OgForEachMut.evidence 1) (outside OgForEachMut.g OgForEachMut.own OgForEachMut.ph OgForEachMut.evidence 1 (at_pc 27)) 21 7 = true := by rfl
theorem clear_for_each_mut_28 : segment (rows OgForEachMut.evidence 1) (outside OgForEachMut.g OgForEachMut.own OgForEachMut.ph OgForEachMut.evidence 1 (at_pc 27)) 28 6 = true := by rfl
theorem clear_for_each_mut : (rows OgForEachMut.evidence 1).all (outside OgForEachMut.g OgForEachMut.own OgForEachMut.ph OgForEachMut.evidence 1 (at_pc 27)) = true :=
  OgRows.advance clear_for_each_mut_0 (
    OgRows.advance clear_for_each_mut_7 (
    OgRows.advance clear_for_each_mut_14 (
    OgRows.advance clear_for_each_mut_21 (
    OgRows.advance clear_for_each_mut_28 (by rfl)))))

theorem for_each_mut :
    only_at OgForEachMut.g OgForEachMut.own OgForEachMut.ph OgForEachMut.evidence 1 27 = true := by
  unfold only_at
  exact both clear_for_each_mut (by rfl)

theorem clear_logic_0 : segment (rows OgLogicBad.evidence 2) (outside OgLogicBad.g OgLogicBad.own OgLogicBad.ph OgLogicBad.evidence 2 (at_pc 19)) 0 7 = true := by rfl
theorem clear_logic_7 : segment (rows OgLogicBad.evidence 2) (outside OgLogicBad.g OgLogicBad.own OgLogicBad.ph OgLogicBad.evidence 2 (at_pc 19)) 7 7 = true := by rfl
theorem clear_logic_14 : segment (rows OgLogicBad.evidence 2) (outside OgLogicBad.g OgLogicBad.own OgLogicBad.ph OgLogicBad.evidence 2 (at_pc 19)) 14 7 = true := by rfl
theorem clear_logic : (rows OgLogicBad.evidence 2).all (outside OgLogicBad.g OgLogicBad.own OgLogicBad.ph OgLogicBad.evidence 2 (at_pc 19)) = true :=
  OgRows.advance clear_logic_0 (
    OgRows.advance clear_logic_7 (
    OgRows.advance clear_logic_14 (by rfl)))

theorem logic :
    only_at OgLogicBad.g OgLogicBad.own OgLogicBad.ph OgLogicBad.evidence 2 19 = true := by
  unfold only_at
  exact both clear_logic (by rfl)

theorem clear_temp_scrutinee_0 : segment (rows OgTempScrutineeBad.evidence 2) (outside OgTempScrutineeBad.g OgTempScrutineeBad.own OgTempScrutineeBad.ph OgTempScrutineeBad.evidence 2 (at_pc 17)) 0 7 = true := by rfl
theorem clear_temp_scrutinee_7 : segment (rows OgTempScrutineeBad.evidence 2) (outside OgTempScrutineeBad.g OgTempScrutineeBad.own OgTempScrutineeBad.ph OgTempScrutineeBad.evidence 2 (at_pc 17)) 7 1 = true := by rfl
theorem clear_temp_scrutinee : (rows OgTempScrutineeBad.evidence 2).all (outside OgTempScrutineeBad.g OgTempScrutineeBad.own OgTempScrutineeBad.ph OgTempScrutineeBad.evidence 2 (at_pc 17)) = true :=
  OgRows.advance clear_temp_scrutinee_0 (
    OgRows.advance clear_temp_scrutinee_7 (by rfl))

theorem temp_scrutinee :
    only_at OgTempScrutineeBad.g OgTempScrutineeBad.own OgTempScrutineeBad.ph OgTempScrutineeBad.evidence 2 17 = true := by
  unfold only_at
  exact both clear_temp_scrutinee (by rfl)

theorem clear_temp_scrutinee_capture_0 : segment (rows OgTempScrutineeCapture.evidence 0) (outside OgTempScrutineeCapture.g OgTempScrutineeCapture.own OgTempScrutineeCapture.ph OgTempScrutineeCapture.evidence 0 (at_pc 14)) 0 7 = true := by rfl
theorem clear_temp_scrutinee_capture_7 : segment (rows OgTempScrutineeCapture.evidence 0) (outside OgTempScrutineeCapture.g OgTempScrutineeCapture.own OgTempScrutineeCapture.ph OgTempScrutineeCapture.evidence 0 (at_pc 14)) 7 7 = true := by rfl
theorem clear_temp_scrutinee_capture_14 : segment (rows OgTempScrutineeCapture.evidence 0) (outside OgTempScrutineeCapture.g OgTempScrutineeCapture.own OgTempScrutineeCapture.ph OgTempScrutineeCapture.evidence 0 (at_pc 14)) 14 5 = true := by rfl
theorem clear_temp_scrutinee_capture : (rows OgTempScrutineeCapture.evidence 0).all (outside OgTempScrutineeCapture.g OgTempScrutineeCapture.own OgTempScrutineeCapture.ph OgTempScrutineeCapture.evidence 0 (at_pc 14)) = true :=
  OgRows.advance clear_temp_scrutinee_capture_0 (
    OgRows.advance clear_temp_scrutinee_capture_7 (
    OgRows.advance clear_temp_scrutinee_capture_14 (by rfl)))

theorem temp_scrutinee_capture :
    only_at OgTempScrutineeCapture.g OgTempScrutineeCapture.own OgTempScrutineeCapture.ph OgTempScrutineeCapture.evidence 0 14 = true := by
  unfold only_at
  exact both clear_temp_scrutinee_capture (by rfl)

theorem clear_computed_index_0 : segment (rows OgComputedIndexBad.evidence 0) (outside OgComputedIndexBad.g OgComputedIndexBad.own OgComputedIndexBad.ph OgComputedIndexBad.evidence 0 (at_pc 10)) 0 7 = true := by rfl
theorem clear_computed_index_7 : segment (rows OgComputedIndexBad.evidence 0) (outside OgComputedIndexBad.g OgComputedIndexBad.own OgComputedIndexBad.ph OgComputedIndexBad.evidence 0 (at_pc 10)) 7 3 = true := by rfl
theorem clear_computed_index : (rows OgComputedIndexBad.evidence 0).all (outside OgComputedIndexBad.g OgComputedIndexBad.own OgComputedIndexBad.ph OgComputedIndexBad.evidence 0 (at_pc 10)) = true :=
  OgRows.advance clear_computed_index_0 (
    OgRows.advance clear_computed_index_7 (by rfl))

theorem computed_index :
    only_at OgComputedIndexBad.g OgComputedIndexBad.own OgComputedIndexBad.ph OgComputedIndexBad.evidence 0 10 = true := by
  unfold only_at
  exact both clear_computed_index (by rfl)

theorem clear_copy_parts_0 : segment (rows OgCopyPartsBad.evidence 0) (outside OgCopyPartsBad.g OgCopyPartsBad.own OgCopyPartsBad.ph OgCopyPartsBad.evidence 0 (at_pc 6)) 0 6 = true := by rfl
theorem clear_copy_parts : (rows OgCopyPartsBad.evidence 0).all (outside OgCopyPartsBad.g OgCopyPartsBad.own OgCopyPartsBad.ph OgCopyPartsBad.evidence 0 (at_pc 6)) = true :=
  OgRows.advance clear_copy_parts_0 (by rfl)

theorem copy_parts :
    only_at OgCopyPartsBad.g OgCopyPartsBad.own OgCopyPartsBad.ph OgCopyPartsBad.evidence 0 6 = true := by
  unfold only_at
  exact both clear_copy_parts (by rfl)

theorem clear_copy_units_0 : segment (rows OgCopyUnits.evidence 0) (outside OgCopyUnits.g OgCopyUnits.own OgCopyUnits.ph OgCopyUnits.evidence 0 (at_pc 6)) 0 6 = true := by rfl
theorem clear_copy_units : (rows OgCopyUnits.evidence 0).all (outside OgCopyUnits.g OgCopyUnits.own OgCopyUnits.ph OgCopyUnits.evidence 0 (at_pc 6)) = true :=
  OgRows.advance clear_copy_units_0 (by rfl)

theorem copy_units :
    only_at OgCopyUnits.g OgCopyUnits.own OgCopyUnits.ph OgCopyUnits.evidence 0 6 = true := by
  unfold only_at
  exact both clear_copy_units (by rfl)

theorem clear_copy_self_0 : segment (rows OgCopySelf.evidence 0) (outside OgCopySelf.g OgCopySelf.own OgCopySelf.ph OgCopySelf.evidence 0 (at_pc 3)) 0 3 = true := by rfl
theorem clear_copy_self : (rows OgCopySelf.evidence 0).all (outside OgCopySelf.g OgCopySelf.own OgCopySelf.ph OgCopySelf.evidence 0 (at_pc 3)) = true :=
  OgRows.advance clear_copy_self_0 (by rfl)

theorem copy_self :
    only_at OgCopySelf.g OgCopySelf.own OgCopySelf.ph OgCopySelf.evidence 0 3 = true := by
  unfold only_at
  exact both clear_copy_self (by rfl)

theorem clear_is_chain_0 : segment (rows OgIsChainBad.evidence 1) (outside OgIsChainBad.g OgIsChainBad.own OgIsChainBad.ph OgIsChainBad.evidence 1 (at_pc 11)) 0 7 = true := by rfl
theorem clear_is_chain_7 : segment (rows OgIsChainBad.evidence 1) (outside OgIsChainBad.g OgIsChainBad.own OgIsChainBad.ph OgIsChainBad.evidence 1 (at_pc 11)) 7 4 = true := by rfl
theorem clear_is_chain : (rows OgIsChainBad.evidence 1).all (outside OgIsChainBad.g OgIsChainBad.own OgIsChainBad.ph OgIsChainBad.evidence 1 (at_pc 11)) = true :=
  OgRows.advance clear_is_chain_0 (
    OgRows.advance clear_is_chain_7 (by rfl))

theorem is_chain :
    only_at OgIsChainBad.g OgIsChainBad.own OgIsChainBad.ph OgIsChainBad.evidence 1 11 = true := by
  unfold only_at
  exact both clear_is_chain (by rfl)

theorem clear_built_take_0 : segment (rows OgBuiltTakeBad.evidence 2) (outside OgBuiltTakeBad.g OgBuiltTakeBad.own OgBuiltTakeBad.ph OgBuiltTakeBad.evidence 2 (at_pc 16)) 0 7 = true := by rfl
theorem clear_built_take_7 : segment (rows OgBuiltTakeBad.evidence 2) (outside OgBuiltTakeBad.g OgBuiltTakeBad.own OgBuiltTakeBad.ph OgBuiltTakeBad.evidence 2 (at_pc 16)) 7 4 = true := by rfl
theorem clear_built_take : (rows OgBuiltTakeBad.evidence 2).all (outside OgBuiltTakeBad.g OgBuiltTakeBad.own OgBuiltTakeBad.ph OgBuiltTakeBad.evidence 2 (at_pc 16)) = true :=
  OgRows.advance clear_built_take_0 (
    OgRows.advance clear_built_take_7 (by rfl))

theorem built_take :
    only_at OgBuiltTakeBad.g OgBuiltTakeBad.own OgBuiltTakeBad.ph OgBuiltTakeBad.evidence 2 16 = true := by
  unfold only_at
  exact both clear_built_take (by rfl)

end Core0.OgRejected

namespace Core0.OgRejected.Contracts

theorem pair_index_type :
    only_at OgPairIndexBad.g OgPairIndexBad.own OgPairIndexBad.ph OgPairIndexBad.evidence 0 10 = true := OgRejected.pair_index

theorem pair_saved_type :
    only_at OgPairSavedBad.g OgPairSavedBad.own OgPairSavedBad.ph OgPairSavedBad.evidence 0 10 = true := OgRejected.pair_saved

theorem pair_break_value_type :
    only_at OgPairBreakValueBad.g OgPairBreakValueBad.own OgPairBreakValueBad.ph OgPairBreakValueBad.evidence 0 11 = true := OgRejected.pair_break_value

theorem view_list_alias_type :
    only_at OgViewListAlias.g OgViewListAlias.own OgViewListAlias.ph OgViewListAlias.evidence 0 9 = true := OgRejected.view_list_alias

theorem pair_stored_type :
    only_at OgPairStoredBad.g OgPairStoredBad.own OgPairStoredBad.ph OgPairStoredBad.evidence 0 8 = true := OgRejected.pair_stored

theorem view_list_sort_type :
    only_at OgViewListSort.g OgViewListSort.own OgViewListSort.ph OgViewListSort.evidence 0 11 = true := OgRejected.view_list_sort

theorem pair_returned_type :
    only_at OgPairReturnedBad.g OgPairReturnedBad.own OgPairReturnedBad.ph OgPairReturnedBad.evidence 0 3 = true := OgRejected.pair_returned

theorem method_view_type :
    only_at OgMethodView.g OgMethodView.own OgMethodView.ph OgMethodView.evidence 1 12 = true := OgRejected.method_view

theorem box_field_type :
    only_at OgBoxField.g OgBoxField.own OgBoxField.ph OgBoxField.evidence 1 10 = true := OgRejected.box_field

theorem str_name_type :
    only_at OgStrName.g OgStrName.own OgStrName.ph OgStrName.evidence 1 11 = true := OgRejected.str_name

theorem branch_value_type :
    only_at OgBranchValueBad.g OgBranchValueBad.own OgBranchValueBad.ph OgBranchValueBad.evidence 1 14 = true := OgRejected.branch_value

theorem return_live_type :
    only_at OgReturnLive.g OgReturnLive.own OgReturnLive.ph OgReturnLive.evidence 2 16 = true := OgRejected.return_live

theorem for_each_mut_type :
    only_at OgForEachMut.g OgForEachMut.own OgForEachMut.ph OgForEachMut.evidence 1 27 = true := OgRejected.for_each_mut

theorem logic_type :
    only_at OgLogicBad.g OgLogicBad.own OgLogicBad.ph OgLogicBad.evidence 2 19 = true := OgRejected.logic

theorem temp_scrutinee_type :
    only_at OgTempScrutineeBad.g OgTempScrutineeBad.own OgTempScrutineeBad.ph OgTempScrutineeBad.evidence 2 17 = true := OgRejected.temp_scrutinee

theorem temp_scrutinee_capture_type :
    only_at OgTempScrutineeCapture.g OgTempScrutineeCapture.own OgTempScrutineeCapture.ph OgTempScrutineeCapture.evidence 0 14 = true := OgRejected.temp_scrutinee_capture

theorem computed_index_type :
    only_at OgComputedIndexBad.g OgComputedIndexBad.own OgComputedIndexBad.ph OgComputedIndexBad.evidence 0 10 = true := OgRejected.computed_index

theorem copy_parts_type :
    only_at OgCopyPartsBad.g OgCopyPartsBad.own OgCopyPartsBad.ph OgCopyPartsBad.evidence 0 6 = true := OgRejected.copy_parts

theorem copy_units_type :
    only_at OgCopyUnits.g OgCopyUnits.own OgCopyUnits.ph OgCopyUnits.evidence 0 6 = true := OgRejected.copy_units

theorem copy_self_type :
    only_at OgCopySelf.g OgCopySelf.own OgCopySelf.ph OgCopySelf.evidence 0 3 = true := OgRejected.copy_self

theorem is_chain_type :
    only_at OgIsChainBad.g OgIsChainBad.own OgIsChainBad.ph OgIsChainBad.evidence 1 11 = true := OgRejected.is_chain

theorem built_take_type :
    only_at OgBuiltTakeBad.g OgBuiltTakeBad.own OgBuiltTakeBad.ph OgBuiltTakeBad.evidence 2 16 = true := OgRejected.built_take

end Core0.OgRejected.Contracts

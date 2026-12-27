import Pilot.BackfillOgRejected
import Pilot.BackfillOgAltBindCases
import Pilot.BackfillOgBindingLendCases
import Pilot.BackfillOgBranchPartBadCases
import Pilot.BackfillOgBuiltinTempCases
import Pilot.BackfillOgElementStoreBadCases
import Pilot.BackfillOgForMutFieldBadCases
import Pilot.BackfillOgFrozenSlotsCases
import Pilot.BackfillOgIsChainCases
import Pilot.BackfillOgNestedPatCases
import Pilot.BackfillOgOrCopyCases
import Pilot.BackfillOgReceiverReadCases
import Pilot.BackfillOgRefWideBadCases
import Pilot.BackfillOgStaticTextCases
import Pilot.BackfillOgTempIsCases
import Pilot.BackfillOgWhileLogicCases

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgRejected
open OgRows

theorem clear_literal_temp_0 : segment (rows OgLiteralTempBad.evidence 1) (outside OgLiteralTempBad.g OgLiteralTempBad.own OgLiteralTempBad.ph OgLiteralTempBad.evidence 1 (at_pc 14)) 0 7 = true := by rfl
theorem clear_literal_temp_7 : segment (rows OgLiteralTempBad.evidence 1) (outside OgLiteralTempBad.g OgLiteralTempBad.own OgLiteralTempBad.ph OgLiteralTempBad.evidence 1 (at_pc 14)) 7 1 = true := by rfl
theorem clear_literal_temp : (rows OgLiteralTempBad.evidence 1).all (outside OgLiteralTempBad.g OgLiteralTempBad.own OgLiteralTempBad.ph OgLiteralTempBad.evidence 1 (at_pc 14)) = true :=
  OgRows.advance clear_literal_temp_0 (
    OgRows.advance clear_literal_temp_7 (by rfl))

theorem literal_temp :
    only_at OgLiteralTempBad.g OgLiteralTempBad.own OgLiteralTempBad.ph OgLiteralTempBad.evidence 1 14 = true := by
  unfold only_at
  exact both clear_literal_temp (by rfl)

theorem clear_never_call_0 : segment (rows OgNeverBad.evidence 1) (outside OgNeverBad.g OgNeverBad.own OgNeverBad.ph OgNeverBad.evidence 1 (at_pc 17)) 0 7 = true := by rfl
theorem clear_never_call_7 : segment (rows OgNeverBad.evidence 1) (outside OgNeverBad.g OgNeverBad.own OgNeverBad.ph OgNeverBad.evidence 1 (at_pc 17)) 7 7 = true := by rfl
theorem clear_never_call : (rows OgNeverBad.evidence 1).all (outside OgNeverBad.g OgNeverBad.own OgNeverBad.ph OgNeverBad.evidence 1 (at_pc 17)) = true :=
  OgRows.advance clear_never_call_0 (
    OgRows.advance clear_never_call_7 (by rfl))

theorem never_call :
    only_at OgNeverBad.g OgNeverBad.own OgNeverBad.ph OgNeverBad.evidence 1 17 = true := by
  unfold only_at
  exact both clear_never_call (by rfl)

theorem clear_ref_watch_0 : segment (rows OgRefWatchBad.evidence 1) (outside OgRefWatchBad.g OgRefWatchBad.own OgRefWatchBad.ph OgRefWatchBad.evidence 1 (at_pc 14)) 0 7 = true := by rfl
theorem clear_ref_watch_7 : segment (rows OgRefWatchBad.evidence 1) (outside OgRefWatchBad.g OgRefWatchBad.own OgRefWatchBad.ph OgRefWatchBad.evidence 1 (at_pc 14)) 7 5 = true := by rfl
theorem clear_ref_watch : (rows OgRefWatchBad.evidence 1).all (outside OgRefWatchBad.g OgRefWatchBad.own OgRefWatchBad.ph OgRefWatchBad.evidence 1 (at_pc 14)) = true :=
  OgRows.advance clear_ref_watch_0 (
    OgRows.advance clear_ref_watch_7 (by rfl))

theorem ref_watch :
    only_at OgRefWatchBad.g OgRefWatchBad.own OgRefWatchBad.ph OgRefWatchBad.evidence 1 14 = true := by
  unfold only_at
  exact both clear_ref_watch (by rfl)

theorem clear_ref_wide_0 : segment (rows OgRefWideBad.evidence 1) (outside OgRefWideBad.g OgRefWideBad.own OgRefWideBad.ph OgRefWideBad.evidence 1 (at_pc 11)) 0 7 = true := by rfl
theorem clear_ref_wide_7 : segment (rows OgRefWideBad.evidence 1) (outside OgRefWideBad.g OgRefWideBad.own OgRefWideBad.ph OgRefWideBad.evidence 1 (at_pc 11)) 7 2 = true := by rfl
theorem clear_ref_wide : (rows OgRefWideBad.evidence 1).all (outside OgRefWideBad.g OgRefWideBad.own OgRefWideBad.ph OgRefWideBad.evidence 1 (at_pc 11)) = true :=
  OgRows.advance clear_ref_wide_0 (
    OgRows.advance clear_ref_wide_7 (by rfl))

theorem ref_wide :
    only_at OgRefWideBad.g OgRefWideBad.own OgRefWideBad.ph OgRefWideBad.evidence 1 11 = true := by
  unfold only_at
  exact both clear_ref_wide (by rfl)

theorem clear_apart_view_0 : segment (rows OgApartViewBad.evidence 2) (outside OgApartViewBad.g OgApartViewBad.own OgApartViewBad.ph OgApartViewBad.evidence 2 (at_pc 23)) 0 7 = true := by rfl
theorem clear_apart_view_7 : segment (rows OgApartViewBad.evidence 2) (outside OgApartViewBad.g OgApartViewBad.own OgApartViewBad.ph OgApartViewBad.evidence 2 (at_pc 23)) 7 5 = true := by rfl
theorem clear_apart_view : (rows OgApartViewBad.evidence 2).all (outside OgApartViewBad.g OgApartViewBad.own OgApartViewBad.ph OgApartViewBad.evidence 2 (at_pc 23)) = true :=
  OgRows.advance clear_apart_view_0 (
    OgRows.advance clear_apart_view_7 (by rfl))

theorem apart_view :
    only_at OgApartViewBad.g OgApartViewBad.own OgApartViewBad.ph OgApartViewBad.evidence 2 23 = true := by
  unfold only_at
  exact both clear_apart_view (by rfl)

theorem clear_builtin_temp_0 : segment (rows OgBuiltinTempBad.evidence 1) (outside OgBuiltinTempBad.g OgBuiltinTempBad.own OgBuiltinTempBad.ph OgBuiltinTempBad.evidence 1 (at_pc 25)) 0 7 = true := by rfl
theorem clear_builtin_temp_7 : segment (rows OgBuiltinTempBad.evidence 1) (outside OgBuiltinTempBad.g OgBuiltinTempBad.own OgBuiltinTempBad.ph OgBuiltinTempBad.evidence 1 (at_pc 25)) 7 4 = true := by rfl
theorem clear_builtin_temp : (rows OgBuiltinTempBad.evidence 1).all (outside OgBuiltinTempBad.g OgBuiltinTempBad.own OgBuiltinTempBad.ph OgBuiltinTempBad.evidence 1 (at_pc 25)) = true :=
  OgRows.advance clear_builtin_temp_0 (
    OgRows.advance clear_builtin_temp_7 (by rfl))

theorem builtin_temp :
    only_at OgBuiltinTempBad.g OgBuiltinTempBad.own OgBuiltinTempBad.ph OgBuiltinTempBad.evidence 1 25 = true := by
  unfold only_at
  exact both clear_builtin_temp (by rfl)

theorem clear_assign_built_0 : segment (rows OgAssignBuiltBad.evidence 0) (outside OgAssignBuiltBad.g OgAssignBuiltBad.own OgAssignBuiltBad.ph OgAssignBuiltBad.evidence 0 (at_pc 17)) 0 7 = true := by rfl
theorem clear_assign_built_7 : segment (rows OgAssignBuiltBad.evidence 0) (outside OgAssignBuiltBad.g OgAssignBuiltBad.own OgAssignBuiltBad.ph OgAssignBuiltBad.evidence 0 (at_pc 17)) 7 7 = true := by rfl
theorem clear_assign_built_14 : segment (rows OgAssignBuiltBad.evidence 0) (outside OgAssignBuiltBad.g OgAssignBuiltBad.own OgAssignBuiltBad.ph OgAssignBuiltBad.evidence 0 (at_pc 17)) 14 7 = true := by rfl
theorem clear_assign_built_21 : segment (rows OgAssignBuiltBad.evidence 0) (outside OgAssignBuiltBad.g OgAssignBuiltBad.own OgAssignBuiltBad.ph OgAssignBuiltBad.evidence 0 (at_pc 17)) 21 2 = true := by rfl
theorem clear_assign_built : (rows OgAssignBuiltBad.evidence 0).all (outside OgAssignBuiltBad.g OgAssignBuiltBad.own OgAssignBuiltBad.ph OgAssignBuiltBad.evidence 0 (at_pc 17)) = true :=
  OgRows.advance clear_assign_built_0 (
    OgRows.advance clear_assign_built_7 (
    OgRows.advance clear_assign_built_14 (
    OgRows.advance clear_assign_built_21 (by rfl))))

theorem assign_built :
    only_at OgAssignBuiltBad.g OgAssignBuiltBad.own OgAssignBuiltBad.ph OgAssignBuiltBad.evidence 0 17 = true := by
  unfold only_at
  exact both clear_assign_built (by rfl)

theorem clear_branch_part_0 : segment (rows OgBranchPartBad.evidence 1) (outside OgBranchPartBad.g OgBranchPartBad.own OgBranchPartBad.ph OgBranchPartBad.evidence 1 (at_pc 21)) 0 7 = true := by rfl
theorem clear_branch_part_7 : segment (rows OgBranchPartBad.evidence 1) (outside OgBranchPartBad.g OgBranchPartBad.own OgBranchPartBad.ph OgBranchPartBad.evidence 1 (at_pc 21)) 7 7 = true := by rfl
theorem clear_branch_part : (rows OgBranchPartBad.evidence 1).all (outside OgBranchPartBad.g OgBranchPartBad.own OgBranchPartBad.ph OgBranchPartBad.evidence 1 (at_pc 21)) = true :=
  OgRows.advance clear_branch_part_0 (
    OgRows.advance clear_branch_part_7 (by rfl))

theorem branch_part :
    only_at OgBranchPartBad.g OgBranchPartBad.own OgBranchPartBad.ph OgBranchPartBad.evidence 1 21 = true := by
  unfold only_at
  exact both clear_branch_part (by rfl)

theorem clear_branch_live_0 : segment (rows OgBranchLiveBad.evidence 1) (outside OgBranchLiveBad.g OgBranchLiveBad.own OgBranchLiveBad.ph OgBranchLiveBad.evidence 1 (at_pc 24)) 0 7 = true := by rfl
theorem clear_branch_live_7 : segment (rows OgBranchLiveBad.evidence 1) (outside OgBranchLiveBad.g OgBranchLiveBad.own OgBranchLiveBad.ph OgBranchLiveBad.evidence 1 (at_pc 24)) 7 7 = true := by rfl
theorem clear_branch_live_14 : segment (rows OgBranchLiveBad.evidence 1) (outside OgBranchLiveBad.g OgBranchLiveBad.own OgBranchLiveBad.ph OgBranchLiveBad.evidence 1 (at_pc 24)) 14 2 = true := by rfl
theorem clear_branch_live : (rows OgBranchLiveBad.evidence 1).all (outside OgBranchLiveBad.g OgBranchLiveBad.own OgBranchLiveBad.ph OgBranchLiveBad.evidence 1 (at_pc 24)) = true :=
  OgRows.advance clear_branch_live_0 (
    OgRows.advance clear_branch_live_7 (
    OgRows.advance clear_branch_live_14 (by rfl)))

theorem branch_live :
    only_at OgBranchLiveBad.g OgBranchLiveBad.own OgBranchLiveBad.ph OgBranchLiveBad.evidence 1 24 = true := by
  unfold only_at
  exact both clear_branch_live (by rfl)

theorem clear_or_copy_0 : segment (rows OgOrCopyBad.evidence 0) (outside OgOrCopyBad.g OgOrCopyBad.own OgOrCopyBad.ph OgOrCopyBad.evidence 0 (at_pc 6)) 0 6 = true := by rfl
theorem clear_or_copy : (rows OgOrCopyBad.evidence 0).all (outside OgOrCopyBad.g OgOrCopyBad.own OgOrCopyBad.ph OgOrCopyBad.evidence 0 (at_pc 6)) = true :=
  OgRows.advance clear_or_copy_0 (by rfl)

theorem or_copy :
    only_at OgOrCopyBad.g OgOrCopyBad.own OgOrCopyBad.ph OgOrCopyBad.evidence 0 6 = true := by
  unfold only_at
  exact both clear_or_copy (by rfl)

theorem clear_guard_0 : segment (rows OgGuardBad.evidence 1) (outside OgGuardBad.g OgGuardBad.own OgGuardBad.ph OgGuardBad.evidence 1 (at_pc 22)) 0 7 = true := by rfl
theorem clear_guard_7 : segment (rows OgGuardBad.evidence 1) (outside OgGuardBad.g OgGuardBad.own OgGuardBad.ph OgGuardBad.evidence 1 (at_pc 22)) 7 7 = true := by rfl
theorem clear_guard_14 : segment (rows OgGuardBad.evidence 1) (outside OgGuardBad.g OgGuardBad.own OgGuardBad.ph OgGuardBad.evidence 1 (at_pc 22)) 14 7 = true := by rfl
theorem clear_guard_21 : segment (rows OgGuardBad.evidence 1) (outside OgGuardBad.g OgGuardBad.own OgGuardBad.ph OgGuardBad.evidence 1 (at_pc 22)) 21 3 = true := by rfl
theorem clear_guard : (rows OgGuardBad.evidence 1).all (outside OgGuardBad.g OgGuardBad.own OgGuardBad.ph OgGuardBad.evidence 1 (at_pc 22)) = true :=
  OgRows.advance clear_guard_0 (
    OgRows.advance clear_guard_7 (
    OgRows.advance clear_guard_14 (
    OgRows.advance clear_guard_21 (by rfl))))

theorem guard :
    only_at OgGuardBad.g OgGuardBad.own OgGuardBad.ph OgGuardBad.evidence 1 22 = true := by
  unfold only_at
  exact both clear_guard (by rfl)

theorem clear_guard_live_0 : segment (rows OgGuardLiveBad.evidence 1) (outside OgGuardLiveBad.g OgGuardLiveBad.own OgGuardLiveBad.ph OgGuardLiveBad.evidence 1 (at_pc 26)) 0 7 = true := by rfl
theorem clear_guard_live_7 : segment (rows OgGuardLiveBad.evidence 1) (outside OgGuardLiveBad.g OgGuardLiveBad.own OgGuardLiveBad.ph OgGuardLiveBad.evidence 1 (at_pc 26)) 7 7 = true := by rfl
theorem clear_guard_live_14 : segment (rows OgGuardLiveBad.evidence 1) (outside OgGuardLiveBad.g OgGuardLiveBad.own OgGuardLiveBad.ph OgGuardLiveBad.evidence 1 (at_pc 26)) 14 4 = true := by rfl
theorem clear_guard_live : (rows OgGuardLiveBad.evidence 1).all (outside OgGuardLiveBad.g OgGuardLiveBad.own OgGuardLiveBad.ph OgGuardLiveBad.evidence 1 (at_pc 26)) = true :=
  OgRows.advance clear_guard_live_0 (
    OgRows.advance clear_guard_live_7 (
    OgRows.advance clear_guard_live_14 (by rfl)))

theorem guard_live :
    only_at OgGuardLiveBad.g OgGuardLiveBad.own OgGuardLiveBad.ph OgGuardLiveBad.evidence 1 26 = true := by
  unfold only_at
  exact both clear_guard_live (by rfl)

theorem clear_guard_index_0 : segment (rows OgGuardIndexBad.evidence 1) (outside OgGuardIndexBad.g OgGuardIndexBad.own OgGuardIndexBad.ph OgGuardIndexBad.evidence 1 (at_pc 13)) 0 7 = true := by rfl
theorem clear_guard_index_7 : segment (rows OgGuardIndexBad.evidence 1) (outside OgGuardIndexBad.g OgGuardIndexBad.own OgGuardIndexBad.ph OgGuardIndexBad.evidence 1 (at_pc 13)) 7 3 = true := by rfl
theorem clear_guard_index : (rows OgGuardIndexBad.evidence 1).all (outside OgGuardIndexBad.g OgGuardIndexBad.own OgGuardIndexBad.ph OgGuardIndexBad.evidence 1 (at_pc 13)) = true :=
  OgRows.advance clear_guard_index_0 (
    OgRows.advance clear_guard_index_7 (by rfl))

theorem guard_index :
    only_at OgGuardIndexBad.g OgGuardIndexBad.own OgGuardIndexBad.ph OgGuardIndexBad.evidence 1 13 = true := by
  unfold only_at
  exact both clear_guard_index (by rfl)

theorem clear_guard_move_0 : segment (rows OgGuardMoveBad.evidence 1) (outside OgGuardMoveBad.g OgGuardMoveBad.own OgGuardMoveBad.ph OgGuardMoveBad.evidence 1 (at_pc 13)) 0 7 = true := by rfl
theorem clear_guard_move_7 : segment (rows OgGuardMoveBad.evidence 1) (outside OgGuardMoveBad.g OgGuardMoveBad.own OgGuardMoveBad.ph OgGuardMoveBad.evidence 1 (at_pc 13)) 7 5 = true := by rfl
theorem clear_guard_move : (rows OgGuardMoveBad.evidence 1).all (outside OgGuardMoveBad.g OgGuardMoveBad.own OgGuardMoveBad.ph OgGuardMoveBad.evidence 1 (at_pc 13)) = true :=
  OgRows.advance clear_guard_move_0 (
    OgRows.advance clear_guard_move_7 (by rfl))

theorem guard_move :
    only_at OgGuardMoveBad.g OgGuardMoveBad.own OgGuardMoveBad.ph OgGuardMoveBad.evidence 1 13 = true := by
  unfold only_at
  exact both clear_guard_move (by rfl)

theorem clear_temp_is_0 : segment (rows OgTempIsBad.evidence 1) (outside OgTempIsBad.g OgTempIsBad.own OgTempIsBad.ph OgTempIsBad.evidence 1 (at_pc 13)) 0 7 = true := by rfl
theorem clear_temp_is_7 : segment (rows OgTempIsBad.evidence 1) (outside OgTempIsBad.g OgTempIsBad.own OgTempIsBad.ph OgTempIsBad.evidence 1 (at_pc 13)) 7 2 = true := by rfl
theorem clear_temp_is : (rows OgTempIsBad.evidence 1).all (outside OgTempIsBad.g OgTempIsBad.own OgTempIsBad.ph OgTempIsBad.evidence 1 (at_pc 13)) = true :=
  OgRows.advance clear_temp_is_0 (
    OgRows.advance clear_temp_is_7 (by rfl))

theorem temp_is :
    only_at OgTempIsBad.g OgTempIsBad.own OgTempIsBad.ph OgTempIsBad.evidence 1 13 = true := by
  unfold only_at
  exact both clear_temp_is (by rfl)

theorem clear_nested_pat_0 : segment (rows OgNestedPatBad.evidence 0) (outside OgNestedPatBad.g OgNestedPatBad.own OgNestedPatBad.ph OgNestedPatBad.evidence 0 (at_pc 19)) 0 7 = true := by rfl
theorem clear_nested_pat_7 : segment (rows OgNestedPatBad.evidence 0) (outside OgNestedPatBad.g OgNestedPatBad.own OgNestedPatBad.ph OgNestedPatBad.evidence 0 (at_pc 19)) 7 7 = true := by rfl
theorem clear_nested_pat_14 : segment (rows OgNestedPatBad.evidence 0) (outside OgNestedPatBad.g OgNestedPatBad.own OgNestedPatBad.ph OgNestedPatBad.evidence 0 (at_pc 19)) 14 7 = true := by rfl
theorem clear_nested_pat_21 : segment (rows OgNestedPatBad.evidence 0) (outside OgNestedPatBad.g OgNestedPatBad.own OgNestedPatBad.ph OgNestedPatBad.evidence 0 (at_pc 19)) 21 3 = true := by rfl
theorem clear_nested_pat : (rows OgNestedPatBad.evidence 0).all (outside OgNestedPatBad.g OgNestedPatBad.own OgNestedPatBad.ph OgNestedPatBad.evidence 0 (at_pc 19)) = true :=
  OgRows.advance clear_nested_pat_0 (
    OgRows.advance clear_nested_pat_7 (
    OgRows.advance clear_nested_pat_14 (
    OgRows.advance clear_nested_pat_21 (by rfl))))

theorem nested_pat :
    only_at OgNestedPatBad.g OgNestedPatBad.own OgNestedPatBad.ph OgNestedPatBad.evidence 0 19 = true := by
  unfold only_at
  exact both clear_nested_pat (by rfl)

theorem clear_for_mut_param_0 : segment (rows OgForMutParamBad.evidence 0) (outside OgForMutParamBad.g OgForMutParamBad.own OgForMutParamBad.ph OgForMutParamBad.evidence 0 (at_pc 17)) 0 7 = true := by rfl
theorem clear_for_mut_param_7 : segment (rows OgForMutParamBad.evidence 0) (outside OgForMutParamBad.g OgForMutParamBad.own OgForMutParamBad.ph OgForMutParamBad.evidence 0 (at_pc 17)) 7 7 = true := by rfl
theorem clear_for_mut_param_14 : segment (rows OgForMutParamBad.evidence 0) (outside OgForMutParamBad.g OgForMutParamBad.own OgForMutParamBad.ph OgForMutParamBad.evidence 0 (at_pc 17)) 14 7 = true := by rfl
theorem clear_for_mut_param_21 : segment (rows OgForMutParamBad.evidence 0) (outside OgForMutParamBad.g OgForMutParamBad.own OgForMutParamBad.ph OgForMutParamBad.evidence 0 (at_pc 17)) 21 2 = true := by rfl
theorem clear_for_mut_param : (rows OgForMutParamBad.evidence 0).all (outside OgForMutParamBad.g OgForMutParamBad.own OgForMutParamBad.ph OgForMutParamBad.evidence 0 (at_pc 17)) = true :=
  OgRows.advance clear_for_mut_param_0 (
    OgRows.advance clear_for_mut_param_7 (
    OgRows.advance clear_for_mut_param_14 (
    OgRows.advance clear_for_mut_param_21 (by rfl))))

theorem for_mut_param :
    only_at OgForMutParamBad.g OgForMutParamBad.own OgForMutParamBad.ph OgForMutParamBad.evidence 0 17 = true := by
  unfold only_at
  exact both clear_for_mut_param (by rfl)

theorem clear_for_mut_field_0 : segment (rows OgForMutFieldBad.evidence 0) (outside OgForMutFieldBad.g OgForMutFieldBad.own OgForMutFieldBad.ph OgForMutFieldBad.evidence 0 (at_pc 15)) 0 7 = true := by rfl
theorem clear_for_mut_field_7 : segment (rows OgForMutFieldBad.evidence 0) (outside OgForMutFieldBad.g OgForMutFieldBad.own OgForMutFieldBad.ph OgForMutFieldBad.evidence 0 (at_pc 15)) 7 7 = true := by rfl
theorem clear_for_mut_field_14 : segment (rows OgForMutFieldBad.evidence 0) (outside OgForMutFieldBad.g OgForMutFieldBad.own OgForMutFieldBad.ph OgForMutFieldBad.evidence 0 (at_pc 15)) 14 5 = true := by rfl
theorem clear_for_mut_field : (rows OgForMutFieldBad.evidence 0).all (outside OgForMutFieldBad.g OgForMutFieldBad.own OgForMutFieldBad.ph OgForMutFieldBad.evidence 0 (at_pc 15)) = true :=
  OgRows.advance clear_for_mut_field_0 (
    OgRows.advance clear_for_mut_field_7 (
    OgRows.advance clear_for_mut_field_14 (by rfl)))

theorem for_mut_field :
    only_at OgForMutFieldBad.g OgForMutFieldBad.own OgForMutFieldBad.ph OgForMutFieldBad.evidence 0 15 = true := by
  unfold only_at
  exact both clear_for_mut_field (by rfl)

theorem clear_field_index_0 : segment (rows OgFieldIndexBad.evidence 0) (outside OgFieldIndexBad.g OgFieldIndexBad.own OgFieldIndexBad.ph OgFieldIndexBad.evidence 0 (at_pc 12)) 0 7 = true := by rfl
theorem clear_field_index_7 : segment (rows OgFieldIndexBad.evidence 0) (outside OgFieldIndexBad.g OgFieldIndexBad.own OgFieldIndexBad.ph OgFieldIndexBad.evidence 0 (at_pc 12)) 7 5 = true := by rfl
theorem clear_field_index : (rows OgFieldIndexBad.evidence 0).all (outside OgFieldIndexBad.g OgFieldIndexBad.own OgFieldIndexBad.ph OgFieldIndexBad.evidence 0 (at_pc 12)) = true :=
  OgRows.advance clear_field_index_0 (
    OgRows.advance clear_field_index_7 (by rfl))

theorem field_index :
    only_at OgFieldIndexBad.g OgFieldIndexBad.own OgFieldIndexBad.ph OgFieldIndexBad.evidence 0 12 = true := by
  unfold only_at
  exact both clear_field_index (by rfl)

theorem clear_guard_self_0 : segment (rows OgGuardSelfBad.evidence 0) (outside OgGuardSelfBad.g OgGuardSelfBad.own OgGuardSelfBad.ph OgGuardSelfBad.evidence 0 (at_pc 16)) 0 7 = true := by rfl
theorem clear_guard_self_7 : segment (rows OgGuardSelfBad.evidence 0) (outside OgGuardSelfBad.g OgGuardSelfBad.own OgGuardSelfBad.ph OgGuardSelfBad.evidence 0 (at_pc 16)) 7 7 = true := by rfl
theorem clear_guard_self_14 : segment (rows OgGuardSelfBad.evidence 0) (outside OgGuardSelfBad.g OgGuardSelfBad.own OgGuardSelfBad.ph OgGuardSelfBad.evidence 0 (at_pc 16)) 14 7 = true := by rfl
theorem clear_guard_self : (rows OgGuardSelfBad.evidence 0).all (outside OgGuardSelfBad.g OgGuardSelfBad.own OgGuardSelfBad.ph OgGuardSelfBad.evidence 0 (at_pc 16)) = true :=
  OgRows.advance clear_guard_self_0 (
    OgRows.advance clear_guard_self_7 (
    OgRows.advance clear_guard_self_14 (by rfl)))

theorem guard_self :
    only_at OgGuardSelfBad.g OgGuardSelfBad.own OgGuardSelfBad.ph OgGuardSelfBad.evidence 0 16 = true := by
  unfold only_at
  exact both clear_guard_self (by rfl)

theorem clear_while_logic_0 : segment (rows OgWhileLogicBad.evidence 0) (outside OgWhileLogicBad.g OgWhileLogicBad.own OgWhileLogicBad.ph OgWhileLogicBad.evidence 0 (at_pc 22)) 0 7 = true := by rfl
theorem clear_while_logic_7 : segment (rows OgWhileLogicBad.evidence 0) (outside OgWhileLogicBad.g OgWhileLogicBad.own OgWhileLogicBad.ph OgWhileLogicBad.evidence 0 (at_pc 22)) 7 7 = true := by rfl
theorem clear_while_logic_14 : segment (rows OgWhileLogicBad.evidence 0) (outside OgWhileLogicBad.g OgWhileLogicBad.own OgWhileLogicBad.ph OgWhileLogicBad.evidence 0 (at_pc 22)) 14 7 = true := by rfl
theorem clear_while_logic_21 : segment (rows OgWhileLogicBad.evidence 0) (outside OgWhileLogicBad.g OgWhileLogicBad.own OgWhileLogicBad.ph OgWhileLogicBad.evidence 0 (at_pc 22)) 21 5 = true := by rfl
theorem clear_while_logic : (rows OgWhileLogicBad.evidence 0).all (outside OgWhileLogicBad.g OgWhileLogicBad.own OgWhileLogicBad.ph OgWhileLogicBad.evidence 0 (at_pc 22)) = true :=
  OgRows.advance clear_while_logic_0 (
    OgRows.advance clear_while_logic_7 (
    OgRows.advance clear_while_logic_14 (
    OgRows.advance clear_while_logic_21 (by rfl))))

theorem while_logic :
    only_at OgWhileLogicBad.g OgWhileLogicBad.own OgWhileLogicBad.ph OgWhileLogicBad.evidence 0 22 = true := by
  unfold only_at
  exact both clear_while_logic (by rfl)

theorem clear_take_literal_0 : segment (rows OgTakeLiteralBad.evidence 2) (outside OgTakeLiteralBad.g OgTakeLiteralBad.own OgTakeLiteralBad.ph OgTakeLiteralBad.evidence 2 (at_pc 13)) 0 7 = true := by rfl
theorem clear_take_literal : (rows OgTakeLiteralBad.evidence 2).all (outside OgTakeLiteralBad.g OgTakeLiteralBad.own OgTakeLiteralBad.ph OgTakeLiteralBad.evidence 2 (at_pc 13)) = true :=
  OgRows.advance clear_take_literal_0 (by rfl)

theorem take_literal :
    only_at OgTakeLiteralBad.g OgTakeLiteralBad.own OgTakeLiteralBad.ph OgTakeLiteralBad.evidence 2 13 = true := by
  unfold only_at
  exact both clear_take_literal (by rfl)

end Core0.OgRejected

namespace Core0.OgRejected.Contracts

theorem literal_temp_type :
    only_at OgLiteralTempBad.g OgLiteralTempBad.own OgLiteralTempBad.ph OgLiteralTempBad.evidence 1 14 = true := OgRejected.literal_temp

theorem never_call_type :
    only_at OgNeverBad.g OgNeverBad.own OgNeverBad.ph OgNeverBad.evidence 1 17 = true := OgRejected.never_call

theorem ref_watch_type :
    only_at OgRefWatchBad.g OgRefWatchBad.own OgRefWatchBad.ph OgRefWatchBad.evidence 1 14 = true := OgRejected.ref_watch

theorem ref_wide_type :
    only_at OgRefWideBad.g OgRefWideBad.own OgRefWideBad.ph OgRefWideBad.evidence 1 11 = true := OgRejected.ref_wide

theorem apart_view_type :
    only_at OgApartViewBad.g OgApartViewBad.own OgApartViewBad.ph OgApartViewBad.evidence 2 23 = true := OgRejected.apart_view

theorem builtin_temp_type :
    only_at OgBuiltinTempBad.g OgBuiltinTempBad.own OgBuiltinTempBad.ph OgBuiltinTempBad.evidence 1 25 = true := OgRejected.builtin_temp

theorem assign_built_type :
    only_at OgAssignBuiltBad.g OgAssignBuiltBad.own OgAssignBuiltBad.ph OgAssignBuiltBad.evidence 0 17 = true := OgRejected.assign_built

theorem branch_part_type :
    only_at OgBranchPartBad.g OgBranchPartBad.own OgBranchPartBad.ph OgBranchPartBad.evidence 1 21 = true := OgRejected.branch_part

theorem branch_live_type :
    only_at OgBranchLiveBad.g OgBranchLiveBad.own OgBranchLiveBad.ph OgBranchLiveBad.evidence 1 24 = true := OgRejected.branch_live

theorem or_copy_type :
    only_at OgOrCopyBad.g OgOrCopyBad.own OgOrCopyBad.ph OgOrCopyBad.evidence 0 6 = true := OgRejected.or_copy

theorem guard_type :
    only_at OgGuardBad.g OgGuardBad.own OgGuardBad.ph OgGuardBad.evidence 1 22 = true := OgRejected.guard

theorem guard_live_type :
    only_at OgGuardLiveBad.g OgGuardLiveBad.own OgGuardLiveBad.ph OgGuardLiveBad.evidence 1 26 = true := OgRejected.guard_live

theorem guard_index_type :
    only_at OgGuardIndexBad.g OgGuardIndexBad.own OgGuardIndexBad.ph OgGuardIndexBad.evidence 1 13 = true := OgRejected.guard_index

theorem guard_move_type :
    only_at OgGuardMoveBad.g OgGuardMoveBad.own OgGuardMoveBad.ph OgGuardMoveBad.evidence 1 13 = true := OgRejected.guard_move

theorem temp_is_type :
    only_at OgTempIsBad.g OgTempIsBad.own OgTempIsBad.ph OgTempIsBad.evidence 1 13 = true := OgRejected.temp_is

theorem nested_pat_type :
    only_at OgNestedPatBad.g OgNestedPatBad.own OgNestedPatBad.ph OgNestedPatBad.evidence 0 19 = true := OgRejected.nested_pat

theorem for_mut_param_type :
    only_at OgForMutParamBad.g OgForMutParamBad.own OgForMutParamBad.ph OgForMutParamBad.evidence 0 17 = true := OgRejected.for_mut_param

theorem for_mut_field_type :
    only_at OgForMutFieldBad.g OgForMutFieldBad.own OgForMutFieldBad.ph OgForMutFieldBad.evidence 0 15 = true := OgRejected.for_mut_field

theorem field_index_type :
    only_at OgFieldIndexBad.g OgFieldIndexBad.own OgFieldIndexBad.ph OgFieldIndexBad.evidence 0 12 = true := OgRejected.field_index

theorem guard_self_type :
    only_at OgGuardSelfBad.g OgGuardSelfBad.own OgGuardSelfBad.ph OgGuardSelfBad.evidence 0 16 = true := OgRejected.guard_self

theorem while_logic_type :
    only_at OgWhileLogicBad.g OgWhileLogicBad.own OgWhileLogicBad.ph OgWhileLogicBad.evidence 0 22 = true := OgRejected.while_logic

theorem take_literal_type :
    only_at OgTakeLiteralBad.g OgTakeLiteralBad.own OgTakeLiteralBad.ph OgTakeLiteralBad.evidence 2 13 = true := OgRejected.take_literal

end Core0.OgRejected.Contracts

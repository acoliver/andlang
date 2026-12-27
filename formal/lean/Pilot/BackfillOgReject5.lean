import Pilot.BackfillOgRejected
import Pilot.BackfillOgAltBindCases
import Pilot.BackfillOgComputedIndexBadCases
import Pilot.BackfillOgCopyTakeCases
import Pilot.BackfillOgElementBindCases
import Pilot.BackfillOgElementMatchCases
import Pilot.BackfillOgElementStoreBadCases
import Pilot.BackfillOgHeadLendCases
import Pilot.BackfillOgHoldParamsBadCases
import Pilot.BackfillOgMatchMoveCases
import Pilot.BackfillOgStaticTextCases
import Pilot.BackfillOgTempIsCases
import Pilot.BackfillOgTextIterCases
import Pilot.BackfillOgUnusedDerivedBadCases

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgRejected
open OgRows

theorem clear_match_text_0 : segment (rows OgMatchTextBad.evidence 0) (outside OgMatchTextBad.g OgMatchTextBad.own OgMatchTextBad.ph OgMatchTextBad.evidence 0 (at_pc 8)) 0 7 = true := by rfl
theorem clear_match_text_7 : segment (rows OgMatchTextBad.evidence 0) (outside OgMatchTextBad.g OgMatchTextBad.own OgMatchTextBad.ph OgMatchTextBad.evidence 0 (at_pc 8)) 7 1 = true := by rfl
theorem clear_match_text : (rows OgMatchTextBad.evidence 0).all (outside OgMatchTextBad.g OgMatchTextBad.own OgMatchTextBad.ph OgMatchTextBad.evidence 0 (at_pc 8)) = true :=
  OgRows.advance clear_match_text_0 (
    OgRows.advance clear_match_text_7 (by rfl))

theorem match_text :
    only_at OgMatchTextBad.g OgMatchTextBad.own OgMatchTextBad.ph OgMatchTextBad.evidence 0 8 = true := by
  unfold only_at
  exact both clear_match_text (by rfl)

theorem clear_text_builtin_0 : segment (rows OgTextBuiltinBad.evidence 0) (outside OgTextBuiltinBad.g OgTextBuiltinBad.own OgTextBuiltinBad.ph OgTextBuiltinBad.evidence 0 (at_pc 7)) 0 7 = true := by rfl
theorem clear_text_builtin : (rows OgTextBuiltinBad.evidence 0).all (outside OgTextBuiltinBad.g OgTextBuiltinBad.own OgTextBuiltinBad.ph OgTextBuiltinBad.evidence 0 (at_pc 7)) = true :=
  OgRows.advance clear_text_builtin_0 (by rfl)

theorem text_builtin :
    only_at OgTextBuiltinBad.g OgTextBuiltinBad.own OgTextBuiltinBad.ph OgTextBuiltinBad.evidence 0 7 = true := by
  unfold only_at
  exact both clear_text_builtin (by rfl)

theorem clear_alt_bind_0 : segment (rows OgAltBindBad.evidence 0) (outside OgAltBindBad.g OgAltBindBad.own OgAltBindBad.ph OgAltBindBad.evidence 0 (fun r => at_pc 15 r || at_pc 26 r)) 0 7 = true := by rfl
theorem clear_alt_bind_7 : segment (rows OgAltBindBad.evidence 0) (outside OgAltBindBad.g OgAltBindBad.own OgAltBindBad.ph OgAltBindBad.evidence 0 (fun r => at_pc 15 r || at_pc 26 r)) 7 7 = true := by rfl
theorem clear_alt_bind_14 : segment (rows OgAltBindBad.evidence 0) (outside OgAltBindBad.g OgAltBindBad.own OgAltBindBad.ph OgAltBindBad.evidence 0 (fun r => at_pc 15 r || at_pc 26 r)) 14 7 = true := by rfl
theorem clear_alt_bind_21 : segment (rows OgAltBindBad.evidence 0) (outside OgAltBindBad.g OgAltBindBad.own OgAltBindBad.ph OgAltBindBad.evidence 0 (fun r => at_pc 15 r || at_pc 26 r)) 21 5 = true := by rfl
theorem clear_alt_bind : (rows OgAltBindBad.evidence 0).all (outside OgAltBindBad.g OgAltBindBad.own OgAltBindBad.ph OgAltBindBad.evidence 0 (fun r => at_pc 15 r || at_pc 26 r)) = true :=
  OgRows.advance clear_alt_bind_0 (
    OgRows.advance clear_alt_bind_7 (
    OgRows.advance clear_alt_bind_14 (
    OgRows.advance clear_alt_bind_21 (by rfl))))

theorem alt_bind :
    only_at2 OgAltBindBad.g OgAltBindBad.own OgAltBindBad.ph OgAltBindBad.evidence 0 15 26 = true := by
  unfold only_at2
  exact both (both clear_alt_bind (by rfl)) (by rfl)

theorem clear_view_read_0 : segment (rows OgViewReadBad.evidence 1) (outside OgViewReadBad.g OgViewReadBad.own OgViewReadBad.ph OgViewReadBad.evidence 1 (at_pc 16)) 0 7 = true := by rfl
theorem clear_view_read_7 : segment (rows OgViewReadBad.evidence 1) (outside OgViewReadBad.g OgViewReadBad.own OgViewReadBad.ph OgViewReadBad.evidence 1 (at_pc 16)) 7 6 = true := by rfl
theorem clear_view_read : (rows OgViewReadBad.evidence 1).all (outside OgViewReadBad.g OgViewReadBad.own OgViewReadBad.ph OgViewReadBad.evidence 1 (at_pc 16)) = true :=
  OgRows.advance clear_view_read_0 (
    OgRows.advance clear_view_read_7 (by rfl))

theorem view_read :
    only_at OgViewReadBad.g OgViewReadBad.own OgViewReadBad.ph OgViewReadBad.evidence 1 16 = true := by
  unfold only_at
  exact both clear_view_read (by rfl)

theorem clear_view_return_0 : segment (rows OgViewReturnBad.evidence 2) (outside OgViewReturnBad.g OgViewReturnBad.own OgViewReturnBad.ph OgViewReturnBad.evidence 2 (at_pc 18)) 0 7 = true := by rfl
theorem clear_view_return_7 : segment (rows OgViewReturnBad.evidence 2) (outside OgViewReturnBad.g OgViewReturnBad.own OgViewReturnBad.ph OgViewReturnBad.evidence 2 (at_pc 18)) 7 6 = true := by rfl
theorem clear_view_return : (rows OgViewReturnBad.evidence 2).all (outside OgViewReturnBad.g OgViewReturnBad.own OgViewReturnBad.ph OgViewReturnBad.evidence 2 (at_pc 18)) = true :=
  OgRows.advance clear_view_return_0 (
    OgRows.advance clear_view_return_7 (by rfl))

theorem view_return :
    only_at OgViewReturnBad.g OgViewReturnBad.own OgViewReturnBad.ph OgViewReturnBad.evidence 2 18 = true := by
  unfold only_at
  exact both clear_view_return (by rfl)

theorem clear_instance_0 : segment (rows OgInstanceBad.evidence 1) (outside OgInstanceBad.g OgInstanceBad.own OgInstanceBad.ph OgInstanceBad.evidence 1 (at_pc 13)) 0 5 = true := by rfl
theorem clear_instance : (rows OgInstanceBad.evidence 1).all (outside OgInstanceBad.g OgInstanceBad.own OgInstanceBad.ph OgInstanceBad.evidence 1 (at_pc 13)) = true :=
  OgRows.advance clear_instance_0 (by rfl)

theorem instance_bad :
    only_at OgInstanceBad.g OgInstanceBad.own OgInstanceBad.ph OgInstanceBad.evidence 1 13 = true := by
  unfold only_at
  exact both clear_instance (by rfl)

theorem clear_hoist_0 : segment (rows OgHoistBad.evidence 2) (outside OgHoistBad.g OgHoistBad.own OgHoistBad.ph OgHoistBad.evidence 2 (at_pc 21)) 0 7 = true := by rfl
theorem clear_hoist_7 : segment (rows OgHoistBad.evidence 2) (outside OgHoistBad.g OgHoistBad.own OgHoistBad.ph OgHoistBad.evidence 2 (at_pc 21)) 7 1 = true := by rfl
theorem clear_hoist : (rows OgHoistBad.evidence 2).all (outside OgHoistBad.g OgHoistBad.own OgHoistBad.ph OgHoistBad.evidence 2 (at_pc 21)) = true :=
  OgRows.advance clear_hoist_0 (
    OgRows.advance clear_hoist_7 (by rfl))

theorem hoist :
    only_at OgHoistBad.g OgHoistBad.own OgHoistBad.ph OgHoistBad.evidence 2 21 = true := by
  unfold only_at
  exact both clear_hoist (by rfl)

theorem clear_element_copy_0 : segment (rows OgElementReadBad.evidence 0) (outside OgElementReadBad.g OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.evidence 0 (at_pc 8)) 0 7 = true := by rfl
theorem clear_element_copy_7 : segment (rows OgElementReadBad.evidence 0) (outside OgElementReadBad.g OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.evidence 0 (at_pc 8)) 7 1 = true := by rfl
theorem clear_element_copy : (rows OgElementReadBad.evidence 0).all (outside OgElementReadBad.g OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.evidence 0 (at_pc 8)) = true :=
  OgRows.advance clear_element_copy_0 (
    OgRows.advance clear_element_copy_7 (by rfl))

theorem element_copy :
    only_at OgElementReadBad.g OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.evidence 0 8 = true := by
  unfold only_at
  exact both clear_element_copy (by rfl)

theorem clear_element_test_0 : segment (rows OgElementReadBad.evidence 1) (outside OgElementReadBad.g OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.evidence 1 (at_pc 23)) 0 7 = true := by rfl
theorem clear_element_test_7 : segment (rows OgElementReadBad.evidence 1) (outside OgElementReadBad.g OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.evidence 1 (at_pc 23)) 7 5 = true := by rfl
theorem clear_element_test : (rows OgElementReadBad.evidence 1).all (outside OgElementReadBad.g OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.evidence 1 (at_pc 23)) = true :=
  OgRows.advance clear_element_test_0 (
    OgRows.advance clear_element_test_7 (by rfl))

theorem element_test :
    only_at OgElementReadBad.g OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.evidence 1 23 = true := by
  unfold only_at
  exact both clear_element_test (by rfl)

theorem clear_store_held_0 : segment (rows OgStoreHeldBad.evidence 2) (outside OgStoreHeldBad.g OgStoreHeldBad.own OgStoreHeldBad.ph OgStoreHeldBad.evidence 2 (at_pc 31)) 0 7 = true := by rfl
theorem clear_store_held_7 : segment (rows OgStoreHeldBad.evidence 2) (outside OgStoreHeldBad.g OgStoreHeldBad.own OgStoreHeldBad.ph OgStoreHeldBad.evidence 2 (at_pc 31)) 7 7 = true := by rfl
theorem clear_store_held_14 : segment (rows OgStoreHeldBad.evidence 2) (outside OgStoreHeldBad.g OgStoreHeldBad.own OgStoreHeldBad.ph OgStoreHeldBad.evidence 2 (at_pc 31)) 14 5 = true := by rfl
theorem clear_store_held : (rows OgStoreHeldBad.evidence 2).all (outside OgStoreHeldBad.g OgStoreHeldBad.own OgStoreHeldBad.ph OgStoreHeldBad.evidence 2 (at_pc 31)) = true :=
  OgRows.advance clear_store_held_0 (
    OgRows.advance clear_store_held_7 (
    OgRows.advance clear_store_held_14 (by rfl)))

theorem store_held :
    only_at OgStoreHeldBad.g OgStoreHeldBad.own OgStoreHeldBad.ph OgStoreHeldBad.evidence 2 31 = true := by
  unfold only_at
  exact both clear_store_held (by rfl)

theorem clear_element_write_0 : segment (rows OgElementWriteBad.evidence 1) (outside OgElementWriteBad.g OgElementWriteBad.own OgElementWriteBad.ph OgElementWriteBad.evidence 1 (at_pc 20)) 0 7 = true := by rfl
theorem clear_element_write_7 : segment (rows OgElementWriteBad.evidence 1) (outside OgElementWriteBad.g OgElementWriteBad.own OgElementWriteBad.ph OgElementWriteBad.evidence 1 (at_pc 20)) 7 7 = true := by rfl
theorem clear_element_write_14 : segment (rows OgElementWriteBad.evidence 1) (outside OgElementWriteBad.g OgElementWriteBad.own OgElementWriteBad.ph OgElementWriteBad.evidence 1 (at_pc 20)) 14 7 = true := by rfl
theorem clear_element_write_21 : segment (rows OgElementWriteBad.evidence 1) (outside OgElementWriteBad.g OgElementWriteBad.own OgElementWriteBad.ph OgElementWriteBad.evidence 1 (at_pc 20)) 21 7 = true := by rfl
theorem clear_element_write_28 : segment (rows OgElementWriteBad.evidence 1) (outside OgElementWriteBad.g OgElementWriteBad.own OgElementWriteBad.ph OgElementWriteBad.evidence 1 (at_pc 20)) 28 1 = true := by rfl
theorem clear_element_write : (rows OgElementWriteBad.evidence 1).all (outside OgElementWriteBad.g OgElementWriteBad.own OgElementWriteBad.ph OgElementWriteBad.evidence 1 (at_pc 20)) = true :=
  OgRows.advance clear_element_write_0 (
    OgRows.advance clear_element_write_7 (
    OgRows.advance clear_element_write_14 (
    OgRows.advance clear_element_write_21 (
    OgRows.advance clear_element_write_28 (by rfl)))))

theorem element_write :
    only_at OgElementWriteBad.g OgElementWriteBad.own OgElementWriteBad.ph OgElementWriteBad.evidence 1 20 = true := by
  unfold only_at
  exact both clear_element_write (by rfl)

theorem clear_defer_write_0 : segment (rows OgDeferWriteBad.evidence 1) (outside OgDeferWriteBad.g OgDeferWriteBad.own OgDeferWriteBad.ph OgDeferWriteBad.evidence 1 (at_pc 22)) 0 7 = true := by rfl
theorem clear_defer_write_7 : segment (rows OgDeferWriteBad.evidence 1) (outside OgDeferWriteBad.g OgDeferWriteBad.own OgDeferWriteBad.ph OgDeferWriteBad.evidence 1 (at_pc 22)) 7 7 = true := by rfl
theorem clear_defer_write_14 : segment (rows OgDeferWriteBad.evidence 1) (outside OgDeferWriteBad.g OgDeferWriteBad.own OgDeferWriteBad.ph OgDeferWriteBad.evidence 1 (at_pc 22)) 14 7 = true := by rfl
theorem clear_defer_write_21 : segment (rows OgDeferWriteBad.evidence 1) (outside OgDeferWriteBad.g OgDeferWriteBad.own OgDeferWriteBad.ph OgDeferWriteBad.evidence 1 (at_pc 22)) 21 7 = true := by rfl
theorem clear_defer_write_28 : segment (rows OgDeferWriteBad.evidence 1) (outside OgDeferWriteBad.g OgDeferWriteBad.own OgDeferWriteBad.ph OgDeferWriteBad.evidence 1 (at_pc 22)) 28 6 = true := by rfl
theorem clear_defer_write : (rows OgDeferWriteBad.evidence 1).all (outside OgDeferWriteBad.g OgDeferWriteBad.own OgDeferWriteBad.ph OgDeferWriteBad.evidence 1 (at_pc 22)) = true :=
  OgRows.advance clear_defer_write_0 (
    OgRows.advance clear_defer_write_7 (
    OgRows.advance clear_defer_write_14 (
    OgRows.advance clear_defer_write_21 (
    OgRows.advance clear_defer_write_28 (by rfl)))))

theorem defer_write :
    only_at OgDeferWriteBad.g OgDeferWriteBad.own OgDeferWriteBad.ph OgDeferWriteBad.evidence 1 22 = true := by
  unfold only_at
  exact both clear_defer_write (by rfl)

theorem clear_element_lend_0 : segment (rows OgElementLendBad.evidence 1) (outside OgElementLendBad.g OgElementLendBad.own OgElementLendBad.ph OgElementLendBad.evidence 1 (at_pc 18)) 0 7 = true := by rfl
theorem clear_element_lend_7 : segment (rows OgElementLendBad.evidence 1) (outside OgElementLendBad.g OgElementLendBad.own OgElementLendBad.ph OgElementLendBad.evidence 1 (at_pc 18)) 7 5 = true := by rfl
theorem clear_element_lend : (rows OgElementLendBad.evidence 1).all (outside OgElementLendBad.g OgElementLendBad.own OgElementLendBad.ph OgElementLendBad.evidence 1 (at_pc 18)) = true :=
  OgRows.advance clear_element_lend_0 (
    OgRows.advance clear_element_lend_7 (by rfl))

theorem element_lend :
    only_at OgElementLendBad.g OgElementLendBad.own OgElementLendBad.ph OgElementLendBad.evidence 1 18 = true := by
  unfold only_at
  exact both clear_element_lend (by rfl)

theorem clear_element_match_0 : segment (rows OgElementMatchBad.evidence 0) (outside OgElementMatchBad.g OgElementMatchBad.own OgElementMatchBad.ph OgElementMatchBad.evidence 0 (at_pc 8)) 0 7 = true := by rfl
theorem clear_element_match_7 : segment (rows OgElementMatchBad.evidence 0) (outside OgElementMatchBad.g OgElementMatchBad.own OgElementMatchBad.ph OgElementMatchBad.evidence 0 (at_pc 8)) 7 1 = true := by rfl
theorem clear_element_match : (rows OgElementMatchBad.evidence 0).all (outside OgElementMatchBad.g OgElementMatchBad.own OgElementMatchBad.ph OgElementMatchBad.evidence 0 (at_pc 8)) = true :=
  OgRows.advance clear_element_match_0 (
    OgRows.advance clear_element_match_7 (by rfl))

theorem element_match :
    only_at OgElementMatchBad.g OgElementMatchBad.own OgElementMatchBad.ph OgElementMatchBad.evidence 0 8 = true := by
  unfold only_at
  exact both clear_element_match (by rfl)

theorem clear_element_store_0 : segment (rows OgElementStoreBad.evidence 0) (outside OgElementStoreBad.g OgElementStoreBad.own OgElementStoreBad.ph OgElementStoreBad.evidence 0 (at_pc 18)) 0 7 = true := by rfl
theorem clear_element_store_7 : segment (rows OgElementStoreBad.evidence 0) (outside OgElementStoreBad.g OgElementStoreBad.own OgElementStoreBad.ph OgElementStoreBad.evidence 0 (at_pc 18)) 7 7 = true := by rfl
theorem clear_element_store_14 : segment (rows OgElementStoreBad.evidence 0) (outside OgElementStoreBad.g OgElementStoreBad.own OgElementStoreBad.ph OgElementStoreBad.evidence 0 (at_pc 18)) 14 4 = true := by rfl
theorem clear_element_store : (rows OgElementStoreBad.evidence 0).all (outside OgElementStoreBad.g OgElementStoreBad.own OgElementStoreBad.ph OgElementStoreBad.evidence 0 (at_pc 18)) = true :=
  OgRows.advance clear_element_store_0 (
    OgRows.advance clear_element_store_7 (
    OgRows.advance clear_element_store_14 (by rfl)))

theorem element_store :
    only_at OgElementStoreBad.g OgElementStoreBad.own OgElementStoreBad.ph OgElementStoreBad.evidence 0 18 = true := by
  unfold only_at
  exact both clear_element_store (by rfl)

theorem clear_copy_lend_0 : segment (rows OgCopyLendBad.evidence 1) (outside OgCopyLendBad.g OgCopyLendBad.own OgCopyLendBad.ph OgCopyLendBad.evidence 1 (at_pc 10)) 0 7 = true := by rfl
theorem clear_copy_lend_7 : segment (rows OgCopyLendBad.evidence 1) (outside OgCopyLendBad.g OgCopyLendBad.own OgCopyLendBad.ph OgCopyLendBad.evidence 1 (at_pc 10)) 7 1 = true := by rfl
theorem clear_copy_lend : (rows OgCopyLendBad.evidence 1).all (outside OgCopyLendBad.g OgCopyLendBad.own OgCopyLendBad.ph OgCopyLendBad.evidence 1 (at_pc 10)) = true :=
  OgRows.advance clear_copy_lend_0 (
    OgRows.advance clear_copy_lend_7 (by rfl))

theorem copy_lend :
    only_at OgCopyLendBad.g OgCopyLendBad.own OgCopyLendBad.ph OgCopyLendBad.evidence 1 10 = true := by
  unfold only_at
  exact both clear_copy_lend (by rfl)

theorem clear_copy_array_0 : segment (rows OgCopyArrayBad.evidence 2) (outside OgCopyArrayBad.g OgCopyArrayBad.own OgCopyArrayBad.ph OgCopyArrayBad.evidence 2 (at_pc 15)) 0 4 = true := by rfl
theorem clear_copy_array : (rows OgCopyArrayBad.evidence 2).all (outside OgCopyArrayBad.g OgCopyArrayBad.own OgCopyArrayBad.ph OgCopyArrayBad.evidence 2 (at_pc 15)) = true :=
  OgRows.advance clear_copy_array_0 (by rfl)

theorem copy_array :
    only_at OgCopyArrayBad.g OgCopyArrayBad.own OgCopyArrayBad.ph OgCopyArrayBad.evidence 2 15 = true := by
  unfold only_at
  exact both clear_copy_array (by rfl)

theorem clear_copy_view_0 : segment (rows OgCopyViewBad.evidence 1) (outside OgCopyViewBad.g OgCopyViewBad.own OgCopyViewBad.ph OgCopyViewBad.evidence 1 (at_pc 9)) 0 7 = true := by rfl
theorem clear_copy_view : (rows OgCopyViewBad.evidence 1).all (outside OgCopyViewBad.g OgCopyViewBad.own OgCopyViewBad.ph OgCopyViewBad.evidence 1 (at_pc 9)) = true :=
  OgRows.advance clear_copy_view_0 (by rfl)

theorem copy_view :
    only_at OgCopyViewBad.g OgCopyViewBad.own OgCopyViewBad.ph OgCopyViewBad.evidence 1 9 = true := by
  unfold only_at
  exact both clear_copy_view (by rfl)

theorem clear_element_arg_0 : segment (rows OgElementArgBad.evidence 1) (outside OgElementArgBad.g OgElementArgBad.own OgElementArgBad.ph OgElementArgBad.evidence 1 (at_pc 17)) 0 7 = true := by rfl
theorem clear_element_arg_7 : segment (rows OgElementArgBad.evidence 1) (outside OgElementArgBad.g OgElementArgBad.own OgElementArgBad.ph OgElementArgBad.evidence 1 (at_pc 17)) 7 7 = true := by rfl
theorem clear_element_arg : (rows OgElementArgBad.evidence 1).all (outside OgElementArgBad.g OgElementArgBad.own OgElementArgBad.ph OgElementArgBad.evidence 1 (at_pc 17)) = true :=
  OgRows.advance clear_element_arg_0 (
    OgRows.advance clear_element_arg_7 (by rfl))

theorem element_arg :
    only_at OgElementArgBad.g OgElementArgBad.own OgElementArgBad.ph OgElementArgBad.evidence 1 17 = true := by
  unfold only_at
  exact both clear_element_arg (by rfl)

theorem clear_element_bind_0 : segment (rows OgElementBindBad.evidence 0) (outside OgElementBindBad.g OgElementBindBad.own OgElementBindBad.ph OgElementBindBad.evidence 0 (at_pc 8)) 0 7 = true := by rfl
theorem clear_element_bind_7 : segment (rows OgElementBindBad.evidence 0) (outside OgElementBindBad.g OgElementBindBad.own OgElementBindBad.ph OgElementBindBad.evidence 0 (at_pc 8)) 7 1 = true := by rfl
theorem clear_element_bind : (rows OgElementBindBad.evidence 0).all (outside OgElementBindBad.g OgElementBindBad.own OgElementBindBad.ph OgElementBindBad.evidence 0 (at_pc 8)) = true :=
  OgRows.advance clear_element_bind_0 (
    OgRows.advance clear_element_bind_7 (by rfl))

theorem element_bind :
    only_at OgElementBindBad.g OgElementBindBad.own OgElementBindBad.ph OgElementBindBad.evidence 0 8 = true := by
  unfold only_at
  exact both clear_element_bind (by rfl)

theorem clear_element_builtin_0 : segment (rows OgElementBuiltinBad.evidence 0) (outside OgElementBuiltinBad.g OgElementBuiltinBad.own OgElementBuiltinBad.ph OgElementBuiltinBad.evidence 0 (at_pc 18)) 0 7 = true := by rfl
theorem clear_element_builtin_7 : segment (rows OgElementBuiltinBad.evidence 0) (outside OgElementBuiltinBad.g OgElementBuiltinBad.own OgElementBuiltinBad.ph OgElementBuiltinBad.evidence 0 (at_pc 18)) 7 7 = true := by rfl
theorem clear_element_builtin_14 : segment (rows OgElementBuiltinBad.evidence 0) (outside OgElementBuiltinBad.g OgElementBuiltinBad.own OgElementBuiltinBad.ph OgElementBuiltinBad.evidence 0 (at_pc 18)) 14 7 = true := by rfl
theorem clear_element_builtin_21 : segment (rows OgElementBuiltinBad.evidence 0) (outside OgElementBuiltinBad.g OgElementBuiltinBad.own OgElementBuiltinBad.ph OgElementBuiltinBad.evidence 0 (at_pc 18)) 21 1 = true := by rfl
theorem clear_element_builtin : (rows OgElementBuiltinBad.evidence 0).all (outside OgElementBuiltinBad.g OgElementBuiltinBad.own OgElementBuiltinBad.ph OgElementBuiltinBad.evidence 0 (at_pc 18)) = true :=
  OgRows.advance clear_element_builtin_0 (
    OgRows.advance clear_element_builtin_7 (
    OgRows.advance clear_element_builtin_14 (
    OgRows.advance clear_element_builtin_21 (by rfl))))

theorem element_builtin :
    only_at OgElementBuiltinBad.g OgElementBuiltinBad.own OgElementBuiltinBad.ph OgElementBuiltinBad.evidence 0 18 = true := by
  unfold only_at
  exact both clear_element_builtin (by rfl)

theorem clear_unused_binding_0 : segment (rows OgUnusedBindingBad.evidence 1) (outside OgUnusedBindingBad.g OgUnusedBindingBad.own OgUnusedBindingBad.ph OgUnusedBindingBad.evidence 1 (at_pc 19)) 0 7 = true := by rfl
theorem clear_unused_binding_7 : segment (rows OgUnusedBindingBad.evidence 1) (outside OgUnusedBindingBad.g OgUnusedBindingBad.own OgUnusedBindingBad.ph OgUnusedBindingBad.evidence 1 (at_pc 19)) 7 7 = true := by rfl
theorem clear_unused_binding_14 : segment (rows OgUnusedBindingBad.evidence 1) (outside OgUnusedBindingBad.g OgUnusedBindingBad.own OgUnusedBindingBad.ph OgUnusedBindingBad.evidence 1 (at_pc 19)) 14 7 = true := by rfl
theorem clear_unused_binding_21 : segment (rows OgUnusedBindingBad.evidence 1) (outside OgUnusedBindingBad.g OgUnusedBindingBad.own OgUnusedBindingBad.ph OgUnusedBindingBad.evidence 1 (at_pc 19)) 21 2 = true := by rfl
theorem clear_unused_binding : (rows OgUnusedBindingBad.evidence 1).all (outside OgUnusedBindingBad.g OgUnusedBindingBad.own OgUnusedBindingBad.ph OgUnusedBindingBad.evidence 1 (at_pc 19)) = true :=
  OgRows.advance clear_unused_binding_0 (
    OgRows.advance clear_unused_binding_7 (
    OgRows.advance clear_unused_binding_14 (
    OgRows.advance clear_unused_binding_21 (by rfl))))

theorem unused_binding :
    only_at OgUnusedBindingBad.g OgUnusedBindingBad.own OgUnusedBindingBad.ph OgUnusedBindingBad.evidence 1 19 = true := by
  unfold only_at
  exact both clear_unused_binding (by rfl)

end Core0.OgRejected

namespace Core0.OgRejected.Contracts

theorem match_text_type :
    only_at OgMatchTextBad.g OgMatchTextBad.own OgMatchTextBad.ph OgMatchTextBad.evidence 0 8 = true := OgRejected.match_text

theorem text_builtin_type :
    only_at OgTextBuiltinBad.g OgTextBuiltinBad.own OgTextBuiltinBad.ph OgTextBuiltinBad.evidence 0 7 = true := OgRejected.text_builtin

theorem alt_bind_type :
    only_at2 OgAltBindBad.g OgAltBindBad.own OgAltBindBad.ph OgAltBindBad.evidence 0 15 26 = true := OgRejected.alt_bind

theorem view_read_type :
    only_at OgViewReadBad.g OgViewReadBad.own OgViewReadBad.ph OgViewReadBad.evidence 1 16 = true := OgRejected.view_read

theorem view_return_type :
    only_at OgViewReturnBad.g OgViewReturnBad.own OgViewReturnBad.ph OgViewReturnBad.evidence 2 18 = true := OgRejected.view_return

theorem instance_type :
    only_at OgInstanceBad.g OgInstanceBad.own OgInstanceBad.ph OgInstanceBad.evidence 1 13 = true := OgRejected.instance_bad

theorem hoist_type :
    only_at OgHoistBad.g OgHoistBad.own OgHoistBad.ph OgHoistBad.evidence 2 21 = true := OgRejected.hoist

theorem element_copy_type :
    only_at OgElementReadBad.g OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.evidence 0 8 = true := OgRejected.element_copy

theorem element_test_type :
    only_at OgElementReadBad.g OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.evidence 1 23 = true := OgRejected.element_test

theorem store_held_type :
    only_at OgStoreHeldBad.g OgStoreHeldBad.own OgStoreHeldBad.ph OgStoreHeldBad.evidence 2 31 = true := OgRejected.store_held

theorem element_write_type :
    only_at OgElementWriteBad.g OgElementWriteBad.own OgElementWriteBad.ph OgElementWriteBad.evidence 1 20 = true := OgRejected.element_write

theorem defer_write_type :
    only_at OgDeferWriteBad.g OgDeferWriteBad.own OgDeferWriteBad.ph OgDeferWriteBad.evidence 1 22 = true := OgRejected.defer_write

theorem element_lend_type :
    only_at OgElementLendBad.g OgElementLendBad.own OgElementLendBad.ph OgElementLendBad.evidence 1 18 = true := OgRejected.element_lend

theorem element_match_type :
    only_at OgElementMatchBad.g OgElementMatchBad.own OgElementMatchBad.ph OgElementMatchBad.evidence 0 8 = true := OgRejected.element_match

theorem element_store_type :
    only_at OgElementStoreBad.g OgElementStoreBad.own OgElementStoreBad.ph OgElementStoreBad.evidence 0 18 = true := OgRejected.element_store

theorem copy_lend_type :
    only_at OgCopyLendBad.g OgCopyLendBad.own OgCopyLendBad.ph OgCopyLendBad.evidence 1 10 = true := OgRejected.copy_lend

theorem copy_array_type :
    only_at OgCopyArrayBad.g OgCopyArrayBad.own OgCopyArrayBad.ph OgCopyArrayBad.evidence 2 15 = true := OgRejected.copy_array

theorem copy_view_type :
    only_at OgCopyViewBad.g OgCopyViewBad.own OgCopyViewBad.ph OgCopyViewBad.evidence 1 9 = true := OgRejected.copy_view

theorem element_arg_type :
    only_at OgElementArgBad.g OgElementArgBad.own OgElementArgBad.ph OgElementArgBad.evidence 1 17 = true := OgRejected.element_arg

theorem element_bind_type :
    only_at OgElementBindBad.g OgElementBindBad.own OgElementBindBad.ph OgElementBindBad.evidence 0 8 = true := OgRejected.element_bind

theorem element_builtin_type :
    only_at OgElementBuiltinBad.g OgElementBuiltinBad.own OgElementBuiltinBad.ph OgElementBuiltinBad.evidence 0 18 = true := OgRejected.element_builtin

theorem unused_binding_type :
    only_at OgUnusedBindingBad.g OgUnusedBindingBad.own OgUnusedBindingBad.ph OgUnusedBindingBad.evidence 1 19 = true := OgRejected.unused_binding

end Core0.OgRejected.Contracts

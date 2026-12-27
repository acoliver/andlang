import Pilot.BackfillOgRejected
import Pilot.BackfillOgForMutFieldBadCases
import Pilot.BackfillOgOwnedSecondBadCases
import Pilot.BackfillOgPrintHoldBadCases
import Pilot.BackfillOgUnusedDerivedBadCases

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgRejected
open OgRows

theorem clear_owned_second_0 : segment (rows OgOwnedSecondBad.evidence 3) (outside OgOwnedSecondBad.g OgOwnedSecondBad.own OgOwnedSecondBad.ph OgOwnedSecondBad.evidence 3 (at_pc 37)) 0 7 = true := by rfl
theorem clear_owned_second_7 : segment (rows OgOwnedSecondBad.evidence 3) (outside OgOwnedSecondBad.g OgOwnedSecondBad.own OgOwnedSecondBad.ph OgOwnedSecondBad.evidence 3 (at_pc 37)) 7 7 = true := by rfl
theorem clear_owned_second_14 : segment (rows OgOwnedSecondBad.evidence 3) (outside OgOwnedSecondBad.g OgOwnedSecondBad.own OgOwnedSecondBad.ph OgOwnedSecondBad.evidence 3 (at_pc 37)) 14 6 = true := by rfl
theorem clear_owned_second : (rows OgOwnedSecondBad.evidence 3).all (outside OgOwnedSecondBad.g OgOwnedSecondBad.own OgOwnedSecondBad.ph OgOwnedSecondBad.evidence 3 (at_pc 37)) = true :=
  OgRows.advance clear_owned_second_0 (
    OgRows.advance clear_owned_second_7 (
    OgRows.advance clear_owned_second_14 (by rfl)))

theorem owned_second :
    only_at OgOwnedSecondBad.g OgOwnedSecondBad.own OgOwnedSecondBad.ph OgOwnedSecondBad.evidence 3 37 = true := by
  unfold only_at
  exact both clear_owned_second (by rfl)

theorem clear_print_hold_0 : segment (rows OgPrintHoldBad.evidence 1) (outside OgPrintHoldBad.g OgPrintHoldBad.own OgPrintHoldBad.ph OgPrintHoldBad.evidence 1 (at_pc 11)) 0 6 = true := by rfl
theorem clear_print_hold : (rows OgPrintHoldBad.evidence 1).all (outside OgPrintHoldBad.g OgPrintHoldBad.own OgPrintHoldBad.ph OgPrintHoldBad.evidence 1 (at_pc 11)) = true :=
  OgRows.advance clear_print_hold_0 (by rfl)

theorem print_hold :
    only_at OgPrintHoldBad.g OgPrintHoldBad.own OgPrintHoldBad.ph OgPrintHoldBad.evidence 1 11 = true := by
  unfold only_at
  exact both clear_print_hold (by rfl)

theorem clear_for_temp_0 : segment (rows OgForTempBad.evidence 1) (outside OgForTempBad.g OgForTempBad.own OgForTempBad.ph OgForTempBad.evidence 1 (at_pc 31)) 0 7 = true := by rfl
theorem clear_for_temp_7 : segment (rows OgForTempBad.evidence 1) (outside OgForTempBad.g OgForTempBad.own OgForTempBad.ph OgForTempBad.evidence 1 (at_pc 31)) 7 7 = true := by rfl
theorem clear_for_temp : (rows OgForTempBad.evidence 1).all (outside OgForTempBad.g OgForTempBad.own OgForTempBad.ph OgForTempBad.evidence 1 (at_pc 31)) = true :=
  OgRows.advance clear_for_temp_0 (
    OgRows.advance clear_for_temp_7 (by rfl))

theorem for_temp :
    only_at OgForTempBad.g OgForTempBad.own OgForTempBad.ph OgForTempBad.evidence 1 31 = true := by
  unfold only_at
  exact both clear_for_temp (by rfl)

theorem clear_view_branch_0 : segment (rows OgViewBranchBad.evidence 0) (outside OgViewBranchBad.g OgViewBranchBad.own OgViewBranchBad.ph OgViewBranchBad.evidence 0 (fun r => at_pc 5 r || at_pc 7 r)) 0 7 = true := by rfl
theorem clear_view_branch : (rows OgViewBranchBad.evidence 0).all (outside OgViewBranchBad.g OgViewBranchBad.own OgViewBranchBad.ph OgViewBranchBad.evidence 0 (fun r => at_pc 5 r || at_pc 7 r)) = true :=
  OgRows.advance clear_view_branch_0 (by rfl)

theorem view_branch :
    only_at2 OgViewBranchBad.g OgViewBranchBad.own OgViewBranchBad.ph OgViewBranchBad.evidence 0 5 7 = true := by
  unfold only_at2
  exact both (both clear_view_branch (by rfl)) (by rfl)

end Core0.OgRejected

namespace Core0.OgRejected.Contracts

theorem owned_second_type :
    only_at OgOwnedSecondBad.g OgOwnedSecondBad.own OgOwnedSecondBad.ph OgOwnedSecondBad.evidence 3 37 = true := OgRejected.owned_second

theorem print_hold_type :
    only_at OgPrintHoldBad.g OgPrintHoldBad.own OgPrintHoldBad.ph OgPrintHoldBad.evidence 1 11 = true := OgRejected.print_hold

theorem for_temp_type :
    only_at OgForTempBad.g OgForTempBad.own OgForTempBad.ph OgForTempBad.evidence 1 31 = true := OgRejected.for_temp

theorem view_branch_type :
    only_at2 OgViewBranchBad.g OgViewBranchBad.own OgViewBranchBad.ph OgViewBranchBad.evidence 0 5 7 = true := OgRejected.view_branch

end Core0.OgRejected.Contracts

import Pilot.BackfillOgRejected
import Pilot.BackfillOgBuiltinTempCases
import Pilot.BackfillOgElementStoreBadCases
import Pilot.BackfillOgOwnedSecondBadCases
import Pilot.BackfillOgPairBranchGapCases
import Pilot.BackfillOgPairCopyPayloadCases

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgRejected
open OgRows

theorem clear_moved_0 : segment (rows OgMoved.evidence 1) (outside OgMoved.g OgMoved.own OgMoved.ph OgMoved.evidence 1 (at_pc 9)) 0 7 = true := by rfl
theorem clear_moved : (rows OgMoved.evidence 1).all (outside OgMoved.g OgMoved.own OgMoved.ph OgMoved.evidence 1 (at_pc 9)) = true :=
  OgRows.advance clear_moved_0 (by rfl)

theorem moved :
    only_at OgMoved.g OgMoved.own OgMoved.ph OgMoved.evidence 1 9 = true := by
  unfold only_at
  exact both clear_moved (by rfl)

theorem clear_branch_moved_0 : segment (rows OgBranchMoved.evidence 1) (outside OgBranchMoved.g OgBranchMoved.own OgBranchMoved.ph OgBranchMoved.evidence 1 (at_pc 12)) 0 7 = true := by rfl
theorem clear_branch_moved_7 : segment (rows OgBranchMoved.evidence 1) (outside OgBranchMoved.g OgBranchMoved.own OgBranchMoved.ph OgBranchMoved.evidence 1 (at_pc 12)) 7 5 = true := by rfl
theorem clear_branch_moved : (rows OgBranchMoved.evidence 1).all (outside OgBranchMoved.g OgBranchMoved.own OgBranchMoved.ph OgBranchMoved.evidence 1 (at_pc 12)) = true :=
  OgRows.advance clear_branch_moved_0 (
    OgRows.advance clear_branch_moved_7 (by rfl))

theorem branch_moved :
    only_at OgBranchMoved.g OgBranchMoved.own OgBranchMoved.ph OgBranchMoved.evidence 1 12 = true := by
  unfold only_at
  exact both clear_branch_moved (by rfl)

theorem clear_loop_moved_0 : segment (rows OgLoopMoved.evidence 1) (outside OgLoopMoved.g OgLoopMoved.own OgLoopMoved.ph OgLoopMoved.evidence 1 (at_pc 11)) 0 7 = true := by rfl
theorem clear_loop_moved_7 : segment (rows OgLoopMoved.evidence 1) (outside OgLoopMoved.g OgLoopMoved.own OgLoopMoved.ph OgLoopMoved.evidence 1 (at_pc 11)) 7 7 = true := by rfl
theorem clear_loop_moved_14 : segment (rows OgLoopMoved.evidence 1) (outside OgLoopMoved.g OgLoopMoved.own OgLoopMoved.ph OgLoopMoved.evidence 1 (at_pc 11)) 14 5 = true := by rfl
theorem clear_loop_moved : (rows OgLoopMoved.evidence 1).all (outside OgLoopMoved.g OgLoopMoved.own OgLoopMoved.ph OgLoopMoved.evidence 1 (at_pc 11)) = true :=
  OgRows.advance clear_loop_moved_0 (
    OgRows.advance clear_loop_moved_7 (
    OgRows.advance clear_loop_moved_14 (by rfl)))

theorem loop_moved :
    only_at OgLoopMoved.g OgLoopMoved.own OgLoopMoved.ph OgLoopMoved.evidence 1 11 = true := by
  unfold only_at
  exact both clear_loop_moved (by rfl)

theorem clear_pair_reassign_0 : segment (rows OgPairReassignBad.evidence 0) (outside OgPairReassignBad.g OgPairReassignBad.own OgPairReassignBad.ph OgPairReassignBad.evidence 0 (at_pc 8)) 0 7 = true := by rfl
theorem clear_pair_reassign_7 : segment (rows OgPairReassignBad.evidence 0) (outside OgPairReassignBad.g OgPairReassignBad.own OgPairReassignBad.ph OgPairReassignBad.evidence 0 (at_pc 8)) 7 1 = true := by rfl
theorem clear_pair_reassign : (rows OgPairReassignBad.evidence 0).all (outside OgPairReassignBad.g OgPairReassignBad.own OgPairReassignBad.ph OgPairReassignBad.evidence 0 (at_pc 8)) = true :=
  OgRows.advance clear_pair_reassign_0 (
    OgRows.advance clear_pair_reassign_7 (by rfl))

theorem pair_reassign :
    only_at OgPairReassignBad.g OgPairReassignBad.own OgPairReassignBad.ph OgPairReassignBad.evidence 0 8 = true := by
  unfold only_at
  exact both clear_pair_reassign (by rfl)

theorem clear_pair_alias_0 : segment (rows OgPairAliasBad.evidence 0) (outside OgPairAliasBad.g OgPairAliasBad.own OgPairAliasBad.ph OgPairAliasBad.evidence 0 (at_pc 10)) 0 7 = true := by rfl
theorem clear_pair_alias_7 : segment (rows OgPairAliasBad.evidence 0) (outside OgPairAliasBad.g OgPairAliasBad.own OgPairAliasBad.ph OgPairAliasBad.evidence 0 (at_pc 10)) 7 3 = true := by rfl
theorem clear_pair_alias : (rows OgPairAliasBad.evidence 0).all (outside OgPairAliasBad.g OgPairAliasBad.own OgPairAliasBad.ph OgPairAliasBad.evidence 0 (at_pc 10)) = true :=
  OgRows.advance clear_pair_alias_0 (
    OgRows.advance clear_pair_alias_7 (by rfl))

theorem pair_alias :
    only_at OgPairAliasBad.g OgPairAliasBad.own OgPairAliasBad.ph OgPairAliasBad.evidence 0 10 = true := by
  unfold only_at
  exact both clear_pair_alias (by rfl)

theorem clear_pair_fields_0 : segment (rows OgPairFieldsBad.evidence 0) (outside OgPairFieldsBad.g OgPairFieldsBad.own OgPairFieldsBad.ph OgPairFieldsBad.evidence 0 (at_pc 8)) 0 7 = true := by rfl
theorem clear_pair_fields_7 : segment (rows OgPairFieldsBad.evidence 0) (outside OgPairFieldsBad.g OgPairFieldsBad.own OgPairFieldsBad.ph OgPairFieldsBad.evidence 0 (at_pc 8)) 7 1 = true := by rfl
theorem clear_pair_fields : (rows OgPairFieldsBad.evidence 0).all (outside OgPairFieldsBad.g OgPairFieldsBad.own OgPairFieldsBad.ph OgPairFieldsBad.evidence 0 (at_pc 8)) = true :=
  OgRows.advance clear_pair_fields_0 (
    OgRows.advance clear_pair_fields_7 (by rfl))

theorem pair_fields :
    only_at OgPairFieldsBad.g OgPairFieldsBad.own OgPairFieldsBad.ph OgPairFieldsBad.evidence 0 8 = true := by
  unfold only_at
  exact both clear_pair_fields (by rfl)

theorem clear_pair_branch_gap_0 : segment (rows OgPairBranchGapBad.evidence 0) (outside OgPairBranchGapBad.g OgPairBranchGapBad.own OgPairBranchGapBad.ph OgPairBranchGapBad.evidence 0 (at_pc 7)) 0 7 = true := by rfl
theorem clear_pair_branch_gap : (rows OgPairBranchGapBad.evidence 0).all (outside OgPairBranchGapBad.g OgPairBranchGapBad.own OgPairBranchGapBad.ph OgPairBranchGapBad.evidence 0 (at_pc 7)) = true :=
  OgRows.advance clear_pair_branch_gap_0 (by rfl)

theorem pair_branch_gap :
    only_at OgPairBranchGapBad.g OgPairBranchGapBad.own OgPairBranchGapBad.ph OgPairBranchGapBad.evidence 0 7 = true := by
  unfold only_at
  exact both clear_pair_branch_gap (by rfl)

theorem clear_pair_join_0 : segment (rows OgPairJoinBad.evidence 0) (outside OgPairJoinBad.g OgPairJoinBad.own OgPairJoinBad.ph OgPairJoinBad.evidence 0 (at_pc 15)) 0 7 = true := by rfl
theorem clear_pair_join_7 : segment (rows OgPairJoinBad.evidence 0) (outside OgPairJoinBad.g OgPairJoinBad.own OgPairJoinBad.ph OgPairJoinBad.evidence 0 (at_pc 15)) 7 7 = true := by rfl
theorem clear_pair_join_14 : segment (rows OgPairJoinBad.evidence 0) (outside OgPairJoinBad.g OgPairJoinBad.own OgPairJoinBad.ph OgPairJoinBad.evidence 0 (at_pc 15)) 14 6 = true := by rfl
theorem clear_pair_join : (rows OgPairJoinBad.evidence 0).all (outside OgPairJoinBad.g OgPairJoinBad.own OgPairJoinBad.ph OgPairJoinBad.evidence 0 (at_pc 15)) = true :=
  OgRows.advance clear_pair_join_0 (
    OgRows.advance clear_pair_join_7 (
    OgRows.advance clear_pair_join_14 (by rfl)))

theorem pair_join :
    only_at OgPairJoinBad.g OgPairJoinBad.own OgPairJoinBad.ph OgPairJoinBad.evidence 0 15 = true := by
  unfold only_at
  exact both clear_pair_join (by rfl)

theorem clear_pair_back_edge_0 : segment (rows OgPairBackEdgeBad.evidence 0) (outside OgPairBackEdgeBad.g OgPairBackEdgeBad.own OgPairBackEdgeBad.ph OgPairBackEdgeBad.evidence 0 (at_pc 15)) 0 7 = true := by rfl
theorem clear_pair_back_edge_7 : segment (rows OgPairBackEdgeBad.evidence 0) (outside OgPairBackEdgeBad.g OgPairBackEdgeBad.own OgPairBackEdgeBad.ph OgPairBackEdgeBad.evidence 0 (at_pc 15)) 7 7 = true := by rfl
theorem clear_pair_back_edge_14 : segment (rows OgPairBackEdgeBad.evidence 0) (outside OgPairBackEdgeBad.g OgPairBackEdgeBad.own OgPairBackEdgeBad.ph OgPairBackEdgeBad.evidence 0 (at_pc 15)) 14 5 = true := by rfl
theorem clear_pair_back_edge : (rows OgPairBackEdgeBad.evidence 0).all (outside OgPairBackEdgeBad.g OgPairBackEdgeBad.own OgPairBackEdgeBad.ph OgPairBackEdgeBad.evidence 0 (at_pc 15)) = true :=
  OgRows.advance clear_pair_back_edge_0 (
    OgRows.advance clear_pair_back_edge_7 (
    OgRows.advance clear_pair_back_edge_14 (by rfl)))

theorem pair_back_edge :
    only_at OgPairBackEdgeBad.g OgPairBackEdgeBad.own OgPairBackEdgeBad.ph OgPairBackEdgeBad.evidence 0 15 = true := by
  unfold only_at
  exact both clear_pair_back_edge (by rfl)

theorem clear_pair_argument_0 : segment (rows OgPairArgumentBad.evidence 2) (outside OgPairArgumentBad.g OgPairArgumentBad.own OgPairArgumentBad.ph OgPairArgumentBad.evidence 2 (at_pc 16)) 0 7 = true := by rfl
theorem clear_pair_argument : (rows OgPairArgumentBad.evidence 2).all (outside OgPairArgumentBad.g OgPairArgumentBad.own OgPairArgumentBad.ph OgPairArgumentBad.evidence 2 (at_pc 16)) = true :=
  OgRows.advance clear_pair_argument_0 (by rfl)

theorem pair_argument :
    only_at OgPairArgumentBad.g OgPairArgumentBad.own OgPairArgumentBad.ph OgPairArgumentBad.evidence 2 16 = true := by
  unfold only_at
  exact both clear_pair_argument (by rfl)

theorem clear_pair_argument_take_0 : segment (rows OgPairArgumentTakeBad.evidence 2) (outside OgPairArgumentTakeBad.g OgPairArgumentTakeBad.own OgPairArgumentTakeBad.ph OgPairArgumentTakeBad.evidence 2 (at_pc 17)) 0 7 = true := by rfl
theorem clear_pair_argument_take : (rows OgPairArgumentTakeBad.evidence 2).all (outside OgPairArgumentTakeBad.g OgPairArgumentTakeBad.own OgPairArgumentTakeBad.ph OgPairArgumentTakeBad.evidence 2 (at_pc 17)) = true :=
  OgRows.advance clear_pair_argument_take_0 (by rfl)

theorem pair_argument_take :
    only_at OgPairArgumentTakeBad.g OgPairArgumentTakeBad.own OgPairArgumentTakeBad.ph OgPairArgumentTakeBad.evidence 2 17 = true := by
  unfold only_at
  exact both clear_pair_argument_take (by rfl)

theorem clear_enum_view_0 : segment (rows OgEnumView.evidence 0) (outside OgEnumView.g OgEnumView.own OgEnumView.ph OgEnumView.evidence 0 (at_pc 8)) 0 7 = true := by rfl
theorem clear_enum_view_7 : segment (rows OgEnumView.evidence 0) (outside OgEnumView.g OgEnumView.own OgEnumView.ph OgEnumView.evidence 0 (at_pc 8)) 7 6 = true := by rfl
theorem clear_enum_view : (rows OgEnumView.evidence 0).all (outside OgEnumView.g OgEnumView.own OgEnumView.ph OgEnumView.evidence 0 (at_pc 8)) = true :=
  OgRows.advance clear_enum_view_0 (
    OgRows.advance clear_enum_view_7 (by rfl))

theorem enum_view :
    only_at OgEnumView.g OgEnumView.own OgEnumView.ph OgEnumView.evidence 0 8 = true := by
  unfold only_at
  exact both clear_enum_view (by rfl)

theorem clear_pair_copy_payload_0 : segment (rows OgPairCopyPayloadBad.evidence 0) (outside OgPairCopyPayloadBad.g OgPairCopyPayloadBad.own OgPairCopyPayloadBad.ph OgPairCopyPayloadBad.evidence 0 (at_pc 8)) 0 7 = true := by rfl
theorem clear_pair_copy_payload_7 : segment (rows OgPairCopyPayloadBad.evidence 0) (outside OgPairCopyPayloadBad.g OgPairCopyPayloadBad.own OgPairCopyPayloadBad.ph OgPairCopyPayloadBad.evidence 0 (at_pc 8)) 7 4 = true := by rfl
theorem clear_pair_copy_payload : (rows OgPairCopyPayloadBad.evidence 0).all (outside OgPairCopyPayloadBad.g OgPairCopyPayloadBad.own OgPairCopyPayloadBad.ph OgPairCopyPayloadBad.evidence 0 (at_pc 8)) = true :=
  OgRows.advance clear_pair_copy_payload_0 (
    OgRows.advance clear_pair_copy_payload_7 (by rfl))

theorem pair_copy_payload :
    only_at OgPairCopyPayloadBad.g OgPairCopyPayloadBad.own OgPairCopyPayloadBad.ph OgPairCopyPayloadBad.evidence 0 8 = true := by
  unfold only_at
  exact both clear_pair_copy_payload (by rfl)

theorem clear_pair_match_arm_0 : segment (rows OgPairMatchArmBad.evidence 0) (outside OgPairMatchArmBad.g OgPairMatchArmBad.own OgPairMatchArmBad.ph OgPairMatchArmBad.evidence 0 (at_pc 10)) 0 7 = true := by rfl
theorem clear_pair_match_arm_7 : segment (rows OgPairMatchArmBad.evidence 0) (outside OgPairMatchArmBad.g OgPairMatchArmBad.own OgPairMatchArmBad.ph OgPairMatchArmBad.evidence 0 (at_pc 10)) 7 7 = true := by rfl
theorem clear_pair_match_arm_14 : segment (rows OgPairMatchArmBad.evidence 0) (outside OgPairMatchArmBad.g OgPairMatchArmBad.own OgPairMatchArmBad.ph OgPairMatchArmBad.evidence 0 (at_pc 10)) 14 3 = true := by rfl
theorem clear_pair_match_arm : (rows OgPairMatchArmBad.evidence 0).all (outside OgPairMatchArmBad.g OgPairMatchArmBad.own OgPairMatchArmBad.ph OgPairMatchArmBad.evidence 0 (at_pc 10)) = true :=
  OgRows.advance clear_pair_match_arm_0 (
    OgRows.advance clear_pair_match_arm_7 (
    OgRows.advance clear_pair_match_arm_14 (by rfl)))

theorem pair_match_arm :
    only_at OgPairMatchArmBad.g OgPairMatchArmBad.own OgPairMatchArmBad.ph OgPairMatchArmBad.evidence 0 10 = true := by
  unfold only_at
  exact both clear_pair_match_arm (by rfl)

theorem clear_pair_pattern_0 : segment (rows OgPairPatternBad.evidence 0) (outside OgPairPatternBad.g OgPairPatternBad.own OgPairPatternBad.ph OgPairPatternBad.evidence 0 (at_pc 10)) 0 7 = true := by rfl
theorem clear_pair_pattern_7 : segment (rows OgPairPatternBad.evidence 0) (outside OgPairPatternBad.g OgPairPatternBad.own OgPairPatternBad.ph OgPairPatternBad.evidence 0 (at_pc 10)) 7 7 = true := by rfl
theorem clear_pair_pattern_14 : segment (rows OgPairPatternBad.evidence 0) (outside OgPairPatternBad.g OgPairPatternBad.own OgPairPatternBad.ph OgPairPatternBad.evidence 0 (at_pc 10)) 14 1 = true := by rfl
theorem clear_pair_pattern : (rows OgPairPatternBad.evidence 0).all (outside OgPairPatternBad.g OgPairPatternBad.own OgPairPatternBad.ph OgPairPatternBad.evidence 0 (at_pc 10)) = true :=
  OgRows.advance clear_pair_pattern_0 (
    OgRows.advance clear_pair_pattern_7 (
    OgRows.advance clear_pair_pattern_14 (by rfl)))

theorem pair_pattern :
    only_at OgPairPatternBad.g OgPairPatternBad.own OgPairPatternBad.ph OgPairPatternBad.evidence 0 10 = true := by
  unfold only_at
  exact both clear_pair_pattern (by rfl)

theorem clear_pair_defer_order_0 : segment (rows OgPairDeferOrderBad.Emitted.evidence 0) (outside OgPairDeferOrderBad.Emitted.g OgPairDeferOrderBad.Emitted.own OgPairDeferOrderBad.Emitted.ph OgPairDeferOrderBad.Emitted.evidence 0 (at_pc 9)) 0 7 = true := by rfl
theorem clear_pair_defer_order_7 : segment (rows OgPairDeferOrderBad.Emitted.evidence 0) (outside OgPairDeferOrderBad.Emitted.g OgPairDeferOrderBad.Emitted.own OgPairDeferOrderBad.Emitted.ph OgPairDeferOrderBad.Emitted.evidence 0 (at_pc 9)) 7 2 = true := by rfl
theorem clear_pair_defer_order : (rows OgPairDeferOrderBad.Emitted.evidence 0).all (outside OgPairDeferOrderBad.Emitted.g OgPairDeferOrderBad.Emitted.own OgPairDeferOrderBad.Emitted.ph OgPairDeferOrderBad.Emitted.evidence 0 (at_pc 9)) = true :=
  OgRows.advance clear_pair_defer_order_0 (
    OgRows.advance clear_pair_defer_order_7 (by rfl))

theorem pair_defer_order :
    only_at OgPairDeferOrderBad.Emitted.g OgPairDeferOrderBad.Emitted.own OgPairDeferOrderBad.Emitted.ph OgPairDeferOrderBad.Emitted.evidence 0 9 = true := by
  unfold only_at
  exact both clear_pair_defer_order (by rfl)

theorem clear_closure_loop_0 : segment (rows OgClosureLoopBad.Emitted.evidence 0) (outside OgClosureLoopBad.Emitted.g OgClosureLoopBad.Emitted.own OgClosureLoopBad.Emitted.ph OgClosureLoopBad.Emitted.evidence 0 (at_pc 11)) 0 7 = true := by rfl
theorem clear_closure_loop_7 : segment (rows OgClosureLoopBad.Emitted.evidence 0) (outside OgClosureLoopBad.Emitted.g OgClosureLoopBad.Emitted.own OgClosureLoopBad.Emitted.ph OgClosureLoopBad.Emitted.evidence 0 (at_pc 11)) 7 7 = true := by rfl
theorem clear_closure_loop_14 : segment (rows OgClosureLoopBad.Emitted.evidence 0) (outside OgClosureLoopBad.Emitted.g OgClosureLoopBad.Emitted.own OgClosureLoopBad.Emitted.ph OgClosureLoopBad.Emitted.evidence 0 (at_pc 11)) 14 1 = true := by rfl
theorem clear_closure_loop : (rows OgClosureLoopBad.Emitted.evidence 0).all (outside OgClosureLoopBad.Emitted.g OgClosureLoopBad.Emitted.own OgClosureLoopBad.Emitted.ph OgClosureLoopBad.Emitted.evidence 0 (at_pc 11)) = true :=
  OgRows.advance clear_closure_loop_0 (
    OgRows.advance clear_closure_loop_7 (
    OgRows.advance clear_closure_loop_14 (by rfl)))

theorem closure_loop :
    only_at OgClosureLoopBad.Emitted.g OgClosureLoopBad.Emitted.own OgClosureLoopBad.Emitted.ph OgClosureLoopBad.Emitted.evidence 0 11 = true := by
  unfold only_at
  exact both clear_closure_loop (by rfl)

theorem clear_pair_closure_gap_0 : segment (rows OgPairClosureGapBad.evidence 0) (outside OgPairClosureGapBad.g OgPairClosureGapBad.own OgPairClosureGapBad.ph OgPairClosureGapBad.evidence 0 (at_pc 7)) 0 7 = true := by rfl
theorem clear_pair_closure_gap : (rows OgPairClosureGapBad.evidence 0).all (outside OgPairClosureGapBad.g OgPairClosureGapBad.own OgPairClosureGapBad.ph OgPairClosureGapBad.evidence 0 (at_pc 7)) = true :=
  OgRows.advance clear_pair_closure_gap_0 (by rfl)

theorem pair_closure_gap :
    only_at OgPairClosureGapBad.g OgPairClosureGapBad.own OgPairClosureGapBad.ph OgPairClosureGapBad.evidence 0 7 = true := by
  unfold only_at
  exact both clear_pair_closure_gap (by rfl)

theorem clear_pair_capture_0 : segment (rows OgPairCaptureBad.evidence 0) (outside OgPairCaptureBad.g OgPairCaptureBad.own OgPairCaptureBad.ph OgPairCaptureBad.evidence 0 (at_pc 5)) 0 5 = true := by rfl
theorem clear_pair_capture : (rows OgPairCaptureBad.evidence 0).all (outside OgPairCaptureBad.g OgPairCaptureBad.own OgPairCaptureBad.ph OgPairCaptureBad.evidence 0 (at_pc 5)) = true :=
  OgRows.advance clear_pair_capture_0 (by rfl)

theorem pair_capture :
    only_at OgPairCaptureBad.g OgPairCaptureBad.own OgPairCaptureBad.ph OgPairCaptureBad.evidence 0 5 = true := by
  unfold only_at
  exact both clear_pair_capture (by rfl)

theorem clear_pair_capture_view_0 : segment (rows OgPairCaptureViewBad.evidence 0) (outside OgPairCaptureViewBad.g OgPairCaptureViewBad.own OgPairCaptureViewBad.ph OgPairCaptureViewBad.evidence 0 (at_pc 7)) 0 7 = true := by rfl
theorem clear_pair_capture_view : (rows OgPairCaptureViewBad.evidence 0).all (outside OgPairCaptureViewBad.g OgPairCaptureViewBad.own OgPairCaptureViewBad.ph OgPairCaptureViewBad.evidence 0 (at_pc 7)) = true :=
  OgRows.advance clear_pair_capture_view_0 (by rfl)

theorem pair_capture_view :
    only_at OgPairCaptureViewBad.g OgPairCaptureViewBad.own OgPairCaptureViewBad.ph OgPairCaptureViewBad.evidence 0 7 = true := by
  unfold only_at
  exact both clear_pair_capture_view (by rfl)

theorem clear_pair_argument_closure_0 : segment (rows OgPairArgumentClosureBad.evidence 0) (outside OgPairArgumentClosureBad.g OgPairArgumentClosureBad.own OgPairArgumentClosureBad.ph OgPairArgumentClosureBad.evidence 0 (at_pc 5)) 0 5 = true := by rfl
theorem clear_pair_argument_closure : (rows OgPairArgumentClosureBad.evidence 0).all (outside OgPairArgumentClosureBad.g OgPairArgumentClosureBad.own OgPairArgumentClosureBad.ph OgPairArgumentClosureBad.evidence 0 (at_pc 5)) = true :=
  OgRows.advance clear_pair_argument_closure_0 (by rfl)

theorem pair_argument_closure :
    only_at OgPairArgumentClosureBad.g OgPairArgumentClosureBad.own OgPairArgumentClosureBad.ph OgPairArgumentClosureBad.evidence 0 5 = true := by
  unfold only_at
  exact both clear_pair_argument_closure (by rfl)

theorem clear_closure_field_0 : segment (rows OgClosureField.evidence 0) (outside OgClosureField.g OgClosureField.own OgClosureField.ph OgClosureField.evidence 0 (at_pc 6)) 0 6 = true := by rfl
theorem clear_closure_field : (rows OgClosureField.evidence 0).all (outside OgClosureField.g OgClosureField.own OgClosureField.ph OgClosureField.evidence 0 (at_pc 6)) = true :=
  OgRows.advance clear_closure_field_0 (by rfl)

theorem closure_field :
    only_at OgClosureField.g OgClosureField.own OgClosureField.ph OgClosureField.evidence 0 6 = true := by
  unfold only_at
  exact both clear_closure_field (by rfl)

end Core0.OgRejected

namespace Core0.OgRejected.Contracts

theorem moved_type :
    only_at OgMoved.g OgMoved.own OgMoved.ph OgMoved.evidence 1 9 = true := OgRejected.moved

theorem branch_moved_type :
    only_at OgBranchMoved.g OgBranchMoved.own OgBranchMoved.ph OgBranchMoved.evidence 1 12 = true := OgRejected.branch_moved

theorem loop_moved_type :
    only_at OgLoopMoved.g OgLoopMoved.own OgLoopMoved.ph OgLoopMoved.evidence 1 11 = true := OgRejected.loop_moved

theorem pair_reassign_type :
    only_at OgPairReassignBad.g OgPairReassignBad.own OgPairReassignBad.ph OgPairReassignBad.evidence 0 8 = true := OgRejected.pair_reassign

theorem pair_alias_type :
    only_at OgPairAliasBad.g OgPairAliasBad.own OgPairAliasBad.ph OgPairAliasBad.evidence 0 10 = true := OgRejected.pair_alias

theorem pair_fields_type :
    only_at OgPairFieldsBad.g OgPairFieldsBad.own OgPairFieldsBad.ph OgPairFieldsBad.evidence 0 8 = true := OgRejected.pair_fields

theorem pair_branch_gap_type :
    only_at OgPairBranchGapBad.g OgPairBranchGapBad.own OgPairBranchGapBad.ph OgPairBranchGapBad.evidence 0 7 = true := OgRejected.pair_branch_gap

theorem pair_join_type :
    only_at OgPairJoinBad.g OgPairJoinBad.own OgPairJoinBad.ph OgPairJoinBad.evidence 0 15 = true := OgRejected.pair_join

theorem pair_back_edge_type :
    only_at OgPairBackEdgeBad.g OgPairBackEdgeBad.own OgPairBackEdgeBad.ph OgPairBackEdgeBad.evidence 0 15 = true := OgRejected.pair_back_edge

theorem pair_argument_type :
    only_at OgPairArgumentBad.g OgPairArgumentBad.own OgPairArgumentBad.ph OgPairArgumentBad.evidence 2 16 = true := OgRejected.pair_argument

theorem pair_argument_take_type :
    only_at OgPairArgumentTakeBad.g OgPairArgumentTakeBad.own OgPairArgumentTakeBad.ph OgPairArgumentTakeBad.evidence 2 17 = true := OgRejected.pair_argument_take

theorem enum_view_type :
    only_at OgEnumView.g OgEnumView.own OgEnumView.ph OgEnumView.evidence 0 8 = true := OgRejected.enum_view

theorem pair_copy_payload_type :
    only_at OgPairCopyPayloadBad.g OgPairCopyPayloadBad.own OgPairCopyPayloadBad.ph OgPairCopyPayloadBad.evidence 0 8 = true := OgRejected.pair_copy_payload

theorem pair_match_arm_type :
    only_at OgPairMatchArmBad.g OgPairMatchArmBad.own OgPairMatchArmBad.ph OgPairMatchArmBad.evidence 0 10 = true := OgRejected.pair_match_arm

theorem pair_pattern_type :
    only_at OgPairPatternBad.g OgPairPatternBad.own OgPairPatternBad.ph OgPairPatternBad.evidence 0 10 = true := OgRejected.pair_pattern

theorem pair_defer_order_type :
    only_at OgPairDeferOrderBad.Emitted.g OgPairDeferOrderBad.Emitted.own OgPairDeferOrderBad.Emitted.ph OgPairDeferOrderBad.Emitted.evidence 0 9 = true := OgRejected.pair_defer_order

theorem closure_loop_type :
    only_at OgClosureLoopBad.Emitted.g OgClosureLoopBad.Emitted.own OgClosureLoopBad.Emitted.ph OgClosureLoopBad.Emitted.evidence 0 11 = true := OgRejected.closure_loop

theorem pair_closure_gap_type :
    only_at OgPairClosureGapBad.g OgPairClosureGapBad.own OgPairClosureGapBad.ph OgPairClosureGapBad.evidence 0 7 = true := OgRejected.pair_closure_gap

theorem pair_capture_type :
    only_at OgPairCaptureBad.g OgPairCaptureBad.own OgPairCaptureBad.ph OgPairCaptureBad.evidence 0 5 = true := OgRejected.pair_capture

theorem pair_capture_view_type :
    only_at OgPairCaptureViewBad.g OgPairCaptureViewBad.own OgPairCaptureViewBad.ph OgPairCaptureViewBad.evidence 0 7 = true := OgRejected.pair_capture_view

theorem pair_argument_closure_type :
    only_at OgPairArgumentClosureBad.g OgPairArgumentClosureBad.own OgPairArgumentClosureBad.ph OgPairArgumentClosureBad.evidence 0 5 = true := OgRejected.pair_argument_closure

theorem closure_field_type :
    only_at OgClosureField.g OgClosureField.own OgClosureField.ph OgClosureField.evidence 0 6 = true := OgRejected.closure_field

end Core0.OgRejected.Contracts

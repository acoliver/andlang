import Pilot.BackfillOgRejected
import Pilot.BackfillOgBindingLendCases
import Pilot.BackfillOgBranchPartBadCases
import Pilot.BackfillOgComputedIndexBadCases
import Pilot.BackfillOgCopyTakeCases
import Pilot.BackfillOgForeignCases
import Pilot.BackfillOgHeadLendCases
import Pilot.BackfillOgHoldParamsBadCases
import Pilot.BackfillOgMatchMoveCases
import Pilot.BackfillOgOrCopyCases
import Pilot.BackfillOgPrintHoldBadCases
import Pilot.BackfillOgTempIsCases

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgRejected
open OgRows

theorem clear_built_take_method_0 : segment (rows OgBuiltTakeMethodBad.evidence 1) (outside OgBuiltTakeMethodBad.g OgBuiltTakeMethodBad.own OgBuiltTakeMethodBad.ph OgBuiltTakeMethodBad.evidence 1 (at_pc 16)) 0 7 = true := by rfl
theorem clear_built_take_method_7 : segment (rows OgBuiltTakeMethodBad.evidence 1) (outside OgBuiltTakeMethodBad.g OgBuiltTakeMethodBad.own OgBuiltTakeMethodBad.ph OgBuiltTakeMethodBad.evidence 1 (at_pc 16)) 7 6 = true := by rfl
theorem clear_built_take_method : (rows OgBuiltTakeMethodBad.evidence 1).all (outside OgBuiltTakeMethodBad.g OgBuiltTakeMethodBad.own OgBuiltTakeMethodBad.ph OgBuiltTakeMethodBad.evidence 1 (at_pc 16)) = true :=
  OgRows.advance clear_built_take_method_0 (
    OgRows.advance clear_built_take_method_7 (by rfl))

theorem built_take_method :
    only_at OgBuiltTakeMethodBad.g OgBuiltTakeMethodBad.own OgBuiltTakeMethodBad.ph OgBuiltTakeMethodBad.evidence 1 16 = true := by
  unfold only_at
  exact both clear_built_take_method (by rfl)

theorem clear_built_take_moved_0 : segment (rows OgBuiltTakeMoved.evidence 0) (outside OgBuiltTakeMoved.g OgBuiltTakeMoved.own OgBuiltTakeMoved.ph OgBuiltTakeMoved.evidence 0 (at_pc 11)) 0 7 = true := by rfl
theorem clear_built_take_moved_7 : segment (rows OgBuiltTakeMoved.evidence 0) (outside OgBuiltTakeMoved.g OgBuiltTakeMoved.own OgBuiltTakeMoved.ph OgBuiltTakeMoved.evidence 0 (at_pc 11)) 7 4 = true := by rfl
theorem clear_built_take_moved : (rows OgBuiltTakeMoved.evidence 0).all (outside OgBuiltTakeMoved.g OgBuiltTakeMoved.own OgBuiltTakeMoved.ph OgBuiltTakeMoved.evidence 0 (at_pc 11)) = true :=
  OgRows.advance clear_built_take_moved_0 (
    OgRows.advance clear_built_take_moved_7 (by rfl))

theorem built_take_moved :
    only_at OgBuiltTakeMoved.g OgBuiltTakeMoved.own OgBuiltTakeMoved.ph OgBuiltTakeMoved.evidence 0 11 = true := by
  unfold only_at
  exact both clear_built_take_moved (by rfl)

theorem clear_format_value_0 : segment (rows OgFormatValueBad.evidence 0) (outside OgFormatValueBad.g OgFormatValueBad.own OgFormatValueBad.ph OgFormatValueBad.evidence 0 (at_pc 7)) 0 7 = true := by rfl
theorem clear_format_value : (rows OgFormatValueBad.evidence 0).all (outside OgFormatValueBad.g OgFormatValueBad.own OgFormatValueBad.ph OgFormatValueBad.evidence 0 (at_pc 7)) = true :=
  OgRows.advance clear_format_value_0 (by rfl)

theorem format_value :
    only_at OgFormatValueBad.g OgFormatValueBad.own OgFormatValueBad.ph OgFormatValueBad.evidence 0 7 = true := by
  unfold only_at
  exact both clear_format_value (by rfl)

theorem clear_format_call_0 : segment (rows OgFormatCallBad.evidence 1) (outside OgFormatCallBad.g OgFormatCallBad.own OgFormatCallBad.ph OgFormatCallBad.evidence 1 (at_pc 12)) 0 7 = true := by rfl
theorem clear_format_call_7 : segment (rows OgFormatCallBad.evidence 1) (outside OgFormatCallBad.g OgFormatCallBad.own OgFormatCallBad.ph OgFormatCallBad.evidence 1 (at_pc 12)) 7 2 = true := by rfl
theorem clear_format_call : (rows OgFormatCallBad.evidence 1).all (outside OgFormatCallBad.g OgFormatCallBad.own OgFormatCallBad.ph OgFormatCallBad.evidence 1 (at_pc 12)) = true :=
  OgRows.advance clear_format_call_0 (
    OgRows.advance clear_format_call_7 (by rfl))

theorem format_call :
    only_at OgFormatCallBad.g OgFormatCallBad.own OgFormatCallBad.ph OgFormatCallBad.evidence 1 12 = true := by
  unfold only_at
  exact both clear_format_call (by rfl)

theorem clear_binding_store_0 : segment (rows OgBindingStoreBad.evidence 1) (outside OgBindingStoreBad.g OgBindingStoreBad.own OgBindingStoreBad.ph OgBindingStoreBad.evidence 1 (at_pc 12)) 0 7 = true := by rfl
theorem clear_binding_store_7 : segment (rows OgBindingStoreBad.evidence 1) (outside OgBindingStoreBad.g OgBindingStoreBad.own OgBindingStoreBad.ph OgBindingStoreBad.evidence 1 (at_pc 12)) 7 6 = true := by rfl
theorem clear_binding_store : (rows OgBindingStoreBad.evidence 1).all (outside OgBindingStoreBad.g OgBindingStoreBad.own OgBindingStoreBad.ph OgBindingStoreBad.evidence 1 (at_pc 12)) = true :=
  OgRows.advance clear_binding_store_0 (
    OgRows.advance clear_binding_store_7 (by rfl))

theorem binding_store :
    only_at OgBindingStoreBad.g OgBindingStoreBad.own OgBindingStoreBad.ph OgBindingStoreBad.evidence 1 12 = true := by
  unfold only_at
  exact both clear_binding_store (by rfl)

theorem clear_binding_lend_0 : segment (rows OgBindingLendBad.evidence 2) (outside OgBindingLendBad.g OgBindingLendBad.own OgBindingLendBad.ph OgBindingLendBad.evidence 2 (at_pc 17)) 0 7 = true := by rfl
theorem clear_binding_lend_7 : segment (rows OgBindingLendBad.evidence 2) (outside OgBindingLendBad.g OgBindingLendBad.own OgBindingLendBad.ph OgBindingLendBad.evidence 2 (at_pc 17)) 7 6 = true := by rfl
theorem clear_binding_lend : (rows OgBindingLendBad.evidence 2).all (outside OgBindingLendBad.g OgBindingLendBad.own OgBindingLendBad.ph OgBindingLendBad.evidence 2 (at_pc 17)) = true :=
  OgRows.advance clear_binding_lend_0 (
    OgRows.advance clear_binding_lend_7 (by rfl))

theorem binding_lend :
    only_at OgBindingLendBad.g OgBindingLendBad.own OgBindingLendBad.ph OgBindingLendBad.evidence 2 17 = true := by
  unfold only_at
  exact both clear_binding_lend (by rfl)

theorem clear_binding_loop_0 : segment (rows OgBindingLoopBad.evidence 0) (outside OgBindingLoopBad.g OgBindingLoopBad.own OgBindingLoopBad.ph OgBindingLoopBad.evidence 0 (at_pc 12)) 0 7 = true := by rfl
theorem clear_binding_loop_7 : segment (rows OgBindingLoopBad.evidence 0) (outside OgBindingLoopBad.g OgBindingLoopBad.own OgBindingLoopBad.ph OgBindingLoopBad.evidence 0 (at_pc 12)) 7 7 = true := by rfl
theorem clear_binding_loop_14 : segment (rows OgBindingLoopBad.evidence 0) (outside OgBindingLoopBad.g OgBindingLoopBad.own OgBindingLoopBad.ph OgBindingLoopBad.evidence 0 (at_pc 12)) 14 3 = true := by rfl
theorem clear_binding_loop : (rows OgBindingLoopBad.evidence 0).all (outside OgBindingLoopBad.g OgBindingLoopBad.own OgBindingLoopBad.ph OgBindingLoopBad.evidence 0 (at_pc 12)) = true :=
  OgRows.advance clear_binding_loop_0 (
    OgRows.advance clear_binding_loop_7 (
    OgRows.advance clear_binding_loop_14 (by rfl)))

theorem binding_loop :
    only_at OgBindingLoopBad.g OgBindingLoopBad.own OgBindingLoopBad.ph OgBindingLoopBad.evidence 0 12 = true := by
  unfold only_at
  exact both clear_binding_loop (by rfl)

theorem clear_copy_take_0 : segment (rows OgCopyTakeBad.evidence 1) (outside OgCopyTakeBad.g OgCopyTakeBad.own OgCopyTakeBad.ph OgCopyTakeBad.evidence 1 (at_pc 12)) 0 7 = true := by rfl
theorem clear_copy_take_7 : segment (rows OgCopyTakeBad.evidence 1) (outside OgCopyTakeBad.g OgCopyTakeBad.own OgCopyTakeBad.ph OgCopyTakeBad.evidence 1 (at_pc 12)) 7 1 = true := by rfl
theorem clear_copy_take : (rows OgCopyTakeBad.evidence 1).all (outside OgCopyTakeBad.g OgCopyTakeBad.own OgCopyTakeBad.ph OgCopyTakeBad.evidence 1 (at_pc 12)) = true :=
  OgRows.advance clear_copy_take_0 (
    OgRows.advance clear_copy_take_7 (by rfl))

theorem copy_take :
    only_at OgCopyTakeBad.g OgCopyTakeBad.own OgCopyTakeBad.ph OgCopyTakeBad.evidence 1 12 = true := by
  unfold only_at
  exact both clear_copy_take (by rfl)

theorem clear_copy_unit_0 : segment (rows OgCopyUnitBad.evidence 1) (outside OgCopyUnitBad.g OgCopyUnitBad.own OgCopyUnitBad.ph OgCopyUnitBad.evidence 1 (at_pc 10)) 0 7 = true := by rfl
theorem clear_copy_unit_7 : segment (rows OgCopyUnitBad.evidence 1) (outside OgCopyUnitBad.g OgCopyUnitBad.own OgCopyUnitBad.ph OgCopyUnitBad.evidence 1 (at_pc 10)) 7 1 = true := by rfl
theorem clear_copy_unit : (rows OgCopyUnitBad.evidence 1).all (outside OgCopyUnitBad.g OgCopyUnitBad.own OgCopyUnitBad.ph OgCopyUnitBad.evidence 1 (at_pc 10)) = true :=
  OgRows.advance clear_copy_unit_0 (
    OgRows.advance clear_copy_unit_7 (by rfl))

theorem copy_unit :
    only_at OgCopyUnitBad.g OgCopyUnitBad.own OgCopyUnitBad.ph OgCopyUnitBad.evidence 1 10 = true := by
  unfold only_at
  exact both clear_copy_unit (by rfl)

theorem clear_binding_value_0 : segment (rows OgBindingValueBad.evidence 1) (outside OgBindingValueBad.g OgBindingValueBad.own OgBindingValueBad.ph OgBindingValueBad.evidence 1 (at_pc 12)) 0 7 = true := by rfl
theorem clear_binding_value_7 : segment (rows OgBindingValueBad.evidence 1) (outside OgBindingValueBad.g OgBindingValueBad.own OgBindingValueBad.ph OgBindingValueBad.evidence 1 (at_pc 12)) 7 7 = true := by rfl
theorem clear_binding_value_14 : segment (rows OgBindingValueBad.evidence 1) (outside OgBindingValueBad.g OgBindingValueBad.own OgBindingValueBad.ph OgBindingValueBad.evidence 1 (at_pc 12)) 14 2 = true := by rfl
theorem clear_binding_value : (rows OgBindingValueBad.evidence 1).all (outside OgBindingValueBad.g OgBindingValueBad.own OgBindingValueBad.ph OgBindingValueBad.evidence 1 (at_pc 12)) = true :=
  OgRows.advance clear_binding_value_0 (
    OgRows.advance clear_binding_value_7 (
    OgRows.advance clear_binding_value_14 (by rfl)))

theorem binding_value :
    only_at OgBindingValueBad.g OgBindingValueBad.own OgBindingValueBad.ph OgBindingValueBad.evidence 1 12 = true := by
  unfold only_at
  exact both clear_binding_value (by rfl)

theorem clear_destructure_0 : segment (rows OgDestructureBad.evidence 0) (outside OgDestructureBad.g OgDestructureBad.own OgDestructureBad.ph OgDestructureBad.evidence 0 (at_pc 9)) 0 7 = true := by rfl
theorem clear_destructure_7 : segment (rows OgDestructureBad.evidence 0) (outside OgDestructureBad.g OgDestructureBad.own OgDestructureBad.ph OgDestructureBad.evidence 0 (at_pc 9)) 7 2 = true := by rfl
theorem clear_destructure : (rows OgDestructureBad.evidence 0).all (outside OgDestructureBad.g OgDestructureBad.own OgDestructureBad.ph OgDestructureBad.evidence 0 (at_pc 9)) = true :=
  OgRows.advance clear_destructure_0 (
    OgRows.advance clear_destructure_7 (by rfl))

theorem destructure :
    only_at OgDestructureBad.g OgDestructureBad.own OgDestructureBad.ph OgDestructureBad.evidence 0 9 = true := by
  unfold only_at
  exact both clear_destructure (by rfl)

theorem clear_question_0 : segment (rows OgQuestionBad.evidence 0) (outside OgQuestionBad.g OgQuestionBad.own OgQuestionBad.ph OgQuestionBad.evidence 0 (at_pc 7)) 0 7 = true := by rfl
theorem clear_question : (rows OgQuestionBad.evidence 0).all (outside OgQuestionBad.g OgQuestionBad.own OgQuestionBad.ph OgQuestionBad.evidence 0 (at_pc 7)) = true :=
  OgRows.advance clear_question_0 (by rfl)

theorem question :
    only_at OgQuestionBad.g OgQuestionBad.own OgQuestionBad.ph OgQuestionBad.evidence 0 7 = true := by
  unfold only_at
  exact both clear_question (by rfl)

theorem clear_match_view_0 : segment (rows OgMatchViewBad.evidence 0) (outside OgMatchViewBad.g OgMatchViewBad.own OgMatchViewBad.ph OgMatchViewBad.evidence 0 (at_pc 14)) 0 7 = true := by rfl
theorem clear_match_view_7 : segment (rows OgMatchViewBad.evidence 0) (outside OgMatchViewBad.g OgMatchViewBad.own OgMatchViewBad.ph OgMatchViewBad.evidence 0 (at_pc 14)) 7 7 = true := by rfl
theorem clear_match_view_14 : segment (rows OgMatchViewBad.evidence 0) (outside OgMatchViewBad.g OgMatchViewBad.own OgMatchViewBad.ph OgMatchViewBad.evidence 0 (at_pc 14)) 14 7 = true := by rfl
theorem clear_match_view : (rows OgMatchViewBad.evidence 0).all (outside OgMatchViewBad.g OgMatchViewBad.own OgMatchViewBad.ph OgMatchViewBad.evidence 0 (at_pc 14)) = true :=
  OgRows.advance clear_match_view_0 (
    OgRows.advance clear_match_view_7 (
    OgRows.advance clear_match_view_14 (by rfl)))

theorem match_view :
    only_at OgMatchViewBad.g OgMatchViewBad.own OgMatchViewBad.ph OgMatchViewBad.evidence 0 14 = true := by
  unfold only_at
  exact both clear_match_view (by rfl)

theorem clear_question_twice_0 : segment (rows OgQuestionTwiceBad.evidence 1) (outside OgQuestionTwiceBad.g OgQuestionTwiceBad.own OgQuestionTwiceBad.ph OgQuestionTwiceBad.evidence 1 (at_pc 50)) 0 7 = true := by rfl
theorem clear_question_twice_7 : segment (rows OgQuestionTwiceBad.evidence 1) (outside OgQuestionTwiceBad.g OgQuestionTwiceBad.own OgQuestionTwiceBad.ph OgQuestionTwiceBad.evidence 1 (at_pc 50)) 7 7 = true := by rfl
theorem clear_question_twice_14 : segment (rows OgQuestionTwiceBad.evidence 1) (outside OgQuestionTwiceBad.g OgQuestionTwiceBad.own OgQuestionTwiceBad.ph OgQuestionTwiceBad.evidence 1 (at_pc 50)) 14 7 = true := by rfl
theorem clear_question_twice_21 : segment (rows OgQuestionTwiceBad.evidence 1) (outside OgQuestionTwiceBad.g OgQuestionTwiceBad.own OgQuestionTwiceBad.ph OgQuestionTwiceBad.evidence 1 (at_pc 50)) 21 7 = true := by rfl
theorem clear_question_twice_28 : segment (rows OgQuestionTwiceBad.evidence 1) (outside OgQuestionTwiceBad.g OgQuestionTwiceBad.own OgQuestionTwiceBad.ph OgQuestionTwiceBad.evidence 1 (at_pc 50)) 28 7 = true := by rfl
theorem clear_question_twice_35 : segment (rows OgQuestionTwiceBad.evidence 1) (outside OgQuestionTwiceBad.g OgQuestionTwiceBad.own OgQuestionTwiceBad.ph OgQuestionTwiceBad.evidence 1 (at_pc 50)) 35 3 = true := by rfl
theorem clear_question_twice : (rows OgQuestionTwiceBad.evidence 1).all (outside OgQuestionTwiceBad.g OgQuestionTwiceBad.own OgQuestionTwiceBad.ph OgQuestionTwiceBad.evidence 1 (at_pc 50)) = true :=
  OgRows.advance clear_question_twice_0 (
    OgRows.advance clear_question_twice_7 (
    OgRows.advance clear_question_twice_14 (
    OgRows.advance clear_question_twice_21 (
    OgRows.advance clear_question_twice_28 (
    OgRows.advance clear_question_twice_35 (by rfl))))))

theorem question_twice :
    only_at OgQuestionTwiceBad.g OgQuestionTwiceBad.own OgQuestionTwiceBad.ph OgQuestionTwiceBad.evidence 1 50 = true := by
  unfold only_at
  exact both clear_question_twice (by rfl)

theorem clear_frozen_push_0 : segment (rows OgFrozenPushBad.evidence 0) (outside OgFrozenPushBad.g OgFrozenPushBad.own OgFrozenPushBad.ph OgFrozenPushBad.evidence 0 (at_pc 15)) 0 7 = true := by rfl
theorem clear_frozen_push_7 : segment (rows OgFrozenPushBad.evidence 0) (outside OgFrozenPushBad.g OgFrozenPushBad.own OgFrozenPushBad.ph OgFrozenPushBad.evidence 0 (at_pc 15)) 7 7 = true := by rfl
theorem clear_frozen_push_14 : segment (rows OgFrozenPushBad.evidence 0) (outside OgFrozenPushBad.g OgFrozenPushBad.own OgFrozenPushBad.ph OgFrozenPushBad.evidence 0 (at_pc 15)) 14 5 = true := by rfl
theorem clear_frozen_push : (rows OgFrozenPushBad.evidence 0).all (outside OgFrozenPushBad.g OgFrozenPushBad.own OgFrozenPushBad.ph OgFrozenPushBad.evidence 0 (at_pc 15)) = true :=
  OgRows.advance clear_frozen_push_0 (
    OgRows.advance clear_frozen_push_7 (
    OgRows.advance clear_frozen_push_14 (by rfl)))

theorem frozen_push :
    only_at OgFrozenPushBad.g OgFrozenPushBad.own OgFrozenPushBad.ph OgFrozenPushBad.evidence 0 15 = true := by
  unfold only_at
  exact both clear_frozen_push (by rfl)

theorem clear_hold_params_0 : segment (rows OgHoldParamsBad.evidence 2) (outside OgHoldParamsBad.g OgHoldParamsBad.own OgHoldParamsBad.ph OgHoldParamsBad.evidence 2 (at_pc 13)) 0 6 = true := by rfl
theorem clear_hold_params : (rows OgHoldParamsBad.evidence 2).all (outside OgHoldParamsBad.g OgHoldParamsBad.own OgHoldParamsBad.ph OgHoldParamsBad.evidence 2 (at_pc 13)) = true :=
  OgRows.advance clear_hold_params_0 (by rfl)

theorem hold_params :
    only_at OgHoldParamsBad.g OgHoldParamsBad.own OgHoldParamsBad.ph OgHoldParamsBad.evidence 2 13 = true := by
  unfold only_at
  exact both clear_hold_params (by rfl)

theorem clear_held_via_0 : segment (rows OgHeldViaBad.evidence 2) (outside OgHeldViaBad.g OgHeldViaBad.own OgHeldViaBad.ph OgHeldViaBad.evidence 2 (at_pc 13)) 0 4 = true := by rfl
theorem clear_held_via : (rows OgHeldViaBad.evidence 2).all (outside OgHeldViaBad.g OgHeldViaBad.own OgHeldViaBad.ph OgHeldViaBad.evidence 2 (at_pc 13)) = true :=
  OgRows.advance clear_held_via_0 (by rfl)

theorem held_via :
    only_at OgHeldViaBad.g OgHeldViaBad.own OgHeldViaBad.ph OgHeldViaBad.evidence 2 13 = true := by
  unfold only_at
  exact both clear_held_via (by rfl)

theorem clear_continue_view_0 : segment (rows OgContinueBad.evidence 0) (outside OgContinueBad.g OgContinueBad.own OgContinueBad.ph OgContinueBad.evidence 0 (at_pc 15)) 0 7 = true := by rfl
theorem clear_continue_view_7 : segment (rows OgContinueBad.evidence 0) (outside OgContinueBad.g OgContinueBad.own OgContinueBad.ph OgContinueBad.evidence 0 (at_pc 15)) 7 7 = true := by rfl
theorem clear_continue_view_14 : segment (rows OgContinueBad.evidence 0) (outside OgContinueBad.g OgContinueBad.own OgContinueBad.ph OgContinueBad.evidence 0 (at_pc 15)) 14 7 = true := by rfl
theorem clear_continue_view_21 : segment (rows OgContinueBad.evidence 0) (outside OgContinueBad.g OgContinueBad.own OgContinueBad.ph OgContinueBad.evidence 0 (at_pc 15)) 21 7 = true := by rfl
theorem clear_continue_view_28 : segment (rows OgContinueBad.evidence 0) (outside OgContinueBad.g OgContinueBad.own OgContinueBad.ph OgContinueBad.evidence 0 (at_pc 15)) 28 7 = true := by rfl
theorem clear_continue_view_35 : segment (rows OgContinueBad.evidence 0) (outside OgContinueBad.g OgContinueBad.own OgContinueBad.ph OgContinueBad.evidence 0 (at_pc 15)) 35 5 = true := by rfl
theorem clear_continue_view : (rows OgContinueBad.evidence 0).all (outside OgContinueBad.g OgContinueBad.own OgContinueBad.ph OgContinueBad.evidence 0 (at_pc 15)) = true :=
  OgRows.advance clear_continue_view_0 (
    OgRows.advance clear_continue_view_7 (
    OgRows.advance clear_continue_view_14 (
    OgRows.advance clear_continue_view_21 (
    OgRows.advance clear_continue_view_28 (
    OgRows.advance clear_continue_view_35 (by rfl))))))

theorem continue_view :
    only_at OgContinueBad.g OgContinueBad.own OgContinueBad.ph OgContinueBad.evidence 0 15 = true := by
  unfold only_at
  exact both clear_continue_view (by rfl)

theorem clear_or_pattern_0 : segment (rows OgOrPatternBad.evidence 1) (outside OgOrPatternBad.g OgOrPatternBad.own OgOrPatternBad.ph OgOrPatternBad.evidence 1 (at_pc 23)) 0 7 = true := by rfl
theorem clear_or_pattern_7 : segment (rows OgOrPatternBad.evidence 1) (outside OgOrPatternBad.g OgOrPatternBad.own OgOrPatternBad.ph OgOrPatternBad.evidence 1 (at_pc 23)) 7 7 = true := by rfl
theorem clear_or_pattern_14 : segment (rows OgOrPatternBad.evidence 1) (outside OgOrPatternBad.g OgOrPatternBad.own OgOrPatternBad.ph OgOrPatternBad.evidence 1 (at_pc 23)) 14 7 = true := by rfl
theorem clear_or_pattern_21 : segment (rows OgOrPatternBad.evidence 1) (outside OgOrPatternBad.g OgOrPatternBad.own OgOrPatternBad.ph OgOrPatternBad.evidence 1 (at_pc 23)) 21 7 = true := by rfl
theorem clear_or_pattern_28 : segment (rows OgOrPatternBad.evidence 1) (outside OgOrPatternBad.g OgOrPatternBad.own OgOrPatternBad.ph OgOrPatternBad.evidence 1 (at_pc 23)) 28 2 = true := by rfl
theorem clear_or_pattern : (rows OgOrPatternBad.evidence 1).all (outside OgOrPatternBad.g OgOrPatternBad.own OgOrPatternBad.ph OgOrPatternBad.evidence 1 (at_pc 23)) = true :=
  OgRows.advance clear_or_pattern_0 (
    OgRows.advance clear_or_pattern_7 (
    OgRows.advance clear_or_pattern_14 (
    OgRows.advance clear_or_pattern_21 (
    OgRows.advance clear_or_pattern_28 (by rfl)))))

theorem or_pattern :
    only_at OgOrPatternBad.g OgOrPatternBad.own OgOrPatternBad.ph OgOrPatternBad.evidence 1 23 = true := by
  unfold only_at
  exact both clear_or_pattern (by rfl)

theorem clear_text_compare_0 : segment (rows OgTextCompareBad.evidence 0) (outside OgTextCompareBad.g OgTextCompareBad.own OgTextCompareBad.ph OgTextCompareBad.evidence 0 (at_pc 7)) 0 7 = true := by rfl
theorem clear_text_compare : (rows OgTextCompareBad.evidence 0).all (outside OgTextCompareBad.g OgTextCompareBad.own OgTextCompareBad.ph OgTextCompareBad.evidence 0 (at_pc 7)) = true :=
  OgRows.advance clear_text_compare_0 (by rfl)

theorem text_compare :
    only_at OgTextCompareBad.g OgTextCompareBad.own OgTextCompareBad.ph OgTextCompareBad.evidence 0 7 = true := by
  unfold only_at
  exact both clear_text_compare (by rfl)

theorem clear_format_temp_0 : segment (rows OgFormatTempBad.evidence 2) (outside OgFormatTempBad.g OgFormatTempBad.own OgFormatTempBad.ph OgFormatTempBad.evidence 2 (at_pc 19)) 0 7 = true := by rfl
theorem clear_format_temp_7 : segment (rows OgFormatTempBad.evidence 2) (outside OgFormatTempBad.g OgFormatTempBad.own OgFormatTempBad.ph OgFormatTempBad.evidence 2 (at_pc 19)) 7 3 = true := by rfl
theorem clear_format_temp : (rows OgFormatTempBad.evidence 2).all (outside OgFormatTempBad.g OgFormatTempBad.own OgFormatTempBad.ph OgFormatTempBad.evidence 2 (at_pc 19)) = true :=
  OgRows.advance clear_format_temp_0 (
    OgRows.advance clear_format_temp_7 (by rfl))

theorem format_temp :
    only_at OgFormatTempBad.g OgFormatTempBad.own OgFormatTempBad.ph OgFormatTempBad.evidence 2 19 = true := by
  unfold only_at
  exact both clear_format_temp (by rfl)

theorem clear_format_hold_0 : segment (rows OgFormatHoldBad.evidence 2) (outside OgFormatHoldBad.g OgFormatHoldBad.own OgFormatHoldBad.ph OgFormatHoldBad.evidence 2 (at_pc 18)) 0 7 = true := by rfl
theorem clear_format_hold_7 : segment (rows OgFormatHoldBad.evidence 2) (outside OgFormatHoldBad.g OgFormatHoldBad.own OgFormatHoldBad.ph OgFormatHoldBad.evidence 2 (at_pc 18)) 7 2 = true := by rfl
theorem clear_format_hold : (rows OgFormatHoldBad.evidence 2).all (outside OgFormatHoldBad.g OgFormatHoldBad.own OgFormatHoldBad.ph OgFormatHoldBad.evidence 2 (at_pc 18)) = true :=
  OgRows.advance clear_format_hold_0 (
    OgRows.advance clear_format_hold_7 (by rfl))

theorem format_hold :
    only_at OgFormatHoldBad.g OgFormatHoldBad.own OgFormatHoldBad.ph OgFormatHoldBad.evidence 2 18 = true := by
  unfold only_at
  exact both clear_format_hold (by rfl)

end Core0.OgRejected

namespace Core0.OgRejected.Contracts

theorem built_take_method_type :
    only_at OgBuiltTakeMethodBad.g OgBuiltTakeMethodBad.own OgBuiltTakeMethodBad.ph OgBuiltTakeMethodBad.evidence 1 16 = true := OgRejected.built_take_method

theorem built_take_moved_type :
    only_at OgBuiltTakeMoved.g OgBuiltTakeMoved.own OgBuiltTakeMoved.ph OgBuiltTakeMoved.evidence 0 11 = true := OgRejected.built_take_moved

theorem format_value_type :
    only_at OgFormatValueBad.g OgFormatValueBad.own OgFormatValueBad.ph OgFormatValueBad.evidence 0 7 = true := OgRejected.format_value

theorem format_call_type :
    only_at OgFormatCallBad.g OgFormatCallBad.own OgFormatCallBad.ph OgFormatCallBad.evidence 1 12 = true := OgRejected.format_call

theorem binding_store_type :
    only_at OgBindingStoreBad.g OgBindingStoreBad.own OgBindingStoreBad.ph OgBindingStoreBad.evidence 1 12 = true := OgRejected.binding_store

theorem binding_lend_type :
    only_at OgBindingLendBad.g OgBindingLendBad.own OgBindingLendBad.ph OgBindingLendBad.evidence 2 17 = true := OgRejected.binding_lend

theorem binding_loop_type :
    only_at OgBindingLoopBad.g OgBindingLoopBad.own OgBindingLoopBad.ph OgBindingLoopBad.evidence 0 12 = true := OgRejected.binding_loop

theorem copy_take_type :
    only_at OgCopyTakeBad.g OgCopyTakeBad.own OgCopyTakeBad.ph OgCopyTakeBad.evidence 1 12 = true := OgRejected.copy_take

theorem copy_unit_type :
    only_at OgCopyUnitBad.g OgCopyUnitBad.own OgCopyUnitBad.ph OgCopyUnitBad.evidence 1 10 = true := OgRejected.copy_unit

theorem binding_value_type :
    only_at OgBindingValueBad.g OgBindingValueBad.own OgBindingValueBad.ph OgBindingValueBad.evidence 1 12 = true := OgRejected.binding_value

theorem destructure_type :
    only_at OgDestructureBad.g OgDestructureBad.own OgDestructureBad.ph OgDestructureBad.evidence 0 9 = true := OgRejected.destructure

theorem question_type :
    only_at OgQuestionBad.g OgQuestionBad.own OgQuestionBad.ph OgQuestionBad.evidence 0 7 = true := OgRejected.question

theorem match_view_type :
    only_at OgMatchViewBad.g OgMatchViewBad.own OgMatchViewBad.ph OgMatchViewBad.evidence 0 14 = true := OgRejected.match_view

theorem question_twice_type :
    only_at OgQuestionTwiceBad.g OgQuestionTwiceBad.own OgQuestionTwiceBad.ph OgQuestionTwiceBad.evidence 1 50 = true := OgRejected.question_twice

theorem frozen_push_type :
    only_at OgFrozenPushBad.g OgFrozenPushBad.own OgFrozenPushBad.ph OgFrozenPushBad.evidence 0 15 = true := OgRejected.frozen_push

theorem hold_params_type :
    only_at OgHoldParamsBad.g OgHoldParamsBad.own OgHoldParamsBad.ph OgHoldParamsBad.evidence 2 13 = true := OgRejected.hold_params

theorem held_via_type :
    only_at OgHeldViaBad.g OgHeldViaBad.own OgHeldViaBad.ph OgHeldViaBad.evidence 2 13 = true := OgRejected.held_via

theorem continue_view_type :
    only_at OgContinueBad.g OgContinueBad.own OgContinueBad.ph OgContinueBad.evidence 0 15 = true := OgRejected.continue_view

theorem or_pattern_type :
    only_at OgOrPatternBad.g OgOrPatternBad.own OgOrPatternBad.ph OgOrPatternBad.evidence 1 23 = true := OgRejected.or_pattern

theorem text_compare_type :
    only_at OgTextCompareBad.g OgTextCompareBad.own OgTextCompareBad.ph OgTextCompareBad.evidence 0 7 = true := OgRejected.text_compare

theorem format_temp_type :
    only_at OgFormatTempBad.g OgFormatTempBad.own OgFormatTempBad.ph OgFormatTempBad.evidence 2 19 = true := OgRejected.format_temp

theorem format_hold_type :
    only_at OgFormatHoldBad.g OgFormatHoldBad.own OgFormatHoldBad.ph OgFormatHoldBad.evidence 2 18 = true := OgRejected.format_hold

end Core0.OgRejected.Contracts

import Pilot.BackfillCaptureTyped

set_option autoImplicit false
namespace Core0.CaptureTypedAssumptions
def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.CaptureTyped.Controls.owned_typed) Core0.CaptureTyped.Controls.shared_plan)
    Core0.CaptureTyped.Controls.shared_typed) Core0.CaptureTyped.Controls.shared_cannot_clear)
    Core0.CaptureTyped.Siblings.outer_plan) Core0.CaptureTyped.Siblings.nested_sibling)
    Core0.CaptureTyped.Siblings.nested_overlap_rejected
end Core0.CaptureTypedAssumptions

namespace Core0.CaptureTyped.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases OperandFrame
open Core1 (mainLayout lendGrant)
open Core2 (ArgumentsType CallPlan protect emptyScope)
open CallbackCopy CallbackMutable CaptureReady.Controls

open Core0.CaptureTyped.Controls

theorem Controls_frame_eq : Controls.frame =
    (Core2.calleeLayout 1 receiver) := rfl

theorem Controls_move_args_eq : Controls.move_args =
    (forward 1 ++ [.takeMove slot]) := rfl

theorem Controls_lend_args_eq : Controls.lend_args =
    (forward 1 ++ [.lend (.Owner slot)]) := rfl

theorem Controls_move_mask_eq : Controls.move_mask =
    ([(.Shared,x)]) := rfl

theorem Controls_lend_mask_eq : Controls.lend_mask =
    ([(.Shared,x),(.Shared,(2,[]))]) := rfl

theorem Controls_owned_typed_type : Core2.ExprType [receiver] frame callback_mut_receiver_scope full CallbackCopy.filled
    (.call 0 move_args) intTy moved := Core0.CaptureTyped.Controls.owned_typed

theorem Controls_shared_plan_type : CallPlan frame callback_mut_receiver_scope full CallbackCopy.filled borrowed lend_args lend_mask both := Core0.CaptureTyped.Controls.shared_plan

theorem Controls_shared_typed_type : Core2.ExprType [borrowed] frame callback_mut_receiver_scope full CallbackCopy.filled
    (.call 0 lend_args) intTy CallbackCopy.filled := Core0.CaptureTyped.Controls.shared_typed

theorem Controls_shared_cannot_clear_type : ∀ (T : Core2.Table), ¬ ArgumentsType T frame (protect callback_mut_receiver_scope lend_mask) full
      CallbackCopy.filled borrowed.parameters lend_args moved := Core0.CaptureTyped.Controls.shared_cannot_clear

open Core0.CaptureTyped.Siblings

theorem Siblings_left_eq : Siblings.left =
    ((0,[.Fst])) := rfl

theorem Siblings_right_eq : Siblings.right =
    ((0,[.Snd])) := rfl

theorem Siblings_start_facts_eq : Siblings.start_facts =
    ([.record (.int true) (.int true)]) := rfl

theorem Siblings_after_move_eq : Siblings.after_move =
    ([.record (.int true) (.int false)]) := rfl

theorem Siblings_consume_eq : Siblings.consume =
    (descriptor [(.byTake,intTy)] (.owned intTy)) := rfl

theorem Siblings_table0_eq : Siblings.table0 =
    ([receiver, consume]) := rfl

theorem Siblings_operands_eq (src : place) : Siblings.operands src =
    ([.lend (.Owner left), .takeExpr (.call 1 [.takeMove src])]) := rfl

theorem Siblings_grants0_eq : Siblings.grants0 =
    ([some (lendGrant .Exclusive left []), none]) := rfl

theorem Siblings_mask_eq : Siblings.mask =
    ([(.Shared,left)]) := rfl

theorem Siblings_outer_plan_type : ∀ (src : place), CallPlan mainLayout emptyScope [] start_facts receiver (operands src) mask grants0 := Core0.CaptureTyped.Siblings.outer_plan

theorem Siblings_nested_sibling_type : Core2.ExprType table0 mainLayout emptyScope [] start_facts
    (.call 0 (operands right)) intTy after_move := Core0.CaptureTyped.Siblings.nested_sibling

theorem Siblings_nested_overlap_rejected_type : ∀ (G : Facts), ¬ ArgumentsType table0 mainLayout (protect emptyScope mask) [] start_facts
      receiver.parameters (operands left) G := Core0.CaptureTyped.Siblings.nested_overlap_rejected

theorem audited_eq : Core0.CaptureTypedAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.CaptureTyped.Controls.owned_typed) Core0.CaptureTyped.Controls.shared_plan)
    Core0.CaptureTyped.Controls.shared_typed) Core0.CaptureTyped.Controls.shared_cannot_clear)
    Core0.CaptureTyped.Siblings.outer_plan) Core0.CaptureTyped.Siblings.nested_sibling)
    Core0.CaptureTyped.Siblings.nested_overlap_rejected := rfl

end Core0.CaptureTyped.Contracts

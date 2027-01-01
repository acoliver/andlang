import Pilot.BackfillOperandFrame
import Pilot.BackfillCaptureReady

set_option autoImplicit false
namespace Core0.CaptureTyped
open Pilot.Memory Pilot.Ownership CallGraph CallCases OperandFrame
open Core1 (mainLayout lendGrant)
open Core2 (ArgumentsType CallPlan protect emptyScope)

namespace Controls
open CallbackCopy CallbackMutable CaptureReady.Controls

def frame := Core2.calleeLayout 1 receiver
def move_args := forward 1 ++ [.takeMove slot]
def lend_args := forward 1 ++ [.lend (.Owner slot)]
def move_mask : loans := [(.Shared,x)]
def lend_mask : loans := [(.Shared,x),(.Shared,(2,[]))]

theorem owned_typed : Core2.ExprType [receiver] frame callback_mut_receiver_scope full CallbackCopy.filled
    (.call 0 move_args) intTy moved := by
  refine typed_owned_call _ _ _ _ _ _ _ receiver _ _ move_mask callback_mut_forwarded rfl rfl rfl
    (.reserved rfl (target_inputs true)) ?_
  exact .lend (m := .Exclusive) rfl (.takeExpr (e := .atom (.move slot)) rfl
    (.atom ⟨rfl, .move (old := .int true) rfl rfl rfl rfl⟩) .nil)

theorem shared_plan :
    CallPlan frame callback_mut_receiver_scope full CallbackCopy.filled borrowed lend_args lend_mask both :=
  .reserved rfl before_borrow

theorem shared_typed : Core2.ExprType [borrowed] frame callback_mut_receiver_scope full CallbackCopy.filled
    (.call 0 lend_args) intTy CallbackCopy.filled := by
  exact typed_owned_call _ _ _ _ _ _ _ _ _ _ _ _ rfl rfl rfl shared_plan
    (.lend (m := .Exclusive) rfl (.lend (m := .Shared) rfl .nil))

theorem shared_cannot_clear (T : Core2.Table) :
    ¬ ArgumentsType T frame (protect callback_mut_receiver_scope lend_mask) full
      CallbackCopy.filled borrowed.parameters lend_args moved := by
  intro h
  have after := activation_inputs T frame _ full _ _ _ _ _ _ rfl shared_plan h
  cases (borrowed_slot_iff false).mp after

end Controls

namespace Siblings

def left : place := (0,[.Fst])
def right : place := (0,[.Snd])
def start_facts : Facts := [.record (.int true) (.int true)]
def after_move : Facts := [.record (.int true) (.int false)]
def consume := descriptor [(.byTake,intTy)] (.owned intTy)
def table0 := [receiver, consume]
def operands (src : place) : List Core2.Argument := [.lend (.Owner left), .takeExpr (.call 1 [.takeMove src])]
def grants0 := [some (lendGrant .Exclusive left []), none]
def mask : loans := [(.Shared,left)]

theorem outer_plan (src : place) :
    CallPlan mainLayout emptyScope [] start_facts receiver (operands src) mask grants0 := by
  refine .reserved rfl ⟨?_, (by intro g h; cases h), ?_⟩
  · intro g hg guard h
    change g ∈ [lendGrant .Exclusive left []] at hg
    simp only [List.mem_singleton] at hg
    subst g
    simp only [lendGrant, List.mem_singleton] at h
    subst guard; decide
  · intro i pm t m hp hm
    match i with
    | 0 => cases hp; cases hm; exact ⟨_, [0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 1 => cases hp; cases hm
    | _+2 => cases hp

theorem nested_sibling : Core2.ExprType table0 mainLayout emptyScope [] start_facts
    (.call 0 (operands right)) intTy after_move := by
  refine typed_owned_call _ _ _ _ _ _ _ _ _ _ _ _ rfl rfl rfl (outer_plan right)
    (.lend (m := .Exclusive) rfl (.takeExpr (e := .call 1 [.takeMove right]) rfl ?_ .nil))
  refine typed_owned_call _ _ _ _ _ _ _ consume _ _ [] [none] rfl rfl rfl (.reserved rfl ?_)
    (.takeExpr (e := .atom (.move right)) rfl (.atom ⟨rfl, .move (old := .int true) rfl rfl rfl rfl⟩) .nil)
  refine ⟨(by intro g h; cases h), ?_, ?_⟩
  · intro guard h
    change guard ∈ [(.Shared,left)] at h
    simp only [List.mem_singleton] at h
    subst guard; decide
  · intro i pm t m hp hm
    match i with
    | 0 => cases hp; cases hm
    | _+1 => cases hp

theorem nested_overlap_rejected (G : Facts) :
    ¬ ArgumentsType table0 mainLayout (protect emptyScope mask) [] start_facts
      receiver.parameters (operands left) G := by
  intro h
  cases h with
  | lend _ tail =>
    cases tail with
    | takeExpr e inner _ =>
      change some (Core2.Expression.call 1 [.takeMove left]) = _ at e
      cases e
      cases inner with
      | callOwned lookup _ _ args _ =>
        change some consume = _ at lookup
        cases lookup
        cases args with
        | takeExpr own atom _ =>
          change some (Core2.Expression.atom (.move left)) = _ at own
          cases own
          cases atom with
          | atom a =>
            have disjoint := Core2.pendingChangeDisjoint (i := .Change) (p := Core1.localPlace mainLayout left)
              (m := .Shared) (q := left) (.inl rfl) a.1 (List.mem_append.mpr (.inr (List.Mem.head _)))
            cases disjoint

end Siblings
end Core0.CaptureTyped

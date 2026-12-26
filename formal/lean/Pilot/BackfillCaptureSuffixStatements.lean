import Pilot.BackfillCaptureSuffix

set_option autoImplicit false
namespace Core0.CaptureSuffixAssumptions
def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.CaptureSuffix.lend_cons) Core0.CaptureSuffix.lend_prefix)
    Core0.CaptureSuffix.forward_arguments) Core0.CaptureSuffix.forwarded_call_iff)
    Core0.CaptureSuffix.Controls.checked) Core0.CaptureSuffix.Controls.literal_plan)
    Core0.CaptureSuffix.Controls.mixed_call) Core0.CaptureSuffix.Controls.wrong_literal
end Core0.CaptureSuffixAssumptions

namespace Core0.CaptureSuffix.Contracts
open Pilot.Memory Pilot.Ownership CallGraph OperandFrame
open Core1 (Layout Passing Formals loanMode lendGrant)
open Core2 (Scope Table Argument Definition ArgumentsType CallPlan inputsOk protect baseOk)
open CaptureGrants.Controls

theorem lend_cons_type : ∀ (T : Table) (I : Layout) (C : Scope) (P F : Facts) (pm : Passing) (t : Ty)
    (ps : Formals) (a : access) (args : List Argument) (G : Facts) (m : mode), loanMode pm = some m → (ArgumentsType T I C P F ((pm,t)::ps) (.lend a::args) G ↔
      ArgumentsType T I C P F ps args G) := Core0.CaptureSuffix.lend_cons

theorem lend_prefix_type : ∀ (T : Table) (I : Layout) (C : Scope) (P F : Facts) (ps qs : Formals)
    (caps : List access) (args : List Argument) (G : Facts), capturePrefix caps.length ps qs = true →
    (ArgumentsType T I C P F qs (caps.map Argument.lend ++ args) G ↔
      ArgumentsType T I C P F (qs.drop caps.length) args G) := Core0.CaptureSuffix.lend_prefix

theorem forward_arguments_type : ∀ (T : Table) (I : Layout) (C : Scope) (P F : Facts) (ps qs : Formals)
    (n : Nat) (args : List Argument) (G : Facts), capturePrefix n ps qs = true →
    (ArgumentsType T I C P F qs (forward n ++ args) G ↔ ArgumentsType T I C P F (qs.drop n) args G) := Core0.CaptureSuffix.forward_arguments

theorem forwarded_call_iff_type : ∀ (T : Table) (I : Layout) (C : Scope) (P F : Facts) (fn : Nat)
    (d : Definition) (t : Ty) (ps : Formals) (n : Nat) (args : List Argument) (G : Facts), baseOk I P → T[fn]? = some d → capturePrefix n ps d.parameters = true →
    (Core2.ExprType T I C P F (.call fn (forward n ++ args)) t G ↔
      d.returns = .owned t ∧ ∃ L gs, CallPlan I C P F d (forward n ++ args) L gs ∧
        ArgumentsType T I (protect C L) P F (d.parameters.drop n) args G) := Core0.CaptureSuffix.forwarded_call_iff

open Core0.CaptureSuffix.Controls

theorem Controls_lifted_eq : Controls.lifted =
    (CallCases.descriptor qs (.owned intTy)) := rfl

theorem Controls_frame_eq : Controls.frame =
    (⟨2, ps.map Prod.fst⟩) := rfl

theorem Controls_caller_eq : Controls.caller =
    ([.int true, .int true]) := rfl

theorem Controls_holes_eq : Controls.holes =
    ([.int false, .int false]) := rfl

theorem Controls_grants0_eq : Controls.grants0 =
    ([some (lendGrant .Shared x [1]), some (lendGrant .Exclusive y [2,0]), none]) := rfl

theorem Controls_checked_type : inputsOk (caller ++ holes) inner lifted grants0 := Core0.CaptureSuffix.Controls.checked

theorem Controls_literal_plan_type : ∀ (v : Value), CallPlan frame inner caller holes lifted
    (forward 2 ++ [.takeLiteral v]) locks grants0 := Core0.CaptureSuffix.Controls.literal_plan

theorem Controls_mixed_call_type : ∀ (z : Int), Core2.ExprType [lifted] frame inner caller holes
    (.call 0 (forward 2 ++ [.takeLiteral (.int z)])) intTy holes := Core0.CaptureSuffix.Controls.mixed_call

theorem Controls_wrong_literal_type : ∀ (G : Facts), ¬ Core2.ExprType [lifted] frame inner caller holes
    (.call 0 (forward 2 ++ [.takeLiteral (.unit ())])) intTy G := Core0.CaptureSuffix.Controls.wrong_literal

theorem audited_eq : Core0.CaptureSuffixAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.CaptureSuffix.lend_cons) Core0.CaptureSuffix.lend_prefix)
    Core0.CaptureSuffix.forward_arguments) Core0.CaptureSuffix.forwarded_call_iff)
    Core0.CaptureSuffix.Controls.checked) Core0.CaptureSuffix.Controls.literal_plan)
    Core0.CaptureSuffix.Controls.mixed_call) Core0.CaptureSuffix.Controls.wrong_literal := rfl

end Core0.CaptureSuffix.Contracts

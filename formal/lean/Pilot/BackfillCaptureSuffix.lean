import Pilot.BackfillOperandFrame
import Pilot.BackfillCaptureGrants
import Pilot.BackfillCallCases

set_option autoImplicit false
namespace Core0.CaptureSuffix
open Pilot.Memory Pilot.Ownership CallGraph OperandFrame
open Core1 (Layout Passing Formals loanMode lendGrant)
open Core2 (Scope Table Argument Definition ArgumentsType CallPlan inputsOk protect baseOk)

theorem lend_cons (T : Table) (I : Layout) (C : Scope) (P F : Facts) (pm : Passing) (t : Ty)
    (ps : Formals) (a : access) (args : List Argument) (G : Facts) (m : mode) :
    loanMode pm = some m → (ArgumentsType T I C P F ((pm,t)::ps) (.lend a::args) G ↔
      ArgumentsType T I C P F ps args G) := by
  intro hm
  constructor
  · intro h
    cases h with
    | lend _ tail => exact tail
    | takeExpr e _ _ => cases e
  · exact .lend hm

theorem lend_prefix (T : Table) (I : Layout) (C : Scope) (P F : Facts) (ps qs : Formals)
    (caps : List access) (args : List Argument) (G : Facts) : capturePrefix caps.length ps qs = true →
    (ArgumentsType T I C P F qs (caps.map Argument.lend ++ args) G ↔
      ArgumentsType T I C P F (qs.drop caps.length) args G) := by
  induction caps generalizing ps qs with
  | nil => simp
  | cons a caps ih =>
    intro pref
    rcases ps with _ | ⟨⟨p,t⟩,ps⟩
    · cases pref
    rcases qs with _ | ⟨⟨q,u⟩,qs⟩
    · cases p <;> cases pref
    cases p <;> cases q <;> simp only [List.length_cons, capturePrefix, Bool.and_eq_true] at pref <;>
      try contradiction
    · exact (lend_cons T I C P F .byBorrow u qs a _ G .Shared rfl).trans (ih ps qs pref.2)
    · exact (lend_cons T I C P F .byMut u qs a _ G .Exclusive rfl).trans (ih ps qs pref.2)

theorem forward_arguments (T : Table) (I : Layout) (C : Scope) (P F : Facts) (ps qs : Formals)
    (n : Nat) (args : List Argument) (G : Facts) : capturePrefix n ps qs = true →
    (ArgumentsType T I C P F qs (forward n ++ args) G ↔ ArgumentsType T I C P F (qs.drop n) args G) := by
  have h := lend_prefix T I C P F ps qs ((List.range n).map fun i => access.Via i []) args G
  have len (k : Nat) (acc : List Nat) : (List.range.loop k acc).length = k + acc.length := by
    induction k generalizing acc with
    | zero => simp [List.range.loop]
    | succ k ih => rw [List.range.loop, ih, List.length_cons]; omega
  have size : (List.range n).length = n := by simp [List.range, len]
  simpa only [List.length_map, size, List.map_map, Function.comp_def, forward] using h

theorem forwarded_call_iff (T : Table) (I : Layout) (C : Scope) (P F : Facts) (fn : Nat)
    (d : Definition) (t : Ty) (ps : Formals) (n : Nat) (args : List Argument) (G : Facts) :
    baseOk I P → T[fn]? = some d → capturePrefix n ps d.parameters = true →
    (Core2.ExprType T I C P F (.call fn (forward n ++ args)) t G ↔
      d.returns = .owned t ∧ ∃ L gs, CallPlan I C P F d (forward n ++ args) L gs ∧
        ArgumentsType T I (protect C L) P F (d.parameters.drop n) args G) := by
  intro base lookup pref
  constructor
  · intro h
    cases h with
    | callOwned found result plan typed _ =>
      rw [lookup] at found
      cases found
      exact ⟨result, _, _, plan, (forward_arguments _ _ _ _ _ _ _ _ _ _ pref).mp typed⟩
  · rintro ⟨result,L,gs,plan,typed⟩
    exact typed_owned_call _ _ _ _ _ _ _ _ _ _ _ _ base lookup result plan
      ((forward_arguments _ _ _ _ _ _ _ _ _ _ pref).mpr typed)

namespace Controls
open CaptureGrants.Controls

def lifted := CallCases.descriptor qs (.owned intTy)
def frame : Layout := ⟨2, ps.map Prod.fst⟩
def caller : Facts := [.int true, .int true]
def holes : Facts := [.int false, .int false]
def grants0 := [some (lendGrant .Shared x [1]), some (lendGrant .Exclusive y [2,0]), none]

theorem checked : inputsOk (caller ++ holes) inner lifted grants0 := by
  refine ⟨?_, (by intro g h; cases h), ?_⟩
  · intro g hg guard h
    change g ∈ [lendGrant .Exclusive y [], lendGrant .Shared x [], lendGrant .Exclusive y [0],
      lendGrant .Shared x [1], lendGrant .Exclusive y [2,0]] at hg
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl | rfl | rfl | rfl <;> simp only [lendGrant, List.mem_singleton] at h <;>
      subst guard <;> decide
  · intro i pm t m hp hm
    match i with
    | 0 => cases hp; cases hm; exact ⟨_, [3,1], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 1 => cases hp; cases hm; exact ⟨_, [4,2,0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 2 => cases hp; cases hm
    | _+3 => cases hp

theorem literal_plan (v : Value) : CallPlan frame inner caller holes lifted
    (forward 2 ++ [.takeLiteral v]) locks grants0 := .reserved rfl checked

theorem mixed_call (z : Int) : Core2.ExprType [lifted] frame inner caller holes
    (.call 0 (forward 2 ++ [.takeLiteral (.int z)])) intTy holes := by
  apply (forwarded_call_iff [lifted] frame inner caller holes 0 lifted intTy ps 2
    [.takeLiteral (.int z)] holes rfl rfl rfl).mpr
  exact ⟨rfl, locks, grants0, literal_plan _,
    .takeExpr (e := .atom (.lit (.int z))) rfl (.atom ⟨rfl,.literal⟩) .nil⟩

theorem wrong_literal (G : Facts) : ¬ Core2.ExprType [lifted] frame inner caller holes
    (.call 0 (forward 2 ++ [.takeLiteral (.unit ())])) intTy G := by
  intro h
  obtain ⟨_,L,gs0,_,suffix⟩ := (forwarded_call_iff [lifted] frame inner caller holes 0 lifted intTy ps 2
    [.takeLiteral (.unit ())] G rfl rfl rfl).mp h
  change ArgumentsType _ _ _ _ _ [(.byTake,intTy)] _ _ at suffix
  cases suffix with
  | takeExpr e typed _ =>
    change some (Core2.Expression.atom (.lit (.unit ()))) = _ at e
    cases e
    cases typed with
    | atom a => cases a.2

end Controls
end Core0.CaptureSuffix

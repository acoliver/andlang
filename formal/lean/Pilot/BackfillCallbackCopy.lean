import Pilot.BackfillCallbackStatements

set_option autoImplicit false
namespace Core0.CallbackCopy
open Pilot.Memory Pilot.Ownership CallGraph CallCases
open Core2 (Argument inputsOk emptyScope calleeScope)

def snapshot : Argument := .takeExpr (.atom (.copyInt (.Owner x)))
def slot : place := (1, [])
def invoke (arg : Argument) (replacement : Int) : Program :=
  ⟨[(receiver, 1), (receiver, 2)], ([.passCallback [1] 0 1 [.Owner x] [arg] .give,
    .applyCallback [.takeMove slot] .give,
    .perform (.assign via (.lit (.int replacement))) 3,
    .eval (.atom (.copyInt (.Owner slot))) .give] : List Node).get?, fun _ => none⟩

theorem snapshot_result (old replacement : Int) (fails : Nat → Bool) :
    run (invoke snapshot replacement) fails [occupied (.int old)] =
      some (.done (.int old) [occupied (.int replacement)] []) := rfl

def filled : Facts := [.int false, .int true]
def moved : Facts := [.int false, .int false]

theorem forwardedInputs (live : Bool) : inputsOk (full ++ [.int false, .int live])
    (calleeScope emptyScope (gs ++ [none])) receiver [some (Core1.lendGrant .Exclusive x [0]), none] := by
  refine ⟨?_, ?_, ?_⟩
  · intro g hg guard hg2
    change g ∈ [Core1.lendGrant .Exclusive x [], Core1.lendGrant .Exclusive x [0]] at hg
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl <;>
      change guard ∈ [(.Exclusive, x)] at hg2 <;>
      simp only [List.mem_singleton] at hg2 <;> subst guard <;> exact Nat.zero_lt_succ 2
  · intro guard hg; cases hg
  · intro n pm t m hp hm
    match n with
    | 0 => cases hp; cases hm; exact ⟨_, [1, 0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 1 => cases hp; cases hm
    | 2 | _+3 => cases hp

theorem slotsMatch (z : Int) : Matches (receiver.parameters.map Core1.paramFact)
    [emptyCells intTy, occupied (.int z)] :=
  All₂.cons (.int (by intro h; cases h)) (.cons (.int (fun _ => ⟨z, rfl⟩)) .nil)

def outer : Saved := ⟨(CallGraph.start 0).here, receiver, gs ++ [none], .carry 1 1 .give⟩
def site := Modular.entry receiver 1 full emptyScope (gs ++ [none]) outer []
def inner : Saved := ⟨site.here, receiver, [some (Core1.lendGrant .Exclusive x [0]), none], .give⟩

set_option maxHeartbeats 2000000 in
theorem replaceAndReturn (replacement : Int) :
    Effects.pre intResult (decode (invoke snapshot replacement)) 31
      (Modular.entry receiver 2 (full ++ moved) site.here.current inner.grants inner [outer])
      ((full ++ moved) ++ filled) := by
  refine ⟨full ++ moved, filled, intTy, filled, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int replacement at hv
  subst v
  refine ⟨full ++ moved, filled, filled, rfl, rfl, ⟨⟨x, [1, 0], rfl⟩,
    .via (p := x) (via := [1, 0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  refine ⟨full ++ moved, filled, intTy, filled, rfl, rfl,
    ⟨rfl, .copy (p := (4, [])) (via := []) rfl rfl⟩, ?_⟩
  intro r hr _
  obtain ⟨b, rfl⟩ := Modules.intForm r hr
  exact ⟨Nat.le_trans (Nat.le_succ 3) (Nat.le_succ 4), Nat.le_trans (Nat.le_succ 1) (Nat.le_succ 2), rfl, rfl⟩

theorem forwardSlot (replacement : Int) :
    Effects.pre intResult (decode (invoke snapshot replacement)) 38 site (full ++ filled) := by
  refine ⟨forwardedInputs true, full, filled, intTy, moved, rfl, rfl,
    ⟨rfl, .move (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
  intro w hw _
  obtain ⟨y, rfl⟩ := Modules.intForm w hw
  exact ⟨forwardedInputs false, True.intro, slotsMatch y, replaceAndReturn replacement⟩

theorem snapshot_certified (replacement : Int) :
    certified (invoke snapshot replacement) intResult 0 full := by
  apply finiteEntry _ _ _ _ 45
  refine ⟨receiverInputs, [], full, intTy, full, rfl, rfl,
    ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro v hv _
  obtain ⟨z, rfl⟩ := Modules.intForm v hv
  exact ⟨receiverInputs, True.intro, slotsMatch z, forwardSlot replacement⟩

theorem move_rejected (replacement : Int) (post : Value → Facts → Prop) (F : Facts) :
    ¬ certified (invoke (.takeMove x) replacement) post 0 F := by
  rintro ⟨inv, h, step⟩
  have h₁ := step _ _ h
  have h₂ := step _ _ h₁
  have h₃ := step _ _ h₂.2
  have h₄ := step _ _ h₃
  have h₅ := step _ _ h₄
  obtain ⟨_, _, _, _, _, _, ⟨allowed, _⟩, _⟩ := h₅
  cases allowed

end Core0.CallbackCopy

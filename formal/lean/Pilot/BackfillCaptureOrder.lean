import Pilot.BackfillDropCases
import Pilot.BackfillModules

set_option autoImplicit false
set_option maxHeartbeats 4000000
namespace Core0.CaptureOrder
open Pilot.Memory Pilot.Ownership CallGraph CallCases
open Core1 (lendGrant)
open Core2 (inputsOk emptyScope calleeScope)

def captures : Core1.Formals := [(.byMut,intTy), (.byMut,intTy)]
def receiver := descriptor captures (.owned intTy)
def callback := descriptor (captures ++ [(.byTake,intTy)]) (.owned intTy)
def left_owner : access := .Owner x
def right_owner : access := .Owner (1,[])
def capture_pair (swapped : Bool) := if swapped then [right_owner,left_owner] else [left_owner,right_owner]
def argument : Core2.Argument := .takeLiteral (.int 99)
def graph (swapped : Bool) : Program :=
  ⟨[(receiver,1), (callback,3)], ([.passCallback [1,2] 0 1 (capture_pair swapped) [] .give,
    .applyCallback [argument] (.ignore 2), .applyCallback [argument] .give,
    .perform (.assign (.Via 0 []) (.copyInt (.Owner (2,[])))) 4,
    .eval (.atom (.copyInt (.Via 1 []))) .give] : List Node).get?, fun _ => none⟩

def cells (a b : Int) := [occupied (.int a), occupied (.int b)]

theorem ordered (a b : Int) (fails : Nat → Bool) :
    run (graph false) fails (cells a b) = some (.done (.int b) (cells 99 b) []) := rfl

theorem permuted (a b : Int) (fails : Nat → Bool) :
    run (graph true) fails (cells a b) = some (.done (.int a) (cells a 99) []) := rfl

def vacant : Facts := [.int false, .int false]
def args_facts := vacant ++ full
def prefix_facts := DropCases.two ++ vacant
def result0 (v : Value) (F : Facts) := shape v = intTy ∧ F = DropCases.two

def first (s : Bool) : place := if s then (1,[]) else x
def second (s : Bool) : place := if s then x else (1,[])
def grants (s : Bool) := [some (lendGrant .Exclusive (first s) []), some (lendGrant .Exclusive (second s) [])]
def passed (s : Bool) := [some (lendGrant .Exclusive (first s) [0]), some (lendGrant .Exclusive (second s) [1]), none]

theorem initialInputs (s : Bool) : inputsOk DropCases.two emptyScope receiver (grants s) := by
  refine ⟨?_, (by intro g h; cases h), ?_⟩
  · intro g hg guard h
    change g ∈ [lendGrant .Exclusive (first s) [], lendGrant .Exclusive (second s) []] at hg
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl <;> simp only [lendGrant, List.mem_singleton] at h <;> subst guard <;>
      cases s <;> decide
  · intro n pm t m hp hm
    match n with
    | 0 => cases hp; cases hm; cases s <;> exact ⟨_, [0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 1 => cases hp; cases hm; cases s <;> exact ⟨_, [1], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | _+2 => cases hp

theorem callbackInputs (s : Bool) : inputsOk prefix_facts (calleeScope emptyScope (grants s)) callback (passed s) := by
  refine ⟨?_, (by intro g h; cases h), ?_⟩
  · intro g hg guard h
    change g ∈ [lendGrant .Exclusive (first s) [], lendGrant .Exclusive (second s) [],
      lendGrant .Exclusive (first s) [0], lendGrant .Exclusive (second s) [1]] at hg
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl | rfl | rfl <;> simp only [lendGrant, List.mem_singleton] at h <;>
      subst guard <;> cases s <;> decide
  · intro n pm t m hp hm
    match n with
    | 0 => cases hp; cases hm; cases s <;> exact ⟨_, [2,0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 1 => cases hp; cases hm; cases s <;> exact ⟨_, [3,1], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 2 => cases hp; cases hm
    | _+3 => cases hp

def outer (s : Bool) : Saved := ⟨(CallGraph.start 0).here, receiver, grants s, .carry 1 2 .give⟩
def site (s : Bool) (pc : Nat) := Modular.entry receiver pc DropCases.two emptyScope (grants s) (outer s) []
def callee (s : Bool) (dst : Sink) := Modular.entry callback 3 prefix_facts (site s 1).here.current
  (passed s) ⟨(site s 1).here, callback, passed s, dst⟩ [outer s]

theorem runBody (s : Bool) (dst : Sink) (n : Nat)
    (resume : ∀ z : Int, Effects.pre result0 (decode (graph s)) n
      ⟨(site s 1).here, [outer s], .deliver (.int z) dst⟩ prefix_facts) :
    Effects.pre result0 (decode (graph s)) (n+8) (callee s dst) (prefix_facts ++ args_facts) := by
  refine ⟨prefix_facts, args_facts, intTy, args_facts, rfl, rfl,
    ⟨?_, .copy (p := (6,[])) (via := []) ?_ rfl⟩, ?_⟩
  · cases s <;> rfl
  · cases s <;> rfl
  intro v hv _
  obtain ⟨z, rfl⟩ := Modules.intForm v hv
  refine ⟨prefix_facts, args_facts, args_facts, rfl, rfl, ⟨⟨first s, [2,0], ?_⟩,
    .via (p := first s) (via := [2,0]) ?_ ?_⟩, ?_⟩
  · cases s <;> rfl
  · cases s <;> rfl
  · cases s <;> exact ⟨.int true, rfl, rfl, rfl⟩
  refine ⟨prefix_facts, args_facts, intTy, args_facts, rfl, rfl,
    ⟨?_, .copy (p := second s) (via := [3,1]) ?_ ?_⟩, ?_⟩
  · cases s <;> rfl
  · cases s <;> rfl
  · cases s <;> rfl
  intro r hr _
  obtain ⟨w, rfl⟩ := Modules.intForm r hr
  exact ⟨Nat.le.step (Nat.le.step (Nat.le_succ 4)), resume w⟩

theorem invoke1 (s : Bool) (n : Nat)
    (body : Effects.pre result0 (decode (graph s)) n (callee s (.ignore 2)) (prefix_facts ++ args_facts)) :
    Effects.pre result0 (decode (graph s)) (n+8) (site s 1) prefix_facts := by
  cases s
  all_goals
    first | refine ⟨callbackInputs false, DropCases.two, vacant, intTy, vacant, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
          | refine ⟨callbackInputs true, DropCases.two, vacant, intTy, vacant, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  all_goals
    intro v _ hv
    change v = .int 99 at hv
    subst v
    first | exact ⟨callbackInputs false, trivial, All₂.cons (.int (by intro h; cases h)) (.cons (.int (by intro h; cases h)) (.cons (.int (fun _ => ⟨99,rfl⟩)) .nil)), body⟩
          | exact ⟨callbackInputs true, trivial, All₂.cons (.int (by intro h; cases h))
      (.cons (.int (by intro h; cases h)) (.cons (.int (fun _ => ⟨99,rfl⟩)) .nil)), body⟩

theorem invoke2 (s : Bool) (n : Nat)
    (body : Effects.pre result0 (decode (graph s)) n (callee s .give) (prefix_facts ++ args_facts)) :
    Effects.pre result0 (decode (graph s)) (n+8) (site s 2) prefix_facts := by
  cases s
  all_goals
    first | refine ⟨callbackInputs false, DropCases.two, vacant, intTy, vacant, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
          | refine ⟨callbackInputs true, DropCases.two, vacant, intTy, vacant, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  all_goals
    intro v _ hv
    change v = .int 99 at hv
    subst v
    first | exact ⟨callbackInputs false, trivial, All₂.cons (.int (by intro h; cases h)) (.cons (.int (by intro h; cases h)) (.cons (.int (fun _ => ⟨99,rfl⟩)) .nil)), body⟩
          | exact ⟨callbackInputs true, trivial, All₂.cons (.int (by intro h; cases h))
      (.cons (.int (by intro h; cases h)) (.cons (.int (fun _ => ⟨99,rfl⟩)) .nil)), body⟩

theorem discard (s : Bool) (z : Int) (n : Nat)
    (next : Effects.pre result0 (decode (graph s)) n (site s 2) prefix_facts) :
    Effects.pre result0 (decode (graph s)) (n+1)
      ⟨(site s 1).here, [outer s], .deliver (.int z) (.ignore 2)⟩ prefix_facts := by
  rw [Effects.pre, show decode (graph s) ⟨(site s 1).here, [outer s], .deliver (.int z) (.ignore 2)⟩ =
    .next (site s 2) from rfl]
  exact next

theorem both_certified (swapped : Bool) : certified (graph swapped) result0 0 DropCases.two := by
  have go : Effects.pre result0 (decode (graph swapped)) 70 (site swapped 1) prefix_facts := by
    refine invoke1 swapped 62 ?_
    refine runBody swapped (.ignore 2) 54 ?_
    intro z
    refine discard swapped z 53 ?_
    refine invoke2 swapped 45 ?_
    refine runBody swapped .give 37 ?_
    intro w
    exact ⟨Nat.le.step (Nat.le_succ 2), rfl, rfl⟩
  apply finiteEntry _ _ _ _ 75
  cases swapped
  · exact ⟨initialInputs false, initialInputs false, trivial,
      All₂.cons (.int (by intro h; cases h)) (.cons (.int (by intro h; cases h)) .nil), go⟩
  · exact ⟨initialInputs true, initialInputs true, trivial,
      All₂.cons (.int (by intro h; cases h)) (.cons (.int (by intro h; cases h)) .nil), go⟩

end Core0.CaptureOrder

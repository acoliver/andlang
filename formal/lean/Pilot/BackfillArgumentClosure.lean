import Pilot.BackfillCaptureOrder

set_option autoImplicit false
set_option maxHeartbeats 5000000
namespace Core0.ArgumentClosure
open Pilot.Memory Pilot.Ownership CallGraph CallCases CaptureOrder
open Core1 (lendGrant mainLayout)
open Core2 (authorize reserve emptyScope calleeScope inputsOk)

theorem capture_compatibility (I : Core1.Layout) (C : Core2.Scope) (cap arg : access) (p q : place)
    (u v : List Nat) (t s : Ty) :
    authorize I C .Change cap = some (p,u) → authorize I C .Read arg = some (q,v) →
    ((∃ plan, reserve I C true [] [(.byMut,t), (.byBorrow,s)] [.lend cap, .lend arg] = some plan) ↔
      overlaps q p = false) := by
  intro hw hr
  simp only [reserve, Core1.loanMode, borrow_intent, hw, hr, clear_of, List.all_cons, List.all_nil]
  cases e : overlaps q p <;> simp [e]

def signature2 := descriptor [(.byMut,intTy), (.byBorrow,intTy)] (.owned intTy)
def invoke (arg : access) : Program :=
  ⟨[(signature2,1), (signature2,2)], ([.passCallback [1] 0 1 [left_owner] [.lend arg] .give,
    .applyCallback [.lend (.Via 1 [])] .give, .perform (.assign (.Via 0 []) (.lit (.int 6))) 3,
    .eval (.atom (.copyInt (.Via 1 []))) .give] : List Node).get?, fun _ => none⟩

theorem alias_at_reservation : reserve mainLayout emptyScope true [] signature2.parameters
    [.lend left_owner, .lend left_owner] = none := by
  cases e : reserve mainLayout emptyScope true [] signature2.parameters [.lend left_owner, .lend left_owner] with
  | none => rfl
  | some plan =>
    have bad := (capture_compatibility mainLayout emptyScope left_owner left_owner x x [] [] intTy intTy
      rfl rfl).mp ⟨plan, e⟩
    cases bad

def call_state (arg : access) : Control := ⟨(CallGraph.start 0).here, [],
  .compute (.call 0 [.lend left_owner, .lend arg]) (.carry 1 1 .give)⟩

theorem dispatch (arg : access) : decode (invoke arg) (CallGraph.start 0) = .next (call_state arg) := rfl

theorem alias_rejected (post : Value → Facts → Prop) (F : Facts) : ¬ certified (invoke left_owner) post 0 F := by
  rintro ⟨inv, entry, closed⟩
  have next := closed _ _ entry
  rw [dispatch] at next
  have blocked := closed (call_state left_owner) F next
  rw [show decode (invoke left_owner) (call_state left_owner) = .bad from rfl] at blocked
  exact blocked

theorem separate_result (a b : Int) (fails : Nat → Bool) :
    run (invoke right_owner) fails (cells a b) = some (.done (.int b) (cells 6 b) []) := rfl

def direct := [some (lendGrant .Exclusive x []), some (lendGrant .Shared (1,[]) [])]
def forwarded := [some (lendGrant .Exclusive x [0]), some (lendGrant .Shared (1,[]) [1])]

theorem directInputs : inputsOk DropCases.two emptyScope signature2 direct := by
  refine ⟨?_, (by intro g h; cases h), ?_⟩
  · intro g hg guard h
    change g ∈ [lendGrant .Exclusive x [], lendGrant .Shared (1,[]) []] at hg
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl <;> simp only [lendGrant, List.mem_singleton] at h <;> subst guard <;> decide
  · intro n pm t m hp hm
    match n with
    | 0 => cases hp; cases hm; exact ⟨_, [0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 1 => cases hp; cases hm; exact ⟨_, [1], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | _+2 => cases hp

theorem nestedInputs : inputsOk prefix_facts (calleeScope emptyScope direct) signature2 forwarded := by
  refine ⟨?_, (by intro g h; cases h), ?_⟩
  · intro g hg guard h
    change g ∈ [lendGrant .Exclusive x [], lendGrant .Shared (1,[]) [],
      lendGrant .Exclusive x [0], lendGrant .Shared (1,[]) [1]] at hg
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl | rfl | rfl <;> simp only [lendGrant, List.mem_singleton] at h <;> subst guard <;> decide
  · intro n pm t m hp hm
    match n with
    | 0 => cases hp; cases hm; exact ⟨_, [2,0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 1 => cases hp; cases hm; exact ⟨_, [3,1], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | _+2 => cases hp

theorem separate_certified : certified (invoke right_owner) result0 0 DropCases.two := by
  apply finiteEntry _ _ _ _ 40
  have slots : Matches (signature2.parameters.map Core1.paramFact) [emptyCells intTy, emptyCells intTy] :=
    All₂.cons (.int (by intro h; cases h)) (.cons (.int (by intro h; cases h)) .nil)
  refine ⟨directInputs, directInputs, trivial, slots, nestedInputs, nestedInputs, trivial, slots, ?_⟩
  refine ⟨prefix_facts, vacant, intTy, vacant, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 6 at hv
  subst v
  refine ⟨prefix_facts, vacant, vacant, rfl, rfl, ⟨⟨x,[2,0],rfl⟩,
    .via (p := x) (via := [2,0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  refine ⟨prefix_facts, vacant, intTy, vacant, rfl, rfl,
    ⟨rfl, .copy (p := (1,[])) (via := [3,1]) rfl rfl⟩, ?_⟩
  intro w hw _
  obtain ⟨_, rfl⟩ := Modules.intForm w hw
  exact ⟨Nat.le.step (Nat.le_succ 4), Nat.le.step (Nat.le_succ 2), rfl, rfl⟩

end Core0.ArgumentClosure

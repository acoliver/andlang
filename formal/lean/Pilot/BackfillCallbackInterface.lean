import Pilot.BackfillCallbackStatements

set_option autoImplicit false
namespace Core0.CallbackInterface
open Pilot.Memory Pilot.Ownership CallGraph CallCases Modular Modules
open Callbacks (shared hole mutableSig)
open Core1 (Grant lendGrant)
open Core2 (inputsOk emptyScope entryFacts)

def callback_grants : List (Option Grant) := [some (lendGrant .Shared x [])]

theorem callback_inputs : inputsOk full emptyScope shared callback_grants := by
  refine ⟨?_, ?_, ?_⟩
  · intro g hg guard h
    change g ∈ [lendGrant .Shared x []] at hg
    simp only [List.mem_singleton] at hg
    subst g
    change guard ∈ [(.Shared, x)] at h
    simp only [List.mem_singleton] at h
    subst guard
    exact Nat.zero_lt_succ 0
  · intro guard h; cases h
  · intro n pm t m hp hm
    match n with
    | 0 => cases hp; cases hm; exact ⟨_, [0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 1 | _+2 => cases hp

def callback_nested_scope : Core2.Scope := ⟨⟨[lendGrant .Shared x []], [some 0]⟩, []⟩
def callback_nested_grants : List (Option Grant) := [some (lendGrant .Shared x [0])]

theorem callback_nested_inputs : inputsOk (full ++ entryFacts shared) callback_nested_scope
    shared callback_nested_grants := by
  refine ⟨?_, ?_, ?_⟩
  · intro g hg guard h
    change g ∈ [lendGrant .Shared x [], lendGrant .Shared x [0]] at hg
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl <;> change guard ∈ [(.Shared, x)] at h <;>
      simp only [List.mem_singleton] at h <;> subst guard <;> exact Nat.zero_lt_succ 1
  · intro guard h; cases h
  · intro n pm t m hp hm
    match n with
    | 0 => cases hp; cases hm; exact ⟨_, [1, 0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 1 | _+2 => cases hp

def accepts (g : Program) : Domain := fun _ pc P c grants cb =>
  if pc == 1 then P = full ∧ c = emptyScope ∧ grants = callback_grants ∧
    ∃ fn q, cb = some (fn, 1) ∧ q ≠ 1 ∧ g.functions[fn]? = some (shared, q)
  else P = full ++ hole ∧ c = callback_nested_scope ∧ grants = callback_nested_grants ∧ cb = none

set_option maxHeartbeats 3000000 in
theorem callback_receiver (g : Program) (node : g.code 1 = some (.applyCallback [] .give)) :
    functionOk g (accepts g) shared 1 := by
  intro P c G s tail dom _ hd hg _
  rcases s with ⟨f, d, grants, dst⟩
  change d = shared at hd
  change grants = G at hg
  subst d grants
  change P = full ∧ c = emptyScope ∧ G = callback_grants ∧ ∃ fn q,
    incoming [_] = some (fn, 1) ∧ q ≠ 1 ∧ g.functions[fn]? = some (shared, q) at dom
  obtain ⟨rfl, rfl, rfl, fn, q, edge, other, lookup⟩ := dom
  cases dst <;> try (cases edge; done)
  case carry target n after _ =>
    change some (target, n) = some (fn, 1) at edge
    cases edge
    let saved : Saved := ⟨f, shared, callback_grants, .carry fn 1 after⟩
    let frame := (entry shared 1 full emptyScope callback_grants saved tail).here
    apply segments _ _ _ _ root
    · intro _ _ h; cases h
    refine ⟨12, ?_⟩
    rw [segment]; unfold obligation
    simp only [decode, entry, node, dispatchNode, incoming, Effects.checks, route]
    rw [segment]; unfold obligation
    simp only [decode, computeStep, lookup]
    refine ⟨callback_nested_inputs, callback_nested_inputs, True.intro,
      All₂.cons (.int (by intro h; cases h)) .nil,
      q, ⟨frame, shared, callback_nested_grants, .give⟩, saved :: tail,
      List.getElem?_mem lookup, ?_, callback_nested_inputs, rfl, rfl, rfl, rfl, True.intro, ?_⟩
    · unfold accepts
      rw [if_neg (fun h => other (eq_of_beq h))]
      exact ⟨rfl, rfl, rfl, rfl⟩
    intro k F result
    cases result with
    | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig
    | byValue t v sig hv =>
      cases sig
      obtain ⟨z, rfl⟩ := intForm v hv
      exact ⟨Nat.le_succ 1, .byValue intTy _ rfl rfl⟩

def pass (fn : Nat) : Node := .passCallback [1] 0 fn [.Owner x] [] .give
def choices : Program := ⟨[(shared, 1), (shared, 2), (shared, 3)],
  ([pass 1, .applyCallback [] .give, .eval (.atom (.copyInt via)) .give,
    .eval (.atom (.lit (.int 9))) .give, pass 2] : List Node).get?, fun _ => none⟩

theorem read_target : functionOk choices (accepts choices) shared 2 := by
  rintro P c G ⟨f, d, grants, dst⟩ tail ⟨rfl, rfl, rfl, _⟩ _ hd hg _
  change d = shared at hd
  change grants = callback_nested_grants at hg
  subst d grants
  apply segments _ _ _ _ root
  · intro _ _ h; cases h
  refine ⟨8, full ++ hole, hole, intTy, hole, rfl, rfl,
    ⟨rfl, .copy (p := x) (via := [1, 0]) rfl rfl⟩, ?_⟩
  intro v hv _
  obtain ⟨z, rfl⟩ := intForm v hv
  exact ⟨Nat.le_succ 2, .byValue intTy _ rfl rfl⟩

theorem literal_target : functionOk choices (accepts choices) shared 3 := by
  rintro P c G ⟨f, d, grants, dst⟩ tail ⟨rfl, rfl, rfl, _⟩ _ hd hg _
  change d = shared at hd
  change grants = callback_nested_grants at hg
  subst d grants
  apply segments _ _ _ _ root
  · intro _ _ h; cases h
  refine ⟨8, full ++ hole, hole, intTy, hole, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 9 at hv
  subst v
  exact ⟨Nat.le_succ 2, .byValue intTy _ rfl rfl⟩

theorem target_library : library choices (accepts choices) := by
  intro d pc h
  change (d, pc) ∈ [(shared, 1), (shared, 2), (shared, 3)] at h
  simp only [List.mem_cons, List.not_mem_nil, or_false, Prod.mk.injEq] at h
  rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · exact callback_receiver _ rfl
  · exact read_target
  · exact literal_target

set_option maxHeartbeats 3000000 in
theorem both_sites : certified choices intResult 0 full ∧ certified choices intResult 4 full := by
  constructor
  all_goals
    apply link _ _ _ _ _ target_library
    apply segments _ _ _ _ root
    · intro _ _ h; cases h
    refine ⟨16, callback_inputs, callback_inputs, True.intro,
      All₂.cons (.int (by intro h; cases h)) .nil, 1,
      ⟨(CallGraph.start 0).here, shared, callback_grants, .carry _ 1 .give⟩, [],
      .head _, ?_, callback_inputs, rfl, rfl, rfl, rfl, True.intro, ?_⟩
    · first | exact ⟨rfl, rfl, rfl, 1, 2, rfl, by decide, rfl⟩
            | exact ⟨rfl, rfl, rfl, 2, 3, rfl, by decide, rfl⟩
    intro k F result
    cases result with
    | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig
    | byValue t v sig hv => cases sig; exact ⟨hv, rfl⟩

def from_site (pc : Nat) (z : Int) :=
  Effects.observe never (decode choices) 80 (CallGraph.start pc) [occupied (.int z)] []

theorem results (z : Int) :
    from_site 0 z = some (.done (.int z) [occupied (.int z)] []) ∧
    from_site 4 z = some (.done (.int 9) [occupied (.int z)] []) := ⟨rfl, rfl⟩

def upgrade : Program := ⟨[(shared, 1), (mutableSig, 2), (shared, 3)], choices.code, fun _ => none⟩

theorem upgrade_rejected (post : Spec) (F : Facts) : ¬ certified upgrade post 0 F := by
  rintro ⟨_, h, step⟩
  exact step _ _ h

end Core0.CallbackInterface

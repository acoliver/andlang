import Pilot.BackfillLastCasesProofs
import Pilot.BackfillSelection
import Pilot.BackfillDropCases

set_option autoImplicit false

namespace Core0.ClosureCases
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases

theorem private_names (n : Nat) (b : Captures.Body) :
    boundb n b = true ↔ Captures.bound n b := by
  induction b <;> simp_all [boundb, Captures.bound]

theorem no_escape (js : List Job) (us : List Captures.Use) :
    usesOf js us = none ↔ Captures.Use.saveClosure ∈ us := by
  induction us with
  | nil => simp [usesOf]
  | cons u us ih =>
    rw [List.mem_cons, ← ih]
    cases u <;> cases h : usesOf js us <;> simp [usesOf, h]

theorem restore_keeps_names (g : Program) (f : Activation) (stack : List Saved)
    (outer : Core2.Scope) (q : Nat) :
    decode g ⟨f, stack, .restore outer q⟩ = .next ⟨rescope f outer, stack, .atPc q⟩ ∧
    (rescope f outer).namesOf = f.namesOf := ⟨rfl, rfl⟩

def change : Option Captures.Body := some (.changeTo 0 [] 9)

def closure (m : mode) (us : List Captures.Use) :=
  graph [.withClosure [(m, x)] change us 1, ret]

def twice := closure .Exclusive [.call, .call]

theorem twice_checks : certified twice restored 0 full := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := [0]) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 9 at hv
  subst v
  refine ⟨[], full, full, rfl, rfl, ⟨⟨x, [0], rfl⟩,
    .via (p := x) (via := [0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  change w = .int 9 at hw
  subst w
  refine ⟨[], full, full, rfl, rfl, ⟨⟨x, [0], rfl⟩,
    .via (p := x) (via := [0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro z _ hz
  exact ⟨hz, rfl⟩

theorem twice_runs : run twice never initial = some (.done (.int 7) [occupied (.int 9)] []) := rfl

theorem unused_bad (post : Value → Facts → Prop) : ¬ certified (closure .Shared []) post 0 full :=
  noCertificate _ post rfl

theorem owner_conflict (post : Value → Facts → Prop) :
    ¬ certified (closure .Exclusive [.readOwner x, .call]) post 0 full :=
  noCertificate _ post rfl

theorem ambient_fallthrough (post : Value → Facts → Prop) :
    ¬ certified (graph [.borrow .Shared (.Owner x) 1,
      .withClosure [] (some (.inspect 0 [])) [.call] 2, ret]) post 0 full :=
  noCertificate _ post rfl

def unrelated (q : Nat) : Node := .withClosure [] none [.call] q

def gap := graph [.perform watch 1, .perform clear 2, unrelated 3, .perform (.touch 0) 4, ret]

def forged := graph [.perform watch 1, .perform (.last 0) 2, .perform clear 3,
  unrelated 4, .perform (.touch 0) 5, ret]

theorem closure_gap (post : Value → Facts → Prop) : ¬ certified gap post 0 full :=
  noCertificate _ post rfl

theorem closure_lie (post : Value → Facts → Prop) : ¬ certified forged post 0 full :=
  noCertificate _ post rfl

theorem through_closure : certified (graph [.perform watch 1, unrelated 2, .perform (.touch 0) 3,
    .perform (.last 0) 4, .perform clear 5, ret]) restored 0 full := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 0 at hv
  subst v
  refine ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
    .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  exact ⟨hw, rfl⟩

theorem stored_bad (post : Value → Facts → Prop) :
    ¬ certified (chain [watch, .alias 7 0, .last 0, clear, .touch 7]) post 0 full :=
  noCertificate _ post rfl

def gap_obligations :=
  PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
    closure_gap reassignmentBad) oneArmBad) stored_bad) savedFallBad)
    savedBreakBad) discriminant) Selection.indexedBad

def combined := graph
  [.openRegion .block 1, .eval (.atom (.lit (.int 0))) (.indexInto 0 x 2),
   .defer [replacePair] 3, .withClosure [(.Shared, fieldPlace .Snd)]
     (some (.inspect 0 [])) [.call] 4,
   .perform (.touch 0) 5, .perform (.last 0) 6, ret]

-- Validate the capture, invoke it, then read the selected first field.
theorem combined_checks : certified combined (fun v F => v = .int 7 ∧ F = pairFacts) 0 pairFacts := by
  apply finiteEntry _ _ _ _ 60
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro i _ hi
  change i = .int 0 at hi
  subst i
  refine ⟨mark true pair, rfl, ⟨mark true pair, rfl, ⟨rfl, rfl⟩⟩,
    ⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl,
    ⟨rfl, .copy (p := fieldPlace .Snd) (via := [0]) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl,
    ⟨rfl, .copy (p := fieldPlace .Snd) (via := [0]) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl,
    ⟨rfl, .copy (p := fieldPlace .Fst) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 7 at hv
  refine ⟨[], pairFacts, pair, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  change w = pairValue at hw
  subst w
  exact ⟨[], pairFacts, pairFacts, rfl, rfl, ⟨⟨x, [], rfl⟩,
    .owner (p := x) (via := []) (old := mark true pair) rfl rfl rfl rfl⟩, hv, rfl⟩

theorem combined_order : DropCases.run DropCases.ordinaryLayout never combined pairStore =
    some (.done (.int 7) pairStore [.evaluated, .destroy 10, .destroy 11, .install,
      .destroy 10, .destroy 11, .retire 0]) := rfl

end Core0.ClosureCases

namespace Core0.ClosureCasesAssumptions
open ClosureCases

def audited :=
  PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
    (PProd.mk (PProd.mk (PProd.mk private_names no_escape) restore_keeps_names)
    twice_checks) unused_bad) owner_conflict) ambient_fallthrough) closure_lie)
    through_closure) gap_obligations) combined_checks) combined_order

end Core0.ClosureCasesAssumptions

import Pilot.BackfillClosureCases

set_option autoImplicit false

namespace Core0.ClosureCases.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases

theorem private_names_type : ∀ (n : Nat) (b : Captures.Body),
    boundb n b = true ↔ Captures.bound n b := private_names

theorem no_escape_type : ∀ (js : List Job) (us : List Captures.Use),
    usesOf js us = none ↔ Captures.Use.saveClosure ∈ us := no_escape

theorem restore_keeps_names_type : ∀ (g : Program) (f : Activation) (stack : List Saved)
    (outer : Core2.Scope) (q : Nat),
    decode g ⟨f, stack, .restore outer q⟩ = .next ⟨rescope f outer, stack, .atPc q⟩ ∧
    (rescope f outer).namesOf = f.namesOf := restore_keeps_names

theorem change_eq : change = some (.changeTo 0 [] 9) := rfl

theorem closure_eq (m : mode) (us : List Captures.Use) : closure m us =
    graph [.withClosure [(m, x)] change us 1, ret] := rfl

theorem twice_eq : twice = closure .Exclusive [.call, .call] := rfl

theorem twice_checks_type : certified twice restored 0 full := twice_checks

theorem twice_runs_type : run twice never initial =
    some (.done (.int 7) [occupied (.int 9)] []) := twice_runs

theorem unused_bad_type : ∀ post : Value → Facts → Prop,
    ¬ certified (closure .Shared []) post 0 full := unused_bad

theorem owner_conflict_type : ∀ post : Value → Facts → Prop,
    ¬ certified (closure .Exclusive [.readOwner x, .call]) post 0 full := owner_conflict

theorem ambient_fallthrough_type : ∀ post : Value → Facts → Prop,
    ¬ certified (graph [.borrow .Shared (.Owner x) 1,
      .withClosure [] (some (.inspect 0 [])) [.call] 2, ret]) post 0 full := ambient_fallthrough

theorem unrelated_eq (q : Nat) : unrelated q = .withClosure [] none [.call] q := rfl

theorem gap_eq : gap = graph [.perform watch 1, .perform clear 2,
    unrelated 3, .perform (.touch 0) 4, ret] := rfl

theorem forged_eq : forged = graph [.perform watch 1, .perform (.last 0) 2, .perform clear 3,
    unrelated 4, .perform (.touch 0) 5, ret] := rfl

theorem closure_gap_type : ∀ post : Value → Facts → Prop, ¬ certified gap post 0 full := closure_gap

theorem closure_lie_type : ∀ post : Value → Facts → Prop, ¬ certified forged post 0 full := closure_lie

theorem through_closure_type : certified (graph [.perform watch 1, unrelated 2,
    .perform (.touch 0) 3, .perform (.last 0) 4, .perform clear 5, ret]) restored 0 full :=
  through_closure

theorem stored_bad_type : ∀ post : Value → Facts → Prop,
    ¬ certified (chain [watch, .alias 7 0, .last 0, clear, .touch 7]) post 0 full := stored_bad

theorem gap_obligations_eq : gap_obligations =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk closure_gap
      LastCases.reassignmentBad) LastCases.oneArmBad) stored_bad) LastCases.savedFallBad)
      LastCases.savedBreakBad) LastCases.discriminant) Selection.indexedBad := rfl

theorem combined_eq : combined = graph [.openRegion .block 1,
    .eval (.atom (.lit (.int 0))) (.indexInto 0 x 2), .defer [replacePair] 3,
    .withClosure [(.Shared, fieldPlace .Snd)] (some (.inspect 0 [])) [.call] 4,
    .perform (.touch 0) 5, .perform (.last 0) 6, ret] := rfl

theorem combined_checks_type : certified combined
    (fun v F => v = .int 7 ∧ F = pairFacts) 0 pairFacts := combined_checks

theorem combined_order_type : DropCases.run DropCases.ordinaryLayout never combined
    pairStore = some (.done (.int 7) pairStore
      [.evaluated, .destroy 10, .destroy 11, .install, .destroy 10, .destroy 11, .retire 0]) :=
  combined_order

theorem audited_eq : ClosureCasesAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
      (PProd.mk (PProd.mk private_names no_escape) restore_keeps_names) twice_checks)
      unused_bad) owner_conflict) ambient_fallthrough) closure_lie) through_closure)
      gap_obligations) combined_checks) combined_order := rfl

end Core0.ClosureCases.Contracts

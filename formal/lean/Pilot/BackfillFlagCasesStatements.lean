import Pilot.BackfillFlagCases

set_option autoImplicit false

namespace Core0.FlagCases.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases
open DropCases (hooked)

theorem live_eq (a b : Int) : live a b = [.record (.int (some a)) (.int (some b))] := rfl
theorem vacant_eq : vacant = [.record (.int none) (.int none)] := rfl

theorem set_type : ∀ (k : Control) (a b : Int), whole k (live a b) := whole.SetFlag
theorem clear_type : ∀ k : Control, whole k vacant := whole.ClearFlag

theorem whole_iff (k : Control) (M : Store) :
    whole k M ↔ (∃ a b, M = live a b) ∨ M = vacant := by
  constructor
  · intro h
    cases h with
    | SetFlag a b => exact .inl ⟨a, b, rfl⟩
    | ClearFlag => exact .inr rfl
  · rintro (⟨a, b, rfl⟩ | rfl)
    · exact .SetFlag k a b
    · exact .ClearFlag k

theorem take_eq : take = .eval (.atom (.move x)) .give := rfl
theorem always_eq : always = graph [take] := rfl
theorem conditional_eq : conditional = graph
    [.eval (.atom (.copyInt (.Owner (fieldPlace .Fst)))) (.test 1 2), take,
     .eval (.atom (.lit pairValue)) .give] := rfl
theorem post_eq : post = fun (v : Value) (_ : Facts) => shape v = pair := rfl

theorem whole_move_type : Flags.finite hooked always post whole (CallGraph.start 0) pairFacts :=
  whole_move

theorem conditional_move_type :
    Flags.finite hooked conditional post whole (CallGraph.start 0) pairFacts := conditional_move

theorem hooked_closed_type : ∀ g : Program, g = always ∨ g = conditional →
    ∃ inv, Flags.closed hooked g post inv whole ∧ inv (CallGraph.start 0) pairFacts := hooked_closed

theorem checked_runs_type : ∀ g : Program, g = always ∨ g = conditional →
    ∀ (a b : Int) (fails : Nat → Bool) (fuel : Nat) (out : Effects.Outcome Control),
    Lifetime.observe fuel hooked fails g (CallGraph.start 0) (live a b) [] = some out →
    out ≠ .wrong := checked_runs

theorem moved_skips_hook_type : DropCases.run hooked never conditional pairStore =
    some (.done pairValue vacant []) := moved_skips_hook

theorem retained_runs_hook_type : DropCases.run hooked never conditional (live 0 4) =
    some (.done pairValue (live 0 4) [.user 8, .destroy 10, .destroy 11, .retire 0]) :=
  retained_runs_hook

theorem retained_can_abort_type : DropCases.run hooked (fun n => 8 == n) conditional (live 0 4) =
    some (.aborted (.hookPanic 8) (live 0 4) [.user 8]) := retained_can_abort

theorem half_rejected_type : ∀ k : Control, ¬ whole k [.record (.int (some 3)) (.int none)] :=
  half_rejected

theorem audited_eq : FlagCasesAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk Flags.step
      Flags.prefixes) hooked_closed) checked_runs) moved_skips_hook) retained_runs_hook)
      retained_can_abort) half_rejected := rfl

end Core0.FlagCases.Contracts

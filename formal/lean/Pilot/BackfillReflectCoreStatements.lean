import Pilot.BackfillReflectCore

set_option autoImplicit false
namespace Core0.ReflectCore.Contracts
open Pilot.Memory CallGraph LowerCore CoreBridge Effects
open Core2 (Statement Kont)

theorem weight_eq (s : Statement) : weight s =
    match s with
    | .seq a b => 2 + weight a + weight b
    | _ => 1 := by cases s <;> rfl

theorem pending_eq (k : Kont) : pending k =
    match k with
    | .next b t => 1 + weight b + pending t
    | _ => 0 := by cases k <;> rfl

theorem rank_eq (c : Core2.Config) : rank c =
    match c with
    | .running _ _ _ _ (.run s k) _ => weight s + pending k
    | _ => 0 := by
  cases c <;> rfl

theorem terminal_eq (r : Core2.Outcome) (out : Effects.Outcome Control) :
    terminal r out = match r with
    | .more _ => False
    | .wrong => Effects.Outcome.wrong = out
    | .done N => Effects.Outcome.done (.unit ()) N [] = out := by cases r <;> rfl

theorem finishes_eq (c : Core2.Config) (out : Effects.Outcome Control) :
    finishes c out = (∃ d, Core2.Reaches c d ∧ terminal (Core2.advance d) out) := rfl

theorem prepend_type : ∀ (c : Core2.Config) (out : Effects.Outcome Control),
    (match Core2.advance c with
    | .more d => finishes d out
    | r => terminal r out) → finishes c out := prepend

theorem seen_eq (g : Program) (out : Effects.Outcome Control) (n : Nat) (k : Control) (M : Store) :
    seen g out n k M = (observe (fun _ => false) (decode g) n k M [] = some out) := rfl

theorem peel_type : ∀ (g : Program) (out : Effects.Outcome Control) (n : Nat) (k : Control) (M : Store),
    seen g out (Nat.succ n) k M →
    match execute (fun _ => false) (decode g k) M [] with
    | .more N log j => observe (fun _ => false) (decode g) n j N log = some out
    | r => r = out := peel

theorem reflect_run_type : ∀ (g : Program) (out : Effects.Outcome Control) (n : Nat)
    (c : Core2.Config) (k : Control) (M : Store),
    Aligned g c k M → seen g out n k M → finishes c out := reflect_run

theorem exact_outcomes_type : ∀ (s : Statement) (g : Program) (pc : Nat) (M : Store)
    (out : Effects.Outcome Control), lower s = some (g,pc) →
    (eventually g out (CallGraph.start pc) M ↔ finishes (initial s M) out) := exact_outcomes

theorem no_terminal_type : ∀ (s : Statement) (g : Program) (pc : Nat) (M : Store),
    lower s = some (g,pc) →
    ((∀ n : Nat, observe (fun _ => false) (decode g) n (CallGraph.start pc) M [] = none) ↔
     (∀ out : Effects.Outcome Control, ¬ finishes (initial s M) out)) := no_terminal

theorem spin_eq : spin = Statement.loop (.atom (.lit (.int 1))) (.seq .skip .skip) := rfl

theorem spinning_eq : spinning = (⟨[], ([halt, .eval (.atom (.lit (.int 1))) (.test 1 0)] :
    List Node).get?, fun _ => none⟩ : Program) := rfl

theorem spin_lower_type : lower spin = some (spinning,1) := spin_lower

theorem spin_forever_type : ∀ (M : Store) (out : Effects.Outcome Control),
    ¬ finishes (initial spin M) out := spin_forever

theorem audited_eq : ReflectCoreAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk reflect_run exact_outcomes) no_terminal)
      spin_lower) spin_forever := rfl

end Core0.ReflectCore.Contracts

namespace Core0.ReflectCore.Controls
open Pilot.Memory CallGraph LowerCore CoreBridge Effects

-- Three steps exhaust the budget just before halt returns the store.
theorem short_budget (M : Store) :
    observe (fun _ => false) (decode (LastCases.graph [halt])) 3 (CallGraph.start 0) M [] = none ∧
    finishes (initial .skip M) (.done (.unit ()) M []) := by
  refine ⟨rfl, ?_⟩
  apply (exact_outcomes .skip (LastCases.graph [halt]) 0 M _ rfl).mp
  exact ⟨4,rfl⟩

theorem not_more (c : Core2.Config) (out : Effects.Outcome Control) :
    ¬ terminal (.more c) out := fun h => h

theorem wrong_is_terminal : terminal .wrong .wrong := rfl

theorem done_exact (M N : Store) (log : Trace) :
    terminal (.done M) (.done (.unit ()) N log) ↔ M = N ∧ log = [] := by
  simp [terminal, eq_comm]

end Core0.ReflectCore.Controls

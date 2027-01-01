import Pilot.BackfillFlags

set_option autoImplicit false

namespace Core0.Flags.Contracts
open Pilot.Memory Pilot.Ownership CallGraph
open Lifetime (Layout permitted requestOf)
open Effects (Trace execute)

theorem refinement_eq : refinement = (Control → Store → Prop) := rfl

theorem valid_eq : valid = fun (L : Layout) (g : Program) (R : refinement) (k : Control) =>
    ∀ M, R k M → permitted L M (requestOf (decode g k)) ∧
      ∀ fails log N t j, execute fails (decode g k) M log = .more N t j → R j N := rfl

theorem closed_eq : closed = fun (L : Layout) (g : Program) (post : Value → Facts → Prop)
    (inv : Control → Facts → Prop) (R : refinement) =>
    Effects.closed post inv (decode g) ∧ ∀ k F, inv k F → valid L g R k := rfl

theorem admitted_state_eq : admitted_state = fun (inv : Control → Facts → Prop)
    (R : refinement) (k : Control) (M : Store) => Effects.typed inv k M ∧ R k M := rfl

theorem step_type : ∀ (L : Layout) (g : Program) (post : Value → Facts → Prop)
    (inv : Control → Facts → Prop) (R : refinement), closed L g post inv R →
    ∀ (fails : Nat → Bool) (k : Control) (M : Store) (log : Trace), admitted_state inv R k M →
    Effects.safe post inv (Lifetime.advance L fails g k M log) ∧
    match Lifetime.advance L fails g k M log with
    | .more N _ j => R j N
    | _ => True := step

theorem prefixes_type : ∀ (L : Layout) (g : Program) (post : Value → Facts → Prop)
    (inv : Control → Facts → Prop) (R : refinement), closed L g post inv R →
    ∀ (fails : Nat → Bool) (fuel : Nat) (k : Control) (M : Store) (log : Trace)
    (out : Effects.Outcome Control), admitted_state inv R k M →
    Lifetime.observe fuel L fails g k M log = some out → Effects.safe post inv out := prefixes

theorem pre_eq (L : Layout) (g : Program) (post : Value → Facts → Prop) (R : refinement)
    (n : Nat) (k : Control) (F : Facts) : pre L g post R n k F =
    match n with
    | 0 => False
    | m+1 => valid L g R k ∧ Effects.checks post (pre L g post R m) (decode g k) F := by
  cases n <;> rfl

theorem finite_eq : finite = fun (L : Layout) (g : Program) (post : Value → Facts → Prop)
    (R : refinement) (k : Control) (F : Facts) => ∃ n, pre L g post R n k F := rfl

theorem finite_closed_type : ∀ (L : Layout) (g : Program) (post : Value → Facts → Prop)
    (R : refinement), closed L g post (finite L g post R) R := finite_closed

end Core0.Flags.Contracts

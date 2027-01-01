import Pilot.BackfillLifetimeProofs

set_option autoImplicit false

namespace Core0.Flags
open Pilot.Memory Pilot.Ownership CallGraph Lifetime
open Effects (typed Trace execute safe checks Outcome)

def refinement := Control → Store → Prop

def valid (L : Layout) (g : Program) (R : refinement) (k : Control) :=
  ∀ M, R k M → permitted L M (requestOf (decode g k)) ∧
    ∀ fails log N t j, execute fails (decode g k) M log = .more N t j → R j N

def closed (L : Layout) (g : Program) (post : Value → Facts → Prop)
    (inv : Control → Facts → Prop) (R : refinement) :=
  Effects.closed post inv (decode g) ∧ ∀ k F, inv k F → valid L g R k

def admitted_state (inv : Control → Facts → Prop) (R : refinement) (k : Control) (M : Store) :=
  typed inv k M ∧ R k M

variable (L : Layout) (g : Program) (post : Value → Facts → Prop)
    (inv : Control → Facts → Prop) (R : refinement)

theorem step (C : closed L g post inv R) (fails : Nat → Bool) (k : Control) (M : Store)
    (log : Trace) (h : admitted_state inv R k M) :
    Effects.safe post inv (Lifetime.advance L fails g k M log) ∧
    match Lifetime.advance L fails g k M log with
    | .more N _ j => R j N
    | _ => True := by
  obtain ⟨F, _, atK⟩ := h.1
  obtain ⟨legal, carry⟩ := C.2 k F atK M h.2
  have sound := Effects.progressPreservation fails C.1 log h.1
  let es := expected L M (requestOf (decode g k))
  have order := drainExact fails M log es (execute fails (decode g k) M)
  simp only [Lifetime.advance, planExact L M _ legal]
  cases e : execute fails (decode g k) M log
  case wrong => rw [e] at sound; exact False.elim sound
  all_goals
    rcases order with commit | ⟨_, _, _, _, _, _, abort⟩
    · rw [commit]
      refine ⟨Effects.progressPreservation fails C.1 _ h.1, ?_⟩
      cases j : execute fails (decode g k) M (log ++ es)
      case more => exact carry _ _ _ _ _ j
      all_goals exact True.intro
    · rw [abort]; exact ⟨True.intro, True.intro⟩

theorem prefixes (C : closed L g post inv R) (fails : Nat → Bool) (fuel : Nat)
    (k : Control) (M : Store) (log : Trace) (out : Effects.Outcome Control)
    (h : admitted_state inv R k M) (e : Lifetime.observe fuel L fails g k M log = some out) :
    Effects.safe post inv out := by
  induction fuel generalizing k M log with
  | zero => cases e
  | succ n ih =>
    have s := step L g post inv R C fails k M log h
    rw [Lifetime.observe] at e
    cases a : Lifetime.advance L fails g k M log <;> rw [a] at e s
    case more => exact ih _ _ _ s e
    all_goals cases e; exact s.1

def pre (layout : Layout) (program : Program) (Q : Value → Facts → Prop) (r : refinement) :
    Nat → Control → Facts → Prop
  | 0, _, _ => False
  | n+1, k, F => valid layout program r k ∧ checks Q (pre layout program Q r n) (decode program k) F

def finite (layout : Layout) (program : Program) (Q : Value → Facts → Prop) (r : refinement)
    (k : Control) (F : Facts) := ∃ n, pre layout program Q r n k F

theorem finite_closed : closed L g post (finite L g post R) R := by
  constructor
  · rintro k F ⟨n, h⟩
    cases n with
    | zero => cases h
    | succ n => exact Effects.widen (fun _ _ hj => ⟨n, hj⟩) h.2
  · rintro k F ⟨n, h⟩
    cases n with
    | zero => cases h
    | succ n => exact h.1

end Core0.Flags

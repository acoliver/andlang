import Pilot.BackfillCallGraphDecoder
import Pilot.BackfillEffectsProofs

set_option autoImplicit false

namespace Core0.CallGraph
open Pilot.Memory

-- The invariant ranges over all controls and facts, independently of fuel,
-- hook failures, the runtime store and the postulated observation.
def certified (g : Program) (post : Value → Facts → Prop) (pc : Nat) (F : Facts) : Prop :=
  ∃ inv : Control → Facts → Prop, inv (start pc) F ∧ Effects.closed post inv (decode g)

theorem graphSafety (g : Program) (post : Value → Facts → Prop) (pc : Nat) (F : Facts)
    (cert : certified g post pc F) (fails : Nat → Bool) (fuel : Nat) (M : Store)
    (out : Effects.Outcome Control) : Matches F M →
    Effects.observe fails (decode g) fuel (start pc) M [] = some out →
    match out with
    | .wrong => False
    | .done v N _ => ∃ G, Matches G N ∧ post v G
    | .aborted r _ _ => Panics.defined r
    | .more _ _ _ => True := by
  intro h run
  obtain ⟨inv, entry, graph⟩ := cert
  have initial : Effects.typed inv (start pc) M := ⟨F, h, entry⟩
  have safe := Effects.allPrefixes graph initial run
  cases out with
  | more => trivial
  | wrong | done | aborted => exact safe

-- Relate the closure decoder's tests to the inherited closure language.
theorem boundbExact (n : Nat) (b : Captures.Body) : boundb n b = true ↔ Captures.bound n b := by
  induction b with
  | inspect | changeTo => simp [boundb, Captures.bound]
  | both a b ha hb => simp [boundb, Captures.bound, ha, hb]

theorem usesOfExact (body : List Job) (us : List Captures.Use) :
    (usesOf body us).isSome = true ↔ Captures.Use.saveClosure ∉ us := by
  induction us with
  | nil => simp [usesOf]
  | cons u rest ih =>
    cases u with
    | saveClosure =>
      cases h : usesOf body rest <;> simp [usesOf, h]
    | call | readOwner | writeOwner =>
      rw [List.mem_cons, not_or]
      cases h : usesOf body rest <;> simp [usesOf, h] at ih ⊢ <;> exact ih

end Core0.CallGraph

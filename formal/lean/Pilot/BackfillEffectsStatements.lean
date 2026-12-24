import Pilot.BackfillEffectsProofs

/- Independent statement contracts for every lemma and theorem in Effects.v. -/
set_option autoImplicit false

namespace Core0.Effects.Statements
open Pilot.Memory Pilot.Ownership

universe u

example : ∀ (F : Facts) (M : Store) (p : place) (G : Facts),
    Matches F M → clearFacts F p = some G →
    ∃ N, clearSlot M p = some N ∧ Matches G N := @clearSound

example : ∀ (b : Nat) (F : Facts) (M : Store),
    Matches F M → Matches (F.take b) (M.take b) := @prefixMatch

example : ∀ (K : Sort u) (fails : Nat → Bool) (post : Value → Facts → Prop)
    (inv : K → Facts → Prop) (op : Effect K) (F : Facts) (M : Store) (log : Trace),
    checks post inv op F → Matches F M → safe post inv (execute fails op M log) :=
  @effectSound

example : ∀ (K : Sort u) (fails : Nat → Bool) (post : Value → Facts → Prop)
    (inv : K → Facts → Prop) (decode : K → Effect K),
    closed post inv decode → ∀ (k : K) (M : Store) (log : Trace),
    typed inv k M → safe post inv (execute fails (decode k) M log) :=
  @progressPreservation

example : ∀ (K : Sort u) (fails : Nat → Bool) (post : Value → Facts → Prop)
    (inv : K → Facts → Prop) (decode : K → Effect K),
    closed post inv decode → ∀ (fuel : Nat) (k : K) (M : Store) (log : Trace) (out : Outcome K),
    typed inv k M → observe fails decode fuel k M log = some out → safe post inv out :=
  @allPrefixes

example : ∀ (K : Sort u) (post : Value → Facts → Prop) (I J : K → Facts → Prop),
    (∀ k F, I k F → J k F) → ∀ (op : Effect K) (F : Facts),
    checks post I op F → checks post J op F := @widen

example : ∀ (K : Sort u) (post : Value → Facts → Prop) (decode : K → Effect K),
    closed post (finite post decode) decode := @finiteClosed

example : ∀ (K : Sort u) (post : Value → Facts → Prop) (decode : K → Effect K)
    (fails : Nat → Bool) (inv : K → Facts → Prop),
    closed post inv decode → ∀ (k : K) (M : Store) (l : Trace) (j : K) (N : Store) (t : Trace),
    Reaches decode fails k M l j N t → typed inv k M →
    typed inv j N ∧ safe post inv (execute fails (decode j) N t) := @reachableSafe

example : ∀ (K : Sort u) (fails : Nat → Bool) (op : Effect K) (M : Store) (l : Trace)
    (why : Panics.Reason) (N : Store) (t : Trace),
    execute fails op M l = .aborted why N t → N = M ∧
    ((op = .panic why ∧ t = l) ∨ ∃ id k, op = .emit (.user id) k ∧ fails id = true ∧
      why = .hookPanic id ∧ t = l ++ [.user id]) := @abortSource

example : Effect (ULift Nat) := .next ⟨0⟩

example : Effect Prop := .next True

example : Outcome Prop := .more [] [] True

end Core0.Effects.Statements

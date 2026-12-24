import Pilot.Origins

namespace Origins

abbrev Edges := List (Op × Nat)
abbrev Graph := Nat → Option Edges
abbrev Invariant := Nat → Env → Prop

structure Certificate (g : Graph) (entry : Nat) (post : Env → Prop) (inv : Invariant) : Prop where
  starts : inv entry []
  closed : (∀ pc e, inv pc e → ∃ es, g pc = some es ∧ (es = [] → post e) ∧
    ∀ a q, (a,q) ∈ es → ∃ f, transfer e a = some f ∧ inv q f)

inductive Walk (g : Graph) : Nat → List Op → Nat → Prop
  | here {pc} : Walk g pc [] pc
  | follow {pc es a q xs r} : g pc = some es → (a,q) ∈ es → Walk g q xs r → Walk g pc (a::xs) r

variable {g : Graph} {entry : Nat} {post : Env → Prop} {inv : Invariant}

theorem walkPrefix (cert : Certificate g entry post inv) {pc xs r} (w : Walk g pc xs r)
    (e : Env) (h : inv pc e) : ∃ f, Derives e xs f ∧ inv r f := by
  induction w generalizing e with
  | here => exact ⟨_,.nil,h⟩
  | follow found mem _ ih =>
    obtain ⟨es,eg,_,next⟩ := cert.closed _ _ h
    rw [found] at eg
    cases eg
    obtain ⟨f,tr,valid⟩ := next _ _ mem
    obtain ⟨u,der,last⟩ := ih f valid
    exact ⟨u,.edge tr der,last⟩

theorem witnessSafety (cert : Certificate g entry post inv) {xs r}
    (w : Walk g entry xs r) (c : Clock) (v : Values) :
    ∃ f d u es, g r = some es ∧ inv r f ∧ (es = [] → post f) ∧
      run c v xs = some (d,u) ∧ agrees f d u := by
  obtain ⟨f,der,valid⟩ := walkPrefix cert w _ cert.starts
  obtain ⟨es,found,exit,_⟩ := cert.closed _ _ valid
  obtain ⟨d,u,res,ok⟩ := originSafety der c v (by intro n o h; contradiction)
  exact ⟨f,d,u,es,found,valid,exit,res,ok⟩

end Origins

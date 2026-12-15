import Pilot.Origins

namespace Origins

abbrev Edges := List (Op × Nat)
abbrev Graph := Nat → Option Edges
abbrev Invariant := Nat → Env → Prop

structure Certificate (g : Graph) (entry : Nat) (post : Env → Prop) (inv : Invariant) : Prop where
  starts : inv entry []
  closed : ∀ pc e, inv pc e → ∃ es, g pc = some es ∧ (es = [] → post e) ∧
    ∀ a q, (a,q) ∈ es → ∃ f, transfer e a = some f ∧ inv q f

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

abbrev Code := List Edges
abbrev Table := List (Nat × Env)
def graphOf (code : Code) : Graph := fun pc => code[pc]?
def tableInv (t : Table) : Invariant := fun pc e => (pc,e) ∈ t
def present (t : Table) (pc : Nat) (e : Env) := decide ((pc,e) ∈ t)
def edgeOk (t : Table) (e : Env) (edge : Op × Nat) :=
  match transfer e edge.1 with
  | none => false
  | some f => present t edge.2 f
def rowOk (code : Code) (test : Env → Bool) (t : Table) (row : Nat × Env) :=
  match graphOf code row.1 with
  | none => false
  | some [] => test row.2
  | some es => es.all (edgeOk t row.2)
def validate (code : Code) (start : Nat) (test : Env → Bool) (t : Table) :=
  present t start [] && t.all (rowOk code test t)

theorem edgeExact (t : Table) (e : Env) (a : Op) (q : Nat) :
    edgeOk t e (a,q) = true ↔ ∃ f, transfer e a = some f ∧ (q,f) ∈ t := by
  cases h : transfer e a <;> simp [edgeOk,h,present]

theorem validateExact (code : Code) (start : Nat) (test : Env → Bool) (t : Table) :
    validate code start test t = true ↔
    Certificate (graphOf code) start (fun e => test e = true) (tableInv t) := by
  simp only [validate,Bool.and_eq_true,present,decide_eq_true_eq,List.all_eq_true]
  constructor
  · rintro ⟨init,rows⟩
    refine ⟨init,?_⟩
    intro pc e m
    have ok := rows (pc,e) m
    cases found : graphOf code pc with
    | none => simp [rowOk,found] at ok
    | some es =>
      refine ⟨es,rfl,?_,?_⟩
      · intro eq; subst es; simpa [rowOk,found] using ok
      · intro a q mem
        apply (edgeExact t e a q).mp
        cases es with
        | nil => contradiction
        | cons edge rest =>
          have all : (edge::rest).all (edgeOk t e) = true := by simpa only [rowOk,found] using ok
          exact List.all_eq_true.mp all _ mem
  · intro cert
    refine ⟨cert.starts,?_⟩
    rintro ⟨pc,e⟩ m
    obtain ⟨es,found,exit,next⟩ := cert.closed pc e m
    simp only [rowOk,found]
    cases es with
    | nil => exact exit rfl
    | cons edge rest =>
      apply List.all_eq_true.mpr
      rintro ⟨a,q⟩ mem
      exact (edgeExact t e a q).mpr (next _ _ mem)

theorem validatedSafety {code start test t} (h : validate code start test t = true)
    {xs r} (w : Walk (graphOf code) start xs r) (c : Clock) (v : Values) :
    ∃ f d u es, graphOf code r = some es ∧ (r,f) ∈ t ∧ (es = [] → test f = true) ∧
      run c v xs = some (d,u) ∧ agrees f d u :=
  witnessSafety ((validateExact _ _ _ _).mp h) w c v
end Origins

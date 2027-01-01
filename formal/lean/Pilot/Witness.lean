import Pilot.WitnessCore

namespace Origins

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

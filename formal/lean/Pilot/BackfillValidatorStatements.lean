import Pilot.BackfillValidator

set_option autoImplicit false

namespace Origins.ValidatorContracts

theorem code_eq : Code = List (List (Op × Nat)) := rfl
theorem graph_of_eq (g : Code) (p : Nat) : graphOf g p = g[p]? := rfl
theorem row_eq : Row = (Nat × Env) := rfl
theorem table_eq : Table = List Row := rfl
theorem table_invariant_eq (t : Table) (p : Nat) (e : Env) : tableInv t p e ↔ (p,e) ∈ t := Iff.rfl

theorem row_decision_eq (x y : Row) : rowEq x y = (inferInstance : Decidable (x = y)) := rfl

theorem present_eq (t : Table) (p : Nat) (e : Env) :
    present t p e = (let _ : DecidableEq Row := rowEq; decide ((p,e) ∈ t)) := rfl

theorem edge_ok_eq (t : Table) (e : Env) (a : Op) (q : Nat) :
    edgeOk t e (a,q) = match transfer e a with
      | none => false
      | some f => present t q f := rfl

theorem row_ok_eq (g : Code) (post : Env → Bool) (t : Table) (p : Nat) (e : Env) :
    rowOk g post t (p,e) = match graphOf g p with
      | none => false
      | some [] => post e
      | some es => es.all (edgeOk t e) := rfl

theorem validate_eq (g : Code) (entry : Nat) (post : Env → Bool) (t : Table) :
    validate g entry post t = (present t entry [] && t.all (rowOk g post t)) := rfl

theorem present_exact_type : ∀ t p e, present t p e = true ↔ (p,e) ∈ t := presentExact

theorem edge_exact_type : ∀ t e a q, edgeOk t e (a,q) = true ↔
    ∃ f, transfer e a = some f ∧ (q,f) ∈ t := edgeExact

theorem validate_exact_type : ∀ g entry post t, validate g entry post t = true ↔
    Certificate (graphOf g) entry (fun e => post e = true) (tableInv t) := validateExact

theorem validated_safety_type : ∀ g entry post t, validate g entry post t = true →
    ∀ xs r, Walk (graphOf g) entry xs r → ∀ c v,
    ∃ f d w es, graphOf g r = some es ∧ (r,f) ∈ t ∧ (es = [] → post f = true) ∧
      run c v xs = some (d,w) ∧ agrees f d w := @validatedSafety

open ValidatorCases

theorem p_eq : p = (0,[]) := rfl
theorem loan_eq : loan = Origin.loan p := rfl
theorem clean_eq (e : Env) : clean e = (match e with | [] => true | _ :: _ => false) := by
  cases e <;> rfl

theorem choices_eq : choices =
    [[(.bind 0 .scalar,1),(.bind 0 loan,1)],[(.use 0,1),(.last 0,2)],[(.write p,3)],[]] := rfl

theorem rows_eq : rows = [(0,[]),(1,[(0,.scalar)]),(1,[(0,loan)]),(2,[]),(3,[])] := rfl

-- Compare the inputs before the two closed computations reduce to the same outcome.
theorem loop_join_type : validate choices 0 clean rows = true := by
  with_reducible apply loop_join

theorem omitted_predecessor_type :
    validate choices 0 clean [(0,[]),(1,[(0,.scalar)]),(2,[]),(3,[])] = false := by
  with_reducible apply omitted_predecessor

theorem missing_back_state_type :
    validate [[(.bind 0 loan,0)]] 0 clean [(0,[])] = false := by
  with_reducible apply missing_back_state

theorem wrong_exit_type : validate [[(.bind 0 loan,1)],[]] 0 clean
    [(0,[]),(1,[(0,loan)])] = false := by
  with_reducible apply wrong_exit

theorem dangling_type : validate [[(.pass,1)]] 0 clean [(0,[]),(1,[])] = false := by
  with_reducible apply dangling

theorem unknown_type : validate [[(.unknown,0)]] 0 clean [(0,[])] = false := by
  with_reducible apply unknown

theorem empty_forgery_type : validate [[]] 0 clean [] = false := by
  with_reducible apply empty_forgery

end Origins.ValidatorContracts

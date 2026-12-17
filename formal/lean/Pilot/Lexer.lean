import Pilot.Generated

namespace Pilot
set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

def matchesByte (xs : List Nat) (i b : Nat) : Bool := xs[i]? == some b

-- Evaluate only the exported program. Keep input data fully symbolic.
theorem exactClause (xs : List Nat) (i b : Nat) (r checks : Bool) (fuel : Nat) :
    predicate_run (fuel+3) checks byte_is_ensures_0 xs i b r =
      .returned (r == matchesByte xs i b) := by
  by_cases h : i < xs.length
  · simp [predicate_run, init, runBlock, exec, put, bindArgs, byte_is_ensures_0,
      h, List.getElem?_eq_getElem h, eqValue, matchesByte] <;> cases r <;> rfl
  · simp [predicate_run, init, runBlock, exec, put, bindArgs, byte_is_ensures_0,
      h, List.getElem?_eq_none (Nat.le_of_not_lt h), eqValue, matchesByte] <;> cases r <;> rfl

theorem bodyExact (xs : List Nat) (i b : Nat) (checks : Bool) (fuel : Nat) :
    body_run (fuel+9) checks byte_is byte_is_ensures_0 xs i b =
      .returned (matchesByte xs i b) := by
  cases checks <;> by_cases h : i < xs.length
  all_goals
    try have hn := Nat.le_of_not_lt h
  all_goals
    simp (config := { maxSteps := 60000 }) [body_run, init, runBlock, exec, put, bindArgs, byte_is, byte_is_ensures_0,
      h, eqValue, matchesByte, List.getElem?_eq_none, List.getElem?_eq_getElem, *] <;> try rfl

theorem clauseAll (xs : List Nat) (i b : Nat) (r checks : Bool) (fuel : Nat) :
    predicate_run fuel checks byte_is_ensures_0 xs i b r = .timeout ∨
    predicate_run fuel checks byte_is_ensures_0 xs i b r =
      .returned (r == matchesByte xs i b) := by
  match fuel with
  | 0 => exact .inl rfl
  | 1 | 2 =>
    by_cases h : i < xs.length
    · simp [predicate_run, init, runBlock, exec, put, bindArgs, byte_is_ensures_0,
        h, List.getElem?_eq_getElem h, eqValue]
    · simp [predicate_run, init, runBlock, exec, put, bindArgs, byte_is_ensures_0, h, eqValue, matchesByte, List.getElem?_eq_none (Nat.le_of_not_lt h)] <;> cases r <;> rfl
  | n+3 => exact .inr (exactClause xs i b r checks n)

theorem uniqueResult (xs : List Nat) (i b : Nat) (r : Bool) (checks : Bool) (fuel : Nat)
    (accepted : predicate_run fuel checks byte_is_ensures_0 xs i b r = .returned true) :
    r = matchesByte xs i b := by
  have either := clauseAll xs i b r checks fuel
  rw [accepted] at either
  simp at either
  exact either

theorem determination (xs : List Nat) (i b : Nat) (r t c d : Bool) (m n : Nat)
    (h : predicate_run m c byte_is_ensures_0 xs i b r = .returned true)
    (k : predicate_run n d byte_is_ensures_0 xs i b t = .returned true) :
    r = t := (uniqueResult xs i b r c m h).trans (uniqueResult xs i b t d n k).symm

theorem bodyAll (xs : List Nat) (i b : Nat) (checks : Bool) (fuel : Nat) :
    body_run fuel checks byte_is byte_is_ensures_0 xs i b = .timeout ∨
    body_run fuel checks byte_is byte_is_ensures_0 xs i b =
      .returned (matchesByte xs i b) := by
  match fuel with
  | n+9 => exact .inr (bodyExact xs i b checks n)
  | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 =>
    cases checks <;> by_cases h : i < xs.length
    all_goals
      try have hn := Nat.le_of_not_lt h
    all_goals
      simp (config := { maxSteps := 60000 }) [body_run, init, runBlock, exec, put, bindArgs,
        byte_is, byte_is_ensures_0, h, eqValue, matchesByte, List.getElem?_eq_none,
        List.getElem?_eq_getElem, *] <;> try rfl

theorem ensuresOnReturn (xs : List Nat) (i b : Nat) (checks result : Bool) (fuel : Nat)
    (done : body_run fuel checks byte_is byte_is_ensures_0 xs i b = .returned result) :
    predicate_run 3 checks byte_is_ensures_0 xs i b result = .returned true := by
  have resultEq := bodyAll xs i b checks fuel
  rw [done] at resultEq
  simp at resultEq
  rw [exactClause xs i b result checks 0, resultEq]
  simp
end Pilot

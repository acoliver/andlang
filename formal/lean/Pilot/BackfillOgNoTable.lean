import Pilot.BackfillOgData

set_option autoImplicit false

namespace Core0.OgNoTable
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff GraphApply GraphCapture GraphClosure GraphNames GraphJobs GraphCheck GraphForward GraphScope GraphRegion GraphView GraphPrivate

def rejected (g : Program) : Prop :=
  ∀ ifc own ph evidence pc start main_rows result after,
    validate10 g ifc own ph evidence pc start main_rows result after = false

theorem bad_frame (g : Program) (fn : Nat) :
    (∀ (own : Nat → Option (Nat × Nat)) (ph : List (Core2.Definition × Nat)) (rows : List Row8),
      match g.functions[fn]? with
      | some (d,entry) => validate9_fn (inst g own ph) d entry rows = false
      | none => False) → rejected g := by
  intro bad ifc own ph evidence pc start main_rows result after
  apply Bool.eq_false_iff.mpr
  intro checked
  simp only [validate10, Bool.and_eq_true, beq_iff_eq] at checked
  obtain ⟨⟨⟨⟨len,checks⟩,_⟩,_⟩,_⟩ := checked
  cases e : g.functions[fn]? with
  | none =>
    have h := bad own ph []
    rw [e] at h
    exact h
  | some f =>
    obtain ⟨d,q⟩ := f
    obtain ⟨rows,hr⟩ := inCombineLeft _ _ (d,q) (List.mem_iff_getElem?.mpr ⟨fn,e⟩) len.symm
    have ok := (Bool.and_eq_true _ _).mp (List.all_eq_true.mp checks _ hr)
    have h := bad own ph rows
    rw [e] at h
    change validate9_fn (inst g own ph) d q rows = false at h
    exact Bool.noConfusion (ok.1.symm.trans h)

theorem first_needed (a b : Bool) : (if a then b else false) = true → a = true := by
  cases a <;> simp

theorem moved : rejected OgMoved.g := by
  apply bad_frame _ 1
  intro own ph rows
  apply Bool.eq_false_iff.mpr
  intro checked
  have both := (Bool.and_eq_true _ _).mp checked
  have node := List.all_eq_true.mp both.2
  have h := node _ (present8In _ _ _ _ _ both.1)
  with_unfolding_all change (present8 rows 4 [(.record (.int false) (.int false)), (.int false), (.int false)] [((.lOpen .block), [])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 5 [(.record (.int false) (.int false)), (.int false), (.int false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 6 [(.record (.int true) (.int true)), (.int false), (.int false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 7 [(.record (.int true) (.int true)), (.int false), (.int false)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgMoved.g own ph).code 7 = some (.eval (.call 0 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 8)) := by rfl
  have fn := instFun OgMoved.g own ph 0 ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 8 [(.record (.int false) (.int false)), (.int true), (.int false)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 9 [(.record (.int false) (.int false)), (.int true), (.int false)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgMoved.g own ph).code 9 = some (.eval (.call 0 [(.takeMove (0, []))]) (.store (.Owner (2, [])) 10)) := by rfl
  have fn := instFun OgMoved.g own ph 0 ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change false = true at h
  contradiction

theorem branch_moved : rejected OgBranchMoved.g := by
  apply bad_frame _ 1
  intro own ph rows
  apply Bool.eq_false_iff.mpr
  intro checked
  have both := (Bool.and_eq_true _ _).mp checked
  have node := List.all_eq_true.mp both.2
  have h := node _ (present8In _ _ _ _ _ both.1)
  with_unfolding_all change (present8 rows 4 [(.record (.int false) (.int false)), (.int false)] [((.lOpen .block), [])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 5 [(.record (.int false) (.int false)), (.int false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 6 [(.record (.int true) (.int true)), (.int false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 7 [(.record (.int true) (.int true)), (.int false)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 8 [(.record (.int true) (.int true)), (.int true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgBranchMoved.g own ph).code 8 = some (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeLiteral (.int (0)))]) (.test 9 12)) := by rfl
  have fn := instFun OgBranchMoved.g own ph 2 ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 9 [(.record (.int true) (.int true)), (.int true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) && present8 rows 12 [(.record (.int true) (.int true)), (.int true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := ((Bool.and_eq_true _ _).mp h).1
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 10 [(.record (.int true) (.int true)), (.int true)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgBranchMoved.g own ph).code 10 = some (.eval (.call 0 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 11)) := by rfl
  have fn := instFun OgBranchMoved.g own ph 0 ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 11 [(.record (.int false) (.int false)), (.int true)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 12 [(.record (.int false) (.int false)), (.int true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgBranchMoved.g own ph).code 12 = some (.eval (.call 0 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 13)) := by rfl
  have fn := instFun OgBranchMoved.g own ph 0 ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change false = true at h
  contradiction

theorem loop_moved : rejected OgLoopMoved.g := by
  apply bad_frame _ 1
  intro own ph rows
  apply Bool.eq_false_iff.mpr
  intro checked
  have both := (Bool.and_eq_true _ _).mp checked
  have node := List.all_eq_true.mp both.2
  have h := node _ (present8In _ _ _ _ _ both.1)
  with_unfolding_all change (present8 rows 4 [(.record (.int false) (.int false)), (.int false)] [((.lOpen .block), [])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 5 [(.record (.int false) (.int false)), (.int false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 6 [(.record (.int true) (.int true)), (.int false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 7 [(.record (.int true) (.int true)), (.int false)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 8 [(.record (.int true) (.int true)), (.int true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 9 [(.record (.int true) (.int true)), (.int true)] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgLoopMoved.g own ph).code 9 = some (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeLiteral (.int (2)))]) (.test 10 14)) := by rfl
  have fn := instFun OgLoopMoved.g own ph 2 ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 10 [(.record (.int true) (.int true)), (.int true)] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) && present8 rows 14 [(.record (.int true) (.int true)), (.int true)] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := ((Bool.and_eq_true _ _).mp h).1
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 11 [(.record (.int true) (.int true)), (.int true)] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgLoopMoved.g own ph).code 11 = some (.eval (.call 0 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 12)) := by rfl
  have fn := instFun OgLoopMoved.g own ph 0 ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 12 [(.record (.int false) (.int false)), (.int true)] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 13 [(.record (.int false) (.int false)), (.int true)] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 8 [(.record (.int false) (.int false)), (.int true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 9 [(.record (.int false) (.int false)), (.int true)] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgLoopMoved.g own ph).code 9 = some (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeLiteral (.int (2)))]) (.test 10 14)) := by rfl
  have fn := instFun OgLoopMoved.g own ph 2 ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 10 [(.record (.int false) (.int false)), (.int true)] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) && present8 rows 14 [(.record (.int false) (.int false)), (.int true)] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := ((Bool.and_eq_true _ _).mp h).1
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 11 [(.record (.int false) (.int false)), (.int true)] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgLoopMoved.g own ph).code 11 = some (.eval (.call 0 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 12)) := by rfl
  have fn := instFun OgLoopMoved.g own ph 0 ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change false = true at h
  contradiction

end Core0.OgNoTable

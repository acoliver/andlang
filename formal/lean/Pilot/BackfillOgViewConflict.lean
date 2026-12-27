import Pilot.BackfillOgNoTable

set_option autoImplicit false

namespace Core0.OgViewConflict
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff GraphApply GraphCapture GraphClosure GraphNames GraphJobs GraphCheck GraphForward GraphScope GraphRegion GraphView GraphPrivate

def impossible (g : Program) : Prop :=
  ∀ ifc own ph tables pc facts top result post,
    validate10 g ifc own ph tables pc facts top result post = false

theorem first_frame (g : Program) (d : Core2.Definition) (entry : Nat)
    (tail : List (Core2.Definition × Nat)) :
    g.functions = (d,entry) :: tail →
    (∀ own ph rows, validate9_fn (inst g own ph) d entry rows = false) → impossible g := by
  intro eq bad
  apply OgNoTable.bad_frame g 0
  intro own ph rows
  rw [eq]
  simpa only [List.getElem?_cons_zero] using bad own ph rows

theorem required_left (a b : Bool) : (if a then b else false) = true → a = true := by
  cases a <;> simp

theorem reassign_write : impossible OgPairReassignBad.g := by
  apply first_frame OgPairReassignBad.g (.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ())))))  1 [((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14)] (by rfl)
  intro own ph rows
  apply Bool.eq_false_iff.mpr
  intro checked
  have both := (Bool.and_eq_true _ _).mp checked
  have node := List.all_eq_true.mp both.2
  have h := node _ (present8In _ _ _ _ _ both.1)
  with_unfolding_all change (present8 rows 2 [(.int false), (.unit false), (.int false)] [((.lOpen .block), [])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 3 [(.int false), (.unit false), (.int false)] [((.lOpen .block), [(.retireLocal 2)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 4 [(.int false), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 2)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 5 [(.int false), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairReassignBad.g own ph).code 5 = some (.eval (.call 1 []) (.store (.Owner (0, [])) 6)) := by rfl
  have fn := instFun OgPairReassignBad.g own ph 1 ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 6 [(.int true), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 7 [(.int true), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (2, []))))], [(1, [])]), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 8 [(.int true), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairReassignBad.g own ph).code 8 = some (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 9)) := by rfl
  have fn := instFun OgPairReassignBad.g own ph 2 ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change false = true at h
  contradiction

theorem alias_write : impossible OgPairAliasBad.g := by
  apply first_frame OgPairAliasBad.g (.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ())))))  1 [((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19)] (by rfl)
  intro own ph rows
  apply Bool.eq_false_iff.mpr
  intro checked
  have both := (Bool.and_eq_true _ _).mp checked
  have node := List.all_eq_true.mp both.2
  have h := node _ (present8In _ _ _ _ _ both.1)
  with_unfolding_all change (present8 rows 2 [(.int false), (.unit false), (.unit false), (.int false)] [((.lOpen .block), [])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 3 [(.int false), (.unit false), (.unit false), (.int false)] [((.lOpen .block), [(.retireLocal 3)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 4 [(.int false), (.unit false), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 3)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 5 [(.int false), (.unit false), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairAliasBad.g own ph).code 5 = some (.eval (.call 1 []) (.store (.Owner (0, [])) 6)) := by rfl
  have fn := instFun OgPairAliasBad.g own ph 1 ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 6 [(.int true), (.unit false), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 7 [(.int true), (.unit false), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 8 [(.int true), (.unit false), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 9 [(.int true), (.unit false), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, [])))), (2, (.loan (.loc (0, []))))], [(2, []), (1, [])]), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 10 [(.int true), (.unit false), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, [])))), (2, (.loan (.loc (0, []))))], [(1, []), (2, [])]), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairAliasBad.g own ph).code 10 = some (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 11)) := by rfl
  have fn := instFun OgPairAliasBad.g own ph 2 ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change false = true at h
  contradiction

theorem field_write : impossible OgPairFieldsBad.g := by
  apply first_frame OgPairFieldsBad.g (.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ())))))  1 [((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14)] (by rfl)
  intro own ph rows
  apply Bool.eq_false_iff.mpr
  intro checked
  have both := (Bool.and_eq_true _ _).mp checked
  have node := List.all_eq_true.mp both.2
  have h := node _ (present8In _ _ _ _ _ both.1)
  with_unfolding_all change (present8 rows 2 [(.record (.int false) (.int false)), (.unit false), (.int false)] [((.lOpen .block), [])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 3 [(.record (.int false) (.int false)), (.unit false), (.int false)] [((.lOpen .block), [(.retireLocal 2)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 4 [(.record (.int false) (.int false)), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 2)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 5 [(.record (.int false) (.int false)), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairFieldsBad.g own ph).code 5 = some (.eval (.call 1 []) (.store (.Owner (0, [.Fst])) 6)) := by rfl
  have fn := instFun OgPairFieldsBad.g own ph 1 ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 6 [(.record (.int true) (.int false)), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairFieldsBad.g own ph).code 6 = some (.eval (.call 1 []) (.store (.Owner (0, [.Snd])) 7)) := by rfl
  have fn := instFun OgPairFieldsBad.g own ph 1 ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 7 [(.record (.int true) (.int true)), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 8 [(.record (.int true) (.int true)), (.unit false), (.int true)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairFieldsBad.g own ph).code 8 = some (.eval (.call 2 [(.lend (.Owner (0, [.Fst])))]) (.ignore 9)) := by rfl
  have fn := instFun OgPairFieldsBad.g own ph 2 ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change false = true at h
  contradiction

theorem payload_write : impossible OgPairCopyPayloadBad.g := by
  apply first_frame OgPairCopyPayloadBad.g (.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.int ()))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ())))))  1 [((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17)] (by rfl)
  intro own ph rows
  apply Bool.eq_false_iff.mpr
  intro checked
  have both := (Bool.and_eq_true _ _).mp checked
  have node := List.all_eq_true.mp both.2
  have h := node _ (present8In _ _ _ _ _ both.1)
  with_unfolding_all change (present8 rows 2 [(.record (.int false) (.record (.unit false) (.int false))), (.unit false)] [((.lOpen .block), [])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 3 [(.record (.int false) (.record (.unit false) (.int false))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 4 [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairCopyPayloadBad.g own ph).code 4 = some (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd])) 5)) := by rfl
  have fn := instFun OgPairCopyPayloadBad.g own ph 1 ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 5 [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairCopyPayloadBad.g own ph).code 5 = some (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 6 13)) := by rfl
  have fn := instFun OgPairCopyPayloadBad.g own ph 2 ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 6 [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) && present8 rows 13 [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := ((Bool.and_eq_true _ _).mp h).1
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 7 [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 8 [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change false = true at h
  contradiction

theorem arm_write : impossible OgPairMatchArmBad.g := by
  apply first_frame OgPairMatchArmBad.g (.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ())))))  1 [((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26)] (by rfl)
  intro own ph rows
  apply Bool.eq_false_iff.mpr
  intro checked
  have both := (Bool.and_eq_true _ _).mp checked
  have node := List.all_eq_true.mp both.2
  have h := node _ (present8In _ _ _ _ _ both.1)
  with_unfolding_all change (present8 rows 2 [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)] [((.lOpen .block), [])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 3 [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 4 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 5 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairMatchArmBad.g own ph).code 5 = some (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 6)) := by rfl
  have fn := instFun OgPairMatchArmBad.g own ph 1 ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 6 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairMatchArmBad.g own ph).code 6 = some (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 7 18)) := by rfl
  have fn := instFun OgPairMatchArmBad.g own ph 2 ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 7 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) && present8 rows 18 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := ((Bool.and_eq_true _ _).mp h).1
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 8 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 9 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [.Fst])]), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 10 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change false = true at h
  contradiction

theorem pattern_write : impossible OgPairPatternBad.g := by
  apply first_frame OgPairPatternBad.g (.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ())))))  1 [((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24)] (by rfl)
  intro own ph rows
  apply Bool.eq_false_iff.mpr
  intro checked
  have both := (Bool.and_eq_true _ _).mp checked
  have node := List.all_eq_true.mp both.2
  have h := node _ (present8In _ _ _ _ _ both.1)
  with_unfolding_all change (present8 rows 2 [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)] [((.lOpen .block), [])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 3 [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 4 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 5 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairPatternBad.g own ph).code 5 = some (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 6)) := by rfl
  have fn := instFun OgPairPatternBad.g own ph 1 ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 6 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  have code : (inst OgPairPatternBad.g own ph).code 6 = some (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 7 18)) := by rfl
  have fn := instFun OgPairPatternBad.g own ph 2 ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24) (by rfl)
  simp only [node9_ok, node8Ok, code, eval8, eval5Call, fn] at h
  with_unfolding_all change (present8 rows 7 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) && present8 rows 18 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := ((Bool.and_eq_true _ _).mp h).1
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 8 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([], []), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 9 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [.Fst])]), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change (present8 rows 10 [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), []) || false) = true at h
  rw [Bool.or_false] at h
  have h := node _ (present8In _ _ _ _ _ h)
  with_unfolding_all change false = true at h
  contradiction

end Core0.OgViewConflict

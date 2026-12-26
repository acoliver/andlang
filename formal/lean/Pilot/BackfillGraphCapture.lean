import Pilot.BackfillGraphClosureStable
import Pilot.BackfillGraphSelect

set_option autoImplicit false
namespace Core0.GraphCapture
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate GraphClosure
open Core2 (Definition emptyScope calleeLayout)
open CapturePrefix (shapeEqSpec)

def validate9_fn (g : Program) (d : Definition) (entry : Nat) (rows : List Row8) : Bool :=
  present8 rows entry (Core2.entryFacts d) [] no_names && rows.all (node9_ok g d rows (give3Fn d))

theorem validated9_fn (g : Program) (d : Definition) (entry : Nat) (rows : List Row8) :
    validate9_fn g d entry rows = true → functionOk g disj d entry := by
  intro checked P c gs s tail dg inputs sig gr compat
  rw [validate9_fn, Bool.and_eq_true] at checked
  refine ⟨inv9 g d rows P c gs (s :: tail) (give3Fn d),
    .e8 _ _ (.atPc entry _ [] no_names Live.empty (present8In _ _ _ _ _ checked.1) (nrel_empty _ _ _)),
    frame9_stable g d rows P c gs (s :: tail) (give3Fn d) _ _ inputs dg checked.2 ?_ ?_ ?_⟩
  · intro v G X ns give
    unfold give3Fn at give
    split at give <;> try contradiction
    rename_i t ret
    have sh := (shapeEqSpec _ _).mp give
    simp only [returnStep,sig,ret,sh,shapeEqRefl,if_true,route,Effects.checks,frame8,I5,calleeLayout]
    refine ⟨by rw [List.length_append]; exact Nat.le_add_right _ _, ?_⟩
    rw [List.take_left]
    exact .byValue t v (by rw [sig,ret]) sh
  · intro n fs G X ns ok
    have h := ok
    unfold viewOk at h
    split at h <;> try contradiction
    rename_i m t o ret
    simp only [compatible,sig,ret,gr] at compat
    obtain ⟨⟨q,dst⟩,caller⟩ := compat
    obtain ⟨sel,_,_,scopes⟩ := calleeView P c d gs n fs m t o inputs ret ok
    obtain ⟨D,scope⟩ := scopes s.caller.current
    simp only [returnStep,dst,sig,ret,gr,route,Effects.checks,frame8,I5,calleeLayout,Core1.handed,List.take_left]
    refine ⟨by rw [List.length_append]; exact Nat.le_add_right _ _,caller,sel,D,scope,?_⟩
    exact .byView m t o n fs q D (by rw [sig,ret]) dst (by rw [sig]; exact sel)
      (by rw [sig,gr]; exact scope)
  · intro ls ns n fs ok
    have h := ok
    unfold viewOk at h
    split at h <;> try contradiction
    rename_i m t o ret
    obtain ⟨_,_,⟨L,locks⟩,_⟩ := calleeView P c d gs n fs m t o inputs ret ok
    exact ⟨L,by simp only [nodeStep,sig,ret,gr,locks]⟩

def validate9 (g : Program) (evidence : List (List Row8)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row8) (t0 : Ty) (G0 : Facts) : Bool :=
  evidence.length == g.functions.length &&
    (List.zip g.functions evidence).all (fun (f,rows) => validate9_fn g f.1 f.2 rows) &&
    present8 mainRows pc F0 [] no_names &&
    mainRows.all (node9_ok g (mainD t0) mainRows (give3Main t0 G0))

theorem validated9_certified (g : Program) (evidence : List (List Row8)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row8) (t0 : Ty) (G0 : Facts) :
    validate9 g evidence pc F0 mainRows t0 G0 = true → certified g (specOf t0 G0) pc F0 := by
  simp only [validate9,Bool.and_eq_true,beq_iff_eq]
  rintro ⟨⟨⟨len,fns⟩,here⟩,nodes⟩
  apply Modular.link g disj
  · intro d q mem
    obtain ⟨rows,hr⟩ := inCombineLeft _ _ _ mem len.symm
    exact validated9_fn g d q rows (List.all_eq_true.mp fns _ hr)
  · have dg : disjointGrants [] := by simp [disjointGrants]
    refine ⟨inv9 g (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0),
      .e8 _ _ (.atPc pc F0 [] no_names Live.empty (present8In _ _ _ _ _ here) (nrel_empty _ _ _)),
      frame9_stable g (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0) _ _
        (mainInputs t0) dg nodes ?_ ?_ ?_⟩
    · intro v G _ _ give
      simp only [give3Main,Bool.and_eq_true,shapeEqSpec] at give
      exact ⟨give.1,factsEqBSpec _ _ give.2⟩
    · intro n fs G X ns ok
      contradiction
    · intro ls ns n fs ok
      contradiction

end Core0.GraphCapture

import Pilot.BackfillGraphLoopStable
import Pilot.BackfillGraphLoopControls

set_option autoImplicit false
namespace Core0.GraphLoop
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs
open Core2 (Definition emptyScope calleeLayout)
open CapturePrefix (shapeEqSpec)

theorem validated7Fn (g : Program) (d : Definition) (entry : Nat) (rows : List Row7)
    (checked : validate7Fn g d entry rows = true) : functionOk g disj d entry := by
  intro P c gs s tail dg inputs sig gr compat
  rw [validate7Fn,Bool.and_eq_true] at checked
  refine ⟨Frame7.inv7 g d rows P c gs (s :: tail) (give3Fn d), .atPc entry _ [] (present7In _ _ _ _ checked.1),
    frame7Stable g d rows P c gs (s :: tail) (give3Fn d) _ _ inputs dg checked.2 ?_ ?_ ?_⟩
  · intro v G X give
    unfold give3Fn at give
    split at give <;> try contradiction
    rename_i t ret
    have sh := (shapeEqSpec _ _).mp give
    simp only [returnStep,sig,ret,sh,shapeEqRefl,if_true,route,Effects.checks,frame7,I5,calleeLayout]
    refine ⟨by rw [List.length_append]; exact Nat.le_add_right _ _, ?_⟩
    rw [List.take_left]
    exact .byValue t v (by rw [sig,ret]) sh
  · intro n fs G X ok
    have h := ok
    unfold viewOk at h
    split at h <;> try contradiction
    rename_i m t o ret
    simp only [compatible,sig,ret,gr] at compat
    obtain ⟨⟨q,dst⟩,caller⟩ := compat
    obtain ⟨sel,_,_,scopes⟩ := calleeView P c d gs n fs m t o inputs ret ok
    obtain ⟨D,scope⟩ := scopes s.caller.current
    simp only [returnStep,dst,sig,ret,gr,route,Effects.checks,frame7,I5,calleeLayout,Core1.handed,List.take_left]
    refine ⟨by rw [List.length_append]; exact Nat.le_add_right _ _,caller,sel,D,scope,?_⟩
    exact .byView m t o n fs q D (by rw [sig,ret]) dst (by rw [sig]; exact sel)
      (by rw [sig,gr]; exact scope)
  · intro ls n fs ok
    have h := ok
    unfold viewOk at h
    split at h <;> try contradiction
    rename_i m t o ret
    obtain ⟨_,_,⟨L,locks⟩,_⟩ := calleeView P c d gs n fs m t o inputs ret ok
    exact ⟨L,by simp only [nodeStep,sig,ret,gr,locks]⟩

theorem validated7Certified (g : Program) (evidence : List (List Row7)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row7) (t0 : Ty) (G0 : Facts)
    (checked : validate7 g evidence pc F0 mainRows t0 G0 = true) : certified g (specOf t0 G0) pc F0 := by
  simp only [validate7,Bool.and_eq_true,beq_iff_eq] at checked
  obtain ⟨⟨⟨len,fns⟩,here⟩,nodes⟩ := checked
  apply Modular.link g disj
  · intro d q mem
    obtain ⟨rows,hr⟩ := inCombineLeft _ _ _ mem len.symm
    exact validated7Fn g d q rows (List.all_eq_true.mp fns _ hr)
  · have dg : disjointGrants [] := by simp [disjointGrants]
    refine ⟨Frame7.inv7 g (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0),
      .atPc pc F0 [] (present7In _ _ _ _ here),
      frame7Stable g (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0) _ _ (mainInputs t0) dg nodes ?_ ?_ ?_⟩
    · intro v G _ give
      simp only [give3Main,Bool.and_eq_true,shapeEqSpec] at give
      exact ⟨give.1,factsEqBSpec _ _ give.2⟩
    · intro n fs G X ok
      contradiction
    · intro ls n fs ok
      contradiction

namespace Controls

theorem loop_certified : certified loop (specOf intTy B) 0 F0 :=
  validated7Certified loop [] 0 F0 (loopRows [.hook 42]) intTy B loop_accepted

end Controls
end Core0.GraphLoop

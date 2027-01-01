import Pilot.BackfillGraphHandoffStable

set_option autoImplicit false
namespace Core0.GraphHandoff
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate GraphClosure GraphCapture GraphCallback GraphApply
open Core1 (Grant Formals)
open Core2 (Definition Scope inputsOk emptyScope calleeLayout)
open CapturePrefix (shapeEqSpec)

theorem frame11_fn (graph : Program) (d : Definition) (q : Nat) (rows : List Row8)
    (P : Facts) (c : Scope) (gs : List (Option Grant)) (s : Saved) (tail : List Saved) :
    validate11_fn graph d q rows = true → disjointGrants gs → inputsOk P c d gs →
    s.signature = d → s.grants = gs → compatible P s →
    stable graph disj impossible (ResultAt P s tail) (inv11 graph d rows P c gs (s :: tail) (give3Fn d)) := by
  intro checked dg inputs sig gr compat
  rw [validate11_fn, Bool.and_eq_true] at checked
  refine frame11_stable graph d rows P c gs (s :: tail) (give3Fn d) _ _ inputs dg checked.2 ?_ ?_ ?_ ?_ ?_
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
  · intro sc
    unfold scopedb at sc
    split at sc <;> try contradiction
    rename_i t o ret
    obtain ⟨⟨L,locks⟩,n,ns,_,oi,_⟩ := callee_scoped P c d gs t o inputs ret sc
    refine ⟨L,?_,fun f v => by simp only [deliverStep,sig,ret,gr,locks]⟩
    rw [oi,Core1.originLocks] at locks
    split at locks <;> try contradiction
    cases locks
    simp
  · intro v G X ns ok
    unfold scoped_ret11 at ok
    split at ok <;> try contradiction
    rename_i t o ret
    rw [Bool.and_eq_true] at ok
    have sh := (shapeEqSpec _ _).mp ok.1
    simp only [compatible,sig,ret,gr] at compat
    obtain ⟨⟨x,q,dst⟩,caller⟩ := compat
    obtain ⟨_,n,tail',u,oi,hd,sel,scopes⟩ := callee_scoped P c d gs t o inputs ret ok.2
    obtain ⟨D,scope⟩ := scopes s.caller.current
    rw [ret] at hd
    simp only [handStep,sig,ret,dst,oi,sh,shapeEqRefl,if_true,gr,route,Effects.checks,hd,frame8,I5,calleeLayout,List.take_left]
    refine ⟨by rw [List.length_append]; exact Nat.le_add_right _ _,caller,sel,D,scope,?_⟩
    exact .byScoped t o n tail' u v x q D (by rw [sig,ret]) dst sh (by rw [sig]; exact oi)
      (by rw [sig]; exact sel) (by rw [sig,gr]; exact scope)

theorem validated11_fn (g : Program) (d : Definition) (entry : Nat) (rows : List Row8) :
    validate11_fn g d entry rows = true → functionOk g disj d entry := by
  intro checked P c gs s tail dg inputs sig gr compat
  refine ⟨inv11 g d rows P c gs (s :: tail) (give3Fn d),?_,
    frame11_fn g d entry rows P c gs s tail checked dg inputs sig gr compat⟩
  rw [validate11_fn,Bool.and_eq_true] at checked
  exact .e9 _ _ (.e8 _ _ (.atPc entry _ [] no_names Live.empty (present8In _ _ _ _ _ checked.1) (nrel_empty _ _ _)))

variable (g : Program) (ifc : Iface) (own : Nat → Option (Nat × Nat)) (ph : List (Definition × Nat))
local notation "gi" => inst g own ph

theorem lifted_stable11 (d : Definition) (rows : List Row8) (P : Facts) (c : Scope)
    (gs : List (Option Grant)) (stack : List Saved) (give : GraphNested.Kont) (post : Spec) (exit : Pred)
    (fif : Option (Nat × Formals × Ty)) : fcb g ifc fif (incoming stack) →
    rowsCb g ifc own ph fif rows = true → stable gi disj post exit (inv11 gi d rows P c gs stack give) →
    stable g (D10 g ifc) post exit (lifted g gi ifc (inv11 gi d rows P c gs stack give)) := by
  rintro fc checked st k F ⟨j,r,h⟩
  obtain ⟨cs,atRow⟩ := inv11_shape _ _ _ _ _ _ _ _ _ _ h
  refine GraphCallback.lift g gi ifc _ post exit j _ _ F (stepRel g ifc own ph fif k j r ?_ ?_) h (st _ _ h)
  · intro pc e
    obtain ⟨G,ls,nm,mem⟩ := atRow pc e
    exact rowsCbAt g ifc own ph fif rows pc G ls nm checked mem
  · rw [r.2.1,cs]
    exact fc

theorem validated11_fn_cb (d : Definition) (q : Nat) (rows : List Row8) :
    validate11_fn gi d q rows = true → rowsCb g ifc own ph (ifc q) rows = true →
    functionOk g (D10 g ifc) d q := by
  rintro v cb P c gs s tail ⟨dg,dom⟩ inputs sig gr compat
  refine ⟨lifted g gi ifc (inv11 gi d rows P c gs (s :: tail) (give3Fn d)),
    ⟨Modular.entry d q P c gs s tail, rFree g gi ifc _ _ _ rfl,?_⟩,
    lifted_stable11 g ifc own ph d rows P c gs (s :: tail) (give3Fn d) _ _ (ifc q) dom cb
      (frame11_fn gi d q rows P c gs s tail v dg inputs sig gr compat)⟩
  rw [validate11_fn,Bool.and_eq_true] at v
  exact .e9 _ _ (.e8 _ _ (.atPc q _ [] no_names Live.empty (present8In _ _ _ _ _ v.1) (nrel_empty _ _ _)))

theorem validated11_certified (evidence : List (List Row8)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row8) (t0 : Ty) (G0 : Facts) :
    validate11 g ifc own ph evidence pc F0 mainRows t0 G0 = true → certified g (specOf t0 G0) pc F0 := by
  simp only [validate11,Bool.and_eq_true,beq_iff_eq]
  rintro ⟨⟨⟨⟨len,fns⟩,here⟩,nodes⟩,cb⟩
  apply Modular.link g (D10 g ifc)
  · intro d q mem
    obtain ⟨rows,hr⟩ := inCombineLeft _ _ _ mem len.symm
    have h := Bool.and_eq_true _ _ |>.mp (List.all_eq_true.mp fns _ hr)
    exact validated11_fn_cb g ifc own ph d q rows h.1 h.2
  · have dg : disjointGrants [] := by simp [disjointGrants]
    refine ⟨lifted g gi ifc (inv11 gi (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0)),
      ⟨CallGraph.start pc,rFree g gi ifc _ _ _ rfl,
        .e9 _ _ (.e8 _ _ (.atPc pc F0 [] no_names Live.empty (present8In _ _ _ _ _ here) (nrel_empty _ _ _)))⟩,
      lifted_stable11 g ifc own ph (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0) _ _ none
        trivial cb (frame11_stable gi (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0) _ _
          (mainInputs t0) dg nodes ?_ ?_ ?_ ?_ ?_)⟩
    · intro v G _ _ give
      simp only [give3Main,Bool.and_eq_true,shapeEqSpec] at give
      exact ⟨give.1,factsEqBSpec _ _ give.2⟩
    · intro n fs G X ns ok
      contradiction
    · intro ls ns n fs ok
      contradiction

    · intro sc
      contradiction
    · intro v G X ns ok
      contradiction

end Core0.GraphHandoff

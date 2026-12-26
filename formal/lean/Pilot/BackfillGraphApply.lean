import Pilot.BackfillGraphCallbackInst
import Pilot.BackfillGraphCapture

set_option autoImplicit false
namespace Core0.GraphApply
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate GraphClosure GraphCapture GraphCallback
open Core1 (Grant Formals)
open Core2 (Definition Scope inputsOk emptyScope calleeLayout)
open CapturePrefix (shapeEqSpec)

theorem inv9Shape (g : Program) (d : Definition) (rows : List Row8) (P : Facts) (c : Scope)
    (gs : List (Option Grant)) (stack : List Saved) (give : GraphNested.Kont) (k : Control) (F : Facts) :
    inv9 g d rows P c gs stack give k F → k.callers = stack ∧
      ∀ pc, k.doing = .atPc pc → ∃ G ls nm, (((pc,G),ls),nm) ∈ rows := by
  intro h
  cases h <;> try exact ⟨rfl,fun _ e => by contradiction⟩
  rename_i h8
  cases h8 <;> try exact ⟨rfl,fun _ e => by contradiction⟩
  case atPc pc G ls nm ns mem _ =>
    refine ⟨rfl,?_⟩
    intro q e
    cases e
    exact ⟨G,ls,nm,mem⟩
  case select ls mutb n p z q t G nm ns wf rel sel => cases mutb <;> exact ⟨rfl,fun _ e => by contradiction⟩

variable (g : Program) (ifc : Iface) (own : Nat → Option (Nat × Nat)) (ph : List (Definition × Nat))
local notation "gi" => inst g own ph

theorem stepRel (fif : Option (Nat × Formals × Ty)) (k k' : Control) :
    R g gi ifc k k' → (∀ pc, k'.doing = .atPc pc → cbrow g ifc own ph fif pc = true) →
    fcb g ifc fif (incoming k.callers) → effRel g gi ifc k' (decode g k) (decode gi k') := by
  rcases k with ⟨f,st,x⟩
  rcases k' with ⟨f',st',x'⟩
  rintro ⟨hf,hs,hx⟩ rows fc
  change f = f' at hf
  change st = st' at hs
  subst f' st'
  change RPhase g gi ifc x x' at hx
  cases hx with
  | pCompute _ _ _ _ h => exact computeRel g gi ifc _ _ _ _ _ _ h
  | pDeliver _ _ _ h => exact deliverRel g gi ifc _ _ _ _ _ h
  | pGather _ _ _ _ _ _ _ _ _ _ _ sig ok pl h =>
    exact gatherRel g gi ifc (instFun g own ph) _ _ _ _ _ _ _ _ _ _ _ _ _ sig ok pl h
  | pFree x fr =>
    cases x
    · exact atRel g ifc own ph f st _ fif (rows _ rfl) fc
    all_goals
      rw [← freeSame g gi (instRec g own ph) f st _ fr (by intro p e; cases e)]
      exact effRefl g gi ifc _ _ (freeConts g gi ifc f st _ fr (by intro p e; cases e))

def rowsCb (fif : Option (Nat × Formals × Ty)) (rows : List Row8) :=
  rows.all fun r => cbrow g ifc own ph fif r.1.1.1

theorem rowsCbAt (fif : Option (Nat × Formals × Ty)) (rows : List Row8) (pc : Nat)
    (G : Facts) (ls : List LJ) (nm : snm) : rowsCb g ifc own ph fif rows = true →
    (((pc,G),ls),nm) ∈ rows → cbrow g ifc own ph fif pc = true := by
  intro checked mem
  exact List.all_eq_true.mp checked _ mem

theorem liftedStable (d : Definition) (rows : List Row8) (P : Facts) (c : Scope)
    (gs : List (Option Grant)) (stack : List Saved) (give : GraphNested.Kont) (post : Spec) (exit : Pred)
    (fif : Option (Nat × Formals × Ty)) : fcb g ifc fif (incoming stack) →
    rowsCb g ifc own ph fif rows = true → stable gi disj post exit (inv9 gi d rows P c gs stack give) →
    stable g (D10 g ifc) post exit (lifted g gi ifc (inv9 gi d rows P c gs stack give)) := by
  rintro fc checked st k F ⟨j,r,h⟩
  obtain ⟨cs,atRow⟩ := inv9Shape _ _ _ _ _ _ _ _ _ _ h
  refine GraphCallback.lift g gi ifc _ post exit j _ _ F (stepRel g ifc own ph fif k j r ?_ ?_) h (st _ _ h)
  · intro pc e
    obtain ⟨G,ls,nm,mem⟩ := atRow pc e
    exact rowsCbAt g ifc own ph fif rows pc G ls nm checked mem
  · rw [r.2.1,cs]
    exact fc

theorem frame9Fn (graph : Program) (d : Definition) (q : Nat) (rows : List Row8)
    (P : Facts) (c : Scope) (gs : List (Option Grant)) (s : Saved) (tail : List Saved) :
    validate9_fn graph d q rows = true → disjointGrants gs → inputsOk P c d gs →
    s.signature = d → s.grants = gs → compatible P s →
    stable graph disj impossible (ResultAt P s tail) (inv9 graph d rows P c gs (s :: tail) (give3Fn d)) := by
  intro checked dg inputs sig gr compat
  rw [validate9_fn, Bool.and_eq_true] at checked
  refine frame9_stable graph d rows P c gs (s :: tail) (give3Fn d) _ _ inputs dg checked.2 ?_ ?_ ?_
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

theorem validated10Fn (d : Definition) (q : Nat) (rows : List Row8) :
    validate9_fn gi d q rows = true → rowsCb g ifc own ph (ifc q) rows = true →
    functionOk g (D10 g ifc) d q := by
  rintro v cb P c gs s tail ⟨dg,dom⟩ inputs sig gr compat
  refine ⟨lifted g gi ifc (inv9 gi d rows P c gs (s :: tail) (give3Fn d)),
    ⟨Modular.entry d q P c gs s tail, rFree g gi ifc _ _ _ rfl,?_⟩,
    liftedStable g ifc own ph d rows P c gs (s :: tail) (give3Fn d) _ _ (ifc q) dom cb
      (frame9Fn gi d q rows P c gs s tail v dg inputs sig gr compat)⟩
  rw [validate9_fn,Bool.and_eq_true] at v
  exact .e8 _ _ (.atPc q _ [] no_names Live.empty (present8In _ _ _ _ _ v.1) (nrel_empty _ _ _))

def validate10 (evidence : List (List Row8)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row8) (t0 : Ty) (G0 : Facts) : Bool :=
  evidence.length == g.functions.length &&
    (List.zip g.functions evidence).all (fun (f,rows) =>
      validate9_fn gi f.1 f.2 rows && rowsCb g ifc own ph (ifc f.2) rows) &&
    present8 mainRows pc F0 [] no_names &&
    mainRows.all (node9_ok gi (mainD t0) mainRows (give3Main t0 G0)) &&
    rowsCb g ifc own ph none mainRows

theorem validated10Certified (evidence : List (List Row8)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row8) (t0 : Ty) (G0 : Facts) :
    validate10 g ifc own ph evidence pc F0 mainRows t0 G0 = true → certified g (specOf t0 G0) pc F0 := by
  simp only [validate10,Bool.and_eq_true,beq_iff_eq]
  rintro ⟨⟨⟨⟨len,fns⟩,here⟩,nodes⟩,cb⟩
  apply Modular.link g (D10 g ifc)
  · intro d q mem
    obtain ⟨rows,hr⟩ := inCombineLeft _ _ _ mem len.symm
    have h := Bool.and_eq_true _ _ |>.mp (List.all_eq_true.mp fns _ hr)
    exact validated10Fn g ifc own ph d q rows h.1 h.2
  · have dg : disjointGrants [] := by simp [disjointGrants]
    refine ⟨lifted g gi ifc (inv9 gi (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0)),
      ⟨CallGraph.start pc,rFree g gi ifc _ _ _ rfl,
        .e8 _ _ (.atPc pc F0 [] no_names Live.empty (present8In _ _ _ _ _ here) (nrel_empty _ _ _))⟩,
      liftedStable g ifc own ph (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0) _ _ none
        trivial cb (frame9_stable gi (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0) _ _
          (mainInputs t0) dg nodes ?_ ?_ ?_)⟩
    · intro v G _ _ give
      simp only [give3Main,Bool.and_eq_true,shapeEqSpec] at give
      exact ⟨give.1,factsEqBSpec _ _ give.2⟩
    · intro n fs G X ns ok
      contradiction
    · intro ls ns n fs ok
      contradiction

end Core0.GraphApply

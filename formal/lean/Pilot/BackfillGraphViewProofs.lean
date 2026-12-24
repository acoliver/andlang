import Pilot.BackfillGraphView

set_option autoImplicit false
namespace Core0.GraphView
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion
open Core1 (Grant Layout Formals Origins Result NoDup originIndices selector loanMode validOrigin originLocks)
open Core2 (Definition Scope inputsOk returnScope)
open CapturePrefix (shapeEqSpec)

theorem pathsOfComplete (t u : Ty) (fs : path) (get : getFields fs t = some u) : fs ∈ pathsOf t := by
  induction fs generalizing t with
  | nil => cases t <;> simp [pathsOf]
  | cons f fs ih =>
    cases t with
    | int | unit => cases f <;> contradiction
    | record l r =>
      rw [pathsOf]
      apply List.mem_cons_of_mem
      cases f with
      | Fst => exact List.mem_append.mpr (.inl (List.mem_map.mpr ⟨fs,ih l get,rfl⟩))
      | Snd => exact List.mem_append.mpr (.inr (List.mem_map.mpr ⟨fs,ih r get,rfl⟩))

theorem existsbNat (n : Nat) (ns : List Nat) : ns.any (n == ·) = true ↔ n ∈ ns := by
  simp only [List.any_eq_true,beq_iff_eq]
  constructor
  · rintro ⟨x,h,rfl⟩
    exact h
  · exact fun h => ⟨n,h,rfl⟩

theorem selectorBSpec (ps : Formals) (m : mode) (t : Ty) (o : Origins) (n : Nat) (fs : path) :
    selectorB ps m t o n fs = true ↔ selector ps m t o n fs := by
  rw [selectorB,Bool.and_eq_true,existsbNat,selector]
  constructor
  · rintro ⟨mem,h⟩
    split at h <;> try contradiction
    rename_i pm input atN
    split at h <;> try contradiction
    rename_i src loan
    rw [Bool.and_eq_true] at h
    obtain ⟨use,h⟩ := h
    split at h <;> try contradiction
    rename_i u get
    exact ⟨mem,pm,input,src,atN,loan,use,get.trans (congrArg some ((shapeEqSpec _ _).mp h))⟩
  · rintro ⟨mem,pm,input,src,atN,loan,use,get⟩
    exact ⟨mem,by simp only [atN,loan,get,Bool.and_eq_true]; exact ⟨use,shapeEqRefl _⟩⟩

theorem noDupBSpec (ns : List Nat) (ok : noDupB ns = true) : NoDup ns := by
  induction ns with
  | nil => exact .nil
  | cons n ns ih =>
    rw [noDupB,Bool.and_eq_true] at ok
    exact .cons (by simpa using ok.1) (ih ok.2)

theorem validOriginBSpec (ps : Formals) (r : Result) (ok : validOriginB ps r = true) : validOrigin ps r := by
  cases r with
  | owned => trivial
  | view | scopedTree =>
    simp only [validOriginB,Bool.and_eq_true] at ok
    refine ⟨fun h => ?_,noDupBSpec _ ok.1.2,?_⟩
    · have ne := ok.1.1
      rw [h] at ne
      contradiction
    intro i mem
    have b := List.all_eq_true.mp ok.2 _ mem
    unfold borrowedWith at b
    split at b <;> try contradiction
    rename_i pm t atI
    split at b <;> try contradiction
    rename_i src loan
    exact ⟨pm,t,src,atI,loan,b⟩

theorem originLocksReal (I : Layout) (C : Scope) (gsym : List (Option Plan)) (m : mode) (ns : List Nat) :
    originLocks (realG3 I C gsym) m ns = (viewFootprint gsym m ns).map (realL I C) := by
  induction ns with
  | nil => rfl
  | cons n ns ih =>
    rw [originLocks,viewFootprint,ih,realG3,List.getElem?_map]
    cases gsym[n]? with
    | none => rfl
    | some x => cases x <;> cases viewFootprint gsym m ns <;> rfl

theorem originLocksSome (gs : List (Option Grant)) (m : mode) (ns : List Nat)
    (each : ∀ i ∈ ns, ∃ g, gs[i]? = some (some g)) : ∃ L, originLocks gs m ns = some L := by
  induction ns with
  | nil => exact ⟨[],rfl⟩
  | cons n ns ih =>
    obtain ⟨g,atN⟩ := each n (by simp)
    obtain ⟨L,h⟩ := ih fun i mem => each i (List.mem_cons_of_mem _ mem)
    exact ⟨(m,g.target) :: L,by rw [originLocks,atN,h]⟩

section Back
variable (P : Facts) (c : Scope) (d0 : Definition) (gs0 : List (Option Grant))
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0

theorem viewBack (inputs : inputsOk P c d0 gs0) (rows : List Row5) (ls : List Level) (d : Definition)
    (gsym : List (Option Plan)) (G : Facts) (q : Nat) (m : mode) (t : Ty) (o : Origins) (n : Nat) (fs : path)
    (c' : Scope) (ret : d.returns = .view m t o) (cont : viewCont rows ls d gsym G q = true)
    (ent : ∀ x, some x ∈ gsym → entryOk d0 ls x) (sel : selector d.parameters m t o n fs)
    (scope : returnScope (rscope IL CS ls) (realG3 IL CS gsym) d.parameters m o n fs = some c') :
    ∃ sn chn fp, c' = rscope IL CS (.lChild m (sext sn fs) chn fp :: ls) ∧
      ((q,G),.lChild m (sext sn fs) chn fp :: ls) ∈ rows := by
  have allowed := (selectorBSpec _ _ _ _ _ _).mpr sel
  obtain ⟨mem,pm,input,src,atN,_,_,get⟩ := sel
  simp only [viewCont,ret] at cont
  split at cont <;> try contradiction
  rename_i fp foot
  have here := List.all_eq_true.mp cont n mem
  simp only [atN] at here
  split at here <;> try contradiction
  rename_i mn sn chn eq gn
  cases eq
  have row := List.all_eq_true.mp here fs (pathsOfComplete _ _ _ get)
  simp only [allowed,Bool.not_true,Bool.false_or] at row
  refine ⟨sn,chn,fp,?_,present5In _ _ _ _ row⟩
  have v := (ent _ (List.mem_iff_getElem?.mpr ⟨n,gn⟩)).1
  have found := foundValid P c d0 gs0 inputs mn sn v
  simp only [returnScope,Core1.returnScope,originLocksReal,foot] at scope
  simp only [realG3,List.getElem?_map,gn,
    Option.map] at scope
  split at scope <;> try contradiction
  rename_i projected
  split at projected <;> try contradiction
  cases projected
  cases scope
  simp only [rscope,kidGrant,rplaceSext IL CS sn fs found]
  rfl
end Back

theorem calleeGrants (P : Facts) (c : Scope) (d0 : Definition) (gs0 : List (Option Grant)) (i : Nat)
    (inputs : inputsOk P c d0 gs0) (b : borrowedWith d0.parameters .Shared i = true ∨
      (∃ m, borrowedWith d0.parameters m i = true)) :
    ∃ g, gs0[i]? = some (some g) ∧ ∃ pm t src, d0.parameters[i]? = some (pm,t) ∧
      loanMode pm = some src ∧ g.grantMode = src := by
  obtain ⟨m,h⟩ := b.elim (fun h => Exists.intro mode.Shared h) id
  unfold borrowedWith at h
  split at h <;> try contradiction
  rename_i pm t atI
  split at h <;> try contradiction
  rename_i src loan
  obtain ⟨g,_,gi,gm,_⟩ := inputs.2.2 i pm t src atI loan
  exact ⟨g,gi,pm,t,src,atI,loan,gm⟩

theorem calleeView (P : Facts) (c : Scope) (d0 : Definition) (gs0 : List (Option Grant)) (n : Nat)
    (fs : path) (m : mode) (t : Ty) (o : Origins) (inputs : inputsOk P c d0 gs0)
    (ret : d0.returns = .view m t o) (ok : viewOk d0 n fs = true) :
    selector d0.parameters m t o n fs ∧ validOrigin d0.parameters d0.returns ∧
    (∃ L, originLocks gs0 m (originIndices d0.parameters o) = some L) ∧
    ∀ c', ∃ D, returnScope c' gs0 d0.parameters m o n fs = some D := by
  simp only [viewOk,ret,Bool.and_eq_true,selectorBSpec] at ok
  refine ⟨ok.1,by rw [ret]; exact validOriginBSpec _ _ ok.2,?_⟩
  obtain ⟨⟨mem,pm,input,src,atN,loan,use,_⟩,vo⟩ := ok
  simp only [validOriginB,Bool.and_eq_true] at vo
  have grants := fun i h => calleeGrants P c d0 gs0 i inputs (.inr ⟨m,List.all_eq_true.mp vo.2 i h⟩)
  obtain ⟨L,locks⟩ := originLocksSome gs0 m (originIndices d0.parameters o) (by
    intro i h
    obtain ⟨g,gi,_⟩ := grants i h
    exact ⟨g,gi⟩)
  refine ⟨⟨L,locks⟩,?_⟩
  intro c'
  obtain ⟨g,gn,p,u,s,pn,ln,gm⟩ := grants n mem
  rw [atN] at pn
  cases pn
  rw [loan] at ln
  cases ln
  unfold Core1.viewMode at use
  simp only [returnScope,Core1.returnScope,gn,locks,(existsbNat _ _).mpr mem,gm,use,
    Bool.and_self,if_true,Option.map_some]
  exact ⟨_,rfl⟩

end Core0.GraphView

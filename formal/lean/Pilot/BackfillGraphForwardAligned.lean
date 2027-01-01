import Pilot.BackfillGraphForwardReserve

set_option autoImplicit false

namespace Core0.GraphForward
universe u
open Pilot.Memory Pilot.Ownership GraphCall
open Core1 (Layout Grant Passing Formals loanMode lookupGrant permit exclusions)
open Core2 (Definition)

theorem exclusionsMore (L : List Grant) (skip : List Nat) (x n : Nat) (i : intent) (p : place)
    (clear : clear_of i p (exclusions L skip n) = true) :
    clear_of i p (exclusions L (x :: skip) n) = true := by
  induction L generalizing n with
  | nil => rfl
  | cons g L ih =>
    rw [exclusions,clearApp,Bool.and_eq_true] at clear ⊢
    refine ⟨?_,ih _ clear.2⟩
    rw [List.any_cons]
    cases n == x
    · exact clear.1
    · rfl

theorem exclusionsSkipIn (live : List Grant) (skip : List Nat) (s n : Nat) (i : intent) (p : place)
    (ins : s ∈ skip) (clear : ∀ (j : Nat) h, n+j ≠ s → live[j]? = some h → clear_of i p h.footprint = true) :
    clear_of i p (exclusions live skip n) = true := by
  induction live generalizing n with
  | nil => rfl
  | cons g live ih =>
    rw [exclusions,clearApp,Bool.and_eq_true]
    constructor
    · split
      · rfl
      · rename_i missed
        apply clear 0 g _ (by simp)
        intro eq
        apply missed
        exact List.any_eq_true.mpr ⟨s,ins,by simp [← eq]⟩
    · exact ih (n+1) fun j h ne atJ => clear (j+1) h (by omega) (by simpa using atJ)

theorem somesIndex {A : Type u} (l : List (Option A)) (j : Nat) (a : A) (atJ : (somes l)[j]? = some a) :
    ∃ i : Nat, l[i]? = some (some a) ∧ (somes (l.take i)).length = j := by
  induction l generalizing j with
  | nil => simp [somes] at atJ
  | cons x l ih =>
    cases x with
    | none =>
      obtain ⟨i,h,len⟩ := ih j atJ
      exact ⟨i+1,by simpa using h,by simpa [somes] using len⟩
    | some x =>
      cases j with
      | zero => simp [somes] at atJ; exact ⟨0,by simp [atJ],by simp [somes]⟩
      | succ j =>
        rw [somes,List.getElem?_cons_succ] at atJ
        obtain ⟨i,h,len⟩ := ih j atJ
        exact ⟨i+1,by simpa using h,by simp [somes,len]⟩

theorem disjointSomes (gs : List (Option Grant)) (j k : Nat) (a b : Grant) (dis : disjointGrants gs)
    (ne : j ≠ k) (ha : (somes gs)[j]? = some a) (hb : (somes gs)[k]? = some b) : grantCompat a b = true := by
  obtain ⟨u,gu,lu⟩ := somesIndex _ _ _ ha
  obtain ⟨v,gv,lv⟩ := somesIndex _ _ _ hb
  exact dis u v a b (by intro eq; subst v; exact ne (lu.symm.trans lv)) gu gv

theorem authPermit (I : Layout) (C : Core1.Scope) (i : intent) (n : Nat) (fs : path) (p : place) (via : List Nat)
    (auth : Core1.authorize I C i (.Via n fs) = some (p,via)) :
    ∃ k g, lookupGrant C n = some (k,g) ∧ via = k :: g.ancestors ∧ permit C i p via = true := by
  simp only [Core1.authorize] at auth
  split at auth <;> try contradiction
  rename_i k g look
  split at auth <;> try contradiction
  rename_i ok
  cases auth
  exact ⟨k,g,look,rfl,((Bool.and_eq_true _ _).mp ok).2⟩

def readySrc (d : Definition) (G : Facts) (s : Source) (t : Ty) : Bool :=
  match s with
  | .loc q => readyB G q t
  | .param n fs => match d.parameters[n]? with
    | some (_,tn) => match getFields fs tn with
      | some u => shapeEq u t
      | none => false
    | none => false

def aligned2 (d : Definition) (G : Facts) : Formals → List (Option (mode × Source)) → Bool
  | [], [] => true
  | (pm,t) :: ps, o :: gs =>
    (match loanMode pm, o with
      | none, none => true
      | some m, some (m',s) => modeEqB m m' && valid d (m',s) && readySrc d G s t
      | _, _ => false) && aligned2 d G ps gs
  | _, _ => false

theorem aligned2Spec (d : Definition) (G : Facts) (ps : Formals) (gs : List (Option (mode × Source)))
    (n : Nat) (pm : Passing) (t : Ty) (m : mode) (al : aligned2 d G ps gs = true)
    (e : ps[n]? = some (pm,t)) (lm : loanMode pm = some m) :
    ∃ s, gs[n]? = some (some (m,s)) ∧ valid d (m,s) = true ∧ readySrc d G s t = true := by
  induction n generalizing ps gs <;> cases ps <;> cases gs <;> try contradiction
  · rename_i pt ps o gs
    simp at e; subst pt
    cases o with
    | none => simp [aligned2,lm] at al
    | some ms =>
      obtain ⟨m',s⟩ := ms
      cases m <;> cases m' <;> simp [aligned2,lm,modeEqB] at al <;> exact ⟨s,by simp,al.1⟩
  · rename_i ih pt ps o gs
    rw [List.getElem?_cons_succ] at e ⊢
    rw [aligned2,Bool.and_eq_true] at al
    exact ih ps gs al.2 e

theorem somesIn {A : Type u} (l : List (Option A)) (x : A) (h : x ∈ somes l) : some x ∈ l := by
  induction l with
  | nil => contradiction
  | cons a l ih =>
    cases a with
    | none => exact List.mem_cons_of_mem _ (ih h)
    | some y =>
      rw [somes,List.mem_cons] at h
      exact h.elim (fun eq => by simp [eq]) (fun mem => List.mem_cons_of_mem _ (ih mem))

theorem aligned2In (d : Definition) (G : Facts) (ps : Formals) (gs : List (Option (mode × Source)))
    (m : mode) (s : Source) (al : aligned2 d G ps gs = true) (mem : some (m,s) ∈ gs) :
    valid d (m,s) = true ∧ ∃ t, readySrc d G s t = true := by
  induction ps generalizing gs <;> cases gs <;> try contradiction
  rename_i pt ps ih o gs
  obtain ⟨pm,t⟩ := pt
  rw [aligned2,Bool.and_eq_true] at al
  rcases List.mem_cons.mp mem with eq | tail
  · subst o
    cases lm : loanMode pm <;> simp only [lm,Bool.and_eq_true] at al <;> try simp at al
    exact ⟨al.1.1.2,t,al.1.2⟩
  exact ih gs al.2 tail

theorem readyBBound (G : Facts) (q : place) (t : Ty) (rd : readyB G q t = true) : q.1 < G.length := by
  unfold readyB at rd
  split at rd <;> try contradiction
  rename_i a got
  exact getBound _ _ a got
end Core0.GraphForward

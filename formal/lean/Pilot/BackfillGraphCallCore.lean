import Pilot.BackfillGraphCheckProofs

set_option autoImplicit false

namespace Core0.GraphCall
open Pilot.Ownership Pilot.Memory Core1

def shiftL (I : Layout) (S : loans) : loans :=
  S.map fun mq => (mq.1, localPlace I mq.2)

universe u v in
def somes {α : Type u} : List (Option α) → List α
  | [] => []
  | none :: rest => somes rest
  | some x :: rest => x :: somes rest

universe u v in
theorem somesMap {α : Type u} {β : Type v} (f : α → β) (xs : List (Option α)) :
    somes (xs.map (Option.map f)) = (somes xs).map f := by
  induction xs with
  | nil => rfl
  | cons item rest ih =>
    cases item <;> simp [somes, ih]

theorem mayUseOwn (m : mode) : may_use (borrow_intent m) m = true := by
  cases m <;> rfl

theorem overlapsLocal (I : Layout) (p q : place) :
    overlaps (localPlace I p) (localPlace I q) = overlaps p q := by
  unfold overlaps localPlace
  have eq : (I.bottom + p.1 == I.bottom + q.1) = (p.1 == q.1) := by
    by_cases h : p.1 = q.1
    · simp [h]
    · have ne : I.bottom + p.1 ≠ I.bottom + q.1 := fun e => h (Nat.add_left_cancel e)
      rw [(beq_eq_false_iff_ne _ _).mpr ne, (beq_eq_false_iff_ne _ _).mpr h]
  exact congrArg (fun b => b && path_overlap p.2 q.2) eq

theorem clearShift (I : Layout) (i : intent) (q : place) (S : loans) :
    clear_of i (localPlace I q) (shiftL I S) = clear_of i q S := by
  unfold clear_of shiftL
  induction S with
  | nil => rfl
  | cons mq S ih =>
    obtain ⟨m,p⟩ := mq
    simp only [List.map_cons, List.all_cons, overlapsLocal, ih]

theorem clearApp (i : intent) (p : place) (A B : loans) :
    clear_of i p (A ++ B) = (clear_of i p A && clear_of i p B) := by
  unfold clear_of
  induction A with
  | nil => rfl
  | cons a A ih => simp only [List.cons_append, List.all_cons, ih, Bool.and_assoc]

theorem installLive (base : Nat) (gs : List (Option Grant)) : (install base gs).1 = somes gs := by
  induction gs generalizing base with
  | nil => rfl
  | cons g gs ih => cases g <;> simp [install, somes, ih]

theorem installName (base : Nat) (gs : List (Option Grant)) (n : Nat) (g : Grant)
    (atN : gs[n]? = some (some g)) :
    (install base gs).2[n]? = some (some (base + (somes (gs.take n)).length)) ∧
    (somes gs)[(somes (gs.take n)).length]? = some g := by
  induction n generalizing base gs with
  | zero =>
    cases gs with
    | nil => contradiction
    | cons h gs => simp at atN; subst h; simp [install, somes]
  | succ n ih =>
    cases gs with
    | nil => contradiction
    | cons h gs =>
      rw [List.getElem?_cons_succ] at atN
      cases h with
      | none => simpa [install,somes] using ih base gs atN
      | some h =>
        have H := ih (base+1) gs atN
        simpa [install, somes, Nat.add_right_comm base 1, Nat.add_assoc] using H

theorem exclusionsApp (A B : List Grant) (skip : List Nat) (n : Nat) :
    exclusions (A ++ B) skip n = exclusions A skip n ++ exclusions B skip (n + A.length) := by
  induction A generalizing n with
  | nil => rfl
  | cons a A ih =>
    change exclusions (a :: (A ++ B)) skip n = _
    rw [exclusions, exclusions, ih, List.append_assoc, List.length_cons, Nat.add_right_comm n 1, Nat.add_assoc]

theorem exclusionsSkip (live : List Grant) (s n : Nat) (i : intent) (p : place)
    (clear : ∀ (j : Nat) h, n + j ≠ s → live[j]? = some h → clear_of i p h.footprint = true) :
    clear_of i p (exclusions live [s] n) = true := by
  induction live generalizing n with
  | nil => rfl
  | cons g live ih =>
    rw [exclusions, clearApp, Bool.and_eq_true]
    constructor
    · by_cases h : n = s
      · subst n; simp [clear_of]
      · simpa [h] using clear 0 g h (by simp)
    · exact ih (n+1) fun j a ne found => clear (j+1) a (by omega) (by simpa using found)

def shiftg (I : Layout) (mq : mode × place) := lendGrant mq.1 (localPlace I mq.2) []
def shiftG (I : Layout) (gs : List (Option (mode × place))) := gs.map (Option.map (shiftg I))

def symReserve (I : Layout) : Bool → loans → Formals → List Core2.Argument →
    Option (loans × List (Option (mode × place)))
  | _, _, [], [] => some ([],[])
  | first, seen, (pm,_) :: ps, a :: args =>
    match loanMode pm, a with
    | some m, .lend (.Owner q) =>
      if localUsable I (borrow_intent m) q && clear_of (borrow_intent m) q seen then
        match symReserve I false ((m,q) :: seen) ps args with
        | some (L,gs) => some ((Core2.pendingMode first m,q) :: L, some (m,q) :: gs)
        | none => none
      else none
    | none, .takeMove _ | none, .takeLiteral _ =>
      match symReserve I false seen ps args with
      | some (L,gs) => some (L, none :: gs)
      | none => none
    | _, _ => none
  | _, _, _, _ => none

theorem reserveShift (P : Facts) (c : Core2.Scope) (d0 : Core2.Definition) (gs0 : List (Option Grant))
    (first : Bool) (seen : loans) (ps : Formals) (args : List Core2.Argument)
    (L : loans) (gs : List (Option (mode × place))) (inputs : Core2.inputsOk P c d0 gs0)
    (plan : symReserve (Core2.calleeLayout 0 d0) first seen ps args = some (L,gs)) :
    Core2.reserve (Core2.calleeLayout P.length d0) (Core2.calleeScope c gs0) first
      (shiftL (Core2.calleeLayout P.length d0) seen) ps args =
      some (shiftL (Core2.calleeLayout P.length d0) L, shiftG (Core2.calleeLayout P.length d0) gs) := by
  induction ps generalizing first seen args L gs with
  | nil =>
    cases args <;> simp [symReserve] at plan
    obtain ⟨rfl,rfl⟩ := plan
    rfl
  | cons pt ps ih =>
    obtain ⟨pm,t⟩ := pt
    cases args with
    | nil => contradiction
    | cons a args =>
      cases lm : loanMode pm <;> cases a <;> simp only [symReserve, lm] at plan <;> try contradiction
      case some.lend m acc =>
        cases acc with
        | Via => contradiction
        | Owner q =>
          simp only at plan
          split at plan <;> try contradiction
          rename_i ok
          obtain ⟨usable,clear⟩ := Bool.and_eq_true _ _ |>.mp ok
          split at plan <;> try contradiction
          rename_i L' gs' rest
          simp only [Option.some.injEq, Prod.mk.injEq] at plan
          obtain ⟨rfl,rfl⟩ := plan
          have auth := GraphCheck.localAccess P c d0 gs0 (borrow_intent m) q inputs usable
          have recPlan := ih false ((m,q)::seen) args L' gs' rest
          simp only [shiftL, List.map_cons] at recPlan
          simp only [Core2.reserve, lm, auth, clearShift, clear, if_true]
          unfold shiftL
          rw [recPlan]
          rfl
      all_goals
        split at plan <;> try contradiction
        rename_i L' gs' rest
        simp only [Option.some.injEq, Prod.mk.injEq] at plan
        obtain ⟨rfl,rfl⟩ := plan
        simp only [Core2.reserve, lm, ih false seen args L' gs' rest]
        rfl

universe u in
theorem somesNth {A : Type u} (l : List (Option A)) (n : Nat) (x : A) (h : l[n]? = some (some x)) :
    (somes l)[(somes (l.take n)).length]? = some x := by
  induction n generalizing l with
  | zero =>
    cases l with
    | nil => contradiction
    | cons a l => simp at h; subst a; simp [somes]
  | succ n ih =>
    cases l with
    | nil => contradiction
    | cons a l => rw [List.getElem?_cons_succ] at h; cases a <;> simpa [somes] using ih l h

def compat (x y : mode × place) := clear_of (borrow_intent x.1) x.2 [y]

def pairwise : loans → Bool
  | [] => true
  | x :: r => r.all (fun y => compat x y && compat y x) && pairwise r

theorem pairwiseSpec (S : loans) (j k : Nat) (x y : mode × place) (pw : pairwise S = true)
    (ne : j ≠ k) (ex : S[j]? = some x) (ey : S[k]? = some y) : compat x y = true := by
  induction S generalizing j k with
  | nil => simp at ex
  | cons z S ih =>
    simp only [pairwise, Bool.and_eq_true, List.all_eq_true] at pw
    cases j <;> cases k <;> simp only [List.getElem?_cons_zero,List.getElem?_cons_succ] at ex ey
    · exact False.elim (ne rfl)
    · cases Option.some.inj ex
      exact (pw.1 y (List.mem_iff_getElem?.mpr ⟨_,ey⟩)).1
    · cases Option.some.inj ey
      exact (pw.1 x (List.mem_iff_getElem?.mpr ⟨_,ex⟩)).2
    · rename_i j k; exact ih j k pw.2 (by omega) ex ey

def readyB (G : Facts) (q : place) (t : Ty) : Bool :=
  match get G q with
  | some x => GraphCheck.readyTreeB x && shapeEq (shape x) t
  | none => false

def modeEqB : mode → mode → Bool
  | .Shared, .Shared | .Exclusive, .Exclusive => true
  | _, _ => false

def aligned (G : Facts) : Formals → List (Option (mode × place)) → Bool
  | [], [] => true
  | (pm,t) :: ps, o :: gs =>
    (match loanMode pm, o with
    | none, none => true
    | some m, some (m',q) => modeEqB m m' && readyB G q t
    | _, _ => false) && aligned G ps gs
  | _, _ => false

theorem alignedSpec (G : Facts) (ps : Formals) (gs : List (Option (mode × place)))
    (n : Nat) (pm : Passing) (t : Ty) (m : mode) (al : aligned G ps gs = true)
    (e : ps[n]? = some (pm,t)) (lm : loanMode pm = some m) :
    ∃ q, gs[n]? = some (some (m,q)) ∧ readyB G q t = true := by
  induction n generalizing ps gs <;> cases ps <;> cases gs <;> try contradiction
  · rename_i pt ps o gs
    simp at e; subst pt
    cases o with
    | none => simp [aligned, lm] at al
    | some mq =>
      obtain ⟨m',q⟩ := mq
      cases m <;> cases m' <;> simp [aligned, lm, modeEqB] at al <;> exact ⟨q,by simp,al.1⟩
  · rename_i ih pt ps o gs
    rw [List.getElem?_cons_succ] at e ⊢
    rw [aligned, Bool.and_eq_true] at al
    exact ih ps gs al.2 e

def symInputs (d : Core2.Definition) (G : Facts) (gs : List (Option (mode × place))) :=
  aligned G d.parameters gs && pairwise (somes gs) && (somes gs).all (fun mq => decide (mq.2.1 < G.length))

theorem subplaceNil (p : place) : subplace p [] = p := by simp [subplace]

end Core0.GraphCall

import Pilot.BackfillIndex

set_option autoImplicit false

namespace Core2.IndexSoundness
open Pilot.Ownership Pilot.Memory Core2.Index

/- A stored element index does not weaken Core2's protection of its place. -/
theorem maskedAccess {I : Core1.Layout} {C : Core2.Scope} {L : List Core2.Index.Address}
    {i : intent} {a : access} {p q : place} {via : List Nat} {m : mode} {j : Nat}
    (inL : ((m,q),j) ∈ L) (which : i = .Change ∨ m = .Exclusive)
    (auth : Core2.authorize I (Core2.Index.protectMask C L) i a = some (p,via)) :
    overlaps p q = false := by
  apply Core2.authorizedPendingDisjoint which auth
  apply List.mem_append.mpr
  left
  apply List.mem_map.mpr
  exact ⟨((m,q),j), inL, rfl⟩

theorem maskedMove {I : Core1.Layout} {C : Core2.Scope} {L : List Core2.Index.Address}
    {P F G : List Fact} {p : place} {t : Ty} {m : mode} {q : place} {j : Nat}
    (inL : ((m,q),j) ∈ L)
    (typed : Core2.atomType I (Core2.Index.protectMask C L) P F (.move p) t G) :
    overlaps (Core1.localPlace I p) q = false := by
  apply Core2.movingPendingDisjoint typed
  apply List.mem_append.mpr
  left
  apply List.mem_map.mpr
  exact ⟨((m,q),j), inL, rfl⟩

theorem maskNth (L : List Core2.Index.Address) (n : Nat) :
    (Core2.Index.mask L)[n]? =
      (L[n]?).map fun ((m, p), _) => (m, p) := by
  induction L generalizing n with
  | nil => cases n <;> rfl
  | cons a L ih => cases n <;> simp [Core2.Index.mask, ih]

theorem setAtLength (xs : List Int) (i : Nat) (z : Int) :
    (Core2.Index.setAt xs i z).length = xs.length := by
  induction xs generalizing i with
  | nil => cases i <;> rfl
  | cons x xs ih => cases i <;> simp [Core2.Index.setAt, ih]

theorem setAtHere (xs : List Int) (i : Nat) (z : Int)
    (bound : i < xs.length) : (Core2.Index.setAt xs i z)[i]? = some z := by
  induction xs generalizing i with
  | nil => exact (Nat.not_lt_zero _ bound).elim
  | cons x xs ih =>
      cases i with
      | zero => simp [Core2.Index.setAt]
      | succ i =>
          simp only [Core2.Index.setAt, List.getElem?_cons_succ]
          apply ih
          exact Nat.succ_lt_succ_iff.mp bound

theorem otherOffset (xs : List Int) (i j : Nat) (z : Int) (neq : i ≠ j) :
    (Core2.Index.setAt xs i z)[j]? = xs[j]? := by
  induction xs generalizing i j with
  | nil => cases j <;> rfl
  | cons x xs ih =>
      cases i with
      | zero =>
          cases j with
          | zero => exact False.elim (neq rfl)
          | succ j => rfl
      | succ i =>
          cases j with
          | zero => simp [Core2.Index.setAt]
          | succ j =>
              simp only [Core2.Index.setAt, List.getElem?_cons_succ]
              apply ih
              intro same
              apply neq
              exact congrArg Nat.succ same


theorem allowedClear {D : Context} {L : loans} {i : intent} {p : place}
    (ok : allowed D L i p = true) : clear_of i p L = true := by
  unfold allowed at ok
  split at ok
  · rename_i result auth
    obtain ⟨q, via⟩ := result
    obtain ⟨owner, clear⟩ := Core2.authorizeParts auth
    simp only [Core1.authorize, Core1.localPlace, Core1.mainLayout, Nat.zero_add] at owner
    split at owner <;> cases owner
    apply List.all_eq_true.mpr
    intro a mem
    exact List.all_eq_true.mp clear a (List.mem_append.mpr (.inl mem))
  · contradiction

/- Each acquisition is checked against every older view, irrespective of offset. -/
inductive Separated : List Address → Prop where
  | empty : Separated []
  | push {m : mode} {p : place} {i : Nat} {L : List Address} :
      clear_of (borrow_intent m) p (mask L) = true → Separated L →
      Separated (((m,p),i) :: L)

def live (M : Heap) (L : List Address) : Prop :=
  ∀ a ∈ L, a.2 < (M a.1.2).length

def valid (D : Context) (c : Index.Config) : Prop :=
  check D (mask c.views) c.code = true ∧ Separated c.views ∧ live c.mem c.views

theorem overlapSelf (p : place) : overlaps p p = true := by
  suffices h : path_overlap p.2 p.2 = true by simp [overlaps, h]
  induction p.2 with
  | nil => rfl
  | cons f fs ih => cases f <;> exact ih

theorem apart {L : List Address} {m : mode} {q : place} {j : Nat} {i : intent} {p : place}
    (clear : clear_of i p (mask L) = true) (seen : ((m,q),j) ∈ L)
    (which : i = .Change ∨ m = .Exclusive) : overlaps p q = false := by
  apply Core2.pendingChangeDisjoint which clear
  exact List.mem_map.mpr ⟨((m,q),j), seen, rfl⟩

theorem replaceLive {M : Heap} {L : List Address} {p : place} {xs : List Int}
    (alive : live M L) (clear : clear_of .Change p (mask L) = true) :
    live (Core2.Index.put M p xs) L := by
  rintro ⟨⟨m,q⟩,j⟩ seen
  change j < (Core2.Index.put M p xs q).length
  unfold Core2.Index.put
  split
  · subst q
    have bad := apart clear seen (.inl rfl)
    rw [overlapSelf] at bad
    contradiction
  · exact alive _ seen

theorem storeLive {M : Heap} {L : List Address} {p : place} {i : Nat} {z : Int}
    (alive : live M L) : live (Core2.Index.put M p (setAt (M p) i z)) L := by
  rintro ⟨⟨m,q⟩,j⟩ seen
  change j < (Core2.Index.put M p (setAt (M p) i z) q).length
  unfold Core2.Index.put
  split
  · subst q
    rw [setAtLength]
    exact alive _ seen
  · exact alive _ seen

theorem selected {M : Heap} {L : List Address} {n : Nat} {m : mode} {p : place} {i : Nat}
    (alive : live M L) (get : L[n]? = some ((m,p),i)) :
    ∃ z, (M p)[i]? = some z := by
  have bound : i < (M p).length := alive _ (List.mem_iff_getElem?.mpr ⟨n, get⟩)
  exact ⟨_, List.getElem?_eq_getElem bound⟩

/- A bounds result reports the size of the collection in the pre-step heap. -/
def safeStep (D : Context) (args : Inputs) (c : Index.Config) : Prop :=
  match Index.advance args c with
  | .more d => valid D d
  | .done _ _ => True
  | .bounds p i size _ => size ≤ i ∧ size = (c.mem p).length
  | .wrong => False

theorem preserve {D : Context} {args : Inputs} {c : Index.Config}
    (v : valid D c) : safeStep D args c := by
  obtain ⟨M, L, todo, log⟩ := c
  obtain ⟨typed, sep, alive⟩ := v
  simp only at typed sep alive
  unfold safeStep
  cases todo with
  | nil =>
    cases L with
    | nil => exact True.intro
    | cons a L => simp [check, mask] at typed
  | cons op k =>
    cases op <;> simp only [check, Bool.and_eq_true] at typed <;> simp only [Index.advance]
    case bind m p slot =>
      obtain ⟨⟨_, ok⟩, tail⟩ := typed
      cases get : (M p)[args slot]? with
      | none => exact ⟨List.getElem?_eq_none_iff.mp get, rfl⟩
      | some z =>
        refine ⟨tail, .push (allowedClear ok) sep, ?_⟩
        obtain ⟨bound, _⟩ := List.getElem?_eq_some.mp get
        exact List.forall_mem_cons.mpr ⟨bound, alive⟩
    case «end» =>
      cases sep with
      | empty => contradiction
      | push _ rest => exact ⟨typed, rest, (List.forall_mem_cons.mp alive).2⟩
    case copy n =>
      rw [maskNth] at typed
      cases get : L[n]? with
      | none => simp [get] at typed
      | some a =>
        obtain ⟨⟨m,p⟩,i⟩ := a
        obtain ⟨z, read⟩ := selected alive get
        simp only [get, Option.map] at typed
        simp only [read]
        exact ⟨typed, sep, alive⟩
    case store n z =>
      rw [maskNth] at typed
      cases get : L[n]? with
      | none => simp [get] at typed
      | some a =>
        obtain ⟨⟨m,p⟩,i⟩ := a
        cases m with
        | Shared => simp [get] at typed
        | Exclusive =>
          obtain ⟨x, read⟩ := selected alive get
          simp only [get, Option.map] at typed
          simp only [read]
          exact ⟨typed, sep, storeLive alive⟩
    case replace p xs =>
      obtain ⟨⟨_, ok⟩, tail⟩ := typed
      exact ⟨tail, sep, replaceLive alive (allowedClear ok)⟩

theorem indexSafety {D : Context} {args : Inputs} {M : Heap} {code : List Op} {c : Index.Config}
    (typed : check D [] code = true)
    (path : Index.Reaches args (runConfig M [] code []) c) : valid D c ∧ safeStep D args c := by
  have v : valid D c := by
    induction path with
    | here => exact ⟨typed, .empty, by simp [runConfig, live]⟩
    | later _ step ih =>
      have safe := preserve (args := args) ih
      unfold safeStep at safe
      rw [step] at safe
      exact safe
  exact ⟨v, preserve v⟩

/- Even different offsets cannot make shared and exclusive views coexist. -/
theorem exclusiveApart {L : List Address} {p : place} {i : Nat} {q : place} {j : Nat}
    (sep : Separated L) (ex : ((.Exclusive,p),i) ∈ L) (sh : ((.Shared,q),j) ∈ L) :
    p ≠ q := by
  induction sep with
  | empty => contradiction
  | push clear _ ih =>
    rcases List.mem_cons.mp ex with eq | olderEx <;>
      rcases List.mem_cons.mp sh with eq' | olderSh
    · cases eq
      cases eq'
    · cases eq
      intro same
      subst q
      have bad := apart clear olderSh (.inl rfl)
      rw [overlapSelf] at bad
      contradiction
    · cases eq'
      intro same
      subst q
      have bad := apart clear olderEx (.inr rfl)
      rw [overlapSelf] at bad
      contradiction
    · exact ih olderEx olderSh

theorem sharedStable {D : Context} {args : Inputs} {c d : Index.Config} {p : place} {j : Nat}
    (v : valid D c) (seen : ((.Shared,p),j) ∈ c.views)
    (step : Index.advance args c = .more d) : d.mem p = c.mem p := by
  obtain ⟨M, L, todo, log⟩ := c
  obtain ⟨typed, sep, -⟩ := v
  simp only at typed sep seen ⊢
  cases todo with
  | nil => cases L <;> cases step
  | cons op k =>
    cases op <;> simp only [Index.advance, Id.run, Id.pure_eq] at step
    case bind => split at step <;> cases step <;> rfl
    case «end» => cases L <;> cases step <;> rfl
    case copy =>
      split at step <;> try contradiction
      split at step <;> cases step <;> rfl
    case store n z =>
      split at step
      · rename_i q i get
        have diff : q ≠ p := exclusiveApart sep (List.mem_iff_getElem?.mpr ⟨n, get⟩) seen
        split at step <;> cases step
        simp only [runConfig, Core2.Index.put]
        split <;> first | contradiction | rfl
      · contradiction
    case replace q xs =>
      cases step
      simp only [check, Bool.and_eq_true] at typed
      have disjoint := apart (allowedClear typed.1.2) seen (.inl rfl)
      simp only [runConfig, Core2.Index.put]
      split
      · subst q
        rw [overlapSelf] at disjoint
        contradiction
      · rfl

/- Every successful step consumes precisely the head operation. -/
theorem shorter {args : Inputs} {c d : Index.Config} (step : Index.advance args c = .more d) :
    c.code.length = Nat.succ d.code.length := by
  obtain ⟨M, L, todo, log⟩ := c
  cases todo with
  | nil => cases L <;> cases step
  | cons op k =>
    cases op <;> simp only [Index.advance, Id.run, Id.pure_eq] at step
    all_goals
      repeat' split at step
      all_goals cases step <;> rfl

def finished (r : Index.Outcome) : Prop :=
  match r with
  | .done _ _ => True
  | .bounds _ i size _ => size ≤ i
  | _ => False

theorem finishes {fuel : Nat} {D : Context} {args : Inputs} {c : Index.Config}
    (v : valid D c) (len : c.code.length < fuel) : finished (run fuel args c) := by
  induction fuel generalizing c with
  | zero => exact (Nat.not_lt_zero _ len).elim
  | succ fuel ih =>
    have safe := preserve (args := args) v
    unfold safeStep at safe
    rw [run]
    cases step : Index.advance args c <;> rw [step] at safe
    case more d =>
      rw [shorter step] at len
      exact ih safe (Nat.succ_lt_succ_iff.mp len)
    case done => exact True.intro
    case bounds => exact safe.1
    case wrong => exact False.elim safe

theorem checkedRun {D : Context} {args : Inputs} {M : Heap} {todo : List Op}
    (typed : check D [] todo = true) :
    finished (run (Nat.succ todo.length) args (runConfig M [] todo [])) := by
  apply finishes (D := D)
  · exact ⟨typed, .empty, by simp [runConfig, live]⟩
  · exact Nat.lt_succ_self _


theorem putSame (M : Core2.Index.Heap) (p : place) (xs : List Int) :
    Core2.Index.put M p xs p = xs := by
  unfold Core2.Index.put Core2.Index.samePlace
  cases (inferInstance : Decidable (p = p)) with
  | isTrue h => rfl
  | isFalse h => exact (h rfl).elim

/- Rocq `IndexSoundness.v`: `put_other`. -/
theorem putOther (M : Core2.Index.Heap) (p q : place) (xs : List Int)
    (neq : p ≠ q) : Core2.Index.put M p xs q = M q := by
  unfold Core2.Index.put Core2.Index.samePlace
  cases (inferInstance : Decidable (p = q)) with
  | isTrue h => exact (neq h).elim
  | isFalse h => rfl

/- Rocq `IndexSoundness.v`: `store_here`. -/
theorem storeHere (M : Core2.Index.Heap) (p : place) (i : Nat) (z : Int)
    (bound : i < (M p).length) :
    (Core2.Index.put M p (Core2.Index.setAt (M p) i z) p)[i]? = some z := by
  rw [putSame]
  exact setAtHere (M p) i z bound

/- Rocq `IndexSoundness.v`: `store_effect`. -/
def storeEffect := ∀ (args : Core2.Index.Inputs) (M : Core2.Index.Heap)
    (L : List Core2.Index.Address) (k : List Core2.Index.Op) (log : List Int)
    (n : Nat) (p : place) (i : Nat) (z : Int) (d : Core2.Index.Config),
    L[n]? = some ((.Exclusive, p), i) →
    Core2.Index.advance args
      (Core2.Index.runConfig M L (.store n z :: k) log) = .more d →
    (d.mem p)[i]? = some z ∧
      (∀ j, i ≠ j → (d.mem p)[j]? = (M p)[j]?) ∧
      (∀ q, p ≠ q → d.mem q = M q)

theorem storeFrame : storeEffect := by
  intro args M L k log n p i z d atView step
  cases old : (M p)[i]? with
  | none =>
      simp [Core2.Index.advance, Core2.Index.runConfig, atView, old] at step
      cases step
  | some value =>
      simp [Core2.Index.advance, Core2.Index.runConfig, atView, old] at step
      cases step
      change (Core2.Index.put M p (Core2.Index.setAt (M p) i z) p)[i]? = some z ∧
        (∀ j, i ≠ j → (Core2.Index.put M p (Core2.Index.setAt (M p) i z) p)[j]? = (M p)[j]?) ∧
        (∀ q, p ≠ q → Core2.Index.put M p (Core2.Index.setAt (M p) i z) q = M q)
      refine ⟨?_, ?_, ?_⟩
      · exact storeHere M p i z (by
          have getBound : ∀ (xs : List Int) (i : Nat) (v : Int),
              xs[i]? = some v → i < xs.length := by
            intro xs
            induction xs with
            | nil => simp
            | cons x xs ih =>
                intro i v found
                cases i with
                | zero => simp
                | succ i =>
                    simp only [List.getElem?_cons_succ] at found
                    exact Nat.succ_lt_succ (ih i v found)
          exact getBound (M p) i value old)
      · intro j neq
        rw [putSame]
        exact otherOffset (M p) i j z neq
      · intro q neq
        exact putOther M p q (Core2.Index.setAt (M p) i z) neq

theorem indexGuarantees :
    storeEffect ∧
    (∀ (D : Context) (args : Inputs) (M : Heap) (todo : List Op),
      check D [] todo = true →
      finished (run (Nat.succ todo.length) args (runConfig M [] todo []))) ∧
    (∀ (D : Context) (args : Inputs) (M : Heap) (todo : List Op)
      (c : Core2.Index.Config),
      check D [] todo = true →
      Core2.Index.Reaches args (runConfig M [] todo []) c →
      valid D c ∧ safeStep D args c) ∧
    (∀ (D : Context) (args : Inputs) (c d : Core2.Index.Config) (p : place) (j : Nat),
      valid D c → ((.Shared, p), j) ∈ c.views →
      Core2.Index.advance args c = .more d → d.mem p = c.mem p) ∧
    (∀ (I : Core1.Layout) (C : Core2.Scope) (L : List Address)
      (i : intent) (a : access) (p : place) (via : List Nat)
      (m : mode) (q : place) (j : Nat),
      ((m, q), j) ∈ L → (i = .Change ∨ m = .Exclusive) →
      Core2.authorize I (protectMask C L) i a = some (p, via) →
      overlaps p q = false) ∧
    (∀ (I : Core1.Layout) (C : Core2.Scope) (L : List Address)
      (P F G : List Fact) (p : place) (t : Ty) (m : mode) (q : place) (j : Nat),
      ((m, q), j) ∈ L →
      Core2.atomType I (protectMask C L) P F (.move p) t G →
      overlaps (Core1.localPlace I p) q = false) := by
  exact ⟨@storeFrame, @checkedRun, @indexSafety, @sharedStable,
    fun I C L i a p via m q j => maskedAccess (I := I) (C := C) (L := L)
      (i := i) (a := a) (p := p) (q := q) (via := via) (m := m) (j := j),
    fun I C L P F G p t m q j => maskedMove (I := I) (C := C) (L := L)
      (P := P) (F := F) (G := G) (p := p) (t := t) (m := m) (q := q) (j := j)⟩

end Core2.IndexSoundness

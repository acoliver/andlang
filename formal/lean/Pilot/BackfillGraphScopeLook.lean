import Pilot.BackfillGraphScope

set_option autoImplicit false
namespace Core0.GraphScope
open Pilot.Ownership GraphForward
open Core1 (Layout Grant lookupGrant subplace exclusions)
open Core2 (Scope Definition)

section
variable (I : Layout) (C : Scope)

theorem kidlistLength (ls : List Level) : (kidlist I C ls).length = live ls := by
  induction ls with
  | nil => rfl
  | cons l ls ih => cases l <;> simp [kidlist,live,ih]

theorem rscopeShape (ls : List Level) :
    (rscope I C ls).granted.active = C.granted.active ++ kidlist I C ls ∧ (rscope I C ls).pending = C.pending := by
  induction ls with
  | nil => simp [kidlist,rscope]
  | cons l ls ih => cases l <;> simp [rscope,kidlist,Core2.extend,Core1.extend,CallGraph.hideChild,ih.1,ih.2]

theorem lookupExtend (X : Core1.Scope) (g : Grant) (n k : Nat) (h : Grant)
    (look : lookupGrant X n = some (k,h)) : lookupGrant (Core1.extend X g) (n+1) = some (k,h) := by
  simp only [lookupGrant,Core1.extend,List.getElem?_cons_succ] at look ⊢
  split at look <;> try contradiction
  rename_i j _
  have lt : j < X.active.length := by
    apply Nat.lt_of_not_ge
    intro hle
    rw [List.getElem?_eq_none hle] at look
    contradiction
  rw [List.getElem?_append lt]
  exact look

theorem slookPar (ls : List Level) (n n' k : Nat) (h : Grant) (look : slook ls n = some (.sPar n'))
    (base : lookupGrant C.granted n' = some (k,h)) : lookupGrant (rscope I C ls).granted n = some (k,h) := by
  induction ls generalizing n with
  | nil => simp [slook] at look; subst n; exact base
  | cons l ls ih =>
    cases l with
    | lOpen => exact ih n look
    | lChild => cases n with
      | zero => simp [slook] at look
      | succ n => exact lookupExtend _ _ _ _ _ (ih n look)
    | lHidden => cases n with
      | zero => simp [slook] at look
      | succ n =>
        simp only [rscope,CallGraph.hideChild,lookupGrant,List.getElem?_cons_succ]
        exact ih n look

theorem slookKid (ls : List Level) (n j : Nat) (m : mode) (s : Source) (ch : Chain) (fp : List (mode × Source))
    (look : slook ls n = some (.sKid j m s ch fp)) :
    lookupGrant (rscope I C ls).granted n = some (C.granted.active.length+j,kidGrant I C m s ch fp) := by
  induction ls generalizing n with
  | nil => simp [slook] at look
  | cons l ls ih =>
    cases l with
    | lOpen => exact ih n look
    | lHidden => cases n with
      | zero => simp [slook] at look
      | succ n =>
        simp only [rscope,CallGraph.hideChild,lookupGrant,List.getElem?_cons_succ]
        exact ih n look
    | lChild => cases n with
      | succ n => exact lookupExtend _ _ _ _ _ (ih n look)
      | zero =>
        simp only [slook,Option.some.injEq,SName.sKid.injEq] at look
        obtain ⟨rfl,rfl,rfl,rfl,rfl⟩ := look
        simp only [rscope,Core2.extend,Core1.extend,lookupGrant,List.getElem?_cons_zero]
        rw [List.getElem?_append_right (Nat.le_refl _),Nat.sub_self,(rscopeShape I C ls).1,
          List.length_append,kidlistLength]
        rfl

theorem rplaceSext (s : Source) (fs : path) (ok : found C s) : rplace I C (sext s fs) = subplace (rplace I C s) fs := by
  cases s with
  | loc => rfl
  | param n xs =>
    cases e : lookupGrant C.granted n with
    | none => exact False.elim (ok e)
    | some g => simp [rplace,sext,resolvePlace,e,subplace]

theorem rviaSext (s : Source) (fs : path) : rvia C (sext s fs) = rvia C s := by cases s <;> rfl
end

theorem mayUseTrans (m m' mn : mode) : may_use (borrow_intent m) m' = true →
    may_use (borrow_intent m') mn = true → may_use (borrow_intent m) mn = true := by
  cases m <;> cases m' <;> cases mn <;> decide

theorem validSext (d : Definition) (m m' : mode) (s : Source) (fs : path)
    (use : may_use (borrow_intent m) m' = true) (v : valid d (m',s) = true) : valid d (m,sext s fs) = true := by
  cases s with
  | loc => rfl
  | param n xs =>
    obtain ⟨_,_,mn,f,lm,u⟩ := validPar _ _ _ _ v
    simp only [sext,valid,validSource,f,lm]
    exact mayUseTrans m m' mn use u

theorem sameRootRvia (C : Scope) (s r : Source) (h : sameRoot s r) : rvia C s = rvia C r := by
  cases s <;> cases r <;> simp only [sameRoot] at h <;> try contradiction
  · rfl
  · rw [h]; rfl

theorem sameRootSext (s r : Source) (fs : path) (h : sameRoot s r) : sameRoot (sext s fs) r := by
  cases s <;> cases r <;> exact h

theorem exclusionsSub (L : List Grant) (ks ks' : List Nat) (n : Nat) (i : intent) (p : place)
    (sub : ∀ x ∈ ks, x ∈ ks') (cl : clear_of i p (exclusions L ks n) = true) :
    clear_of i p (exclusions L ks' n) = true := by
  induction L generalizing n with
  | nil => rfl
  | cons g L ih =>
    rw [exclusions,GraphCall.clearApp,Bool.and_eq_true] at cl ⊢
    refine ⟨?_,ih _ cl.2⟩
    split
    · rfl
    · rename_i missing
      have no : ¬ ks.any (n == ·) = true := by
        intro h
        obtain ⟨x,mem,eq⟩ := List.any_eq_true.mp h
        exact missing (List.any_eq_true.mpr ⟨x,sub x mem,eq⟩)
      rw [if_neg no] at cl
      exact cl.1

theorem existsbShift (a j : Nat) (ks : List Nat) : (ks.map (a + ·)).any (a+j == ·) = ks.any (j == ·) := by
  induction ks with
  | nil => rfl
  | cons k ks ih =>
    rw [List.map_cons,List.any_cons,ih,List.any_cons]
    by_cases eq : j = k
    · subst j; simp
    · rw [(beq_eq_false_iff_ne _ _).mpr eq,(beq_eq_false_iff_ne _ _).mpr (by omega : a+j ≠ a+k)]

theorem slookWf (d : Definition) (ls : List Level) (n j : Nat) (m : mode) (s : Source) (ch : Chain)
    (fp : List (mode × Source)) (w : wfl d ls) (look : slook ls n = some (.sKid j m s ch fp)) :
    valid d (m,s) = true ∧ sameRoot s ch.root := by
  induction ls generalizing n with
  | nil => simp [slook] at look
  | cons l ls ih =>
    cases l with
    | lOpen => exact ih n w look
    | lHidden => cases n with
      | zero => simp [slook] at look
      | succ n => exact ih n w look
    | lChild => cases n with
      | succ n => exact ih n w.2.2.2 look
      | zero =>
        simp only [slook,Option.some.injEq,SName.sKid.injEq] at look
        obtain ⟨rfl,rfl,rfl,rfl,rfl⟩ := look
        exact ⟨w.1,w.2.2.1⟩

end Core0.GraphScope

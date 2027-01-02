import Pilot.Loans

namespace Pilot.Ownership
open field mode access intent

def isPart (p q : path) := ∃ r, q = p ++ r
-- This is the existential prefix criterion used by Syntax.v.
theorem path_overlap_prefix (p q : path) :
    path_overlap p q = true ↔ isPart p q ∨ isPart q p := by
  induction p generalizing q with
  | nil => simp [path_overlap, isPart]
  | cons a tail ih =>
    cases q with
    | nil => simp [path_overlap, isPart]
    | cons b rest =>
      cases a <;> cases b <;> simp [path_overlap, ih, isPart]

theorem overlaps_prefix (p q : place) :
    overlaps p q = true ↔ p.1 = q.1 ∧ (isPart p.2 q.2 ∨ isPart q.2 p.2) := by
  simp [overlaps, path_overlap_prefix]

theorem overlapSymm (p q : place) : overlaps p q = overlaps q p := by
  apply Bool.eq_iff_iff.mpr
  rw [overlaps_prefix, overlaps_prefix, eq_comm, or_comm]

theorem conflict (p q : place) (ls : loans) (m : mode)
    (live : (m,q) ∈ ls) (same : overlaps p q = true) :
    resolve ls Change (Owner p) = none := by
  have h : clear_of Change p ls ≠ true := by
    intro clear
    have test := List.all_eq_true.mp clear (m,q) live
    cases m <;> simp [same] at test
  simp [resolve, h]

theorem sharedRead (p q : place) : resolve [(Shared,q)] Read (Owner p) = some (p,none) := by
  simp [resolve, clear_of]

theorem sharedCannotWrite (p : place) (fs : path) (ls : loans) :
    resolve ((Shared,p)::ls) Change (Via 0 fs) = none := by
  cases p
  rfl

theorem viaExclusive (n : Nat) (base more : path) :
    resolve [(Exclusive,(n,base))] Change (Via 0 more) =
      some ((n,base ++ more), some (n,base)) := by rfl

theorem sibling (n : Nat) (a b : path) (m : mode) :
    resolve [(m,(n,Fst::a))] Change (Owner (n,Snd::b)) = some ((n,Snd::b),none) := by
  cases m <;> simp [resolve, clear_of, overlaps, path_overlap]

theorem selectedRemoved (n : Nat) (ls rest : loans) (l : mode × place)
    (h : select_loan n ls = some (l,rest)) :
    ls[n]? = some l ∧ rest = ls.eraseIdx n := by
  induction ls generalizing n rest with
  | nil => cases n <;> simp [select_loan] at h
  | cons x xs ih =>
    cases n with
    | zero => simp [select_loan] at h; simp [h, List.eraseIdx]
    | succ n =>
      cases e : select_loan n xs with
      | none => simp [select_loan, e] at h
      | some pair =>
        obtain ⟨picked,others⟩ := pair
        simp [select_loan, e] at h
        obtain ⟨rfl,rfl⟩ := h
        obtain ⟨a,b⟩ := ih n others e
        simp [a, b, List.eraseIdx]

-- A borrowed path must still consider other entries, even identical ones.
example : resolve [(Exclusive,(1,[])),(Shared,(1,[Fst]))] Change (Via 0 []) = none := by rfl
example : resolve [(Shared,(1,[]))] Read (Via 1 []) = none := by rfl

end Pilot.Ownership

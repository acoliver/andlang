import Pilot.Recursive

namespace Pilot.Boundary
open Outcome Value
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000

-- Stop at the first recursive call, as in SameBytesBoundary.boundary_run.
def run (n : Nat) (c : Bool) (s : List Nat) (i : Nat) (p : List Nat) (k : Nat) :=
  init (runBlock c n [] false same_bytes) same_bytes [text s, num i, text p, num k]

variable {s p : List Nat} {i k : Nat}

inductive Case (s : List Nat) (i : Nat) (p : List Nat) (k : Nat) : Outcome → Prop
  | base : k = p.length → Case s i p k (returned true)
  | miss {x y} : k < p.length → s[i+k]? = some x → p[k]? = some y → x ≠ y →
      Case s i p k (returned false)
  | next {x} : k < p.length → s[i+k]? = some x → p[k]? = some x →
      Case s i p k (selfEdge s i p (k+1))

theorem step (hs : s.length < limit) (win : i+p.length ≤ s.length)
    (hk : k ≤ p.length) (n : Nat) (c : Bool) :
    (run n c s i p k = timeout ∧ n < 15) ∨ Case s i p k (run n c s i p k) := by
  have hi : i ≤ s.length := by omega
  have hs' : s.length - i < limit := by omega
  have hp : p.length ≤ s.length - i := by omega
  by_cases last : k = p.length
  · subst k
    match n with
    | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | _+10 =>
      cases c <;> simp [run, init, runBlock, exec, put, bindArgs, same_bytes, hi, hp, hs', eqValue]
      all_goals first | exact Case.base rfl | exact .inl rfl
  have lt : k < p.length := by omega
  have source : i+k < s.length := by omega
  have fits : i+k < limit := by omega
  have fits' : k+1 < limit := by omega
  have one : 1 < limit := by decide
  have xs := List.getElem?_eq_getElem source
  have ys := List.getElem?_eq_getElem lt
  have early (small : n < if c then 11 else 5) : run n c s i p k = timeout := by
    cases c
    · match n with
      | 0 | 1 | 2 | 3 | 4 =>
        simp [run, init, runBlock, exec, put, bindArgs, same_bytes, last, fits, eqValue, xs, ys]
      | _+5 => simp at small; omega
    · match n with
      | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 =>
        simp [run, init, runBlock, exec, put, bindArgs, same_bytes, hi, hp, hs', hk,
          last, fits, eqValue, xs, ys]
      | _+11 => simp at small; omega
  by_cases small : n < if c then 11 else 5
  · exact .inl ⟨early small, by split at small <;> omega⟩
  obtain ⟨m, rfl⟩ : ∃ m, n = if c then m+11 else m+5 := by
    cases c <;> simp at small ⊢ <;> exact ⟨_, (Nat.sub_add_cancel small).symm⟩
  by_cases eq : s[i+k] = p[k]
  · have next := Case.next (s := s) (i := i) lt (xs.trans (congrArg some eq)) ys
    right
    cases c <;> simp [run, init, runBlock, exec, put, bindArgs, same_bytes,
      hi, hp, hs', hk, last, fits, fits', one, eqValue, xs, ys, eq] <;> exact next
  · have miss := Case.miss (s := s) (i := i) lt xs ys eq
    cases c <;> simp [run, init, runBlock, exec, put, bindArgs, same_bytes,
      hi, hp, hs', hk, last, fits, eqValue, xs, ys, eq, (beq_eq_false_iff_ne _ _).mpr eq]
    all_goals
      cases m with
      | zero => exact .inl ⟨rfl, by decide⟩
      | succ _ => exact .inr miss

theorem correct (hs : s.length < limit) (win : i+p.length ≤ s.length)
    (hk : k ≤ p.length) (c : Bool) :
    (∀ n, run n c s i p k = timeout ∨ Case s i p k (run n c s i p k)) ∧
    (∀ n, same_bytes.blocks.length ≤ n → Case s i p k (run n c s i p k)) ∧
    (∀ n t j q m, run n c s i p k = selfEdge t j q m →
      t = s ∧ j = i ∧ q = p ∧ m = k+1 ∧ m < limit ∧ m ≤ q.length ∧
      j+q.length ≤ t.length ∧ q.length - m < p.length - k) := by
  refine ⟨fun n => (step hs win hk n c).imp And.left id, ?_, ?_⟩
  · intro n enough
    change 15 ≤ n at enough
    exact (step hs win hk n c).resolve_left (by omega)
  · intro n t j q m call
    have h := step hs win hk n c
    rw [call] at h
    rcases h with ⟨bad, _⟩ | ok
    · contradiction
    · cases ok
      exact ⟨rfl, rfl, rfl, rfl, by omega, by omega, win, by omega⟩
end Pilot.Boundary

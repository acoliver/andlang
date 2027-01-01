import AmountsModel
import Proofs

namespace Amounts
open Batch

theorem scanFrom (lo hi : Nat) (xs : Slice) (n : Nat) : ∀ m j, n - j = m →
    (payable lo hi xs n j = true ↔
      ∀ k, j ≤ k → k < n → (lo : Int) ≤ xs k ∧ xs k ≤ (hi : Int)) := by
  intro m
  induction m with
  | zero =>
    intro j h
    have ge : ¬ j < n := by omega
    rw [payable, dif_neg ge]
    constructor
    · intro _ k a b
      omega
    · intro _
      rfl
  | succ m ih =>
    intro j h
    have lt : j < n := by omega
    have next := ih (j + 1) (by omega)
    rw [payable, dif_pos lt]
    by_cases bad : xs j < (lo : Int) ∨ (hi : Int) < xs j
    · rw [if_pos bad]
      constructor
      · intro f
        cases f
      · intro all
        have fine := all j (Nat.le_refl j) lt
        exact absurd bad (by omega)
    · rw [if_neg bad]
      constructor
      · intro ok k a b
        by_cases e : k = j
        · subst e
          omega
        · exact next.mp ok k (by omega) b
      · intro all
        exact next.mpr (fun k a b => all k (by omega) b)

theorem scanned : Exact := by
  intro lo hi xs n
  have scan := scanFrom lo hi xs n (n - 0) 0 rfl
  constructor
  · intro ok j lt
    exact scan.mp ok j (Nat.zero_le j) lt
  · intro all
    exact scan.mpr (fun k _ lt => all k lt)

theorem admitted : Admit 1 100 := by
  intro b n xs entry
  obtain ⟨opening, fits, length, ok⟩ := entry
  refine ⟨opening, fits, length, ?_⟩
  intro j lt
  have both := (scanned 1 100 xs n).mp ok j lt
  omega

theorem runs (b : Int) (n : Nat) (xs : Slice) (domain : Domain b n xs) :
    ∀ m i left, n - i = m → Header b n xs i left →
      body xs n i left = b - total xs n - 2 * (n : Int) := by
  intro m
  induction m with
  | zero =>
    intro i left h header
    have hExit : ¬ i < n := by omega
    rw [body, dif_neg hExit]
    exact (leave b n xs i left header hExit).2
  | succ m ih =>
    intro i left h header
    have edge : i < n := by omega
    rw [body, dif_pos edge]
    exact ih (i + 1) (pay true left (xs i)) (by omega)
      (preserve b n xs xs i left domain (fun _ _ => rfl) header edge).2.2.2.2.2.2

theorem result : Result 1 100 := by
  intro b n xs entry
  have domain := admitted b n xs entry
  exact runs b n xs domain (n - 0) 0 b rfl (initHeader b n xs domain)

-- A cap of 200 admits a payment of 150, which the batch domain excludes.
theorem looseCap : ¬ Admit 1 200 := by
  intro admit
  have ok : payable 1 200 (fun _ => 150) 1 0 = true :=
    (scanned 1 200 (fun _ => 150) 1).mpr (fun _ _ =>
      show ((1 : Nat) : Int) ≤ 150 ∧ (150 : Int) ≤ ((200 : Nat) : Int) by omega)
  have domain := admit 408 1 (fun _ => 150) ⟨by decide, by decide, by decide, ok⟩
  have bad : (150 : Int) ≤ 100 := (domain.2.2.2 0 (by decide)).2
  omega

end Amounts

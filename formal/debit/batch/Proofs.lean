import Model

namespace Batch

theorem extendSum : Extend := by
  intro s n k bound valid
  exact ⟨by omega, rfl⟩

theorem initHeader : Init := by
  intro b n xs domain
  obtain ⟨opening, fits, _, _⟩ := domain
  unfold Header
  rw [total]
  omega

theorem preserve : Step true := by
  intro b n xs s i left domain frozen header edge
  obtain ⟨_, _, length, amounts⟩ := domain
  obtain ⟨_, fits, reserve, balance⟩ := header
  obtain ⟨small, large⟩ := amounts i edge
  have extension := extendSum s n i (by omega) edge
  have paid : pay true left (xs i) = left - xs i - 2 := rfl
  unfold Header
  rw [paid, extension.2, frozen i edge]
  omega

theorem leave : Exit := by
  intro b n s i left header hExit
  obtain ⟨bound, _, _, balance⟩ := header
  have eq : i = n := by omega
  subst i
  omega

theorem law : Settle := by
  intro b n s r summary
  omega

theorem visits : Visits := by
  unfold Visits
  decide

-- At the first back edge on [30] the waived update leaves 378, not 376.
theorem missingFee : ¬ Step false := by
  intro step
  let xs : Slice := fun _ => 30
  have domain : Domain 408 1 xs := by
    exact ⟨by decide, by decide, by decide, fun _ _ => (show (1 : Int) ≤ 30 ∧ (30 : Int) ≤ 100 by decide)⟩
  have hstep := step 408 1 xs xs 0 408 domain (fun _ _ => rfl)
    (initHeader 408 1 xs domain) (by decide)
  have header : Header 408 1 xs 1 378 := hstep.2.2.2.2.2.2
  have impossible : ¬ ((378 : Int) + 30 + 2 * 1 = 408) := by decide
  exact impossible header.2.2.2

end Batch

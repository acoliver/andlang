import Std

/- Hand-written counterpart of the admitted-success Nat model in
   formal/cases/adequacy/ApplicationDebit.v. Not a source/Core translation. -/
namespace ApplicationDebit

def max_i64 : Nat := 9223372036854775807

def admitted (b w f : Nat) : Prop :=
  b ≤ max_i64 ∧ w ≤ max_i64 ∧ f ≤ max_i64 ∧
  0 < w ∧ w ≤ b ∧ f ≤ b - w

def strong_contract (b w f result : Nat) : Prop :=
  0 ≤ result ∧ result = b - w - f

def weak_contract (b result : Nat) : Prop :=
  0 ≤ result ∧ result < b

def correct (b w f : Nat) : Nat := b - w - f
def waived_fee (b w _f : Nat) : Nat := b - w

theorem correct_meets_strong (b w f : Nat) :
    admitted b w f → strong_contract b w f (correct b w f) := by
  intro _
  unfold strong_contract correct
  exact ⟨Nat.zero_le _, rfl⟩

theorem wrong_meets_weak (b w f : Nat) :
    admitted b w f → weak_contract b (waived_fee b w f) := by
  intro h
  unfold admitted at h
  rcases h with ⟨_, _, _, hw, hwb, _⟩
  unfold weak_contract waived_fee
  exact ⟨Nat.zero_le _, by omega⟩

theorem wrong_counterexample_not_strong :
    admitted 100 30 2 ∧ weak_contract 100 (waived_fee 100 30 2) ∧
    ¬ strong_contract 100 30 2 (waived_fee 100 30 2) := by
  unfold admitted max_i64 weak_contract strong_contract waived_fee
  decide

theorem correct_example : correct 100 30 2 = 68 ∧ strong_contract 100 30 2 68 := by
  unfold correct strong_contract
  decide

-- Numeric range and determinacy statements in the same hand-written model.
-- They do not establish checked machine subtraction or observation correspondence.
theorem admitted_subtractions_in_range (b w f : Nat) :
    admitted b w f → w ≤ b ∧ f ≤ b - w ∧
    b - w ≤ max_i64 ∧ b - w - f ≤ max_i64 := by
  intro h
  unfold admitted at h
  rcases h with ⟨hb, _, _, _, hw, hf⟩
  exact ⟨hw, hf, by omega, by omega⟩

theorem strong_determination (b w f x y : Nat) :
    strong_contract b w f x → strong_contract b w f y → x = y := by
  intro hx hy
  unfold strong_contract at hx hy
  exact hx.2.trans hy.2.symm

theorem weak_allows_both :
    weak_contract 100 68 ∧ weak_contract 100 70 ∧ (68 : Nat) ≠ 70 := by
  unfold weak_contract
  decide

end ApplicationDebit

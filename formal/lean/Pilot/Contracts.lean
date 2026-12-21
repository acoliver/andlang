import Std

namespace Pilot

-- Same predicates as the scalar pilot on its admitted nonnegative domain.
def weak (bal r : Int) := 0 ≤ r ∧ r < bal
def exactFee (bal amount fee r : Int) := r = bal - amount - fee
def admitted (bal amount fee : Int) :=
  0 ≤ bal ∧ 0 < amount ∧ amount ≤ bal ∧ 0 ≤ fee ∧ fee ≤ bal - amount

theorem withdrawal (bal amount fee : Int) (h : admitted bal amount fee) :
    weak bal (bal - amount - fee) ∧ weak bal (bal - amount) ∧
    (0 < fee → bal - amount - fee ≠ bal - amount) := by
  unfold admitted at h
  unfold weak
  omega

theorem inadequate : admitted 100 30 2 ∧ weak 100 68 ∧ weak 100 70 ∧
    exactFee 100 30 2 68 ∧ ¬ exactFee 100 30 2 70 := by unfold admitted weak exactFee; decide

theorem feeDetermined (b a f x y : Int)
    (hx : exactFee b a f x) (hy : exactFee b a f y) : x = y := hx.trans hy.symm

-- The partial subtractions are on mathematical naturals under explicit guards.
theorem guardedAdd (i n : Nat) (h : n < 2^64) :
    i ≤ 2^64 - 1 - n ↔ i + n < 2^64 := by omega

theorem wrapWithoutGuard : (2^64 - 1 + 1) % (2^64 : Nat) = 0 ∧
    ¬ (2^64 - 1 + 1 : Nat) < 2^64 := by decide

theorem boundedByte (i n len k : Nat) (window : i + n ≤ len)
    (within : k < n) : i + k < len := by omega

theorem weakenedBoundFails (len : Nat) :
    ∃ i, i ≤ len ∧ ¬ i < len := ⟨len, Nat.le_refl _, Nat.lt_irrefl _⟩

-- GraphJoin.v projection. The caller supplies a list of alternatives.
-- A single row with two pending jobs cannot replace the two branch states.
def joinAccepted (a b : Nat) (pending : List (List Nat)) :=
  pending.contains [a] && pending.contains [b]

theorem bothRequired (a b : Nat) (pending : List (List Nat)) :
    joinAccepted a b pending = true ↔ [a] ∈ pending ∧ [b] ∈ pending := by
  simp [joinAccepted]

theorem distinctJobs :
    joinAccepted 1 2 [[1],[2]] = true ∧ joinAccepted 1 2 [[2],[1]] = true ∧
    joinAccepted 1 2 [[1]] = false ∧ joinAccepted 1 2 [[2]] = false ∧
    joinAccepted 1 2 [[1],[1]] = false ∧ joinAccepted 1 2 [[1,2]] = false ∧
    joinAccepted 1 1 [[1]] = true := by decide

/-- Mathematical signed representative of an unsigned 64-bit bit pattern;
    not a model of the whole compiler or of arbitrary integer arithmetic. -/
def signedLiteral64 (n : Int) : Int :=
  if n < 2^63 then n else n - 2^64

theorem signedLiteral64_range (n : Int) (lo : 0 ≤ n) (hi : n < 2^64) :
    -(2^63) ≤ signedLiteral64 n ∧ signedLiteral64 n < 2^63 := by
  unfold signedLiteral64
  split <;> omega

theorem signedLiteral64_zero_iff (n : Int) (lo : 0 ≤ n) (hi : n < 2^64) :
    signedLiteral64 n = 0 ↔ n = 0 := by
  unfold signedLiteral64
  split <;> omega

theorem signedLiteral64_bits (n : Int) (lo : 0 ≤ n) (hi : n < 2^64) :
    signedLiteral64 n % (2^64) = n := by
  unfold signedLiteral64
  split <;> omega

theorem signedLiteral64_edges :
    signedLiteral64 0 = 0 ∧
    signedLiteral64 (2^63 - 1) = 2^63 - 1 ∧
    signedLiteral64 (2^63) = -(2^63) ∧
    signedLiteral64 (2^64 - 1) = -1 := by decide


end Pilot

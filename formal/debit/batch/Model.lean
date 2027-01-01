import Std

namespace Batch

-- A slice is a length and an immutable read function. No read outside n
-- contributes to an admitted prefix. The fee in Header is independent of pay.
abbrev Slice := Nat → Int

def total (s : Slice) : Nat → Int
  | 0 => 0
  | k+1 => total s k + s k

def pay (charge : Bool) (left amount : Int) : Int :=
  if charge then left - amount - 2 else left - amount

def Domain (b : Int) (n : Nat) (xs : Slice) : Prop :=
  408 ≤ b ∧ b ≤ 9223372036854775807 ∧ n ≤ 4 ∧
  ∀ j, j < n → 1 ≤ xs j ∧ xs j ≤ 100

def Header (b : Int) (n : Nat) (s : Slice) (i : Nat) (left : Int) : Prop :=
  i ≤ n ∧ left ≤ 9223372036854775807 ∧ 102 * (4 - (i : Int)) ≤ left ∧
  left + total s i + 2 * (i : Int) = b

def Extend : Prop := ∀ (s : Slice) (n k : Nat), n ≤ 18446744073709551615 → k < n →
  k + 1 ≤ 18446744073709551615 ∧ total s (k + 1) = total s k + s k

def Init : Prop := ∀ b n xs, Domain b n xs → Header b n xs 0 b

-- Header block 9, body 10, back edge 12 → 9. The read in block 10
-- uses the checked index, and both arithmetic results must fit i64.
def Step (charge : Bool) : Prop :=
  ∀ (b : Int) (n : Nat) (xs s : Slice) (i : Nat) (left : Int),
    Domain b n xs → (∀ j, j < n → s j = xs j) →
    Header b n s i left → i < n →
    0 ≤ left - xs i ∧ left - xs i ≤ left ∧
    0 ≤ pay charge left (xs i) ∧ pay charge left (xs i) ≤ left - xs i ∧
    i + 1 ≤ 18446744073709551615 ∧ n - (i + 1) + 1 = n - i ∧
    Header b n s (i + 1) (pay charge left (xs i))

def Exit : Prop := ∀ b n s i left, Header b n s i left → ¬ i < n →
  i = n ∧ left = b - total s n - 2 * (n : Int)

def Settle : Prop := ∀ (b : Int) (n : Nat) (s : Slice) (r : Int),
  r = b - total s n - 2 * (n : Int) → r + total s n + 2 * (n : Int) = b

def Visits : Prop :=
  pay true 408 30 = 376 ∧ pay true (pay true 408 30) 10 = 364 ∧
  pay false 408 30 = 378 ∧ pay false (pay false 408 30) 10 = 368 ∧
  378 + (30 : Int) + 2 ≠ 408

end Batch

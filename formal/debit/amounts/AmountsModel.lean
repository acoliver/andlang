import Model

namespace Amounts
open Batch

-- Core function 2. Block 1 tests j < n, blocks 2 and 6 compare one element
-- with each bound, block 8 returns false and block 10 advances j.
def payable (lo hi : Nat) (xs : Slice) (n j : Nat) : Bool :=
  if _h : j < n then
    if xs j < (lo : Int) ∨ (hi : Int) < xs j then false
    else payable lo hi xs n (j + 1)
  else true
termination_by n - j
decreasing_by all_goals first | omega | (simp_wf; omega)

-- Core function 1 from the loop header in block 15.
def body (xs : Slice) (n i : Nat) (left : Int) : Int :=
  if _h : i < n then body xs n (i + 1) (pay true left (xs i)) else left
termination_by n - i
decreasing_by all_goals first | omega | (simp_wf; omega)

-- The facts available in block 11 after both executable clauses pass.
def Entry (lo hi : Nat) (b : Int) (n : Nat) (xs : Slice) : Prop :=
  408 ≤ b ∧ b ≤ 9223372036854775807 ∧ n ≤ 4 ∧ payable lo hi xs n 0 = true

def Exact : Prop := ∀ (lo hi : Nat) (xs : Slice) (n : Nat),
  payable lo hi xs n 0 = true ↔ ∀ j, j < n → (lo : Int) ≤ xs j ∧ xs j ≤ (hi : Int)

def Admit (lo hi : Nat) : Prop := ∀ (b : Int) (n : Nat) (xs : Slice),
  Entry lo hi b n xs → Domain b n xs

def Result (lo hi : Nat) : Prop := ∀ (b : Int) (n : Nat) (xs : Slice),
  Entry lo hi b n xs → body xs n 0 b = b - total xs n - 2 * (n : Int)

end Amounts

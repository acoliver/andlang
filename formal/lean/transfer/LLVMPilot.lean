import Std

/- Arithmetic guard lemmas for the newly added LLVM object pilot.
   This integer model does not model LLVM instructions, Core lowering,
   ABI, memory, or the runtime panic implementation. -/
namespace LLVMPilot

def low : Int := -9223372036854775808
def high : Int := 9223372036854775807
def modulus : Int := 18446744073709551616

def inRange (x : Int) : Prop := low ≤ x ∧ x ≤ high

-- A single correction suffices for sums and differences of two i64s.
def wrapOne (x : Int) : Int :=
  if x < low then x + modulus else if high < x then x - modulus else x

def addSignGuard (a b r : Int) : Prop :=
  (a < 0 ∧ b < 0 ∧ 0 ≤ r) ∨ (0 ≤ a ∧ 0 ≤ b ∧ r < 0)

def subSignGuard (a b r : Int) : Prop :=
  (a < 0 ∧ 0 ≤ b ∧ 0 ≤ r) ∨ (0 ≤ a ∧ b < 0 ∧ r < 0)

theorem add_sign_guard (a b : Int) (ha : inRange a) (hb : inRange b) :
    addSignGuard a b (wrapOne (a + b)) ↔ ¬ inRange (a + b) := by
  unfold inRange at *
  unfold addSignGuard wrapOne
  unfold low high modulus at *
  split
  · omega
  · split <;> omega

theorem sub_sign_guard (a b : Int) (ha : inRange a) (hb : inRange b) :
    subSignGuard a b (wrapOne (a - b)) ↔ ¬ inRange (a - b) := by
  unfold inRange at *
  unfold subSignGuard wrapOne
  unfold low high modulus at *
  split
  · omega
  · split <;> omega

theorem add_wrap_range (a b : Int) (ha : inRange a) (hb : inRange b) :
    inRange (wrapOne (a+b)) := by
  unfold inRange at *
  unfold wrapOne
  unfold low high modulus at *
  split
  · omega
  · split <;> omega

theorem sub_wrap_range (a b : Int) (ha : inRange a) (hb : inRange b) :
    inRange (wrapOne (a-b)) := by
  unfold inRange at *
  unfold wrapOne
  unfold low high modulus at *
  split
  · omega
  · split <;> omega

def signed64 (x : Int) : Int :=
  (x + 9223372036854775808) % modulus - 9223372036854775808

theorem signed64_range (x : Int) : inRange (signed64 x) := by
  unfold inRange low high signed64 modulus
  omega

theorem signed64_fixed_iff (x : Int) : signed64 x = x ↔ inRange x := by
  constructor
  · intro h
    have hr := signed64_range x
    rw [h] at hr
    exact hr
  · intro h
    unfold inRange low high at h
    unfold signed64 modulus
    omega

-- The wide-product roundtrip test, conditional on a mathematically exact
-- wide product and the abstract signed narrowing operation.
theorem mul_roundtrip_guard (a b : Int) :
    a*b ≠ signed64 (a*b) ↔ ¬ inRange (a*b) := by
  have h := signed64_fixed_iff (a*b)
  constructor
  · intro ne hr
    exact ne (h.mpr hr).symm
  · intro nr eq
    exact nr (h.mp eq.symm)

def unsigned64 (k : Int) : Int := if k < 0 then k + modulus else k

theorem shift_count_guard (k : Int) (hk : inRange k) :
    ¬ (64 ≤ unsigned64 k) ↔ (0 ≤ k ∧ k < 64) := by
  unfold inRange low high at hk
  unfold unsigned64 modulus
  split <;> omega

end LLVMPilot

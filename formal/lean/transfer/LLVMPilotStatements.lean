import LLVMPilot
open LLVMPilot
example : low = (-9223372036854775808 : Int) := rfl
example : high = (9223372036854775807 : Int) := rfl
example : modulus = (18446744073709551616 : Int) := rfl
example (a b r : Int) : addSignGuard a b r =
  ((a < 0 ∧ b < 0 ∧ 0 ≤ r) ∨ (0 ≤ a ∧ 0 ≤ b ∧ r < 0)) := rfl
example (a b r : Int) : subSignGuard a b r =
  ((a < 0 ∧ 0 ≤ b ∧ 0 ≤ r) ∨ (0 ≤ a ∧ b < 0 ∧ r < 0)) := rfl
example (a b : Int) (ha : inRange a) (hb : inRange b) :
  addSignGuard a b (wrapOne (a+b)) ↔ ¬ inRange (a+b) := add_sign_guard a b ha hb
example (a b : Int) (ha : inRange a) (hb : inRange b) :
  subSignGuard a b (wrapOne (a-b)) ↔ ¬ inRange (a-b) := sub_sign_guard a b ha hb
example (x : Int) : signed64 x = x ↔ inRange x := signed64_fixed_iff x
example (a b : Int) : a*b ≠ signed64 (a*b) ↔ ¬ inRange (a*b) := mul_roundtrip_guard a b
example (k : Int) (h : inRange k) :
  ¬ (64 ≤ unsigned64 k) ↔ (0 ≤ k ∧ k < 64) := shift_count_guard k h

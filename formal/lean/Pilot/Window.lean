import Pilot.Recursive

namespace Pilot.Window
open Outcome Value
set_option maxRecDepth 16000
set_option maxHeartbeats 3000000

-- Bound from BytesAtSpec.bytes_at_predicate_fuel.
def budget (p : List Nat) := 2 + 15 * (p.length+1)
def bitAt (s : List Nat) (i : Nat) (p : List Nat) :=
  decide (i+p.length ≤ s.length) && suffixBit s i p 0

def pred (n : Nat) (c : Bool) := bytes_at_predicate_run n c bytes_at_ensures_0 same_bytes

def settles (n cost : Nat) (x : Outcome) (b : Bool) :=
  agrees x b ∧ (cost ≤ n → x = returned b)

variable {s p : List Nat} {i : Nat}

theorem predicate (hs : s.length < limit) (room : i+p.length < limit)
    (c r : Bool) (fuel : Nat) :
    settles fuel (budget p) (pred fuel c s i p r) (r == bitAt s i p) := by
  have z : 0 < limit := by decide
  match fuel with
  | 0 | 1 =>
    by_cases win : i+p.length ≤ s.length <;>
      simp [settles, agrees, budget, pred, bytes_at_predicate_run, init, runBlock, exec, put,
        bindArgs, bytes_at_ensures_0, room, win] <;> omega
  | n+2 =>
    by_cases win : i+p.length ≤ s.length
    · have ih := sameAll c hs win (Nat.zero_le _) n
      rcases ih with short | done
      · have small : ¬ budget p ≤ n+2 := by
          intro h
          have ok := sameExact c hs win (Nat.zero_le _) n (by unfold budget at h; omega)
          rw [ok] at short
          contradiction
        simp [settles, agrees, small, pred, bytes_at_predicate_run, init, runBlock, exec, put,
          bindArgs, bytes_at_ensures_0, room, win, z, sameRun] at short ⊢
        rw [short]
        exact Or.inl rfl
      · simp [pred, bytes_at_predicate_run, init, runBlock, exec, put,
          bindArgs, bytes_at_ensures_0, room, win, z, sameRun, bitAt] at done ⊢
        rw [done]
        cases n with
        | zero => simp [settles, agrees, budget, runBlock] <;> omega
        | succ n =>
          simp [settles, agrees, runBlock, exec, put, bytes_at_ensures_0, eqValue]
    · simp [settles, agrees, pred, bytes_at_predicate_run, init, runBlock, exec, put,
        bindArgs, bytes_at_ensures_0, room, win, eqValue, bitAt]

theorem unique (hs : s.length < limit) (room : i+p.length < limit)
    {c r : Bool} {fuel : Nat} (ok : pred fuel c s i p r = returned true) :
    r = bitAt s i p := by
  have h := (predicate hs room c r fuel).1
  simp [agrees, ok] at h
  exact h

theorem determined (hs : s.length < limit) (room : i+p.length < limit)
    {c d r t : Bool} {m n : Nat} (a : pred m c s i p r = returned true)
    (b : pred n d s i p t = returned true) : r = t :=
  (unique hs room a).trans (unique hs room b).symm

end Pilot.Window

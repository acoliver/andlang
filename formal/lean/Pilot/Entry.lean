import Pilot.Body
namespace Pilot.Window
open Outcome Value
set_option maxRecDepth 16000
set_option maxHeartbeats 6000000
variable {s p : List Nat} {i : Nat} {u : Bank}

theorem choose (hs : s.length < limit) (room : i+p.length < limit)
    (c : Bool) (fuel : Nat) (v : Bank) (frame : Frame s i p u) :
    settles fuel (budget p + 9 + 4*p.length) (go c fuel 7 u v) (bitAt s i p) := by
  have src := frame.src
  have ix := frame.ix
  have pat := frame.pat
  have z : 0 < limit := by decide
  by_cases win : i+p.length ≤ s.length
  · have ok : ¬ i+p.length > s.length := by omega
    match fuel with
    | 0 | 1 | 2 =>
      simp [settles, agrees, go, runBlock, exec, put, bytes_at, src, ix, pat, room, ok, win] <;> omega
    | n+3 =>
      simp [go, runBlock, exec, put, bytes_at, src, ix, pat, room, win, ok, z]
      apply settles.relax (loop hs room win c n _ _ 0 (Nat.zero_le _) _ _ (by simp [bitAt, win])) (by omega)
      · exact ⟨frame.src, frame.ix, frame.pat⟩
      · rfl
      · rfl
  · have past : i+p.length > s.length := by omega
    have no : bitAt s i p = false := by simp [bitAt, win]
    cases fuel with
    | zero => exact ⟨.inl rfl, by omega⟩
    | succ n =>
      simp [go, runBlock, exec, put, bytes_at, src, ix, pat, room, past]
      apply settles.relax (jump hs room c n _ frame 9 (.inr ⟨.inl rfl,no⟩)) (by omega)

def cost (p : List Nat) := 24 + 4*p.length + 15*(p.length+1)
def body (n : Nat) (c : Bool) := bytes_at_run n c bytes_at bytes_at_ensures_0 same_bytes

theorem enters (hs : s.length < limit) (room : i+p.length < limit)
    (c : Bool) (fuel : Nat) :
    settles fuel (cost p) (body fuel c s i p) (bitAt s i p) := by
  have bound : 18446744073709551615 < limit := by decide
  have hp : p.length ≤ 18446744073709551615 := by unfold limit at *; omega
  have hd : 18446744073709551615 - p.length < limit := by omega
  have hi : i ≤ 18446744073709551615 - p.length := by unfold limit at *; omega
  cases c with
  | false =>
    match fuel with
    | 0 | 1 | 2 =>
      simp [settles, agrees, body, bytes_at_run, init, runBlock, exec, put, bindArgs, bytes_at, cost] <;> omega
    | n+3 =>
      simp [body, bytes_at_run, init, runBlock, exec, put, bindArgs, bytes_at]
      apply settles.relax (choose hs room false n _ _) (by unfold cost budget; omega)
      exact ⟨rfl,rfl,rfl⟩
  | true =>
    match fuel with
    | 0 | 1 | 2 | 3 | 4 =>
      simp [settles, agrees, body, bytes_at_run, init, runBlock, exec, put,
        bindArgs, bytes_at, cost, bound, hp, hd, hi] <;> omega
    | n+5 =>
      simp [body, bytes_at_run, init, runBlock, exec, put, bindArgs, bytes_at, bound, hp, hd, hi]
      apply settles.relax (choose hs room true n _ _) (by unfold cost budget; omega)
      exact ⟨rfl,rfl,rfl⟩

theorem rejects (s : List Nat) (hp : p.length < limit)
    (bad : ¬ i ≤ 18446744073709551615 - p.length) (fuel : Nat) :
    body fuel true s i p = if fuel < 3 then timeout else failedRequires := by
  have bound : 18446744073709551615 < limit := by decide
  have size : p.length ≤ 18446744073709551615 := by unfold limit at *; omega
  have hd : 18446744073709551615 - p.length < limit := by omega
  match fuel with
  | 0 | 1 | 2 | _+3 =>
    simp [body, bytes_at_run, init, runBlock, exec, put, bindArgs, bytes_at,
      bound, size, hd, bad] <;> split <;> first | rfl | omega

theorem correct (hs : s.length < limit) (room : i+p.length < limit) (c : Bool) :
    (∀ n, agrees (body n c s i p) (bitAt s i p)) ∧
    (∀ n, cost p ≤ n → body n c s i p = returned (bitAt s i p)) ∧
    (∀ n b, body n c s i p = returned b →
      (b = true ↔ i+p.length ≤ s.length ∧ (s.drop i).take p.length = p)) := by
  refine ⟨fun n => (enters hs room c n).1, fun n => (enters hs room c n).2, ?_⟩
  intro n b done
  have h := (enters hs room c n).1
  simp [agrees, done] at h
  simp [h, bitAt, suffixBit]

theorem ensures (hs : s.length < limit) (room : i+p.length < limit)
    {c r : Bool} {fuel : Nat} (done : body fuel c s i p = returned r) :
    pred (budget p) c s i p r = returned true := by
  have h := (enters hs room c fuel).1
  simp [agrees, done] at h
  rw [(predicate hs room c r (budget p)).2 (Nat.le_refl _), h]
  simp

end Pilot.Window

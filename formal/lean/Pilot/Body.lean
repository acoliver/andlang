import Pilot.Window
namespace Pilot.Window
open Outcome Value
set_option maxRecDepth 16000
set_option maxHeartbeats 4000000

abbrev go (c : Bool) (fuel : Nat) :=
  runBlock c fuel [(bytes_at_ensures_0,false),(same_bytes,true)] false bytes_at

structure Frame (s : List Nat) (i : Nat) (p : List Nat) (u : Bank) : Prop where
  src : u 0 = some (lexer s)
  ix : u 1 = some (num i)
  pat : u 2 = some (text p)

variable {s p : List Nat} {i : Nat} {u : Bank}

theorem finish (hs : s.length < limit) (room : i+p.length < limit)
    (c : Bool) (fuel : Nat) (v : Bank) (frame : Frame s i p u)
    (result : u 5 = some (bit (bitAt s i p))) :
    settles fuel (budget p + 5) (go c fuel 8 u v) (bitAt s i p) := by
  obtain ⟨src, ix, pat⟩ := frame
  cases c with
  | false =>
    match fuel with
    | 0 | 1 | 2 | _+3 =>
      simp [settles, agrees, go, runBlock, exec, put, bytes_at, result] <;> omega
  | true =>
    match fuel with
    | 0 | 1 =>
      simp [settles, agrees, go, runBlock, exec, put, bytes_at, result] <;> omega
    | n+2 =>
      have post := predicate hs room true (bitAt s i p) n
      simp only [beq_self_eq_true] at post
      rcases post.1 with short | done
      · have small : ¬ budget p + 5 ≤ n + 2 := by
          intro h
          have ok := post.2 (by omega)
          rw [short] at ok
          contradiction
        simp [settles, agrees, go, runBlock, exec, put, bytes_at, result, src, ix, pat,
          pred, bytes_at_predicate_run, small] at short ⊢
        rw [short]
        exact Or.inl rfl
      · simp [go, runBlock, exec, put, bytes_at, result, src, ix, pat,
          pred, bytes_at_predicate_run] at done ⊢
        rw [done]
        match n with
        | 0 | 1 | 2 | _+3 =>
          simp [settles, agrees, runBlock, exec, put, bytes_at] <;> omega

theorem settles.relax {n k m j : Nat} {x : Outcome} {b : Bool}
    (h : settles n k x b) (g : j ≤ m → k ≤ n) : settles m j x b :=
  ⟨h.1, fun e => h.2 (g e)⟩

theorem jump (hs : s.length < limit) (room : i+p.length < limit)
    (c : Bool) (fuel : Nat) (v : Bank) (frame : Frame s i p u) (pc : Nat)
    (atExit : (pc = 14 ∧ bitAt s i p = true) ∨
      ((pc = 9 ∨ pc = 15) ∧ bitAt s i p = false)) :
    settles fuel (budget p + 6) (go c fuel pc u v) (bitAt s i p) := by
  cases fuel with
  | zero => exact ⟨.inl rfl, by omega⟩
  | succ n =>
    rcases atExit with ⟨rfl, ret⟩ | ⟨rfl|rfl,ret⟩
    all_goals
      simp [go, runBlock, exec, bytes_at]
      apply settles.relax (finish hs room c n _ _ _) (by omega)
      · exact ⟨frame.src, frame.ix, frame.pat⟩
      · rw [ret]; rfl

def loopPC (k : Nat) (p : List Nat) := if k < p.length then 12 else 14

theorem loop (hs : s.length < limit) (room : i+p.length < limit)
    (win : i+p.length ≤ s.length) (c : Bool) (fuel : Nat) (v : Bank)
    (frame : Frame s i p u) (k : Nat) (hk : k ≤ p.length)
    (cur : u 6 = some (num k)) (bound : u 7 = some (num p.length))
    (inv : suffixBit s i p k = bitAt s i p) :
    settles fuel (budget p + 6 + 4 * (p.length - k))
      (go c fuel (loopPC k p) u v) (bitAt s i p) := by
  generalize hd : p.length - k = d
  induction d generalizing k fuel u v with
  | zero =>
    have eq : k = p.length := by omega
    subst k
    have yes : bitAt s i p = true := by simp [← inv, suffixBit]
    simpa [loopPC] using jump hs room c fuel v frame 14 (.inl ⟨rfl,yes⟩)
  | succ d ih =>
    have lt : k < p.length := by omega
    have source : i+k < s.length := by omega
    have fits : i+k < limit := by omega
    have fits' : k+1 < limit := by omega
    have one : 1 < limit := by decide
    rw [suffixStep win lt] at inv
    have src := frame.src
    have ix := frame.ix
    have pat := frame.pat
    by_cases eq : s[i+k] = p[k]
    · rw [if_pos eq] at inv
      match fuel with
      | 0 | 1 | 2 | 3 =>
        simp [settles, agrees, go, loopPC, lt, runBlock, exec, put, bytes_at, src, ix, pat,
          cur, fits, List.getElem?_eq_getElem lt, List.getElem?_eq_getElem source, eq, eqValue] <;> omega
      | n+4 =>
        simp [go, loopPC, lt, runBlock, exec, put, bytes_at, src, ix, pat,
          cur, bound, fits, fits', one, List.getElem?_eq_getElem lt,
          List.getElem?_eq_getElem source, eq, eqValue]
        apply settles.relax (ih n _ _ (k+1) (by omega) _ _ inv (by omega)) (by omega)
        · exact ⟨frame.src, frame.ix, frame.pat⟩
        · rfl
        · exact bound
    · rw [if_neg eq] at inv
      cases fuel with
      | zero => exact ⟨.inl rfl, by omega⟩
      | succ n =>
        simp [go, loopPC, lt, runBlock, exec, put, bytes_at, src, ix, pat,
          cur, fits, List.getElem?_eq_getElem lt, List.getElem?_eq_getElem source, eq, eqValue]
        apply settles.relax (jump hs room c n _ _ 15 (.inr ⟨.inr rfl,inv.symm⟩)) (by omega)
        exact ⟨frame.src, frame.ix, frame.pat⟩
end Pilot.Window

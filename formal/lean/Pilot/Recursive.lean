import Pilot.Generated

namespace Pilot
open Outcome Value
set_option maxRecDepth 16000
set_option maxHeartbeats 3000000

-- Run the exported recursive program, with the same self-call convention
-- as the linked helper used by bytes_at. No source-level evaluator.
def sameRun (fuel : Nat) (checks : Bool) (s : List Nat) (i : Nat) (p : List Nat) (k : Nat) :=
  init (runBlock checks fuel [] true same_bytes) same_bytes [text s, num i, text p, num k]

def suffixBit (s : List Nat) (i : Nat) (p : List Nat) (k : Nat) :=
  decide ((s.drop (i+k)).take (p.length-k) = p.drop k)

variable {s p : List Nat} {i k : Nat}

def agrees (x : Outcome) (b : Bool) : Prop := x = timeout ∨ x = returned b

theorem sameBaseAll (fuel : Nat) (checks : Bool) (hs : s.length < limit)
    (hw : i + p.length ≤ s.length) :
    agrees (sameRun fuel checks s i p p.length) true := by
  have hi : i ≤ s.length := by omega
  have hs' : s.length - i < limit := by omega
  have hp : p.length ≤ s.length - i := by omega
  match fuel with
  | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | _+10 =>
    cases checks <;> simp (config := { maxSteps := 20000 }) [agrees, sameRun, init, runBlock, exec, put,
      bindArgs, same_bytes, hi, hp, hs', eqValue]

theorem shortRun (fuel : Nat) (checks : Bool) (hs : s.length < limit)
    (hw : i + p.length ≤ s.length) (hk : k < p.length)
    (short : fuel < if checks then 11 else 5) :
    sameRun fuel checks s i p k = timeout := by
  have hi : i ≤ s.length := by omega
  have hs' : s.length - i < limit := by omega
  have hp : p.length ≤ s.length - i := by omega
  have hk' : k ≤ p.length := by omega
  have hn : k ≠ p.length := by omega
  have hi' : i+k < s.length := by omega
  have hlim : i+k < limit := by omega
  cases checks
  · match fuel with
    | 0 | 1 | 2 | 3 | 4 =>
      simp (config := { maxSteps := 20000 }) [sameRun, init, runBlock, exec, put,
        bindArgs, same_bytes, hn, hlim, eqValue, List.getElem?_eq_getElem hk,
        List.getElem?_eq_getElem hi']
    | _+5 => simp at short; omega
  · match fuel with
    | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 =>
      simp (config := { maxSteps := 20000 }) [sameRun, init, runBlock, exec, put,
        bindArgs, same_bytes, hi, hp, hs', hk', hn, hlim, eqValue,
        List.getElem?_eq_getElem hk, List.getElem?_eq_getElem hi']
    | _+11 => simp at short; omega

-- A self call consumes 11 blocks with checks, 5 without. There are
-- two continuation blocks after it, one on a mismatch.
theorem sameStepAll (n : Nat) (checks b : Bool) (hs : s.length < limit)
    (hw : i + p.length ≤ s.length) (hk : k < p.length)
    (ih : agrees (sameRun n checks s i p (k+1)) b) :
    agrees (sameRun (if checks then n+11 else n+5) checks s i p k)
      (if s[i+k]'(by omega) = p[k] then b else false) := by
  have hi : i ≤ s.length := by omega
  have hs' : s.length - i < limit := by omega
  have hp : p.length ≤ s.length - i := by omega
  have hk' : k ≤ p.length := by omega
  have hn : k ≠ p.length := by omega
  have hi' : i+k < s.length := by omega
  have hlim : i+k < limit := by omega
  have hlim' : k+1 < limit := by omega
  have h1 : 1 < limit := by decide
  by_cases h : s[i+k] = p[k]
  all_goals
    cases checks <;> simp (config := { maxSteps := 20000 }) [agrees, sameRun, init, runBlock, exec, put,
      bindArgs, same_bytes, hi, hp, hs', hk', hn, hi', hlim, hlim', h1, eqValue,
      List.getElem?_eq_getElem hk, List.getElem?_eq_getElem hi', h] at ih ⊢
  all_goals
    first
    | rcases ih with ht | hr
      · rw [ht]; exact Or.inl rfl
      · rw [hr]
        match n with
        | 0 | 1 => exact Or.inl rfl
        | _+2 => exact Or.inr rfl
    | simp only [(beq_eq_false_iff_ne _ _).mpr h]
      match n with
      | 0 => exact Or.inl rfl
      | _+1 => exact Or.inr rfl

theorem sameBase (n : Nat) (checks : Bool) (hs : s.length < limit)
    (hw : i + p.length ≤ s.length) :
    sameRun (n+10) checks s i p p.length = returned true := by
  have hi : i ≤ s.length := by omega
  have hs' : s.length - i < limit := by omega
  have hp : p.length ≤ s.length - i := by omega
  cases checks <;> simp (config := { maxSteps := 20000 }) [sameRun, init, runBlock, exec, put,
    bindArgs, same_bytes, hi, hp, hs', eqValue]

theorem sameStep (n : Nat) (checks b : Bool) (hs : s.length < limit)
    (hw : i + p.length ≤ s.length) (hk : k < p.length)
    (fuel : 2 ≤ n) (ih : sameRun n checks s i p (k+1) = returned b) :
    sameRun (if checks then n+11 else n+5) checks s i p k =
      if s[i+k]'(by omega) = p[k] then returned b
      else returned false := by
  have hi : i ≤ s.length := by omega
  have hs' : s.length - i < limit := by omega
  have hp : p.length ≤ s.length - i := by omega
  have hk' : k ≤ p.length := by omega
  have hn : k ≠ p.length := by omega
  have hi' : i+k < s.length := by omega
  have hlim : i+k < limit := by omega
  have hlim' : k+1 < limit := by omega
  have h1 : 1 < limit := by decide
  by_cases h : s[i+k] = p[k]
  all_goals
    cases checks <;> simp (config := { maxSteps := 20000 }) [sameRun, init, runBlock, exec, put,
      bindArgs, same_bytes, hi, hp, hs', hk', hn, hi', hlim, hlim', h1, eqValue,
      List.getElem?_eq_getElem hk, List.getElem?_eq_getElem hi', h] at ih ⊢
    all_goals try rw [ih]
  all_goals
    obtain ⟨m, rfl⟩ : ∃ m, n = m + 2 := ⟨n-2, by omega⟩
    try simp only [(beq_eq_false_iff_ne _ _).mpr h]
    rfl

theorem suffixStep (hw : i + p.length ≤ s.length) (hk : k < p.length) :
    suffixBit s i p k =
      if s[i+k]'(by omega) = p[k] then suffixBit s i p (k+1) else false := by
  have hi : i+k < s.length := by omega
  unfold suffixBit
  rw [List.drop_eq_getElem_cons hi, List.drop_eq_getElem_cons hk,
      show p.length - k = p.length - (k+1) + 1 by omega, List.take_succ_cons]
  by_cases h : s[i+k] = p[k] <;> simp [h, Nat.add_assoc, -List.getElem_cons_drop]

theorem sameExact (checks : Bool) (hs : s.length < limit)
    (hw : i + p.length ≤ s.length) (hk : k ≤ p.length)
    (fuel : Nat) (enough : 15 * (p.length - k + 1) ≤ fuel) :
    sameRun fuel checks s i p k = returned (suffixBit s i p k) := by
  generalize hd : p.length - k = d at enough
  induction d generalizing k fuel with
  | zero =>
    have eq : k = p.length := by omega
    subst k
    rw [show fuel = fuel - 10 + 10 by omega, sameBase _ checks hs hw]
    simp [suffixBit]
  | succ d ih =>
    have lt : k < p.length := by omega
    let cost := if checks then 11 else 5
    have hc : cost ≤ 11 := by dsimp [cost]; split <;> omega
    have recEq := ih (k := k+1) (by omega) (fuel - cost) (by omega) (by omega)
    have step := sameStep (fuel - cost) checks _ hs hw lt (by omega) recEq
    rw [show (if checks then fuel - cost + 11 else fuel - cost + 5) = fuel by
          dsimp [cost]; cases checks <;> simp <;> omega] at step
    rw [step, suffixStep hw lt]
    split <;> rfl

theorem sameAll (checks : Bool) (hs : s.length < limit)
    (hw : i + p.length ≤ s.length) (hk : k ≤ p.length) (fuel : Nat) :
    agrees (sameRun fuel checks s i p k) (suffixBit s i p k) := by
  generalize hd : p.length - k = d
  induction d generalizing k fuel with
  | zero =>
    have eq : k = p.length := by omega
    subst k
    simpa [suffixBit] using sameBaseAll fuel checks hs hw
  | succ d ih =>
    have lt : k < p.length := by omega
    by_cases short : fuel < if checks then 11 else 5
    · exact Or.inl (shortRun fuel checks hs hw lt short)
    let cost := if checks then 11 else 5
    have recEq := ih (k := k+1) (by omega) (fuel - cost) (by omega)
    have step := sameStepAll (fuel - cost) checks _ hs hw lt recEq
    rw [show (if checks then fuel - cost + 11 else fuel - cost + 5) = fuel by
          dsimp [cost]; cases checks <;> simp at short ⊢ <;> omega] at step
    rw [suffixStep hw lt]
    exact step

-- Corresponding to SameBytesSpec.full_correct. The input can contain
-- arbitrary naturals. Only the source length needs an explicit width
-- bound because the valid-window hypotheses bound all other arithmetic.
theorem sameFull (checks : Bool) (hs : s.length < limit)
    (hw : i + p.length ≤ s.length) (hk : k ≤ p.length) :
    (∀ fuel, agrees (sameRun fuel checks s i p k) (suffixBit s i p k)) ∧
    (∀ fuel, same_bytes.blocks.length * (p.length - k + 1) ≤ fuel →
      sameRun fuel checks s i p k = returned (suffixBit s i p k)) ∧
    (∀ fuel b, sameRun fuel checks s i p k = returned b →
      (b = true ↔ (s.drop (i+k)).take (p.length-k) = p.drop k)) := by
  refine ⟨sameAll checks hs hw hk, ?_, ?_⟩
  · intro fuel enough
    exact sameExact checks hs hw hk fuel enough
  · intro fuel b yes
    have h := sameAll checks hs hw hk fuel
    simp [agrees, yes] at h
    simp [h, suffixBit]

-- Check both early guard exits and the subtraction guard with checks on.
theorem sameRejectSteps (hs : s.length < limit)
    (invalid : ¬ (k ≤ p.length ∧ i + p.length ≤ s.length))
    (fuel : Nat) :
    sameRun fuel true s i p k = timeout ∧ fuel < 7 ∨
      sameRun fuel true s i p k = failedRequires := by
  have hs' : s.length - i < limit := by omega
  have casesBad : (¬ k ≤ p.length) ∨
      (k ≤ p.length ∧ ¬ i ≤ s.length) ∨
      (k ≤ p.length ∧ i ≤ s.length ∧ ¬ p.length ≤ s.length - i) := by omega
  rcases casesBad with bad | ⟨hk, bad⟩ | ⟨hk, hi, bad⟩
  all_goals
    match fuel with
    | 0 | 1 | 2 | 3 | 4 | 5 | 6 | _+7 =>
      simp (config := { maxSteps := 20000 }) [sameRun, init, runBlock, exec, put,
        bindArgs, same_bytes, eqValue, hs', *]

theorem sameRejects (hs : s.length < limit)
    (invalid : ¬ (k ≤ p.length ∧ i + p.length ≤ s.length))
    (fuel : Nat) :
    sameRun fuel true s i p k = timeout ∧ fuel < same_bytes.blocks.length ∨
      sameRun fuel true s i p k = failedRequires := by
  apply (sameRejectSteps hs invalid fuel).imp _ id
  exact fun h => ⟨h.1, Nat.lt_of_lt_of_le h.2 (by decide)⟩

-- Taking two steps passes over the sole mismatch in the second byte.
def skippedByte : Code :=
  { same_bytes with blocks := same_bytes.blocks.map fun block =>
    { block with ops := block.ops.map fun op => match op with
      | .ConstUsize 36 1 => .ConstUsize 36 2
      | other => other } }

theorem skipMutation :
    sameRun 40 true [65,66] 0 [65,67] 0 = returned false ∧
    init (runBlock true 40 [] true skippedByte) skippedByte
      [text [65,66], num 0, text [65,67], num 0] = returned true := by
  constructor <;> rfl
end Pilot

import Pilot.Ownership

namespace Pilot.Ownership
open field mode intent

-- The bit instance of Syntax.tree. Keep Int and Unit distinct.
inductive Fact where
  | int (b : Bool) | unit (b : Bool) | pair (l r : Fact)
  deriving Repr, DecidableEq

namespace Fact

def ready : Fact → Bool
  | .int b | .unit b => b
  | .pair l r => ready l && ready r

def allPresent : Fact → Prop
  | .int b | .unit b => b = true
  | .pair l r => allPresent l ∧ allPresent r

theorem readySpec (t : Fact) : t.ready = true ↔ t.allPresent := by
  induction t <;> simp_all [ready, allPresent]

def mark (b : Bool) : Fact → Fact
  | .int _ => .int b
  | .unit _ => .unit b
  | .pair l r => .pair (mark b l) (mark b r)

def get : Fact → path → Option Fact
  | t, [] => some t
  | .pair l _, .Fst::p => get l p
  | .pair _ r, .Snd::p => get r p
  | _, _ => none

def put : Fact → path → Fact → Option Fact
  | _, [], x => some x
  | .pair l r, .Fst::p, x => (put l p x).map (fun l' => .pair l' r)
  | .pair l r, .Snd::p, x => (put r p x).map (.pair l)
  | _, _, _ => none

theorem readAfterWrite (p : path) (t x u : Fact) (h : t.put p x = some u) :
    u.get p = some x := by
  induction p generalizing t u with
  | nil => simp [put] at h; subst u; simp [get]
  | cons a p ih =>
    cases t <;> cases a <;> simp [put] at h
    all_goals
      obtain ⟨v, hv, rfl⟩ := h
      exact ih _ _ hv

theorem disjoint (p q : path) (t x u : Fact) (h : t.put p x = some u)
    (sep : path_overlap p q = false) : u.get q = t.get q := by
  induction p generalizing q t u with
  | nil => simp [path_overlap] at sep
  | cons a p ih =>
    cases t <;> cases a <;> simp [put] at h
    all_goals
      obtain ⟨v, hv, rfl⟩ := h
      cases q with
      | nil => simp [path_overlap] at sep
      | cons b q =>
        cases b <;> first | rfl | exact ih q _ _ hv sep

theorem marked (t : Fact) (b : Bool) : (t.mark b).ready = b := by
  induction t <;> simp_all [mark, ready]

-- Core0 at a selected local. Projection can fail, and a live overlap
-- always blocks a move. Local-number lookup is outside this theorem.
def takeAt (ls : loans) (slot : Nat) (t : Fact) (p : path) : Option Fact :=
  if clear_of Change (slot,p) ls then
    match t.get p with
    | some old => if old.ready then t.put p (old.mark false) else none
    | none => none
  else none

theorem moveSafety (ls : loans) (slot : Nat) (p : path) (t u : Fact)
    (ok : takeAt ls slot t p = some u) :
    clear_of Change (slot,p) ls = true ∧
    (∃ old, t.get p = some old ∧ old.allPresent ∧ u.get p = some (old.mark false)) ∧
    takeAt ls slot u p = none ∧
    (∀ q, path_overlap p q = false → u.get q = t.get q) := by
  cases hc : clear_of Change (slot,p) ls <;> simp [takeAt, hc] at ok
  cases hg : t.get p with
  | none => simp [hg] at ok
  | some old =>
    cases hr : old.ready <;> simp [hg, hr] at ok
    have h := readAfterWrite _ _ _ _ ok
    exact ⟨rfl, ⟨old, rfl, (readySpec _).mp hr, h⟩, by simp [takeAt, hc, h, marked],
      fun q sep => disjoint _ _ _ _ _ ok sep⟩

example : takeAt [] 0 (.pair (.int true) (.unit true)) [Fst] =
    some (.pair (.int false) (.unit true)) := by rfl
example : takeAt [] 0 (.pair (.int false) (.unit true)) [] = none := by rfl
example : takeAt [(Shared,(0,[]))] 0 (.pair (.int true) (.unit true)) [Snd] = none := by rfl
end Fact
end Pilot.Ownership

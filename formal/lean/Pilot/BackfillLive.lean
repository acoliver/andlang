import Pilot.Origins

namespace Live
open Pilot.Ownership

/- Port of formal/theories/Live.v from the historical source revision. -/
structure Writer where
  key : Nat
  root : place
  fields : path
  deriving DecidableEq, Repr

def extract (n : Nat) : List Writer → Option (Writer × List Writer)
  | [] => none
  | w :: rest =>
    if n == w.key then some (w, rest) else
      match extract n rest with
      | none => none
      | some (v, others) => some (v, w :: others)

structure Names where
  active : Origins.Env
  suffix : Nat → path
  writers : List Writer

def replace (s : Names) (ws : List Writer) : Names :=
  ⟨s.active, s.suffix, ws⟩
def empty : Names := ⟨[], fun _ => [], []⟩
def change (s : Names) (a : Origins.Op) : Option Names :=
  match Origins.transfer s.active a with
  | none => none
  | some e =>
    let old := s.suffix
    some ⟨e,
      match a with
      | .assignView dst src => fun n => if n == dst then old src else old n
      | _ => old,
      s.writers⟩
def bind (s : Names) (n : Nat) (p : place) (fs : path) : Names :=
  ⟨Origins.bind n (.loan p) s.active,
   fun k => if k == n then fs else s.suffix k,
   s.writers⟩
def selected (s : Names) (n : Nat) : Option place :=
  match Origins.lookup n s.active with
  | some (.loan (root, path)) => some (root, path ++ s.suffix n)
  | _ => none

def locks : Origins.Env → loans
  | [] => []
  | (_, .scalar) :: rest => locks rest
  | (_, .loan p) :: rest => (Pilot.Ownership.mode.Shared, p) :: locks rest

theorem clearShared (p q : place) (ls : loans) :
    clear_of Pilot.Ownership.intent.Change p ((Pilot.Ownership.mode.Shared, q) :: ls) =
      (!overlaps p q && clear_of Pilot.Ownership.intent.Change p ls) := by
  simp [clear_of]

theorem maskExact (e : Origins.Env) (p : place) :
    clear_of Pilot.Ownership.intent.Change p (locks e) = true ↔ Origins.transfer e (.write p) = some e := by
  have bridge : clear_of Pilot.Ownership.intent.Change p (locks e) = e.all (fun kv => Origins.excludes p kv.2) := by
    induction e with
    | nil => rfl
    | cons x rest ih =>
      obtain ⟨n, origin⟩ := x
      cases origin with
      | scalar => simpa [locks] using ih
      | loan q =>
        simp only [locks]
        rw [clearShared, ih]
        rfl
  rw [bridge]
  by_cases h : e.all (fun kv => Origins.excludes p kv.2) = true <;>
    simp [Origins.transfer, h]

inductive History : Names → List Origins.Op → Names → Prop
  | empty (s : Names) : History s [] s
  | acquire (s : Names) (n : Nat) (p : place) (fs : path) (xs : List Origins.Op) (t : Names) :
      History (bind s n p fs) xs t → History s (.bind n (.loan p) :: xs) t
  | edge (s : Names) (a : Origins.Op) (u : Names) (xs : List Origins.Op) (t : Names) :
      change s a = some u → History u xs t → History s (a :: xs) t

theorem projection (s : Names) (xs : List Origins.Op) (t : Names) (h : History s xs t) :
    Origins.Derives s.active xs t.active := by
  apply (Origins.exactCheck s.active xs t.active).mp
  induction h with
  | empty s => rfl
  | @acquire s n p fs xs t history ih =>
    simpa [Origins.check, Origins.transfer, Origins.bind] using ih
  | @edge s a u xs t changed history ih =>
    unfold change at changed
    cases transfer : Origins.transfer s.active a with
    | none => simp [transfer] at changed
    | some e =>
      simp [transfer] at changed
      cases changed
      simpa [Origins.check, transfer] using ih

theorem erasedLast (s : Names) (xs : List Origins.Op) (t : Names)
    (h : History s xs t) :
    ∀ c v, Origins.agrees s.active c v →
      ∃ d w, Origins.run c v xs = some (d, w) ∧ Origins.agrees t.active d w := by
  intro c v agrees
  exact Origins.originSafety (projection s xs t h) c v agrees

end Live

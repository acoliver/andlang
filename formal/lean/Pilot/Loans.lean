import Std
namespace Pilot.Ownership
inductive field where
  | Fst | Snd
  deriving DecidableEq, Repr
open field

abbrev path := List field

abbrev place := Nat × path

def path_overlap (p q : path) : Bool :=
  match p, q with
  | [], _ | _, [] => true
  | Fst :: p', Fst :: q' | Snd :: p', Snd :: q' => path_overlap p' q'
  | _, _ => false

def overlaps (p q : place) : Bool :=
  (p.1 == q.1) && path_overlap p.2 q.2

inductive mode where
  | Shared | Exclusive
  deriving DecidableEq, Repr
open mode

abbrev loans := List (mode × place)

inductive access where
  | Owner (p : place) | Via (name : Nat) (fields : path)
  deriving DecidableEq, Repr
open access

inductive intent where
  | Read | Change
  deriving DecidableEq, Repr
open intent

def clear_of (i : intent) (p : place) (L : loans) : Bool :=
  L.all fun (m, q) =>
    match i, m with
    | Read, Shared => true
    | _, _ => !(overlaps p q)

def select_loan (n : Nat) (L : loans) : Option ((mode × place) × loans) :=
  match n, L with
  | _, [] => none
  | 0, l :: rest => some (l, rest)
  | n'+1, l :: rest =>
      match select_loan n' rest with
      | some (picked, others) => some (picked, l :: others)
      | none => none

def may_use (i : intent) (m : mode) : Bool :=
  match i, m with | Change, Shared => false | _, _ => true

def resolve (L : loans) (i : intent) (a : access)
    : Option (place × Option place) :=
  match a with
  | Owner p => if clear_of i p L then some (p, none) else none
  | Via n fs =>
      match select_loan n L with
      | some ((m, (x, base)), others) =>
          let p := (x, base ++ fs)
          if may_use i m && clear_of i p others
          then some (p, some (x, base)) else none
      | none => none

def borrow_intent (m : mode) : intent :=
  match m with | Shared => Read | Exclusive => Change

end Pilot.Ownership

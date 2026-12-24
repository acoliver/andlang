import Pilot.BackfillGraphCallMain

set_option autoImplicit false

namespace Core0.GraphForward
open Pilot.Ownership Core1

/-- A forwarding source is either a local place or a borrowed parameter path. -/
inductive Source where
  | loc (place : Pilot.Ownership.place)
  | param (index : Nat) (fields : Pilot.Ownership.path)
  deriving DecidableEq

def sourceOf : Pilot.Ownership.access → Source
  | .Owner p => .loc p
  | .Via n fields => .param n fields

/-- Resolve a forwarding source into the callee's installed layout. -/
def resolvePlace (I : Core1.Layout) (C : Core1.Scope) : Source → Pilot.Ownership.place
  | .loc p => localPlace I p
  | .param n fields =>
      match lookupGrant C n with
      | some (_, grant) => subplace grant.target fields
      | none => (0, [])

/-- The authority chain used when resolving a forwarded parameter. -/
def resolveVia (C : Core1.Scope) : Source → List Nat
  | .loc _ => []
  | .param n _ =>
      match lookupGrant C n with
      | some (index, grant) => index :: grant.ancestors
      | none => []

def realGrant (I : Core1.Layout) (C : Core1.Scope) (loan : mode × Source) : Core1.Grant :=
  lendGrant loan.1 (resolvePlace I C loan.2) (resolveVia C loan.2)

def realGrants (I : Core1.Layout) (C : Core1.Scope) (grants : List (Option (mode × Source))) :
    List (Option Core1.Grant) :=
  grants.map (Option.map (realGrant I C))

def realLoans (I : Core1.Layout) (C : Core1.Scope) (loans : List (mode × Source)) :
    Pilot.Ownership.loans :=
  loans.map fun loan => (loan.1, resolvePlace I C loan.2)

def grantCompat (a b : Core1.Grant) : Bool :=
  clear_of (borrow_intent a.grantMode) a.target [(b.grantMode, b.target)]

def disjointGrants (grants : List (Option Core1.Grant)) : Prop :=
  ∀ (i j : Nat) a b, i ≠ j → grants[i]? = some (some a) → grants[j]? = some (some b) →
    grantCompat a b = true

def validSource (d : Core2.Definition) (borrowMode : mode) (source : Source) : Bool :=
  match source with
  | .loc _ => true
  | .param n _ =>
      match d.parameters[n]? with
      | some (passing, _) =>
          match loanMode passing with
          | some parameterMode => may_use (borrow_intent borrowMode) parameterMode
          | none => false
      | none => false

def compatSource (left right : mode × Source) : Bool :=
  match left.2, right.2 with
  | .loc p, .loc q =>
      clear_of (borrow_intent left.1) p [(right.1, q)]
  | .param n fs, .param n' fs' =>
      if n == n' then
        clear_of (borrow_intent left.1) (0, fs) [(right.1, (0, fs'))]
      else true
  | _, _ => true

end Core0.GraphForward

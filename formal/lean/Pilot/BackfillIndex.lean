import Pilot.BackfillCore2Soundness

/- `formal/theories/Index.v`: the checked collection-index fragment. -/

set_option autoImplicit false

namespace Core2.Index
open Pilot.Ownership Pilot.Memory

abbrev Heap := place → List Int
abbrev Inputs := Nat → Nat
abbrev Address := (mode × place) × Nat

def mask (L : List Address) : loans := L.map fun ((m,p),_) => (m,p)
def protectMask (C : Core2.Scope) (L : List Address) := Core2.protect C (mask L)

def samePlace (p q : place) : Decidable (p = q) := inferInstance
def put (M : Heap) (p : place) (xs : List Int) : Heap :=
  fun q => match samePlace p q with | isTrue _ => xs | isFalse _ => M q

def setAt (xs : List Int) (k : Nat) (z : Int) : List Int :=
  match xs, k with
  | [], _ => []
  | _ :: rest, 0 => z :: rest
  | x :: rest, j+1 => x :: setAt rest j z

inductive Op where
  | bind (m : mode) (p : place) (slot : Nat)
  | end
  | copy (n : Nat)
  | store (n : Nat) (z : Int)
  | replace (p : place) (xs : List Int)
  deriving DecidableEq, Repr

structure Context where
  leaves : List place
  ambient : Core2.Scope

def member (D : List place) (p : place) : Bool := D.contains p
def allowed (D : Context) (L : loans) (i : intent) (p : place) : Bool :=
  match Core2.authorize Core1.mainLayout (Core2.protect D.ambient L) i (.Owner p) with
  | some _ => true
  | none => false

def check (D : Context) (L : loans) : List Op → Bool
  | [] => L.isEmpty
  | .bind m p _ :: k =>
      member D.leaves p && allowed D L (borrow_intent m) p && check D ((m,p)::L) k
  | .end :: k => match L with | [] => false | _::R => check D R k
  | .copy n :: k => match L[n]? with | some _ => check D L k | none => false
  | .store n _ :: k =>
      match L[n]? with | some (.Exclusive,_) => check D L k | _ => false
  | .replace p _ :: k => member D.leaves p && allowed D L .Change p && check D L k

structure Config where
  mem : Heap
  views : List Address
  code : List Op
  reads : List Int

def runConfig (M : Heap) (L : List Address) (todo : List Op) (log : List Int) : Config :=
  ⟨M,L,todo,log⟩

inductive Outcome where
  | more (c : Config)
  | done (M : Heap) (trace : List Int)
  | bounds (p : place) (index size : Nat) (trace : List Int)
  | wrong

/-- Operational execution does not call the checker. -/
def advance (args : Inputs) (c : Config) : Outcome := Id.run do
  let M := c.mem
  let L := c.views
  let log := c.reads
  match c.code with
  | [] => match L with | [] => return .done M log | _ => return .wrong
  | .bind m p slot :: k =>
      let i := args slot
      match (M p)[i]? with
      | none => return .bounds p i (M p).length log
      | some _ => return .more (runConfig M (((m,p),i)::L) k log)
  | .end :: k => match L with
      | [] => return .wrong
      | _::R => return .more (runConfig M R k log)
  | .copy n :: k => match L[n]? with
      | none => return .wrong
      | some ((_,p),i) => match (M p)[i]? with
          | none => return .wrong
          | some z => return .more (runConfig M L k (z::log))
  | .store n z :: k => match L[n]? with
      | some ((.Exclusive,p),i) =>
          match (M p)[i]? with
          | none => return .wrong
          | some _ => return .more (runConfig (put M p (setAt (M p) i z)) L k log)
      | _ => return .wrong
  | .replace p xs :: k => return .more (runConfig (put M p xs) L k log)

inductive Reaches (args : Inputs) (c : Config) : Config → Prop
  | here : Reaches args c c
  | later {d e} : Reaches args c d → advance args d = .more e → Reaches args c e

def run (fuel : Nat) (args : Inputs) (c : Config) : Outcome :=
  match fuel with
  | 0 => .more c
  | n+1 => match advance args c with
      | .more d => run n args d
      | r => r

end Core2.Index

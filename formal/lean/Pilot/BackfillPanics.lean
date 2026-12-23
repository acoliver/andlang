import Pilot.Destruction
import Pilot.BackfillIndex
import Pilot.BackfillIndexExamples

/- D010: terminal panics and the control projection of the index machine. -/
set_option autoImplicit false

namespace Core0.Panics
open Pilot.Memory Pilot.Ownership Core2

inductive Reason where
  | explicit
  | assertion
  | badIndex (atIndex size : Nat)
  | hookPanic (id : Nat)

inductive Instruction where
  | raise
  | assert (condition : Bool)
  | checkIndex (offset size : Nat)
  | cleanup (L : loans) (a : Deferred.Action)
  | dropEvent (e : Destruction.Event)

inductive Result where
  | resume (M : Store) (trace : List Destruction.Event)
  | aborted (why : Reason) (trace : List Destruction.Event)
  | stuck

def one (fails : Nat → Bool) (M : Store) (log : List Destruction.Event) : Instruction → Result
  | .raise => .aborted .explicit log
  | .assert true => .resume M log
  | .assert false => .aborted .assertion log
  | .checkIndex i n => if i < n then .resume M log else .aborted (.badIndex i n) log
  | .cleanup L a =>
      match Deferred.perform M (L, a) with
      | none => .stuck
      | some N => .resume N log
  | .dropEvent e =>
      -- Entry into the user hook is observable even when the hook fails.
      let next := log ++ [e]
      match e with
      | .user id => if fails id then .aborted (.hookPanic id) next else .resume M next
      | _ => .resume M next

def execute (fails : Nat → Bool) : List Instruction → Result → Result
  | op :: rest, .resume M log => execute fails rest (one fails M log op)
  | _, state => state

inductive Typed : Facts → Instruction → Facts → Prop where
  | tRaise (F) : Typed F .raise F
  | tAssert (F b) : Typed F (.assert b) F
  | tIndex (F i n) : Typed F (.checkIndex i n) F
  | tDrop (F e) : Typed F (.dropEvent e) F
  | tCleanup (F L a G) : Deferred.Enabled L F a G → Typed F (.cleanup L a) G

inductive Path : Facts → List Instruction → Facts → Prop where
  | stop (F) : Path F [] F
  | next (F op G rest H) : Typed F op G → Path G rest H → Path F (op :: rest) H

def defined : Reason → Prop
  | .badIndex i n => n ≤ i
  | _ => True

def safe (G : Facts) : Result → Prop
  | .resume M _ => Matches G M
  | .aborted r _ => defined r
  | .stuck => False

/-- Only control crosses this boundary. The index heap and read trace are separate. -/
def indexExit (M : Store) (log : List Destruction.Event) : Index.Outcome → Result
  | .done _ _ => .resume M log
  | .bounds _ i n _ => .aborted (.badIndex i n) log
  | .more _ | .wrong => .stuck

namespace Examples

def start := Result.resume [] []
def pending := Instruction.cleanup [] (.takeAt (0, []))
def slots : List Destruction.Binding := [(0, .leaf 1), (1, .pair (some 2) (.leaf 3) (.leaf 4))]
def clean := (Destruction.expected slots).map Instruction.dropEvent

end Examples


/-- Independent specification of the reason and complete trace of a fault. -/
def fault (fails : Nat → Bool) (log : List Destruction.Event) :
    Instruction → Option (Reason × List Destruction.Event)
  | .raise => some (.explicit, log)
  | .assert false => some (.assertion, log)
  | .checkIndex i n => if n ≤ i then some (.badIndex i n, log) else none
  | .dropEvent (.user n) => if fails n then some (.hookPanic n, log ++ [.user n]) else none
  | _ => none

end Core0.Panics

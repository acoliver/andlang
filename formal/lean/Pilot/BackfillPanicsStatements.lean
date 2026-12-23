import Pilot.BackfillPanicsProofs

/- Statement checks for every Lemma, Theorem and Example in Panics.v. -/
set_option autoImplicit false

namespace Core0.Panics
open Pilot.Memory Core2

example : ∀ (fails : Nat → Bool) (F : Facts) (op : Instruction) (G : Facts)
    (M : Store) (log : List Destruction.Event),
    Typed F op G → Matches F M → safe G (one fails M log op) := oneSafe

example : ∀ (fails : Nat → Bool) (F : Facts) (ops : List Instruction) (G : Facts),
    Path F ops G → ∀ (M : Store) (log : List Destruction.Event),
    Matches F M → safe G (execute fails ops (.resume M log)) := pathSafe

example : ∀ (fails : Nat → Bool) (pre post : List Instruction) (state : Result),
    execute fails (pre ++ post) state = execute fails post (execute fails pre state) := appendRun

example : ∀ (fails : Nat → Bool) (pre post : List Instruction) (state : Result)
    (why : Reason) (log : List Destruction.Event),
    execute fails pre state = .aborted why log →
    execute fails (pre ++ post) state = .aborted why log := abortStops

example : ∀ (D : Index.Context) (args : Index.Inputs) (heap : Index.Heap) (ops : List Index.Op)
    (F : Facts) (M : Store) (log : List Destruction.Event),
    Index.check D [] ops = true → Matches F M →
    safe F (indexExit M log (Index.run (Nat.succ ops.length) args ⟨heap, [], ops, []⟩)) :=
  indexDefined

example :
    (∀ fails F ops G, Path F ops G → ∀ M log, Matches F M →
      safe G (execute fails ops (.resume M log))) ∧
    (∀ fails pre post state why log, execute fails pre state = .aborted why log →
      execute fails (pre ++ post) state = .aborted why log) ∧
    (∀ D args heap ops F M log, Index.check D [] ops = true → Matches F M →
      safe F (indexExit M log (Index.run (Nat.succ ops.length) args ⟨heap, [], ops, []⟩))) :=
  abortSafety

namespace Examples

example : execute (fun _ => false) [pending] start = .stuck := badCleanupIsStuck
example : execute (fun _ => false) [.assert false, pending] start = .aborted .assertion [] :=
  noUnwind
example : execute (fun _ => false) [.checkIndex 2 2, .raise] start = .aborted (.badIndex 2 2) [] :=
  exactBoundary
example : execute (fun _ => true) clean start = .aborted (.hookPanic 2) [.user 2] := abortInDrop
example : execute (fun _ => false) clean start = .resume [] (Destruction.expected slots) :=
  normalCleanup

end Examples

example : indexExit [] [] (IndexExamples.execute (fun _ => 0) IndexExamples.stale) = .stuck :=
  staleProjectsToStuck
example : indexExit [] [] (IndexExamples.execute (fun i => 2 * i) IndexExamples.twoReads) =
    .aborted (.badIndex 2 2) [] := boundsProjectsToAbort
example : indexExit [] [] (Index.run 1 (fun i => i)
    ⟨IndexExamples.initial, [], IndexExamples.twoReads, []⟩) = .stuck := outOfFuelIsStuck

example : ∀ (fails : Nat → Bool) (F : Facts) (op : Instruction) (G : Facts)
    (M : Store) (log : List Destruction.Event), Typed F op G → Matches F M →
    match fault fails log op with
    | some (r,t) => one fails M log op = .aborted r t
    | none => ∃ N t, one fails M log op = .resume N t ∧ Matches G N := panicExact

end Core0.Panics

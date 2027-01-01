import Pilot.BackfillPanics
import Pilot.BackfillIndexSoundness
import Pilot.BackfillIndexExamples

set_option autoImplicit false

namespace Core0.Panics
open Pilot.Memory Core2

theorem oneSafe (fails : Nat → Bool) (F : Facts) (op : Instruction) (G : Facts)
    (M : Store) (log : List Destruction.Event) (typed : Typed F op G) (init : Matches F M) :
    safe G (one fails M log op) := by
  cases typed with
  | tRaise => exact True.intro
  | tAssert b => cases b <;> simp [one, safe, defined, init]
  | tIndex i n =>
      simp only [one]
      by_cases h : i < n
      · rw [if_pos h]
        exact init
      · rw [if_neg h]
        exact Nat.le_of_not_gt h
  | tDrop e =>
      cases e with
      | user id => cases h : fails id <;> simp [one, h, safe, defined, init]
      | destroy | retire | evaluated | install => exact init
  | tCleanup =>
      rename_i enabled
      obtain ⟨N, step, ok⟩ := Deferred.actionSound enabled init
      simpa only [one, step, safe] using ok

theorem pathSafe (fails : Nat → Bool) (F : Facts) (ops : List Instruction) (G : Facts)
    (path : Path F ops G) : ∀ M log, Matches F M → safe G (execute fails ops (.resume M log)) := by
  induction path with
  | stop => exact fun _ _ init => init
  | next F op G rest H typed _ ih =>
      intro M log init
      have ok := oneSafe fails F op G M log typed init
      rw [execute]
      cases step : one fails M log op <;> rw [step] at ok
      · exact ih _ _ ok
      · cases rest <;> exact ok
      · exact False.elim ok

theorem appendRun (fails : Nat → Bool) (pre post : List Instruction) (state : Result) :
    execute fails (pre ++ post) state = execute fails post (execute fails pre state) := by
  induction pre generalizing state with
  | nil => rfl
  | cons op rest ih =>
      cases state with
      | resume M log => exact ih (one fails M log op)
      | aborted | stuck => cases post <;> rfl

theorem abortStops (fails : Nat → Bool) (pre post : List Instruction) (state : Result)
    (why : Reason) (log : List Destruction.Event)
    (aborted : execute fails pre state = .aborted why log) :
    execute fails (pre ++ post) state = .aborted why log := by
  rw [appendRun, aborted]
  cases post <;> rfl

theorem indexDefined (D : Index.Context) (args : Index.Inputs) (heap : Index.Heap)
    (ops : List Index.Op) (F : Facts) (M : Store) (log : List Destruction.Event)
    (ok : Index.check D [] ops = true) (init : Matches F M) :
    safe F (indexExit M log (Index.run (Nat.succ ops.length) args (Index.runConfig heap [] ops []))) := by
  have done := Core2.IndexSoundness.checkedRun (args := args) (M := heap) ok
  cases step : Index.run (Nat.succ ops.length) args (Index.runConfig heap [] ops []) <;>
    rw [step] at done
  case done => exact init
  case bounds => exact done
  case more => exact False.elim done
  case wrong => exact False.elim done

theorem abortSafety :
    (∀ fails F ops G, Path F ops G → ∀ M log, Matches F M →
      safe G (execute fails ops (.resume M log))) ∧
    (∀ fails pre post state why log, execute fails pre state = .aborted why log →
      execute fails (pre ++ post) state = .aborted why log) ∧
    (∀ D args heap ops F M log, Index.check D [] ops = true → Matches F M →
      safe F (indexExit M log
        (Index.run (Nat.succ ops.length) args (Index.runConfig heap [] ops [])))) :=
  ⟨pathSafe, abortStops, indexDefined⟩

namespace Examples

theorem badCleanupIsStuck : execute (fun _ => false) [pending] start = .stuck := rfl

theorem noUnwind : execute (fun _ => false) [.assert false, pending] start =
    .aborted .assertion [] := rfl

theorem exactBoundary : execute (fun _ => false) [.checkIndex 2 2, .raise] start =
    .aborted (.badIndex 2 2) [] := rfl

theorem abortInDrop : execute (fun _ => true) clean start =
    .aborted (.hookPanic 2) [.user 2] := rfl

theorem normalCleanup : execute (fun _ => false) clean start =
    .resume [] (Destruction.expected slots) := rfl

end Examples

theorem staleProjectsToStuck :
    indexExit [] [] (Core0.IndexExamples.execute (fun _ => 0) Core0.IndexExamples.stale) = .stuck := rfl

theorem boundsProjectsToAbort :
    indexExit [] [] (Core0.IndexExamples.execute (fun i => 2 * i) Core0.IndexExamples.twoReads) =
      .aborted (.badIndex 2 2) [] := rfl

theorem outOfFuelIsStuck : indexExit [] [] (Index.run 1 (fun i => i)
    (Index.runConfig Core0.IndexExamples.initial [] Core0.IndexExamples.twoReads [])) = .stuck := rfl

theorem panicExact (fails : Nat → Bool) (F : Facts) (op : Instruction) (G : Facts)
    (M : Store) (log : List Destruction.Event) (typed : Typed F op G) (init : Matches F M) :
    match fault fails log op with
    | some (r,t) => one fails M log op = .aborted r t
    | none => ∃ N t, one fails M log op = .resume N t ∧ Matches G N := by
  cases typed with
  | tRaise => rfl
  | tAssert b =>
      cases b
      · rfl
      · exact ⟨M, log, rfl, init⟩
  | tIndex i n =>
      simp only [fault, one]
      by_cases h : n ≤ i
      · rw [if_pos h, if_neg (Nat.not_lt.mpr h)]
      · rw [if_neg h, if_pos (Nat.lt_of_not_ge h)]
        exact ⟨M, log, rfl, init⟩
  | tDrop e =>
      cases e with
      | user id =>
          cases h : fails id
          · simp only [fault, h, Bool.false_eq_true, if_false]
            exact ⟨M, log ++ [.user id], by simp [one, h], init⟩
          · simp [fault, one, h]
      | destroy | retire | evaluated | install => exact ⟨M, _, rfl, init⟩
  | tCleanup =>
      rename_i enabled
      obtain ⟨N, step, ok⟩ := Deferred.actionSound enabled init
      exact ⟨N, log, by simp only [one, step], ok⟩

end Core0.Panics

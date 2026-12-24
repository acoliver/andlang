import Pilot.BackfillLifetimeProofs
import Pilot.BackfillLastCasesGraphs
import Pilot.BackfillCallCasesProofs

set_option autoImplicit false

namespace Core0.DropCases
open Pilot.Memory Pilot.Ownership CallGraph LastCases
open CallCases (x never initial unit finiteEntry)

def ids (p : place) : Nat :=
  match p.2 with
  | .Fst :: _ => 10
  | .Snd :: _ => 11
  | [] => p.1

def ordinaryLayout := Lifetime.plain ids
def hooked : Lifetime.Layout := ⟨ids, fun p => match p.2 with
  | [] => some 8
  | _ => none⟩

def run (L : Lifetime.Layout) (fails : Nat → Bool) (g : Program) (M : Store) :=
  Lifetime.observe 100 L fails g (CallGraph.start 0) M []

def block := graph
  [.openRegion .block 1, .declare 0 2, .defer [.inspect (.move x)] 3, .declare 1 4, ret]

theorem blockOrder : run ordinaryLayout never block [occupied (.int 1), occupied (.int 2)] =
    some (.done (.int 7) [.int none, .int none] [.destroy 1, .retire 1, .retire 0]) := rfl

def two : Facts := [.int true, .int true]
def emptyPair (v : Value) (F : Facts) : Prop := v = .int 7 ∧ F = [.int false, .int false]

-- The defer consumes slot zero after the result is saved but before either retirement.
theorem blockChecks : certified block emptyPair 0 two := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨[], two, intTy, two, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 7 at hv
  subst v
  refine ⟨[], two, intTy, [.int false, .int true], rfl, rfl,
    ⟨rfl, .move (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
  intro _ _ _
  exact ⟨[.int false, .int false], rfl, [.int false, .int false], rfl, rfl, rfl⟩

theorem blockSafe (fails : Nat → Bool) (fuel : Nat) (M : Store) (out : Effects.Outcome Control)
    (matched : Matches two M)
    (observed : Lifetime.observe fuel ordinaryLayout fails block (CallGraph.start 0) M [] = some out) :
    out ≠ .wrong := by
  obtain ⟨inv, entry, graphOk⟩ := blockChecks
  have closed := Lifetime.plainLift ids block emptyPair inv graphOk
  have safeOut := Lifetime.allPrefixes ordinaryLayout fails block emptyPair inv closed fuel
    (CallGraph.start 0) M [] out ⟨two, matched, entry⟩ observed
  intro wrong
  subst out
  exact safeOut

def selfMove := graph [.eval (.atom (.move x)) (.store (.Owner x) 1), ret]

theorem afterRhs : run ordinaryLayout never selfMove initial =
    some (.done (.int 7) initial [.evaluated, .install, .destroy 0, .retire 0]) := rfl

def replacement := graph [.eval (.atom (.lit pairValue)) (.store (.Owner x) 1), ret]

theorem replacementOrder : run hooked never replacement pairStore =
    some (.done (.int 7) pairStore [.evaluated, .user 8, .destroy 10, .destroy 11, .install,
      .user 8, .destroy 10, .destroy 11, .retire 0]) := rfl

theorem failedHookNoInstall : run hooked (fun n => 8 == n) replacement pairStore =
    some (.aborted (.hookPanic 8) pairStore [.evaluated, .user 8]) := rfl

def partialMove := graph [.eval (.atom (.move (fieldPlace .Fst))) (.ignore 1), ret]

theorem skipMoved : run ordinaryLayout never partialMove pairStore =
    some (.done (.int 7) [.record (.int none) (.int (some 4))] [.destroy 11, .retire 0]) := rfl

theorem hookedPartialForbidden : run hooked never partialMove pairStore = some .wrong := rfl

def localCall : Program :=
  ⟨[(⟨[], .owned intTy, [intTy], .skip, .returnOwned (.atom unit)⟩, 1)], (fun
    | 0 => some (.eval (.call 0 []) .give)
    | 1 => some (.openRegion .block 2)
    | 2 => some (.defer [.hook 5] 3)
    | 3 => some (.eval (.atom (.lit (.int 2))) (.store (.Owner x) 4))
    | 4 => some ret
    | _ => none), fun _ => none⟩

theorem popAfterDefer : run ordinaryLayout never localCall initial =
    some (.done (.int 7) initial
      [.evaluated, .install, .user 5, .destroy 1, .retire 1, .destroy 0, .retire 0]) := rfl

theorem calleeAbortSkipsBoth : run ordinaryLayout (fun n => 5 == n) localCall initial =
    some (.aborted (.hookPanic 5) (initial ++ [occupied (.int 2)])
      [.evaluated, .install, .user 5]) := rfl

end Core0.DropCases

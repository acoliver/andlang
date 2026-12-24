import Pilot.BackfillDropCases
import Pilot.BackfillLifetimeStatements

set_option autoImplicit false

namespace Core0.DropCases.Statements
open Pilot.Memory Pilot.Ownership CallGraph LastCases
open CallCases (x never initial unit)

example (p : place) : ids p = (match p.2 with
    | .Fst :: _ => 10 | .Snd :: _ => 11 | [] => p.1) := rfl
example : ordinaryLayout = Lifetime.plain ids := rfl
example : hooked = Lifetime.Layout.mk ids (fun p => match p.2 with
    | [] => some 8 | _ => none) := rfl
example (L : Lifetime.Layout) (fails : Nat → Bool) (g : Program) (M : Store) :
    run L fails g M = Lifetime.observe 100 L fails g (CallGraph.start 0) M [] := rfl
example : block = graph [.openRegion .block 1, .declare 0 2, .defer [.inspect (.move x)] 3,
    .declare 1 4, ret] := rfl
example : run ordinaryLayout never block [occupied (.int 1), occupied (.int 2)] =
    some (.done (.int 7) [.int none, .int none] [.destroy 1, .retire 1, .retire 0]) := blockOrder
example : two = [Tree.int true, .int true] := rfl
example (v : Value) (F : Facts) : emptyPair v F ↔ v = .int 7 ∧ F = [.int false, .int false] := Iff.rfl
example : certified block (fun v F => v = .int 7 ∧ F = [.int false, .int false]) 0
    [.int true, .int true] := blockChecks
example : ∀ (fails : Nat → Bool) (fuel : Nat) (M : Store) (out : Effects.Outcome Control),
    Matches two M → Lifetime.observe fuel ordinaryLayout fails block (CallGraph.start 0) M [] = some out →
    out ≠ .wrong := blockSafe

example : selfMove = graph [.eval (.atom (.move x)) (.store (.Owner x) 1), ret] := rfl
example : run ordinaryLayout never selfMove initial =
    some (.done (.int 7) initial [.evaluated, .install, .destroy 0, .retire 0]) := afterRhs
example : replacement = graph [.eval (.atom (.lit pairValue)) (.store (.Owner x) 1), ret] := rfl
example : run hooked never replacement pairStore = some (.done (.int 7) pairStore
    [.evaluated, .user 8, .destroy 10, .destroy 11, .install, .user 8, .destroy 10, .destroy 11,
     .retire 0]) := replacementOrder
example : run hooked (fun n => 8 == n) replacement pairStore =
    some (.aborted (.hookPanic 8) pairStore [.evaluated, .user 8]) := failedHookNoInstall
example : partialMove = graph [.eval (.atom (.move (fieldPlace .Fst))) (.ignore 1), ret] := rfl
example : run ordinaryLayout never partialMove pairStore =
    some (.done (.int 7) [.record (.int none) (.int (some 4))] [.destroy 11, .retire 0]) := skipMoved
example : run hooked never partialMove pairStore = some .wrong := hookedPartialForbidden

example : localCall = Program.mk
    [(⟨[], .owned intTy, [intTy], .skip, .returnOwned (.atom unit)⟩, 1)] (fun
      | 0 => some (.eval (.call 0 []) .give)
      | 1 => some (.openRegion .block 2)
      | 2 => some (.defer [.hook 5] 3)
      | 3 => some (.eval (.atom (.lit (.int 2))) (.store (.Owner x) 4))
      | 4 => some ret
      | _ => none) (fun _ => none) := rfl
example : run ordinaryLayout never localCall initial = some (.done (.int 7) initial
    [.evaluated, .install, .user 5, .destroy 1, .retire 1, .destroy 0, .retire 0]) := popAfterDefer
example : run ordinaryLayout (fun n => 5 == n) localCall initial =
    some (.aborted (.hookPanic 5) (initial ++ [occupied (.int 2)])
      [.evaluated, .install, .user 5]) := calleeAbortSkipsBoth

example : ∀ (F : Facts) (M : Store) (p : place) (G : Facts),
    Matches F M → Effects.clearFacts F p = some G →
    ∃ N, Effects.clearSlot M p = some N ∧ Matches G N := @Effects.clearSound

end Core0.DropCases.Statements

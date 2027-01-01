import Pilot.BackfillCallCasesProofs

set_option autoImplicit false

namespace Core0.CallCases.Statements
open Pilot.Memory Pilot.Ownership CallGraph

-- Check the public fixture domains and the observation boundary independently.
example : Core1.Formals → Core1.Result → Core2.Definition := descriptor
example : List Job → Program := returning
example : Core1.Passing → Core2.Definition := argumentReader
example : Core1.Passing → Program := twoPhase
example (g : Program) (fails : Nat → Bool) (M : Store) :
    run g fails M = Effects.observe fails (decode g) 80 (CallGraph.start 0) M [] := rfl

example : Core2.inputsOk [] Core2.emptyScope plain [] := noInputs
example : ∀ (g : Program) (post : Value → Facts → Prop) (p : Nat) (F : Facts) (n : Nat),
    Effects.pre post (decode g) n (CallGraph.start p) F → certified g post p F := finiteEntry
example : certified nested (fun v F => v = .int 7 ∧ F = []) 0 [] := nestedChecks
example : run nested never [] = some (.done (.int 7) [] [.user 2, .user 3, .user 1]) :=
  calleeFirst
example : run nested (fun n => 2 == n) [] = some (.aborted (.hookPanic 2) [] [.user 2]) :=
  noUnwinding

example : Core2.inputsOk full Core2.emptyScope view [some (Core1.lendGrant .Exclusive x [])] :=
  viewInputs
example : certified (returning [.hook 4]) (fun v F => shape v = intTy ∧ F = full) 0 full :=
  returnedViewChecks
example : run (returning [.hook 4]) never initial = some (.done (.int 4) initial [.user 4]) :=
  viewAfterCleanup
example : run (returning [.assign (.Via 0 []) (.lit (.int 9))]) never initial = some .wrong :=
  savedOriginProtected
example : Matches [.int true] [occupied (.int 4)] := matchesInitial
example : ∀ (g : Program) (post : Value → Facts → Prop),
    run g never initial = some .wrong → ¬ certified g post 0 full := noCertificate
example : ∀ post : Value → Facts → Prop, ¬ certified (returning [overwrite]) post 0 full :=
  cannotWriteReturnedOrigin

example : run (twoPhase .byBorrow) never initial = some (.done (.int 4) initial []) := nestedRead
example : ∀ post : Value → Facts → Prop, ¬ certified (twoPhase .byMut) post 0 full := nestedWriter
example : Core2.inputsOk full Core2.emptyScope receiver (gs ++ [none]) := receiverInputs
example : Core2.inputsOk full (Core2.protect Core2.emptyScope [(.Shared, x)])
    (argumentReader .byBorrow) [some (Core1.lendGrant .Shared x [])] := readerInputs
example : certified (twoPhase .byBorrow) (fun v F => shape v = intTy ∧ F = full) 0 full :=
  nestedReadChecks
example : run loops never [] = some (.done (.int 7) [] [.user 3, .user 3, .user 2, .user 1]) :=
  loopTrace

end Core0.CallCases.Statements

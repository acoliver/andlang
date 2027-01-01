import Pilot.BackfillCleanupRunsProofs
import Pilot.BackfillCleanupRunsValidation

set_option autoImplicit false
namespace Core0.CleanupRuns.Statements
open Pilot.Memory CallGraph OgClosureLoopBad

example (p : Program) : run p = Effects.observe CallCases.never (decode p) 400
    (CallGraph.start 0) [] [] := rfl
example : ∀ p : Program, run p = some .wrong →
    ∀ post : Value → Facts → Prop, ¬ certified p post 0 [] := wrongExcludesCertificate
example : run OgPairDeferOrder.g = some (.done (.unit ()) [] []) := readFirst
example : run OgPairDeferOrderBad.g = some .wrong := writeFirst
example : ∀ post : Value → Facts → Prop, ¬ certified OgPairDeferOrderBad.g post 0 [] :=
  writeFirstUncertified

example (z : Int) : Loop.literal z = .eval (.atom (.lit (.int z))) .give := rfl
example : Loop.comparisonEntry = (g.functions.get? 3).map Prod.snd := rfl
example (z : Int) : Loop.withResult z = match Loop.comparisonEntry with
    | some entry => ⟨g.functions, fun pc => if pc == entry then some (Loop.literal z)
        else g.code pc, g.receive⟩
    | none => g := rfl
example : (∃ entry, Loop.comparisonEntry = some entry ∧ g.code entry = some (Loop.literal 0)) ∧
    run g = some (.done (.unit ()) [] []) := Loop.printed
example : ∀ z : Int, z ≠ 0 → run (Loop.withResult z) = some .wrong := Loop.entered
example : ∀ z : Int, z ≠ 0 → ∀ post : Value → Facts → Prop,
    ¬ certified (Loop.withResult z) post 0 [] := Loop.enteredUncertified
example : ∀ z : Int, Machine.r_validate10 (Encode.program (Loop.withResult z))
    Machine.r_ifc0 Machine.r_own0 Machine.r_ph Machine.r_evidence7 0 Machine.r_start5
    Machine.r_main_rows8 Machine.r_result1 Machine.r_after0 = false := Loop.rejected

end Core0.CleanupRuns.Statements

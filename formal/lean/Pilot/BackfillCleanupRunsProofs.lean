import Pilot.BackfillCleanupRuns
import Pilot.BackfillCallGraphProofs

set_option autoImplicit false
set_option maxRecDepth 16000
set_option maxHeartbeats 10000000

namespace Core0.CleanupRuns
open Pilot.Memory CallGraph

theorem wrongExcludesCertificate (g : Program) (bad : run g = some .wrong) :
    ∀ post : Value → Facts → Prop, ¬ certified g post 0 [] := by
  intro post cert
  exact graphSafety g post 0 [] cert CallCases.never 400 [] .wrong All₂.nil bad

theorem readFirst : run OgPairDeferOrder.g = some (.done (.unit ()) [] []) := by rfl

theorem writeFirst : run OgPairDeferOrderBad.g = some .wrong := by rfl

theorem writeFirstUncertified : ∀ post : Value → Facts → Prop,
    ¬ certified OgPairDeferOrderBad.g post 0 [] :=
  wrongExcludesCertificate _ writeFirst

namespace Loop
open OgClosureLoopBad

theorem printed :
    (∃ entry, comparisonEntry = some entry ∧ g.code entry = some (literal 0)) ∧
    run g = some (.done (.unit ()) [] []) := by
  exact ⟨⟨20, rfl, rfl⟩, rfl⟩

theorem entered (z : Int) (nonzero : z ≠ 0) : run (withResult z) = some .wrong := by
  cases z with
  | ofNat n =>
    cases n with
    | zero => exact False.elim (nonzero rfl)
    | succ _ => rfl
  | negSucc _ => rfl

theorem enteredUncertified (z : Int) (nonzero : z ≠ 0) :
    ∀ post : Value → Facts → Prop, ¬ certified (withResult z) post 0 [] :=
  wrongExcludesCertificate _ (entered z nonzero)

end Loop
end Core0.CleanupRuns

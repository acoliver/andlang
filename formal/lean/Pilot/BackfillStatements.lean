import Pilot.BackfillCore1Soundness
import Pilot.BackfillCore2Soundness

/- Statement contracts for the two safety theorems. `Replay.lean` requires
   theorem names only, so each proposition is restated here from the Rocq
   source and `lake build` fails if the theorem no longer proves it.
   `example` adds no constant, so nothing here counts as another theorem. -/

set_option autoImplicit false

example : ∀ {initial reachable : Core1.Config},
    Core1.wellTyped initial → Core1.Reaches initial reachable →
    Core1.wellTyped reachable ∧
      ((∃ M, Core1.advance reachable = .done M) ∨
        (∃ next, Core1.step reachable next)) :=
  @Core1.core1_safety

example : ∀ {initial reachable : Core2.Config},
    Core2.wellTyped initial → Core2.Reaches initial reachable →
    Core2.wellTyped reachable ∧
      ((∃ M, Core2.advance reachable = .done M) ∨
        (∃ next, Core2.step reachable next)) :=
  @Core2.core2_safety

import Pilot.BackfillGraphLoopStable

set_option autoImplicit false
namespace Core0.GraphLoop.StableContracts
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphJobs GraphForward GraphView GraphNested

-- Expand stability to the decoder obligation for every invariant state.
theorem stable (g : Program) (d : Core2.Definition) (rows : List Row7) (P : Facts)
    (c : Core2.Scope) (gs : List (Option Core1.Grant)) (stack : List Saved)
    (give : Kont) (post : Spec) (exit : Pred) :
    Core2.inputsOk P c d gs → disjointGrants gs → rows.all (node7Ok g d rows give) = true →
    (∀ v G X, give (shape v) G = true → obligation g disj post exit X
      (returnStep (frame7 d P c gs [] []) stack (.ret v)) (P ++ G)) →
    (∀ n fs (G : Facts) X, viewOk d n fs = true → obligation g disj post exit X
      (returnStep (frame7 d P c gs [] []) stack (.viewResult n fs)) (P ++ G)) →
    (∀ ls n fs, viewOk d n fs = true → ∃ locks,
      nodeStep (frame7 d P c gs ls []) stack (.returnView n fs) =
        .next ⟨frame7 d P c gs ls [], stack, .unwind (.viewResult n fs) locks⟩) →
    ∀ k F, Frame7.inv7 g d rows P c gs stack give k F →
      Effects.checks post (route g disj exit (Frame7.inv7 g d rows P c gs stack give)
        (decode g k) F) (decode g k) F :=
  frame7Stable g d rows P c gs stack give post exit

end Core0.GraphLoop.StableContracts

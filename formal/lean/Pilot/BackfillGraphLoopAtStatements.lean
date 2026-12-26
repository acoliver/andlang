import Pilot.BackfillGraphLoopAt

set_option autoImplicit false

namespace Core0.GraphLoop.AtContracts
open Pilot.Memory Pilot.Ownership CallGraph GraphForward GraphJobs GraphNested
open Core1 (Grant)
open Core2 (Definition Scope)
open Core0.Modular (Spec Pred obligation)

variable (g : Program) (d0 : Definition) (rows : List GraphJobs.Row7)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
variable (Inputs : Core2.inputsOk P c d0 gs0) (Disjoint : disjointGrants gs0)
variable (Nodes : rows.all (GraphJobs.node7Ok g d0 rows give) = true)

theorem obAtStatement (lockH : ∀ levels n fs, GraphView.viewOk d0 n fs = true → ∃ L,
    nodeStep (frame7 d0 P c gs0 levels []) stack (.returnView n fs) =
      .next ⟨frame7 d0 P c gs0 levels [],stack,.unwind (.viewResult n fs) L⟩)
    (pc : Nat) (G : Facts) (ls : List GraphJobs.LJ)
    (In : ((pc, G), ls) ∈ rows) :
    obligation g GraphForward.disj post exit
      (Core0.GraphLoop.Frame7.inv7 g d0 rows P c gs0 stack give)
      (CallGraph.decode g ⟨GraphJobs.frame7 d0 P c gs0 ls [], stack, .atPc pc⟩) (P ++ G) :=
  Core0.GraphLoop.ob_at g d0 rows P c gs0 stack give post exit Inputs Disjoint Nodes lockH pc G ls In

end Core0.GraphLoop.AtContracts

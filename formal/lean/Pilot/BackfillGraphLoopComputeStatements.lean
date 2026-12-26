import Pilot.BackfillGraphLoopCompute

set_option autoImplicit false
namespace Core0.GraphLoop.ComputeStatements
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphForward GraphRegion GraphScope GraphJobs GraphNested
open Core2 (Definition Scope inputsOk)

variable (g : Program) (d : Definition) (rows : List Row7) (P : Facts) (c : Scope)
  (gs : List (Option Core1.Grant)) (stack : List Saved) (give : Kont) (post : Spec) (exit : Pred)

theorem compute : inputsOk P c d gs → disjointGrants gs →
    ∀ ls Ss e k K G, wfl d (List.map Prod.fst ls) → Frame7.ctx7 g d rows P c gs give ls Ss k K →
    VS d Ss → eval5 g d (ls.map Prod.fst) Ss G e K = true →
    obligation g disj post exit (Frame7.inv7 g d rows P c gs stack give)
      (decode g ⟨frame7 d P c gs ls Ss,stack,.compute e k⟩) (P ++ G) :=
  ob_compute g d rows P c gs stack give post exit

theorem computeView : inputsOk P c d gs → disjointGrants gs →
    ∀ ls fn args q G, wfl d (List.map Prod.fst ls) → viewCall7 g d rows ls G fn args q = true →
    obligation g disj post exit (Frame7.inv7 g d rows P c gs stack give)
      (decode g ⟨frame7 d P c gs ls [],stack,.compute (.call fn args) (.bindView q)⟩) (P ++ G) :=
  ob_computeV g d rows P c gs stack give post exit

end Core0.GraphLoop.ComputeStatements

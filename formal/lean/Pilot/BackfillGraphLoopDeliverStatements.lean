import Pilot.BackfillGraphLoopDeliver

set_option autoImplicit false

namespace Core0.GraphLoop.Deliver7Statements
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNested
open Core1 (Grant)
open Core2 (Definition Scope inputsOk)
open CapturePrefix (shapeEqSpec)
open Core0.Modular (Domain Spec Pred)

variable (g : Program) (d0 : Definition) (rows : List GraphJobs.Row7)
  (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
  (give : Kont) (post : Spec) (exit : Pred)

local notation "FR" => GraphJobs.frame7 d0 P c gs0

theorem obDeliverStatement (inputs : inputsOk P c d0 gs0) (disjoint : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (Ss : Layers) (v : Value) (k : Sink) (K : Kont) (G : Facts) :
    wfl d0 (ls.map Prod.fst) → Frame7.ctx7 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss →
    K (shape v) G = true →
    Modular.obligation g disj post exit (Frame7.inv7 g d0 rows P c gs0 stack give)
      (decode g ⟨FR ls Ss, stack, .deliver v k⟩) (P ++ G) :=
  obDeliver g d0 rows P c gs0 stack give post exit inputs disjoint ls Ss v k K G

end Core0.GraphLoop.Deliver7Statements

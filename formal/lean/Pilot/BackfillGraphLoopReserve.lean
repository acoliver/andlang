import Pilot.BackfillGraphLoopFrame

set_option autoImplicit false

namespace Core0.GraphLoop
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNested
open Core1 (Grant)
open Core2 (Definition Scope)

section Reserve7
variable (g : Program) (d0 : Definition) (rows : List GraphJobs.Row7)
  (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)

local notation "I" => I5 d0 P
local notation "C" => C5 c gs0

theorem call_reserve7 (ls : List GraphJobs.LJ) (Ss : Layers) (k : Sink) (fn : Nat)
    (args : List Core2.Argument) (d : Definition) (entry : Nat) (L : List (mode × Source))
    (gsym : List (Option Plan)) :
    g.functions[fn]? = some (d, entry) →
    Core2.reserve I (cur I C (ls.map Prod.fst) Ss) true [] d.parameters args =
      some (realL I C L, realG3 I C gsym) →
    decode g ⟨GraphJobs.frame7 d0 P c gs0 ls Ss, stack, .compute (.call fn args) k⟩ =
      .reserve (cur I C (ls.map Prod.fst) Ss) d (realG3 I C gsym)
        ⟨rescope (GraphJobs.frame7 d0 P c gs0 ls Ss)
          (Core2.protect (cur I C (ls.map Prod.fst) Ss) (realL I C L)), stack,
          .gather d entry d.parameters args [] (realG3 I C gsym)
            (cur I C (ls.map Prod.fst) Ss) k⟩ := by
  intro Fn R
  simp only [CallGraph.decode, CallGraph.computeStep, Fn]
  rw [show (GraphJobs.frame7 d0 P c gs0 ls Ss).layoutOf = I by rfl]
  simp only [GraphJobs.eff7, R]
  rfl

theorem rescope7 (ls : List GraphJobs.LJ) (Ss : Layers) (Y : Scope) :
    rescope (GraphJobs.frame7 d0 P c gs0 ls Ss) Y =
      ⟨I, Y, (GraphJobs.frame7 d0 P c gs0 ls Ss).regions, Live.empty⟩ := by
  rfl

theorem rescope7_back (ls : List GraphJobs.LJ) (Ss : Layers) :
    rescope (GraphJobs.frame7 d0 P c gs0 ls Ss)
      (cur I C (ls.map Prod.fst) []) = GraphJobs.frame7 d0 P c gs0 ls [] := by
  rfl

end Reserve7
end Core0.GraphLoop

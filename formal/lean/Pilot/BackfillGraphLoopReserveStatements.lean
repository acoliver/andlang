import Pilot.BackfillGraphLoopReserve

set_option autoImplicit false

namespace Core0.GraphLoop.Reserve7Statements
open Pilot.Memory Pilot.Ownership CallGraph GraphJobs GraphScope GraphRegion GraphView GraphForward GraphNested
open Core1 (Grant)
open Core2 (Definition Scope)

theorem callReserve7Statement (g : Program) (d0 : Definition) (P : Facts)
    (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
    (ls : List GraphJobs.LJ) (Ss : Layers) (k : Sink) (fn : Nat) (args : List Core2.Argument)
    (d : Definition) (entry : Nat) (L : List (mode × Source)) (gsym : List (Option Plan)) :
    g.functions[fn]? = some (d, entry) →
    Core2.reserve (I5 d0 P) (cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss) true []
      d.parameters args =
      some (realL (I5 d0 P) (C5 c gs0) L, realG3 (I5 d0 P) (C5 c gs0) gsym) →
    decode g ⟨GraphJobs.frame7 d0 P c gs0 ls Ss, stack, .compute (.call fn args) k⟩ =
      .reserve (cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss) d
        (realG3 (I5 d0 P) (C5 c gs0) gsym)
        ⟨rescope (GraphJobs.frame7 d0 P c gs0 ls Ss)
          (Core2.protect (cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss)
            (realL (I5 d0 P) (C5 c gs0) L)), stack,
          .gather d entry d.parameters args [] (realG3 (I5 d0 P) (C5 c gs0) gsym)
            (cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss) k⟩ := by
  exact call_reserve7 g d0 P c gs0 stack ls Ss k fn args d entry L gsym

theorem rescope7Statement (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Grant))
    (ls : List GraphJobs.LJ) (Ss : Layers) (Y : Scope) :
    rescope (GraphJobs.frame7 d0 P c gs0 ls Ss) Y =
      ⟨I5 d0 P, Y, (GraphJobs.frame7 d0 P c gs0 ls Ss).regions, Live.empty⟩ := by
  exact rescope7 d0 P c gs0 ls Ss Y

theorem rescope7BackStatement (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Grant))
    (ls : List GraphJobs.LJ) (Ss : Layers) :
    rescope (GraphJobs.frame7 d0 P c gs0 ls Ss)
      (cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) []) =
      GraphJobs.frame7 d0 P c gs0 ls [] := by
  exact rescope7_back d0 P c gs0 ls Ss

end Core0.GraphLoop.Reserve7Statements

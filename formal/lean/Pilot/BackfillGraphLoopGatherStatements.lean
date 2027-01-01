import Pilot.BackfillGraphLoopGather

set_option autoImplicit false

namespace Core0.GraphLoop.Gather7Statements
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNested
open Core1 (Grant paramFact)
open Core2 (Argument Definition Scope inputsOk)
open Core0.Modular (Domain Spec Pred)

variable (g : Program) (d0 : Definition) (rows : List GraphJobs.Row7)
  (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
  (give : Kont) (post : Spec) (exit : Pred)

local notation "I" => I5 d0 P
local notation "C" => C5 c gs0
local notation "FR" => GraphJobs.frame7 d0 P c gs0

theorem obGatherStatement (inputs : inputsOk P c d0 gs0) (disjoint : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (Ss : Layers) (k : Sink) (K : Kont) (d : Definition)
    (entry : Nat) (tr : Ty) (L : List (mode × Source)) (gsym : List (Option Plan))
    (done ps : Core1.Formals) (args : List Argument) (slots : Store) (G : Facts) :
    wfl d0 (ls.map Prod.fst) → Frame7.ctx7 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss →
    (d,entry) ∈ g.functions → d.returns = .owned tr → done ++ ps = d.parameters →
    Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
    disjointGrants (realG3 I C gsym) → (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
    args5 (eval5 g d0 (ls.map Prod.fst) (L :: Ss)) d0 (ls.map Prod.fst) (L :: Ss)
      ps args G (finK5 d0 (ls.map Prod.fst) Ss d gsym tr K) = true →
    Modular.obligation g disj post exit (Frame7.inv7 g d0 rows P c gs0 stack give)
      (decode g ⟨FR ls (L :: Ss), stack,
        .gather d entry ps args slots (realG3 I C gsym) (cur I C (ls.map Prod.fst) Ss) k⟩) (P ++ G) :=
  obGather g d0 rows P c gs0 stack give post exit inputs disjoint ls Ss k K d entry tr L gsym done ps args slots G

theorem obGatherViewStatement (inputs : inputsOk P c d0 gs0) (disjoint : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (d : Definition) (entry : Nat) (m : mode) (tv : Ty)
    (o : Core1.Origins) (L : List (mode × Source)) (gsym : List (Option Plan))
    (done ps : Core1.Formals) (args : List Argument) (slots : Store) (q : Nat) (G : Facts) :
    wfl d0 (ls.map Prod.fst) → (d,entry) ∈ g.functions → d.returns = .view m tv o →
    validOriginB d.parameters d.returns = true → done ++ ps = d.parameters →
    Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
    disjointGrants (realG3 I C gsym) → (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
    args5 (eval5 g d0 (ls.map Prod.fst) [L]) d0 (ls.map Prod.fst) [L]
      ps args G (GraphJobs.finV7 d0 rows ls d gsym q) = true →
    Modular.obligation g disj post exit (Frame7.inv7 g d0 rows P c gs0 stack give)
      (decode g ⟨FR ls [L], stack,
        .gather d entry ps args slots (realG3 I C gsym) (cur I C (ls.map Prod.fst) []) (.bindView q)⟩) (P ++ G) :=
  obGatherView g d0 rows P c gs0 stack give post exit inputs disjoint ls d entry m tv o L gsym done ps args slots q G

end Core0.GraphLoop.Gather7Statements

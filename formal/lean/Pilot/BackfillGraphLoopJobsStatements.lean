import Pilot.BackfillGraphLoopJobs

set_option autoImplicit false
namespace Core0.GraphLoop.JobsStatements
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphScope GraphJobs GraphNested GraphForward GraphView
open Core2 (Definition Scope inputsOk)

variable (g : Program) (d : Definition) (rows : List Row7) (P : Facts) (c : Scope)
  (gs : List (Option Core1.Grant)) (stack : List Saved) (give : Kont) (post : Spec) (exit : Pred)
local notation "F" => frame7 d P c gs
local notation "J" => Frame7.inv7 g d rows P c gs stack give

theorem jobs : inputsOk P c d gs → disjointGrants gs →
    ∀ (ls : List LJ) js locks after free K G, wfl d (ls.map Prod.fst) →
    Frame7.aft g d rows give ls locks after free K → jobsOk d (ls.map Prod.fst) free js G K = true →
    obligation g disj post exit J (decode g ⟨F ls [], stack, .jobs js locks after⟩) (P ++ G) :=
  obJobs g d rows P c gs stack give post exit

theorem install : inputsOk P c d gs → disjointGrants gs →
    ∀ (ls : List LJ) a v rest after K G, wfl d (ls.map Prod.fst) →
    Frame7.aft g d rows give ls [] after false K →
    (match symWrite3 d (ls.map Prod.fst) G a (shape v) with
     | some H => jobsOk d (ls.map Prod.fst) false rest H K
     | none => false) = true →
    obligation g disj post exit J
      (decode g ⟨F ls [], stack, .install a v [] (.jobs rest [] after)⟩) (P ++ G) :=
  obInstall g d rows P c gs stack give post exit

theorem breaking : inputsOk P c d gs → disjointGrants gs →
    ∀ (ls : List LJ) a v q G, wfl d (ls.map Prod.fst) →
    (match symWrite3 d (ls.map Prod.fst) G a (shape v) with
     | some H => present7 rows q H ls
     | none => false) = true →
    obligation g disj post exit J (decode g ⟨F ls [], stack, .breaking a v q⟩) (P ++ G) :=
  obBreak g d rows P c gs stack give post exit

theorem unwind :
    (∀ v G X, give (shape v) G = true →
      obligation g disj post exit X (returnStep (F [] []) stack (.ret v)) (P ++ G)) →
    (∀ n fs (G : Facts) X, viewOk d n fs = true →
      obligation g disj post exit X (returnStep (F [] []) stack (.viewResult n fs)) (P ++ G)) →
    ∀ (ls : List LJ) why locks G, wfl d (ls.map Prod.fst) →
    (isView (symWhy why) = false → locks = []) → unw g d rows give ls G (symWhy why) = true →
    obligation g disj post exit J (decode g ⟨F ls [], stack, .unwind why locks⟩) (P ++ G) :=
  obUnwind g d rows P c gs stack give post exit

end Core0.GraphLoop.JobsStatements

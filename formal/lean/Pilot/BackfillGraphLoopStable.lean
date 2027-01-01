import Pilot.BackfillGraphLoopAt
import Pilot.BackfillGraphLoopJobs
import Pilot.BackfillGraphLoopDeliver
import Pilot.BackfillGraphLoopGather

set_option autoImplicit false
namespace Core0.GraphLoop
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphForward GraphJobs GraphNested GraphView
open Core2 (Definition Scope inputsOk)

variable (g : Program) (d0 : Definition) (rows : List Row7) (P : Facts) (c : Scope)
  (gs0 : List (Option Core1.Grant)) (stack : List Saved) (give : Kont)
local notation "FR" => frame7 d0 P c gs0

theorem frame7Stable (post : Spec) (exit : Pred) (inputs : inputsOk P c d0 gs0)
    (dis : disjointGrants gs0) (nodes : rows.all (node7Ok g d0 rows give) = true)
    (retH : ∀ v G X, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] []) stack (.ret v)) (P ++ G))
      (returnStep (FR [] []) stack (.ret v)) (P ++ G))
    (viewH : ∀ n fs (G : Facts) X, viewOk d0 n fs = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] []) stack (.viewResult n fs)) (P ++ G))
      (returnStep (FR [] []) stack (.viewResult n fs)) (P ++ G))
    (lockH : ∀ ls n fs, viewOk d0 n fs = true → ∃ L,
      nodeStep (FR ls []) stack (.returnView n fs) =
        .next ⟨FR ls [],stack,.unwind (.viewResult n fs) L⟩) :
    stable g disj post exit (Frame7.inv7 g d0 rows P c gs0 stack give) := by
  intro k F inv
  cases inv with
  | atPc pc G ls mem =>
    exact ob_at g d0 rows P c gs0 stack give post exit inputs dis nodes lockH pc G ls mem
  | compute ls Ss e k K G w ctx vs ev =>
    exact ob_compute g d0 rows P c gs0 stack give post exit inputs dis ls Ss e k K G w ctx vs ev
  | computeView ls fn args q G w ev =>
    exact ob_computeV g d0 rows P c gs0 stack give post exit inputs dis ls fn args q G w ev
  | deliver ls Ss v k K G w ctx vs ok =>
    exact obDeliver g d0 rows P c gs0 stack give post exit inputs dis ls Ss v k K G w ctx vs ok
  | unwind ls why locks G w lk ok =>
    exact obUnwind g d0 rows P c gs0 stack give post exit retH viewH ls why locks G w lk ok
  | jobs ls js locks after free K G w cont ok =>
    exact obJobs g d0 rows P c gs0 stack give post exit inputs dis ls js locks after free K G w cont ok
  | install ls a v rest after K G w cont ok =>
    exact obInstall g d0 rows P c gs0 stack give post exit inputs dis ls a v rest after K G w cont ok
  | breaking ls a v q G w ok =>
    exact obBreak g d0 rows P c gs0 stack give post exit inputs dis ls a v q G w ok
  | gather ls Ss k K d pc tr L gs done ps args slots G w ctx vs mem ret eq rel lv dg ent ok =>
    exact obGather g d0 rows P c gs0 stack give post exit inputs dis ls Ss k K d pc tr L gs
      done ps args slots G w ctx vs mem ret eq rel lv dg ent ok
  | gatherView ls d pc m t o L gs done ps args slots q G w mem ret vo eq rel lv dg ent ok =>
    exact obGatherView g d0 rows P c gs0 stack give post exit inputs dis ls d pc m t o L gs
      done ps args slots q G w mem ret vo eq rel lv dg ent ok

end Core0.GraphLoop

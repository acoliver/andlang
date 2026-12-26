import Pilot.BackfillGraphClosureSteps

set_option autoImplicit false
namespace Core0.GraphClosure
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate
open Core1 (Grant)
open Core2 (Definition Scope protect authorize inputsOk)
open Modular (Spec Pred obligation route stable)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)

theorem frame9_stable (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (nodes : rows.all (node9_ok g d0 rows give) = true)
    (retH : ∀ v G X ns, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (frame8 d0 P c gs0 [] [] ns) stack (.ret v)) (P ++ G))
      (returnStep (frame8 d0 P c gs0 [] [] ns) stack (.ret v)) (P ++ G))
    (viewH : ∀ n fs (G : Facts) X ns, viewOk d0 n fs = true → Effects.checks post
      (route g disj exit X (returnStep (frame8 d0 P c gs0 [] [] ns) stack (.viewResult n fs)) (P ++ G))
      (returnStep (frame8 d0 P c gs0 [] [] ns) stack (.viewResult n fs)) (P ++ G))
    (lockH : ∀ ls ns n fs, viewOk d0 n fs = true → ∃ L,
      nodeStep (frame8 d0 P c gs0 ls [] ns) stack (.returnView n fs) =
        .next ⟨frame8 d0 P c gs0 ls [] ns,stack,.unwind (.viewResult n fs) L⟩) :
    stable g disj post exit (Stable9.J g d0 rows P c gs0 stack give) := by
  intro k F inv
  have lift : ∀ k F, obligation g disj post exit (Stable9.J8 g d0 rows P c gs0 stack give) (decode g k) F →
      obligation g disj post exit (Stable9.J g d0 rows P c gs0 stack give) (decode g k) F :=
    fun k F => Contracts.obligation_mono g disj post exit _ _ (decode g k) F (fun x H => inv9.e8 x H)
  cases inv with
  | e8 k F i8 =>
    cases i8 with
    | atPc pc G ls nm ns mem r =>
      have node := List.all_eq_true.mp nodes _ mem
      rw [node9_ok,Bool.or_eq_true] at node
      rcases node with old | clo
      · exact lift _ _ (ob_at8 g d0 rows P c gs0 stack give post exit inputs dis lockH pc G ls nm ns old r)
      · simp only [Bool.and_eq_true] at clo
        obtain ⟨wf,clo⟩ := clo
        split at clo <;> try contradiction
        rename_i caps b us q code
        exact ob_clo g d0 rows P c gs0 stack give post exit pc G ls nm ns caps b us q (wflbSpec _ _ wf) r code clo
    | compute ls Ss e k K G nm ns w r ctx vs ev =>
      exact lift _ _ (ob_compute8 g d0 rows P c gs0 stack give post exit inputs dis ls Ss e k K G nm ns w r ctx vs ev)
    | computeI ls z k G nm ns w r ix =>
      exact lift _ _ (ob_computeI g d0 rows P c gs0 stack give post exit inputs dis ls z k G nm ns w r ix)
    | computeView ls fn args q G nm ns w r ev =>
      exact lift _ _ (ob_computeV8 g d0 rows P c gs0 stack give post exit inputs dis ls fn args q G nm ns w r ev)
    | deliver ls Ss v k K G nm ns w r ctx vs ok =>
      exact lift _ _ (ob_deliver8 g d0 rows P c gs0 stack give post exit inputs dis ls Ss v k K G nm ns w r ctx vs ok)
    | deliverI ls z k G nm ns w r ix =>
      exact lift _ _ (ob_deliverI g d0 rows P c gs0 stack give post exit inputs dis ls z k G nm ns w r ix)
    | select ls mutb n p z q t G nm ns w r ok =>
      exact lift _ _ (ob_select g d0 rows P c gs0 stack give post exit ls mutb n p z q t G nm ns w r ok)
    | unwind ls why locks G nm ns w r lk ok =>
      exact lift _ _ (ob_unwind8 g d0 rows P c gs0 stack give post exit retH viewH ls why locks G nm ns w r lk ok)
    | jobs ls js locks after free K G nm ns w r aft ok =>
      exact lift _ _ (ob_jobs8 g d0 rows P c gs0 stack give post exit inputs dis ls js locks after free K G nm ns w r aft ok)
    | check ls pl rest after K G nm ns w r aft rd ok =>
      exact lift _ _ (ob_check g d0 rows P c gs0 stack give post exit ls pl rest after K G nm ns w r aft rd ok)
    | install ls a v rest after K G nm ns w r aft ok =>
      exact lift _ _ (ob_install8 g d0 rows P c gs0 stack give post exit inputs dis ls a v rest after K G nm ns w r aft ok)
    | breaking ls a v q G nm ns w r ok =>
      exact lift _ _ (ob_break8 g d0 rows P c gs0 stack give post exit inputs dis ls a v q G nm ns w r ok)
    | gather ls Ss k K d entry tr L gs done ps args slots G nm ns w r ctx vs mem ret eq rel lv dg ent ok =>
      exact lift _ _ (ob_gather8 g d0 rows P c gs0 stack give post exit inputs dis ls Ss k K d entry tr L gs
        done ps args slots G nm ns w r ctx vs mem ret eq rel lv dg ent ok)
    | gatherView ls d entry m t o L gs done ps args slots q G nm ns w r mem ret vo eq rel lv dg ent ok =>
      exact lift _ _ (ob_gatherV8 g d0 rows P c gs0 stack give post exit inputs dis ls d entry m t o L gs
        done ps args slots q G nm ns w r mem ret vo eq rel lv dg ent ok)
  | cap ls cs rest tests js q G nm ns w w0 r ok =>
    exact ob_cap g d0 rows P c gs0 stack give post exit inputs dis ls cs rest tests js q G nm ns w w0 r ok
  | val ls cs tests js q G nm ns w w0 r ok =>
    exact ob_val g d0 rows P c gs0 stack give post exit inputs dis ls cs tests js q G nm ns w w0 r ok
  | jobs ls cs js q G nm ns w w0 r ok =>
    exact ob_jobsc g d0 rows P c gs0 stack give post exit inputs dis ls cs js q G nm ns w w0 r ok
  | inst ls cs a v js q G nm ns w w0 r ok =>
    exact ob_inst g d0 rows P c gs0 stack give post exit inputs dis ls cs a v js q G nm ns w w0 r ok
  | rest ls cs q G nm ns r row =>
    exact ob_rest g d0 rows P c gs0 stack give post exit ls cs q G nm ns r row

end Core0.GraphClosure

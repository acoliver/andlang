import Pilot.BackfillClosureCases

set_option autoImplicit false

namespace Core0.Neighbors
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases

def pair_post (v : Value) (F : Facts) : Prop := v = .int 7 ∧ F = pairFacts

theorem pattern_end : certified (chain [.watch 0 x [.Fst], .touch 0, .last 0, replacePair])
    pair_post 0 pairFacts := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨⟨mark true pair, rfl, ⟨rfl, rfl⟩⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl,
    ⟨rfl, .copy (p := fieldPlace .Fst) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], pairFacts, pair, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = pairValue at hv
  subst v
  refine ⟨[], pairFacts, pairFacts, rfl, rfl, ⟨⟨x, [], rfl⟩,
    .owner (p := x) (via := []) (old := mark true pair) rfl rfl rfl rfl⟩, ?_⟩
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  exact ⟨hw, rfl⟩

theorem index_end : certified (graph [.eval (.atom (.lit (.int 0))) (.indexInto 0 x 1),
    .perform (.touch 0) 2, .perform (.last 0) 3, .perform changeOther 4, ret])
    pair_post 0 pairFacts := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro i _ hi
  change i = .int 0 at hi
  subst i
  refine ⟨mark true pair, rfl, ⟨mark true pair, rfl, ⟨rfl, rfl⟩⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl,
    ⟨rfl, .copy (p := fieldPlace .Fst) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 9 at hv
  subst v
  refine ⟨[], pairFacts, pairFacts, rfl, rfl, ⟨⟨fieldPlace .Snd, [], rfl⟩,
    .owner (p := fieldPlace .Snd) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  exact ⟨hw, rfl⟩

def copied := graph [.openRegion .block 1, .defer [replacePair] 2,
  .eval (.atom (.copyInt (.Owner (fieldPlace .Fst)))) .give]

theorem copy_end : certified copied (fun _ F => F = pairFacts) 0 pairFacts := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl,
    ⟨rfl, .copy (p := fieldPlace .Fst) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], pairFacts, pair, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = pairValue at hv
  subst v
  exact ⟨[], pairFacts, pairFacts, rfl, rfl, ⟨⟨x, [], rfl⟩,
    .owner (p := x) (via := []) (old := mark true pair) rfl rfl rfl rfl⟩, rfl⟩

theorem copy_preserved : run copied never [occupied (.record (.int 17) (.int 4))] =
    some (.done (.int 17) pairStore []) := rfl

def owned_break : Program :=
  ⟨[], ([.openRegion (.iter 0 3) 1, .perform watch 2, .defer [.last 0, clear] 3,
    .readNamed 0 .leave, .eval (.atom (.copyInt (.Owner x))) .give] : List Node).get?,
    fun _ => some (.Owner x, 4)⟩

theorem break_end : certified owned_break (fun _ F => F = full) 0 full := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro v hv _
  cases v with
  | unit | record => cases hv
  | int =>
    refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro w _ hw
    change w = .int 0 at hw
    subst w
    refine ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
      .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
    refine ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
      .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
    refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
    intro _ _ _
    rfl

theorem break_preserved : run owned_break never initial = some (.done (.int 4) initial []) := rfl

theorem stored_end : certified (chain [watch, .alias 7 0, .last 0, .touch 7, .last 7, clear])
    restored 0 full := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 0 at hv
  subst v
  refine ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
    .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  exact ⟨hw, rfl⟩

def killed_join := graph
  [.perform watch 1, .eval (.atom (.copyInt (.Owner x))) (.test 2 3),
   .perform (.alias 1 0) 4, .perform (.last 0) 4, .perform (.last 0) 5,
   .perform (.last 1) 6, .perform clear 7, ret]

theorem join_end : certified killed_join restored 0 full := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro v hv hread
  clear hread
  cases v with
  | unit | record => cases hv
  | int z =>
    cases z
    rename_i n
    cases n
    all_goals
      refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
      intro w _ hw
      change w = .int 0 at hw
      subst w
      refine ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
        .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
      refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
      intro u _ hu
      exact ⟨hu, rfl⟩

def saved_copy := graph [.openRegion .block 1, .perform watch 2,
  .defer [.last 0, clear] 3, .readNamed 0 (.store (.Owner (1, [])) 4),
  .fallTo 5, .eval (.atom (.copyInt (.Owner (1, [])))) .give]

def two_full : Facts := [.int true, .int true]

theorem saved_end : certified saved_copy (fun _ F => F = two_full) 0 two_full := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], two_full, intTy, two_full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro v hv _
  cases v with
  | unit | record => cases hv
  | int =>
    refine ⟨[], two_full, two_full, rfl, rfl, ⟨⟨(1, []), [], rfl⟩,
      .owner (p := (1, [])) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
    refine ⟨[], two_full, intTy, two_full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro w _ hw
    change w = .int 0 at hw
    subst w
    refine ⟨[], two_full, two_full, rfl, rfl, ⟨⟨x, [], rfl⟩,
      .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
    refine ⟨[], two_full, intTy, two_full, rfl, rfl,
      ⟨rfl, .copy (p := (1, [])) (via := []) rfl rfl⟩, ?_⟩
    intro _ _ _
    rfl

theorem fall_preserved : run saved_copy never (initial ++ initial) =
    some (.done (.int 4) ([occupied (.int 0)] ++ initial) []) := rfl

def legal_neighbors :=
  PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
    ClosureCases.through_closure overwrittenSlot) join_end) stored_end) saved_end)
    break_end) pattern_end) copy_end) index_end

end Core0.Neighbors

namespace Core0.NeighborsAssumptions
open Neighbors

def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk ClosureCases.gap_obligations
  legal_neighbors) copy_preserved) break_preserved) fall_preserved

end Core0.NeighborsAssumptions

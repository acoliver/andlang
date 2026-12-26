import Pilot.BackfillLastCasesProofs

set_option autoImplicit false
namespace Core0.ReviewViews
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases

def defer_good := graph [.openRegion .block 1, .perform watch 2,
  .defer [clear] 3, .defer [.touch 0, .last 0] 4, ret]

theorem defer_order_good_certified : certified defer_good restored 0 full := by
  apply finiteEntry _ _ _ _ 44
  refine ⟨⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 7 at hv
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  change w = .int 0 at hw
  subst w
  exact ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
    .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, hv, rfl⟩

def defer_bad := graph [.openRegion .block 1, .perform watch 2,
  .defer [.touch 0, .last 0] 3, .defer [clear] 4, ret]

theorem defer_order_bad : ∀ post, ¬ certified defer_bad post 0 full :=
  fun post => noCertificate defer_bad post rfl

theorem a_view_reads_its_projection : run (graph [.perform (.watch 0 x [.Fst]) 1,
    .readNamed 0 .give]) never pairStore = some (.done (.int 3) pairStore []) := rfl

theorem an_alias_copies_the_projection : run (graph [.perform (.watch 0 x [.Snd]) 1,
    .perform (.alias 1 0) 2, .readNamed 1 .give]) never pairStore =
    some (.done (.int 4) pairStore []) := rfl

theorem a_store_respects_a_live_view : run (graph [.perform watch 1,
    .eval (.atom (.lit (.int 9))) (.store (.Owner x) 2), .perform (.touch 0) 3, ret])
    never initial = some .wrong := rfl

theorem an_exclusive_borrow_under_a_live_view : run (graph [.perform watch 1,
    .borrow .Exclusive (.Owner x) 2, ret]) never initial = some .wrong := rfl

theorem an_alias_of_nothing : run (chain [.alias 1 0]) never initial = some .wrong := rfl

theorem a_view_outlives_its_block : run (graph [.openRegion .block 1, .perform watch 2,
    .fallTo 3, .perform (.touch 0) 4, ret]) never initial = some (.done (.int 7) initial []) := rfl

theorem and_still_protects : run (graph [.openRegion .block 1, .perform watch 2,
    .fallTo 3, .perform clear 4, ret]) never initial = some .wrong := rfl

theorem absent_projection : run (chain [.watch 0 x [.Fst]]) never initial = some .wrong := rfl

theorem last_is_idempotent : run (chain [watch, .last 0, .last 0, clear]) never initial =
    some (.done (.int 7) [occupied (.int 0)] []) := rfl

def child : Core2.Definition := ⟨[], .owned intTy, [intTy], .skip, .returnOwned (.atom unit)⟩

def frame_case (bind : Bool) : Program := ⟨[(child, 2)],
  ([.perform watch 1, .eval (.call 0 []) .give, .eval (.atom (.lit (.int 9))) (.store (.Owner x) 3),
    if bind then .perform watch 4 else .readNamed 0 .give, .readNamed 0 .give] : List Node).get?,
  fun _ => none⟩

theorem named_offset : run (frame_case true) never initial = some (.done (.int 9) initial []) := rfl

theorem private_names : run (frame_case false) never initial = some .wrong := rfl

end Core0.ReviewViews

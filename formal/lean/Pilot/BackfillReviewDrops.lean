import Pilot.BackfillDropCases

set_option autoImplicit false
namespace Core0.ReviewDrops
open Pilot.Memory Pilot.Ownership CallGraph LastCases DropCases
open CallCases (never initial x)

theorem defers_run_before_locals_are_destroyed : run ordinaryLayout never
    (graph [.openRegion .block 1, .declare 0 2, .defer [.hook 5] 3, .declare 1 4, ret])
    [occupied (.int 1), occupied (.int 2)] = some (.done (.int 7) [.int none, .int none]
      [.user 5, .destroy 1, .retire 1, .destroy 0, .retire 0]) := rfl

theorem a_local_cannot_retire_under_a_live_view : run ordinaryLayout never
    (graph [.openRegion .block 1, .declare 0 2, .perform watch 3, ret]) initial = some .wrong := rfl

theorem it_retires_once_the_view_has_ended : run ordinaryLayout never
    (graph [.openRegion .block 1, .declare 0 2, .perform watch 3, .perform (.touch 0) 4,
      .perform (.last 0) 5, ret]) initial = some (.done (.int 7) [.int none] [.destroy 0, .retire 0]) := rfl

theorem no_retirement_in_a_deferred_body : run ordinaryLayout never
    (graph [.openRegion .block 1, .defer [.retireLocal 0] 2, ret]) initial = some .wrong := rfl

theorem no_retirement_as_a_statement : run ordinaryLayout never
    (graph [.perform (.retireLocal 0) 1, ret]) initial = some .wrong := rfl

theorem a_hooked_record_keeps_its_fields : run hooked never (graph
    [.eval (.atom (.move (fieldPlace .Fst))) (.store (.Owner (fieldPlace .Fst)) 1), ret])
    pairStore = some .wrong := rfl

theorem a_failing_hook_stops_the_rest : run hooked (fun n => 8 == n) (graph [ret]) pairStore =
    some (.aborted (.hookPanic 8) pairStore [.user 8]) := rfl

def unknown : Facts := [mark false LastCases.pair]
def half : Store := [.record (.int (some 3)) (.int none)]

theorem unknown_matches_a_half_empty_record : Matches unknown half :=
  .cons (.record (.int (fun h => by cases h)) (.int (fun h => by cases h))) .nil

theorem and_its_destruction_is_not_permitted : ¬ Lifetime.permitted hooked half (.popping 0) := by
  intro permitted
  have illegal := permitted _ (List.Mem.head _)
  cases illegal

theorem no_obligation_after_a_whole_move :
    ¬ (∀ M, Matches unknown M → Lifetime.permitted hooked M (.popping 0)) := by
  intro all
  exact and_its_destruction_is_not_permitted (all half unknown_matches_a_half_empty_record)

theorem yet_the_run_is_defined : run hooked never
    (graph [.eval (.atom (.move x)) (.ignore 1), ret]) pairStore =
    some (.done (.int 7) [.record (.int none) (.int none)] []) := rfl

end Core0.ReviewDrops

import Pilot.BackfillReviewSuite

set_option autoImplicit false
namespace Core0
open Pilot.Memory Pilot.Ownership CallGraph LastCases

namespace ReviewCalls.Contracts
open CallCases

theorem lit_eq (z : Int) : lit z = Core2.Expression.atom (.lit (.int z)) := rfl
theorem only_eq (c : Nat → Option Node) : only c = Program.mk [] c (fun _ => none) := rfl

theorem borrow_then_read_type : run (only (fun
    | 0 => some (.borrow .Shared (.Owner x) 1)
    | 1 => some (.eval (.atom (.copyInt via)) .give)
    | _ => none)) never initial = some (.done (.int 4) initial []) := borrow_then_read

theorem borrow_blocks_owner_write_type : run (only (fun
    | 0 => some (.borrow .Shared (.Owner x) 1)
    | 1 => some (.eval (lit 9) (.store (.Owner x) 2))
    | 2 => some (.eval (lit 1) .give)
    | _ => none)) never initial = some .wrong := borrow_blocks_owner_write

theorem borrow_of_an_empty_place_type : run (only (fun
    | 0 => some (.borrow .Shared (.Owner x) 1)
    | 1 => some (.eval (lit 7) .give)
    | _ => none)) never [emptyCells intTy] = some .wrong := borrow_of_an_empty_place

theorem later_defers_run_first_type : run (only (fun
    | 0 => some (.openRegion .block 1)
    | 1 => some (.defer [.hook 1] 2)
    | 2 => some (.defer [.hook 2] 3)
    | 3 => some (.eval (lit 7) .give)
    | _ => none)) never initial = some (.done (.int 7) initial (List.map Destruction.Event.user [2, 1])) :=
  later_defers_run_first

theorem raise_aborts_type : run (only (fun
    | 0 => some (.perform .raise 1)
    | 1 => some (.eval (lit 7) .give)
    | _ => none)) never initial = some (.aborted .explicit initial []) := raise_aborts

theorem failed_assertion_aborts_type : run (only (fun
    | 0 => some (.perform (.assert false) 1)
    | 1 => some (.eval (lit 7) .give)
    | _ => none)) never initial = some (.aborted .assertion initial []) := failed_assertion_aborts

theorem wrong_result_shape_type : run (Program.mk [(plain, 2)] (fun
    | 0 => some (.eval (.call 0 []) .give)
    | 2 => some (.eval (.atom unit) .give)
    | _ => none) (fun _ => none)) never initial = some .wrong := wrong_result_shape

theorem argument_sink_in_a_node_type : run (Program.mk [(plain, 2)] (fun
    | 0 => some (.eval (lit 7) (.argument plain 2 [] [] [] [] Core2.emptyScope .give))
    | 2 => some (.eval (lit 7) .give)
    | _ => none) (fun _ => none)) never initial = some .wrong := argument_sink_in_a_node

theorem defer_outside_any_region_type : run (only (fun
    | 0 => some (.defer [.hook 1] 1)
    | 1 => some (.eval (lit 7) .give)
    | _ => none)) never initial = some .wrong := defer_outside_any_region

theorem no_code_at_entry_type : run (only (fun
    | 1 => some (.eval (lit 7) .give)
    | _ => none)) never initial = some .wrong := no_code_at_entry

theorem reserve_checks_live_type : Effects.observe never (decode (returning [])) 3 (CallGraph.start 0)
    [.int none] [] = some .wrong := reserve_checks_live
theorem reserve_live_neighbor_type : Effects.observe never (decode (returning [])) 3 (CallGraph.start 0)
    initial [] = none := reserve_live_neighbor

theorem projection_eq (fs : path) : projection fs = Program.mk [(view, 2)]
    ([.eval (.call 0 [lend]) (.bindView 1), ret, .returnView 0 fs] : List Node).get? (fun _ => none) := rfl
theorem project_checks_live_type : run (projection [.Fst]) never initial = some .wrong := project_checks_live
theorem project_live_neighbor_type : run (projection []) never initial =
    some (.done (.int 7) initial []) := project_live_neighbor
theorem scope_alone_accepts_path_type : ∃ c : Core2.Scope,
    Core2.returnScope Core2.emptyScope gs view.parameters .Shared (.named [0]) 0 [.Fst] = some c :=
  scope_alone_accepts_path

end ReviewCalls.Contracts

namespace ReviewViews.Contracts
open CallCases

theorem defer_good_eq : defer_good = graph [.openRegion .block 1, .perform watch 2, .defer [clear] 3,
    .defer [.touch 0, .last 0] 4, ret] := rfl
theorem defer_order_good_certified_type : certified defer_good restored 0 full := defer_order_good_certified
theorem defer_bad_eq : defer_bad = graph [.openRegion .block 1, .perform watch 2,
    .defer [.touch 0, .last 0] 3, .defer [clear] 4, ret] := rfl
theorem defer_order_bad_type : ∀ post : Value → Facts → Prop, ¬ certified defer_bad post 0 full := defer_order_bad

theorem a_view_reads_its_projection_type : run (graph [.perform (.watch 0 x [.Fst]) 1, .readNamed 0 .give])
    never pairStore = some (.done (.int 3) pairStore []) := a_view_reads_its_projection
theorem an_alias_copies_the_projection_type : run (graph [.perform (.watch 0 x [.Snd]) 1,
    .perform (.alias 1 0) 2, .readNamed 1 .give]) never pairStore =
    some (.done (.int 4) pairStore []) := an_alias_copies_the_projection
theorem a_store_respects_a_live_view_type : run (graph [.perform watch 1,
    .eval (.atom (.lit (.int 9))) (.store (.Owner x) 2), .perform (.touch 0) 3, ret]) never initial =
    some .wrong := a_store_respects_a_live_view
theorem an_exclusive_borrow_under_a_live_view_type : run (graph [.perform watch 1,
    .borrow .Exclusive (.Owner x) 2, ret]) never initial = some .wrong := an_exclusive_borrow_under_a_live_view
theorem an_alias_of_nothing_type : run (chain [.alias 1 0]) never initial = some .wrong := an_alias_of_nothing
theorem a_view_outlives_its_block_type : run (graph [.openRegion .block 1, .perform watch 2,
    .fallTo 3, .perform (.touch 0) 4, ret]) never initial = some (.done (.int 7) initial []) := a_view_outlives_its_block
theorem and_still_protects_type : run (graph [.openRegion .block 1, .perform watch 2, .fallTo 3,
    .perform clear 4, ret]) never initial = some .wrong := and_still_protects
theorem absent_projection_type : run (chain [.watch 0 x [.Fst]]) never initial = some .wrong := absent_projection
theorem last_is_idempotent_type : run (chain [watch, .last 0, .last 0, clear]) never initial =
    some (.done (.int 7) [occupied (.int 0)] []) := last_is_idempotent

theorem child_eq : child = Core2.Definition.mk [] (.owned intTy) [intTy] .skip (.returnOwned (.atom unit)) := rfl
theorem frame_case_eq (bind : Bool) : frame_case bind = Program.mk [(child, 2)]
    ([.perform watch 1, .eval (.call 0 []) .give, .eval (.atom (.lit (.int 9))) (.store (.Owner x) 3),
      if bind then .perform watch 4 else .readNamed 0 .give, .readNamed 0 .give] : List Node).get?
    (fun _ => none) := rfl
theorem named_offset_type : run (frame_case true) never initial = some (.done (.int 9) initial []) := named_offset
theorem private_names_type : run (frame_case false) never initial = some .wrong := private_names

end ReviewViews.Contracts

namespace ReviewDrops.Contracts
open DropCases
open CallCases (initial never x)

theorem defers_run_before_locals_are_destroyed_type : DropCases.run ordinaryLayout never
    (graph [.openRegion .block 1, .declare 0 2, .defer [.hook 5] 3, .declare 1 4, ret])
    [occupied (.int 1), occupied (.int 2)] = some (.done (.int 7) [.int none, .int none]
      [.user 5, .destroy 1, .retire 1, .destroy 0, .retire 0]) := defers_run_before_locals_are_destroyed
theorem a_local_cannot_retire_under_a_live_view_type : DropCases.run ordinaryLayout never
    (graph [.openRegion .block 1, .declare 0 2, .perform watch 3, ret]) initial =
    some .wrong := a_local_cannot_retire_under_a_live_view
theorem it_retires_once_the_view_has_ended_type : DropCases.run ordinaryLayout never
    (graph [.openRegion .block 1, .declare 0 2, .perform watch 3, .perform (.touch 0) 4,
      .perform (.last 0) 5, ret]) initial = some (.done (.int 7) [.int none] [.destroy 0, .retire 0]) :=
  it_retires_once_the_view_has_ended
theorem no_retirement_in_a_deferred_body_type : DropCases.run ordinaryLayout never
    (graph [.openRegion .block 1, .defer [.retireLocal 0] 2, ret]) initial = some .wrong := no_retirement_in_a_deferred_body
theorem no_retirement_as_a_statement_type : DropCases.run ordinaryLayout never
    (graph [.perform (.retireLocal 0) 1, ret]) initial = some .wrong := no_retirement_as_a_statement
theorem a_hooked_record_keeps_its_fields_type : DropCases.run hooked never
    (graph [.eval (.atom (.move (fieldPlace .Fst))) (.store (.Owner (fieldPlace .Fst)) 1), ret])
    pairStore = some .wrong := a_hooked_record_keeps_its_fields
theorem a_failing_hook_stops_the_rest_type : DropCases.run hooked (fun n => 8 == n) (graph [ret]) pairStore =
    some (.aborted (.hookPanic 8) pairStore [.user 8]) := a_failing_hook_stops_the_rest

theorem unknown_eq : unknown = [mark false LastCases.pair] := rfl
theorem half_eq : half = [.record (.int (some 3)) (.int none)] := rfl
theorem unknown_matches_a_half_empty_record_type : Matches unknown half := unknown_matches_a_half_empty_record
theorem and_its_destruction_is_not_permitted_type : ¬ Lifetime.permitted hooked half (.popping 0) :=
  and_its_destruction_is_not_permitted
theorem no_obligation_after_a_whole_move_type : ¬ (∀ M : Store, Matches unknown M →
    Lifetime.permitted hooked M (.popping 0)) := no_obligation_after_a_whole_move
theorem yet_the_run_is_defined_type : DropCases.run hooked never (graph [.eval (.atom (.move x)) (.ignore 1), ret])
    pairStore = some (.done (.int 7) [.record (.int none) (.int none)] []) := yet_the_run_is_defined

end ReviewDrops.Contracts

namespace ReviewIndex.Contracts
open CallCases

theorem zero_eq : zero = Core2.Expression.atom (.lit (.int 0)) := rfl
theorem an_index_beside_a_shared_view_type : run (graph [.perform (.watch 1 x [.Snd]) 1,
    .eval zero (.indexInto 0 x 2), .perform (.touch 0) 3, .perform (.touch 1) 4, ret]) never pairStore =
    some (.done (.int 7) pairStore []) := an_index_beside_a_shared_view
theorem the_indexed_element_is_protected_type : run (graph [.eval zero (.indexInto 0 x 1),
    .perform (.assign (.Owner (fieldPlace .Fst)) (.lit (.int 9))) 2, .perform (.touch 0) 3, ret])
    never pairStore = some .wrong := the_indexed_element_is_protected
theorem the_collection_is_free_after_the_last_use_type : run (graph [.eval zero (.indexInto 0 x 1),
    .perform (.touch 0) 2, .perform (.last 0) 3, .perform changeOther 4, ret]) never pairStore =
    some (.done (.int 7) [occupied (.record (.int 3) (.int 9))] []) := the_collection_is_free_after_the_last_use
theorem an_index_must_be_an_integer_type : run (graph [.eval (.atom (.lit (.unit ()))) (.indexInto 0 x 1), ret])
    never pairStore = some .wrong := an_index_must_be_an_integer

theorem index_at_eq (z : Int) (q : Nat) : index_at z q = Node.eval (.atom (.lit (.int z))) (.indexInto 0 x q) := rfl
theorem borrowed_eq (z : Int) : borrowed z = graph [.borrow .Exclusive (.Owner x) 1, index_at z 2, ret] := rfl
theorem direct_eq (z : Int) : direct z = graph [index_at z 1, ret] := rfl
theorem exclusive_in_range_type : run (borrowed 0) never pairStore = some .wrong := exclusive_in_range
theorem exclusive_before_bounds_type : run (borrowed 2) never pairStore = some .wrong := exclusive_before_bounds
theorem authorized_pair_bounds_type : run (direct 2) never pairStore =
    some (.aborted (.badIndex 2 2) pairStore []) := authorized_pair_bounds
theorem missing_in_range_type : run (direct 0) never [] = some .wrong := missing_in_range
theorem missing_before_bounds_type : run (direct 1) never [] = some .wrong := missing_before_bounds
theorem present_integer_bounds_type : run (direct 1) never [occupied (.int 7)] =
    some (.aborted (.badIndex 1 1) [occupied (.int 7)] []) := present_integer_bounds

end ReviewIndex.Contracts

namespace ReviewClosures.Contracts
open CallCases

theorem look_eq : look = some (Captures.Body.inspect 0 []) := rfl
theorem two_captures_eq : two_captures = [(.Exclusive, fieldPlace .Fst), (.Shared, fieldPlace .Snd)] := rfl
theorem captures_are_numbered_in_order_type : run (graph
    [.withClosure two_captures (some (.changeTo 0 [] 9)) [.call] 1, ret]) never pairStore =
    some (.done (.int 7) [occupied (.record (.int 9) (.int 4))] []) := captures_are_numbered_in_order
theorem a_shared_capture_cannot_be_written_type : run (graph
    [.withClosure two_captures (some (.changeTo 1 [] 9)) [.call] 1, ret]) never pairStore =
    some .wrong := a_shared_capture_cannot_be_written
theorem no_exclusive_capture_under_a_live_view_type : run (graph [.perform watch 1,
    .withClosure [(.Exclusive, x)] none [] 2, .perform (.touch 0) 3, ret]) never initial =
    some .wrong := no_exclusive_capture_under_a_live_view
theorem an_exclusive_capture_after_the_view_has_ended_type : run (graph [.perform watch 1,
    .perform (.touch 0) 2, .perform (.last 0) 3, .withClosure [(.Exclusive, x)] none [] 4, ret]) never initial =
    some (.done (.int 7) initial []) := an_exclusive_capture_after_the_view_has_ended
theorem capture_bad_type : run (graph [.withClosure [(.Shared, x)] look [.writeOwner x 5, .call] 1, ret])
    never initial = some .wrong := capture_bad
theorem capture_good_type : run (graph [.withClosure [(.Shared, x)] look [.call] 1, .perform clear 2, ret])
    never initial = some (.done (.int 7) [occupied (.int 0)] []) := capture_good
theorem an_owner_read_beside_a_shared_capture_type : run (graph
    [.withClosure [(.Shared, x)] look [.readOwner x, .call] 1, ret]) never initial =
    some (.done (.int 7) initial []) := an_owner_read_beside_a_shared_capture

end ReviewClosures.Contracts

namespace ReviewReads.Contracts
open CallCases

theorem a_named_read_keeps_the_view_type : run (graph [.perform watch 1, .readNamed 0 (.ignore 2),
    .perform (.touch 0) 3, ret]) never initial = some (.done (.int 7) initial []) := a_named_read_keeps_the_view
theorem and_keeps_its_protection_type : run (graph [.perform watch 1, .readNamed 0 (.ignore 2),
    .perform clear 3, ret]) never initial = some .wrong := and_keeps_its_protection

end ReviewReads.Contracts

namespace ReviewSuite.Contracts
open ReviewCalls ReviewViews ReviewDrops ReviewIndex ReviewClosures ReviewReads

theorem regressions_eq : regressions =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
    borrow_then_read borrow_blocks_owner_write) borrow_of_an_empty_place) later_defers_run_first) raise_aborts)
    failed_assertion_aborts) wrong_result_shape) argument_sink_in_a_node) defer_outside_any_region) no_code_at_entry)
    reserve_checks_live) reserve_live_neighbor) project_checks_live) project_live_neighbor) scope_alone_accepts_path)
    defer_order_good_certified) defer_order_bad) a_view_reads_its_projection) an_alias_copies_the_projection)
    a_store_respects_a_live_view) an_exclusive_borrow_under_a_live_view) an_alias_of_nothing) a_view_outlives_its_block)
    and_still_protects) absent_projection) last_is_idempotent) named_offset) private_names)
    defers_run_before_locals_are_destroyed) a_local_cannot_retire_under_a_live_view) it_retires_once_the_view_has_ended)
    no_retirement_in_a_deferred_body) no_retirement_as_a_statement) a_hooked_record_keeps_its_fields)
    a_failing_hook_stops_the_rest) unknown_matches_a_half_empty_record) and_its_destruction_is_not_permitted)
    no_obligation_after_a_whole_move) yet_the_run_is_defined) an_index_beside_a_shared_view)
    the_indexed_element_is_protected) the_collection_is_free_after_the_last_use) an_index_must_be_an_integer)
    exclusive_in_range) exclusive_before_bounds) authorized_pair_bounds) missing_in_range) missing_before_bounds)
    present_integer_bounds) captures_are_numbered_in_order) a_shared_capture_cannot_be_written)
    no_exclusive_capture_under_a_live_view) an_exclusive_capture_after_the_view_has_ended) capture_bad) capture_good)
    an_owner_read_beside_a_shared_capture) a_named_read_keeps_the_view) and_keeps_its_protection := rfl

theorem audited_eq : ReviewSuiteAssumptions.audited = ReviewSuite.regressions := rfl

end ReviewSuite.Contracts
end Core0

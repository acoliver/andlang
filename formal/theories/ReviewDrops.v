From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases Lifetime DropCases.
From Core0 Require Core1 Core2 Exit Destruction Panics Captures.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases Lifetime DropCases Destruction.

(* Regression cases supplied by the compiler lead in the review of #69. *)
Example defers_run_before_locals_are_destroyed :
  run ordinary_layout never
    (graph [Open Exit.Block 1; Declare 0 2; Defer [CallGraph.Hook 5] 3; Declare 1 4; ret])
    [occupied (int_val 1); occupied (int_val 2)]
  = Some (Done (int_val 7) [Int None; Int None] [User 5; Destroy 1; Retire 1; Destroy 0; Retire 0]).
Proof. reflexivity. Qed.
Example a_local_cannot_retire_under_a_live_view :
  run ordinary_layout never (graph [Open Exit.Block 1; Declare 0 2; Perform watch 3; ret]) initial
  = Some Wrong.
Proof. reflexivity. Qed.
Example it_retires_once_the_view_has_ended :
  run ordinary_layout never
    (graph [Open Exit.Block 1; Declare 0 2; Perform watch 3; Perform (Touch 0) 4; Perform (Last 0) 5; ret])
    initial = Some (Done (int_val 7) [Int None] [Destroy 0; Retire 0]).
Proof. reflexivity. Qed.
Example no_retirement_in_a_deferred_body :
  run ordinary_layout never (graph [Open Exit.Block 1; Defer [RetireLocal 0] 2; ret]) initial = Some Wrong.
Proof. reflexivity. Qed.
Example no_retirement_as_a_statement :
  run ordinary_layout never (graph [Perform (RetireLocal 0) 1; ret]) initial = Some Wrong.
Proof. reflexivity. Qed.
Example a_hooked_record_keeps_its_fields :
  run hooked never (graph [Eval (Atom (Move (field Fst))) (Store (Owner (field Fst)) 1); ret]) pair_store
  = Some Wrong.
Proof. reflexivity. Qed.
Example a_failing_hook_stops_the_rest :
  run hooked (Nat.eqb 8) (graph [ret]) pair_store
  = Some (Aborted (Panics.HookPanic 8) pair_store [User 8]).
Proof. reflexivity. Qed.

Definition unknown : facts := [mark false LastCases.pair].
Definition half : store := [Record (Int (Some 3%Z)) (Int None)].
Example unknown_matches_a_half_empty_record : matches unknown half.
Proof. repeat constructor; intro H; discriminate H. Qed.
Example and_its_destruction_is_not_permitted : ~ permitted hooked half (Popping 0).
Proof. intro H. inversion H as [|? ? bad _]; subst. discriminate bad. Qed.
(* So the obligation of Lifetime.closed cannot be met at the end of a frame whose facts are `unknown`. *)
Example no_obligation_after_a_whole_move :
  ~ (forall M, matches unknown M -> permitted hooked M (Popping 0)).
Proof. intro H. exact (and_its_destruction_is_not_permitted (H half unknown_matches_a_half_empty_record)). Qed.
(* The run itself is fine: move the whole record out, then leave. *)
Example yet_the_run_is_defined :
  run hooked never (graph [Eval (Atom (Move x)) (Ignore 1); ret]) pair_store
  = Some (Done (int_val 7) [Record (Int None) (Int None)] []).
Proof. reflexivity. Qed.

From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases.
From Core0 Require Core1 Core2 Exit Destruction Panics Captures.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

(* Regression cases supplied by the compiler lead in the review of #68. *)
Definition defer_good := graph
  [Open Exit.Block 1; Perform watch 2; Defer [clear] 3; Defer [Touch 0; Last 0] 4; ret].
Ltac go := repeat (steps; first [ready_int | read_int | literal int_ty | write_int | (split; reflexivity)]).
Example defer_order_good_certified : certified defer_good restored 0 full.
Proof. apply finite_entry with (n:=44). go. Qed.
Definition defer_bad := graph
  [Open Exit.Block 1; Perform watch 2; Defer [Touch 0; Last 0] 3; Defer [clear] 4; ret].
Example defer_order_bad : forall post, ~ certified defer_bad post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example a_view_reads_its_projection :
  run (graph [Perform (Watch 0 x [Fst]) 1; ReadNamed 0 Give]) never pair_store
  = Some (Done (int_val 3) pair_store []).
Proof. reflexivity. Qed.
Example an_alias_copies_the_projection :
  run (graph [Perform (Watch 0 x [Snd]) 1; Perform (Alias 1 0) 2; ReadNamed 1 Give]) never pair_store
  = Some (Done (int_val 4) pair_store []).
Proof. reflexivity. Qed.
Example a_store_respects_a_live_view :
  run (graph [Perform watch 1; Eval (Atom (Lit (int_val 9))) (Store (Owner x) 2); Perform (Touch 0) 3; ret])
    never initial = Some Wrong.
Proof. reflexivity. Qed.
Example an_exclusive_borrow_under_a_live_view :
  run (graph [Perform watch 1; Borrow Exclusive (Owner x) 2; ret]) never initial = Some Wrong.
Proof. reflexivity. Qed.
Example an_alias_of_nothing : run (chain [Alias 1 0]) never initial = Some Wrong.
Proof. reflexivity. Qed.
Example a_view_outlives_its_block :
  run (graph [Open Exit.Block 1; Perform watch 2; FallTo 3; Perform (Touch 0) 4; ret]) never initial
  = Some (Done (int_val 7) initial []).
Proof. reflexivity. Qed.
Example and_still_protects :
  run (graph [Open Exit.Block 1; Perform watch 2; FallTo 3; Perform clear 4; ret]) never initial = Some Wrong.
Proof. reflexivity. Qed.


Example absent_projection : run (chain [Watch 0 x [Fst]]) never initial = Some Wrong.
Proof. reflexivity. Qed.
Example last_is_idempotent : run (chain [watch;Last 0;Last 0;clear]) never initial =
  Some (Done (int_val 7) [occupied (int_val 0)] []).
Proof. reflexivity. Qed.

(* With a nonempty caller segment, local zero must read the callee slot.
   A caller's view names cannot become callee authority. *)
Definition child := Def [] (Owned int_ty) [int_ty] Skip1 (ReturnOwned (Atom unit)).
Definition frame_case (bind : bool) := Program [(child,2)] (nth_error
  [Perform watch 1;Eval (Call 0 []) Give;
   Eval (Atom (Lit (int_val 9))) (Store (Owner x) 3);
   if bind then Perform watch 4 else ReadNamed 0 Give;ReadNamed 0 Give]) (fun _ => None).
Example named_offset : run (frame_case true) never initial =
  Some (Done (int_val 9) initial []).
Proof. reflexivity. Qed.
Example private_names : run (frame_case false) never initial = Some Wrong.
Proof. reflexivity. Qed.

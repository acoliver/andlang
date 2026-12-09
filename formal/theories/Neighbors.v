From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases Selection ClosureCases.
From Core0 Require Core1 Core1Typing Core2 Exit.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

Definition pair_post v F := v = int_val 7 /\ F = pair_facts.
Ltac replace_at dst prior :=
  exists [],pair_facts,pair_facts; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnInit_assign_owner with (p:=dst) (via:=[]) (old:=prior); reflexivity]|].
Ltac watch_pair :=
  split; [exists (mark true pair); repeat split; reflexivity|]; steps; ready_int; steps.
Example pattern_end : certified
  (chain [Watch 0 x [Fst];Touch 0;Last 0;replace_pair]) pair_post 0 pair_facts.
Proof.
  apply finite_entry with (n:=40). steps. watch_pair. pair_read. steps.
  pair_literal pair. steps. replace_at x (mark true pair). steps.
  pair_literal int_ty. steps. split; reflexivity.
Qed.
Example index_end : certified
  (graph [Eval (Atom (Lit (int_val 0))) (IndexInto 0 x 1);
    Perform (Touch 0) 2;Perform (Last 0) 3;Perform change_other 4;ret]) pair_post 0 pair_facts.
Proof.
  apply finite_entry with (n:=40). steps. pair_literal int_ty. steps.
  eexists. split; [reflexivity|]. steps. watch_pair. pair_read. steps.
  pair_literal int_ty. steps. replace_at (field Snd) (@Int bit true). steps.
  pair_literal int_ty. steps. split; reflexivity.
Qed.
(* A scalar copy can be returned across replacement. No live reference
   to the discriminant is needed once the scalar is copied. *)
Definition copied := graph [Open Exit.Block 1;Defer [replace_pair] 2;
  Eval (Atom (CopyInt (Owner (field Fst)))) Give].
Example copy_end : certified copied (fun _ F => F = pair_facts) 0 pair_facts.
Proof.
  apply finite_entry with (n:=40). steps. pair_read. steps.
  pair_literal pair. steps. replace_at x (mark true pair). steps. reflexivity.
Qed.
Example copy_preserved : run copied never [occupied (Record (int_val 17) (int_val 4))] =
  Some (Done (int_val 17) pair_store []).
Proof. reflexivity. Qed.

Definition owned_break := Program [] (nth_error
  [Open (Exit.Iter 0 3) 1;Perform watch 2;Defer [Last 0;clear] 3;
   ReadNamed 0 Leave;Eval (Atom (CopyInt (Owner x))) Give])
  (fun _ => Some (Owner x,4)).
Example break_end : certified owned_break (fun _ F => F = full) 0 full.
Proof.
  apply finite_entry with (n:=40). steps. ready_int. steps. ready_int. steps.
  exists [],full,int_ty,full. split; [reflexivity|]. split; [reflexivity|]. split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|].
  intros [z|u|a b] H _; try discriminate. steps.
  literal int_ty. steps. write_int. steps.
  exists [],full,full. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnInit_assign_owner with (old:=Int true); reflexivity]|].
  steps. read_int. steps. reflexivity.
Qed.
Example break_preserved : run owned_break never initial = Some (Done (int_val 4) initial []).
Proof. reflexivity. Qed.
Example stored_end : certified
  (chain [watch;Alias 7 0;Last 0;Touch 7;Last 7;clear]) restored 0 full.
Proof.
  apply finite_entry with (n:=40). steps. ready_int. steps. ready_int. steps. read_int. steps.
  literal int_ty. steps. write_int. steps. literal int_ty. steps. split; reflexivity.
Qed.
(* Both incoming paths reach the overwrite. Last removes the origin of
   the overwritten slot even when that arm had no local origin. *)
Definition killed_join := graph
  [Perform watch 1;Eval (Atom (CopyInt (Owner x))) (Test 2 3);
   Perform (Alias 1 0) 4;Perform (Last 0) 4;Perform (Last 0) 5;
   Perform (Last 1) 6;Perform clear 7;ret].
Example join_end : certified killed_join restored 0 full.
Proof.
  apply finite_entry with (n:=40). steps. ready_int. steps. ready_int. steps.
  exists [],full,int_ty,full. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|].
  intros [z|u|a b] H _; try discriminate.
  destruct z;
    steps; literal int_ty; steps; write_int; steps; literal int_ty; steps; split; reflexivity.
Qed.
(* Keep an owned copy in a separate slot through block cleanup. *)
Definition saved_copy := graph [Open Exit.Block 1;Perform watch 2;
  Defer [Last 0;clear] 3;ReadNamed 0 (Store (Owner (1,[])) 4);
  FallTo 5;Eval (Atom (CopyInt (Owner (1,[])))) Give].
Definition two_full : facts := [Int true;Int true].
Ltac read_two :=
  exists [],two_full,int_ty,two_full; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|].
Ltac write_two :=
  exists [],two_full,two_full; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnInit_assign_owner with (old:=Int true); reflexivity]|].
Example saved_end : certified saved_copy (fun _ F => F = two_full) 0 two_full.
Proof.
  apply finite_entry with (n:=40). steps. ready_int. steps. ready_int. steps.
  read_two. intros [z|u|a b] H _; try discriminate. steps. write_two. steps.
  exists [],two_full,int_ty,two_full. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|constructor]|]. intros ? _ ->. steps. write_two. steps.
  read_two. intros ? _ _. steps. reflexivity.
Qed.
Example fall_preserved : run saved_copy never (initial ++ initial) =
  Some (Done (int_val 4) ([occupied (int_val 0)] ++ initial) []).
Proof. reflexivity. Qed.
Definition legal_neighbors :=
  (through_closure,overwritten_slot,join_end,stored_end,saved_end,
   break_end,pattern_end,copy_end,index_end).

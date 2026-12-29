From Stdlib Require Import List Bool Arith ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases Selection Lifetime DropCases.
From Core0 Require Core1 Core1Typing Core2 Captures.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

Lemma private_names : forall n b, boundb n b = true <-> Captures.bound n b.
Proof.
  intros n b. induction b; simpl; try apply Nat.ltb_lt.
  rewrite andb_true_iff, IHb1, IHb2. reflexivity.
Qed.
Lemma no_escape : forall js us, uses_of js us = None <-> In Captures.SaveClosure us.
Proof.
  intros js us. induction us as [|u us IH]; simpl.
  - split; [discriminate|contradiction].
  - rewrite <- IH. destruct u; destruct (uses_of js us); split; intuition congruence.
Qed.
Lemma restore_keeps_names : forall g f stack outer q,
  decode g (State f stack (Restore outer q)) =
    Next (State (rescope f outer) stack (At q)) /\
  names_of (rescope f outer) = names_of f.
Proof. split; reflexivity. Qed.

Definition change := Some (Captures.ChangeTo 0 [] 9).
Definition closure m us := graph [WithClosure [(m,x)] change us 1;ret].
Definition twice := closure Exclusive [Captures.Call;Captures.Call].
Ltac read_capture :=
  exists [],full,int_ty,full; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|]; intros ? _ _.
Ltac write_capture :=
  exists [],full,full; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnRef_assign_mut; [reflexivity|exists (Int true); repeat split; reflexivity]]|].
Example twice_checks : certified twice restored 0 full.
Proof.
  apply finite_entry with (n:=40). steps. ready_int. steps. read_capture. steps.
  literal int_ty. steps. write_capture. steps. literal int_ty. steps. write_capture.
  steps. literal int_ty. steps. split; reflexivity.
Qed.
Example twice_runs : run twice never initial =
  Some (Done (int_val 7) [occupied (int_val 9)] []).
Proof. reflexivity. Qed.
Example unused_bad : forall post, ~ certified (closure Shared []) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example owner_conflict : forall post,
  ~ certified (closure Exclusive [Captures.ReadOwner x;Captures.Call]) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example ambient_fallthrough : forall post, ~ certified
  (graph [Borrow Shared (Owner x) 1;
    WithClosure [] (Some (Captures.Inspect 0 [])) [Captures.Call] 2;ret]) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.

Definition unrelated q := WithClosure [] None [Captures.Call] q.
Definition gap := graph [Perform watch 1;Perform clear 2;unrelated 3;Perform (Touch 0) 4;ret].
Definition forged := graph [Perform watch 1;Perform (Last 0) 2;Perform clear 3;
  unrelated 4;Perform (Touch 0) 5;ret].
Example closure_gap : forall post, ~ certified gap post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example closure_lie : forall post, ~ certified forged post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example through_closure : certified
  (graph [Perform watch 1;unrelated 2;Perform (Touch 0) 3;Perform (Last 0) 4;Perform clear 5;ret])
  restored 0 full.
Proof.
  apply finite_entry with (n:=40). steps. ready_int. steps. ready_int. steps. read_int.
  steps. literal int_ty. steps. write_int. steps. literal int_ty. steps. split; reflexivity.
Qed.
(* A stable destination slot represents the stored view. A source
   translation must still establish that every retrieval uses it. *)
Example stored_bad : forall post, ~ certified
  (chain [watch;Alias 7 0;Last 0;clear;Touch 7]) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Definition gap_obligations :=
  (closure_gap,reassignment_bad,one_arm_bad,stored_bad,saved_fall_bad,
   saved_break_bad,discriminant,indexed_bad).


(* The index loan survives a shared closure invocation. Its last read
   precedes a deferred replacement of the entire two-element root. *)
Definition combined := graph
  [Open Exit.Block 1;Eval (Atom (Lit (int_val 0))) (IndexInto 0 x 2);
   Defer [replace_pair] 3;
   WithClosure [(Shared,field Snd)] (Some (Captures.Inspect 0 [])) [Captures.Call] 4;
   Perform (Touch 0) 5;Perform (Last 0) 6;ret].
Ltac pair_literal t :=
  exists [],pair_facts,t,pair_facts; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|constructor]|]; intros ? _ ->.
Ltac pair_read :=
  exists [],pair_facts,int_ty,pair_facts; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|]; intros ? _ _.
Example combined_checks : certified combined
  (fun v F => v = int_val 7 /\ F = pair_facts) 0 pair_facts.
Proof.
  apply finite_entry with (n:=60). steps. pair_literal int_ty. steps.
  eexists. split; [reflexivity|]. steps.
  split; [exists (mark true pair); repeat split; reflexivity|]. steps.
  ready_int. steps. ready_int. steps. pair_read. steps. pair_read. steps. pair_read.
  steps. pair_literal int_ty. steps. pair_literal pair. steps.
  exists [],pair_facts,pair_facts. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnInit_assign_owner with (old:=mark true pair); reflexivity]|].
  steps. split; reflexivity.
Qed.
Example combined_order : DropCases.run ordinary_layout never combined pair_store =
  Some (Done (int_val 7) pair_store
    [Destruction.Evaluated;Destruction.Destroy 10;Destruction.Destroy 11;
     Destruction.Install;Destruction.Destroy 10;Destruction.Destroy 11;Destruction.Retire 0]).
Proof. reflexivity. Qed.

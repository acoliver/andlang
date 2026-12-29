From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases.
From Core0 Require Core1 Core1Typing Core2 Core2Typing Modules.
Import ListNotations Core1 Core2 Effects CallGraph CallCases.

(* Model g(d) from borrowed_copy_argument.and. Both functions have one
   exclusive capture and one owned argument. The receiver can move its
   private copy into the callback, which writes before reading the copy. *)
Definition snapshot := TakeExpr (Atom (CopyInt (Owner x))).
Definition slot : place := (1,[]).
Definition invoke arg replacement := Program [(receiver,1);(receiver,2)] (nth_error
  [PassCallback [1] 0 1 [Owner x] [arg] Give;
   ApplyCallback [TakeMove slot] Give;
   Perform (Assign via (Lit (int_val replacement))) 3;
   Eval (Atom (CopyInt (Owner slot))) Give]) (fun _ => None).

Theorem snapshot_result old replacement fails :
  run (invoke snapshot replacement) fails [occupied (int_val old)] =
  Some (Done (int_val old) [occupied (int_val replacement)] []).
Proof. reflexivity. Qed.

Definition filled : facts := [Int false;Int true].
Definition moved : facts := [Int false;Int false].

Local Ltac callback_inputs :=
  split; [repeat constructor; simpl; auto|]; split; [constructor|];
  intros [|[|[|n]]] pm t m H J; try discriminate; inversion H; subst; try discriminate;
  inversion J; subst; eexists; eexists;
  split; [reflexivity|]; split; [reflexivity|]; split; [reflexivity|];
  exists (Int true); repeat split.

Local Ltac push_slots :=
  split; [exact Logic.I|]; split;
  [repeat constructor; try discriminate; intros _; eauto|]; steps.

Theorem snapshot_certified replacement :
  certified (invoke snapshot replacement) int_result 0 full.
Proof.
  apply finite_entry with (n:=45). steps.
  split; [exact receiver_inputs|]. steps.
  (* The pending capture still permits the initial read. *)
  exists [],full,int_ty,full. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|].
  intros v V _. destruct (Modules.int_form v V) as [z ->]. steps.
  split; [exact receiver_inputs|]. push_slots.
  (* Only the receiver's owned slot moves. *)
  split; [callback_inputs|]. steps.
  exists full,filled,int_ty,moved. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|
    eapply Core1Typing.OwnMove_owner with (old:=Int true); reflexivity]|].
  intros w W _. destruct (Modules.int_form w W) as [y ->]. steps.
  split; [callback_inputs|]. push_slots.
  (* Write through the capture, then read the callback's owned slot. *)
  exists (full++moved),filled,int_ty,filled.
  split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|constructor]|]. intros ? _ ->. steps.
  exists (full++moved),filled,filled. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnRef_assign_mut; [reflexivity|exists (Int true); repeat split]]|].
  steps. exists (full++moved),filled,int_ty,filled.
  split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|].
  intros r R _. destruct (Modules.int_form r R) as [b ->]. steps.
  split; [repeat constructor|]. steps. split; [repeat constructor|].
  steps. split; reflexivity.
Qed.

(* Change only the initial copy into a move of the captured owner.
   Follow the certificate to the operand, before activation. *)
Local Ltac unfold_node closed_inv H :=
  let K := fresh in
  pose proof (closed_inv _ _ H) as K; clear H;
  match type of K with
  | checks ?post ?inv (decode ?g ?k) ?F =>
    let op := eval cbv in (decode g k) in
    change (checks post inv op F) in K; cbv beta iota zeta delta [checks] in K
  end; rename K into H.

Theorem move_rejected replacement post F :
  ~ certified (invoke (TakeMove x) replacement) post 0 F.
Proof.
  intros [inv [H closed_inv]].
  unfold_node closed_inv H. unfold_node closed_inv H. destruct H as [_ H].
  unfold_node closed_inv H. unfold_node closed_inv H. unfold_node closed_inv H.
  destruct H as [P [A [t [G [_ [_ [[allowed _] _]]]]]]]. discriminate allowed.
Qed.

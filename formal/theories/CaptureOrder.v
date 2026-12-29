From Stdlib Require Import List ZArith Lia.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases DropCases Modules.
From Core0 Require Core1 Core1Typing Core2 Core2Typing.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

Definition captures := [(ByMut,int_ty);(ByMut,int_ty)].
Definition receiver := descriptor captures (Owned int_ty).
Definition callback := descriptor (captures ++ [(ByTake,int_ty)]) (Owned int_ty).
Definition left_owner := Owner x.
Definition right_owner := Owner (1,[]).
Definition capture_pair (swapped : bool) :=
  if swapped then [right_owner; left_owner] else [left_owner; right_owner].
Definition argument := TakeLiteral (int_val 99).
(* Invoke twice with an explicit argument. The lifted body writes the
   first capture and reads the second. The receiver routes both calls. *)
Definition graph swapped := Program [(receiver,1);(callback,3)] (nth_error
  [PassCallback [1;2] 0 1 (capture_pair swapped) [] Give;
   ApplyCallback [argument] (Ignore 2);
   ApplyCallback [argument] Give;
   Perform (Assign (Via 0 []) (CopyInt (Owner (2,[])))) 4;
   Eval (Atom (CopyInt (Via 1 []))) Give]) (fun _ => None).

Definition cells (a b : Z) := [occupied (int_val a);occupied (int_val b)].
Theorem ordered a b fails :
  run (graph false) fails (cells a b) = Some (Done (int_val b) (cells 99 b) []).
Proof. reflexivity. Qed.
Theorem permuted a b fails :
  run (graph true) fails (cells a b) = Some (Done (int_val a) (cells a 99) []).
Proof. reflexivity. Qed.

Definition vacant : facts := [Int false;Int false].
Definition args_facts := vacant ++ full.
Definition prefix_facts := DropCases.two ++ vacant.
Definition result0 (v : value) F := shape v = int_ty /\ F = DropCases.two.

(* Both orders are safe. An exact result and store distinguish them. *)
Ltac grant_inputs :=
  unfold Core2Typing.inputs_ok;
  split;
  [ solve [ unfold Core1Typing.scope_bounded; cbv;
            repeat (first [apply Forall_nil | apply Forall_cons | solve [lia]]) ]
  | ];
  split; [apply Forall_nil|];
  let H := fresh in let J := fresh in
  intros [|[|[|[|n]]]] pm t m H J; try discriminate;
  inversion H; subst; try discriminate; inversion J; subst;
  (eexists; eexists; split; [reflexivity|]; split; [reflexivity|];
   split; [reflexivity|]; exists (Int true); repeat split).
Ltac slots := repeat constructor; try discriminate; intros _; eauto.
Ltac start_receiver :=
  split; [once grant_inputs|]; steps;
  split; [once grant_inputs|]; split; [exact Logic.I|]; split; [once slots|]; steps.
Ltac callback_entry :=
  split; [once grant_inputs|]; steps;
  exists DropCases.two,vacant,int_ty,vacant; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|exact (Core1Typing.OwnRefWhere_literal _ _ _ _ (int_val 99))]|];
  intros ? _ ->; steps;
  split; [once grant_inputs|]; split; [exact Logic.I|]; split; [once slots|]; steps.
Ltac callee :=
  exists prefix_facts,args_facts,int_ty,args_facts;
  split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|];
  let v := fresh in let V := fresh in let z := fresh in
  intros v V _; destruct (Modules.int_form v V) as [z ->]; steps;
  exists prefix_facts,args_facts,args_facts;
  split; [reflexivity|]; split; [reflexivity|];
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnRef_assign_mut; [reflexivity|exists (Int true); repeat split]]|];
  steps;
  exists prefix_facts,args_facts,int_ty,args_facts;
  split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|];
  let v := fresh in let S := fresh in
  intros v S _; let z := fresh in destruct v as [z| |]; try discriminate;
  steps; split; [repeat constructor|].
Theorem both_certified swapped : certified (graph swapped) result0 0 DropCases.two.
Proof.
  destruct swapped; apply finite_entry with (n:=75); steps.
  all: start_receiver.
  all: callback_entry.
  all: callee.
  all: steps.
  all: callback_entry.
  all: callee.
  all: steps.
  all: split; [repeat constructor|]; steps; split; reflexivity.
Qed.

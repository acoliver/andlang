From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph.
From Core0 Require Core1 Core2 Core1Typing Core2Typing Destruction Panics.
Import ListNotations Core1 Core2 Effects CallGraph.
Definition unit := Lit unit_val.
Definition descriptor ps r := Def ps r [] Skip1 (ReturnOwned (Atom unit)).
Definition plain := descriptor [] (Owned int_ty).
Lemma no_inputs : Core2Typing.inputs_ok [] empty_scope plain [].
Proof.
  split; [constructor|]. split; [constructor|].
  intros [|n] pm t m H; discriminate.
Qed.

(* Caller and callee each register work. Saving the callee result
   precedes its cleanup. A failing hook runs neither remaining suffix. *)
Definition nested := Program [(plain,4)]
  (fun p => match p with
   | 0 => Some (Open Exit.Block 1)
   | 1 => Some (Defer [Hook 1] 2)
   | 2 => Some (Eval (Call 0 []) Give)
   | 4 => Some (Open Exit.Block 5)
   | 5 => Some (Defer [Hook 2;Hook 3] 6)
   | 6 => Some (Eval (Atom (Lit (int_val 7))) Give)
   | _ => None end) (fun _ => None).
Definition seven v (F : facts) := v = int_val 7 /\ F = [].
Lemma finite_entry : forall g post p F n, pre post (decode g) n (start p) F ->
  certified g post p F.
Proof.
  intros. exists (finite post (decode g)). split; [now exists n|apply finite_closed].
Qed.
Ltac tick := match goal with
  | |- pre ?post (decode ?g) (S ?n) ?k ?F =>
    let op := eval cbv in (decode g k) in
    change (checks post (pre post (decode g) n) op F); cbv beta iota zeta delta [checks]
  end.
Ltac steps := repeat tick.

Example nested_checks : certified nested seven 0 [].
Proof.
  apply finite_entry with (n:=36).
  steps.
  split; [exact no_inputs|]. steps.
  split; [exact no_inputs|]. split; [exact Logic.I|]. split; [constructor|]. steps.
  exists [],[],int_ty,[]. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|constructor]|]. intros v _ ->. steps. split; [constructor|]. steps.
  split; reflexivity.
Qed.


Definition never (_ : nat) := false.
Definition run g fails M := observe fails (decode g) 80 (start 0) M [].
Example callee_first : run nested never [] =
  Some (Done (int_val 7) [] (map Destruction.User [2;3;1])).
Proof. reflexivity. Qed.
Example no_unwinding : run nested (Nat.eqb 2) [] =
  Some (Aborted (Panics.HookPanic 2) [] [Destruction.User 2]).
Proof. reflexivity. Qed.

Definition x : place := (0,[]).
Definition initial : store := [occupied (int_val 4)].
Definition full : facts := [Int true].
Definition view := descriptor [(ByMut,int_ty)] (View Shared int_ty (Named [0])).
Definition via := Via 0 [].
Definition lend := Lend (Owner x).
Definition returning cleanup := Program [(view,3)]
  (fun p => match p with
   | 0 => Some (Eval (Call 0 [lend]) (BindView 1))
   | 1 => Some (Eval (Atom (CopyInt via)) Give)
   | 3 => Some (Open Exit.Block 4)
   | 4 => Some (Defer cleanup 5)
   | 5 => Some (ReturnView 0 [])
   | _ => None end) (fun _ => None).
Definition gs := [Some (lend_grant Exclusive x [])].
Lemma view_inputs : Core2Typing.inputs_ok full empty_scope view gs.
Proof.
  split; [repeat constructor|]. split; [constructor|].
  intros [|[|n]] pm t m H J; try discriminate. inversion H; subst.
  inversion J; subst. exists (lend_grant Exclusive x []),[0].
  split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
  exists (Int true). repeat split.
Qed.
Definition int_result (v : value) (F : facts) := shape v = int_ty /\ F = full.
Example returned_view_checks : certified (returning [Hook 4]) int_result 0 full.
Proof.
  apply finite_entry with (n:=32). steps.
  split; [exact view_inputs|]. steps.
  split; [exact view_inputs|]. split.
  - split; [discriminate|]. split; [repeat constructor; simpl; tauto|].
    constructor; [exists ByMut,int_ty,Exclusive; repeat split|constructor].
  - split; [repeat constructor; discriminate|]. steps.
    split; [simpl; auto|]. split; [exact view_inputs|]. split.
    + split; [now left|]. exists ByMut,int_ty,Exclusive. repeat split.
    + eexists. split; [reflexivity|]. steps.
      exists [],full,int_ty,full. split; [reflexivity|]. split; [reflexivity|].
      split.
      * split; [reflexivity|]. eapply Core1Typing.OwnCopy_read with (p:=x) (via:=[0]);
          reflexivity.
      * intros v S _. steps. split; auto.
Qed.
Example view_after_cleanup : run (returning [Hook 4]) never initial =
  Some (Done (int_val 4) initial [Destruction.User 4]).
Proof. reflexivity. Qed.
Definition overwrite := Assign via (Lit (int_val 9)).
Example saved_origin_protected : run (returning [overwrite]) never initial = Some Wrong.
Proof. reflexivity. Qed.
Lemma matches_initial : matches full initial.
Proof. constructor; [constructor; intros _; eauto|constructor]. Qed.
Lemma no_certificate : forall g post, run g never initial = Some Wrong ->
  ~ certified g post 0 full.
Proof.
  intros g post run_bad cert.
  exact (graph_safety _ _ _ _ cert never 80 initial Wrong matches_initial run_bad).
Qed.
Example cannot_write_returned_origin : forall post,
  ~ certified (returning [overwrite]) post 0 full.
Proof. intro. apply no_certificate. exact saved_origin_protected. Qed.

(* A nested argument call may read the reserved receiver. A second
   exclusive call on the same place fails before activation. *)
Definition receiver := descriptor [(ByMut,int_ty);(ByTake,int_ty)] (Owned int_ty).
Definition argument_reader m := descriptor [(m,int_ty)] (Owned int_ty).
Definition two_phase m := Program [(receiver,1);(argument_reader m,2)]
  (fun p => match p with
   | 0 => Some (Eval (Call 0 [lend;TakeExpr (Call 1 [lend])]) Give)
   | 1 => Some (Eval (Atom (CopyInt (Owner (1,[])))) Give)
   | 2 => Some (Eval (Atom (CopyInt via)) Give)
   | _ => None end) (fun _ => None).
Example nested_read : run (two_phase ByBorrow) never initial =
  Some (Done (int_val 4) initial []).
Proof. reflexivity. Qed.
Example nested_writer : forall post, ~ certified (two_phase ByMut) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.


Lemma receiver_inputs : Core2Typing.inputs_ok full empty_scope receiver (gs++[None]).
Proof.
  split; [repeat constructor|]. split; [constructor|].
  intros [|[|[|n]]] pm t m H J; try discriminate; inversion H; subst; try discriminate.
  inversion J; subst. exists (lend_grant Exclusive x []),[0].
  split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
  exists (Int true). repeat split.
Qed.
Lemma reader_inputs : Core2Typing.inputs_ok full (protect empty_scope [(Shared,x)])
  (argument_reader ByBorrow) [Some (lend_grant Shared x [])].
Proof.
  split; [repeat constructor|]. split; [repeat constructor|].
  intros [|[|n]] pm t m H J; try discriminate. inversion H; subst.
  inversion J; subst. exists (lend_grant Shared x []),[0].
  split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
  exists (Int true). repeat split.
Qed.
Example nested_read_checks : certified (two_phase ByBorrow) int_result 0 full.
Proof.
  apply finite_entry with (n:=42). steps.
  split; [exact receiver_inputs|]. steps.
  split; [exact reader_inputs|]. steps.
  split; [exact reader_inputs|]. split; [exact Logic.I|].
  split; [repeat constructor; discriminate|]. steps.
  exists full,[Int false],int_ty,[Int false].
  split; [reflexivity|]. split; [reflexivity|]. split.
  - split; [reflexivity|]. eapply Core1Typing.OwnCopy_read with (p:=x) (via:=[0]); reflexivity.
  - intros [z|u|l r] S _; try discriminate. steps. split; [simpl; auto|]. steps.
    split; [exact receiver_inputs|]. split; [exact Logic.I|].
    split; [repeat constructor; try discriminate; intros _; eauto|]. steps.
    exists full,[Int false;Int true],int_ty,[Int false;Int true].
    split; [reflexivity|]. split; [reflexivity|]. split.
    + split; [reflexivity|]. eapply Core1Typing.OwnCopy_read with (p:=(2,[])) (via:=[]); reflexivity.
    + intros [w|u|l r] W _; try discriminate. steps. split; [simpl; auto|]. steps.
      split; reflexivity.
Qed.


(* Early loop exits inside a callee. Continue drains the iteration,
   break delivers its saved value after cleanup, then return drains the
   outer function block before the caller resumes. *)
Definition loops := Program
  [(Def [] (Owned int_ty) [int_ty] Skip1 (ReturnOwned (Atom unit)),3)]
  (fun p => match p with
   | 0 => Some (Open Exit.Block 1)
   | 1 => Some (Defer [Hook 1] 2)
   | 2 => Some (Eval (Call 0 []) Give)
   | 3 => Some (Open Exit.Block 4)
   | 4 => Some (Defer [Hook 2] 5)
   | 5 => Some (Eval (Atom (Lit (int_val 0))) (Store (Owner x) 6))
   | 6 => Some (Open (Exit.Iter 6 10) 7)
   | 7 => Some (Defer [Hook 3; Assign (Owner x) (Lit (int_val 1))] 8)
   | 8 => Some (Eval (Atom (CopyInt (Owner x))) (Test 9 11))
   | 9 => Some (Eval (Atom (Lit (int_val 7))) Leave)
   | 10 => Some (Eval (Atom (CopyInt (Owner x))) Give)
   | 11 => Some Continue
   | _ => None end) (fun _ => Some (Owner x,10)).
Example loop_trace : run loops never [] =
  Some (Done (int_val 7) [] (map Destruction.User [3;3;2;1])).
Proof. reflexivity. Qed.

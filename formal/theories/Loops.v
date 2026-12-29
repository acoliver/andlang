From Stdlib Require Import List ZArith Arith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases Modular Modules.
From Core0 Require Core1 Core1Typing Core2 Core2Typing Exit Live.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases Modular Modules.

(* Bound only the distance to the next cut or exit. A back edge may
   stop immediately, independently of the length of the other arm. *)
Fixpoint leg g D post E (cut : pred) n k F :=
  match n with
  | 0 => cut k F
  | S m => cut k F \/ obligation g D post E (leg g D post E cut m) (decode g k) F
  end.
Theorem induction_at_cut : forall g D post E (cut : pred) k F,
  (forall j G, cut j G -> exists n,
    obligation g D post E (leg g D post E cut n) (decode g j) G) ->
  (exists n, leg g D post E cut n k F) -> proves g D post E k F.
Proof.
  intros g D post E cut k F loop entry.
  exists (fun j G => exists n, leg g D post E cut n j G). split; [exact entry|].
  intros j G [n H].
  assert (extend : forall m, obligation g D post E (leg g D post E cut m) (decode g j) G ->
    obligation g D post E (fun u A => exists t, leg g D post E cut t u A) (decode g j) G).
  { intros m T. eapply grow; [|exact T]. intros u A B. now exists m. }
  destruct n; [|destruct H as [H|H]; [|eapply extend; exact H]];
    destruct (loop j G H) as [m T]; now apply (extend m).
Qed.

Definition d := Def [] (Owned int_ty) [int_ty] Skip1 (ReturnOwned (Atom unit)).
Definition empty_call : domain := fun _ _ P c gs _ => P = [] /\ c = empty_scope /\ gs = [].
Definition header s tail :=
  State (Frame (callee_layout 0 d) empty_scope
    [Region Exit.Block empty_scope [Hook 2]] Live.empty) (s::tail) (At 6).
Definition invariant s tail : pred := fun k F => k = header s tail /\ F = full.
Ltac reduce_op := match goal with
| |- obligation ?g ?D ?Q ?E ?A (decode ?g ?k) ?F =>
  let op := eval cbv in (decode g k) in
  change (checks Q (route g D E A op F) op F); cbv beta iota zeta delta [checks route]
end.
Ltac walk := repeat match goal with
| |- leg _ _ _ _ _ (S _) _ _ => first [solve [left; split; reflexivity]|right; reduce_op]
end.
Ltac read_x :=
  exists [],full,int_ty,full; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|].
Ltac leave_loop :=
  walk; literal int_ty; walk; literal int_ty; walk; write_int;
  walk; write_int; walk; read_x; let h := fresh in intros ? h _;
  match goal with | h : shape ?v = int_ty |- _ => destruct (int_form v h) as [? ->] end;
  walk; split; [apply Nat.le_0_l|eapply ByValue; reflexivity].
Lemma body : function_ok loops empty_call d 3.
Proof.
  intros P c gs [f sig grants dst] tail [-> [-> ->]] _ S G _.
  simpl in S,G. subst.
  eapply induction_at_cut with (cut:=invariant (Saved f d [] dst) tail).
  - intros j A [-> ->]. exists 48. reduce_op. walk. read_x.
    intros v T _. destruct (int_form v T) as [z ->]. destruct z.
    + walk. literal int_ty. walk. write_int. walk.
    + leave_loop.
    + leave_loop.
  - exists 16. walk.
    exists [],[Int false],int_ty,[Int false]. split; [reflexivity|]. split; [reflexivity|].
    split; [split; [reflexivity|constructor]|]. intros ? _ ->. walk.
    exists [],[Int false],full. split; [reflexivity|]. split; [reflexivity|].
    split; [split; [eexists; eexists; reflexivity|
      eapply Core1Typing.OwnInit_assign_owner with (old:=Int false); reflexivity]|]. walk.
Qed.
Theorem loop_certificate : certified loops output 0 [].
Proof.
  apply link with (D:=empty_call).
  - intros fn pc [E|[]]. inversion E; subst. exact body.
  - straight 24. parts. split; [exact no_inputs|]. parts.
    split; [exact no_inputs|]. split; [exact Logic.I|]. split; [constructor|].
    exists 3,(Saved (Frame main_layout empty_scope [Region Exit.Block empty_scope [Hook 1]]
        Live.empty) d [] Give),[].
    split; [now left|]. split; [repeat split|]. split; [exact no_inputs|].
    split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
    split; [reflexivity|]. split; [exact Logic.I|].
    intros k F R. destruct R as [t v S H|m t o n fs q c S B U V|t3 o3 n3 ns3 u3 v3 x3 q3 c3 S]; try discriminate.
    inversion S; subst. parts. split; auto.
Qed.

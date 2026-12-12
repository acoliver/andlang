From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing Core2Soundness Core2Examples.
From Core0 Require Core1 Core1Typing.
Import ListNotations Core1 Core2 Core2Typing Core2Examples.

(* A planned lend protects its physical target while owned operands
   evaluate. The nested call may itself be reserving a receiver. *)
Theorem argument_protected I C ps args L gs g :
  reserve I C true [] ps args = Some (L,gs) ->
  In (Some g) gs ->
  (forall a p via,
     authorize I (protect C L) Change a = Some (p,via) ->
     overlaps p (target g) = false) /\
  (forall p t P F G,
     atom_type I (protect C L) P F (Move p) t G ->
     overlaps (local I p) (target g) = false).
Proof.
  intros Plan Entry.
  destruct (reserve_footprints _ _ _ _ _ _ _ _ Plan _ Entry) as [_ Guard].
  assert (H : exists m, In (m,target g) (pending (protect C L))).
  { destruct Guard as [H|H]; eexists; apply in_or_app; left; exact H. }
  destruct H as [m H]. split.
  - intros a p via A. eapply authorized_pending_disjoint; [now left|exact A|exact H].
  - intros p t P F G A. eapply moving_pending_disjoint; [exact A|exact H].
Qed.

(* Compare argument lists at the premises of
   OwnParam_call_owned. Reuse the typed len and writer of Core2Examples.
   The outer result type is irrelevant to these premises. *)
Definition operands F ps args G :=
  exists L gs, reserve main_layout empty_scope true [] ps args = Some (L,gs) /\
    arguments_type defs main_layout (protect empty_scope L) [] F ps args G.
Definition borrowed := [(ByBorrow,pair_ty);(ByTake,int_ty)].
Definition mutate := TakeExpr (Call 2 [Lend name_xs]).
Definition snapshot := TakeExpr (Atom (CopyInt (Owner xs_first))).

Example shared_then_read :
  operands initial_facts borrowed [Lend name_xs;TakeExpr len_xs] initial_facts.
Proof.
  exists receiver_mask,[xs_grant Shared;None]. split; [reflexivity|].
  eapply OwnParam_lend; [reflexivity|].
  eapply OwnParam_take_expr; [reflexivity| |constructor].
  eapply OwnParam_call_owned with (d:=len) (L:=receiver_mask) (gs:=[xs_grant Shared]).
  - reflexivity.
  - reflexivity.
  - apply OwnExcl_reserve; [reflexivity|exact len_inputs].
  - eapply OwnParam_lend; [reflexivity|constructor].
  - exact len_inputs.
Qed.

Lemma writer_inputs : inputs_ok initial_facts empty_scope writer [xs_grant Exclusive].
Proof.
  split; [repeat constructor; cbn; auto|]. split; [constructor|].
  intros [|n] pm t m Nth Mode; [|destruct n; discriminate].
  inversion Nth; subst. inversion Mode; subst. eexists _,[0]; repeat split; try reflexivity.
  eexists; repeat split; reflexivity.
Qed.

Example copy_then_write :
  operands initial_facts [(ByTake,int_ty);(ByTake,int_ty)] [snapshot;mutate] initial_facts.
Proof.
  exists [],[None;None]. split; [reflexivity|].
  eapply OwnParam_take_expr; [reflexivity|eapply copy_owned; reflexivity|].
  eapply OwnParam_take_expr; [reflexivity| |constructor].
  eapply OwnParam_call_owned with (d:=writer) (L:=receiver_mask) (gs:=[xs_grant Exclusive]).
  - reflexivity.
  - reflexivity.
  - apply OwnExcl_reserve; [reflexivity|exact writer_inputs].
  - eapply OwnParam_lend; [reflexivity|constructor].
  - exact writer_inputs.
Qed.

Local Ltac expose_second :=
  intros G [L [gs [Plan Args]]]; inversion Plan; subst; clear Plan;
  inversion Args; subst; clear Args;
  match goal with H : arguments_type _ _ _ _ _ _ _ _ |- _ =>
    inversion H; subst; clear H end;
  match goal with H : owned_argument _ = Some _ |- _ =>
    cbn in H; inversion H; subst; clear H end.

Example shared_then_write_rejected : forall G,
  ~ operands initial_facts borrowed [Lend name_xs;mutate] G.
Proof.
  expose_second.
  match goal with H : expr_type2 _ _ _ _ _ (Call _ _) _ _ |- _ =>
    inversion H; subst; clear H end.
  match goal with H : nth_error defs 2 = Some _ |- _ =>
    cbn in H; inversion H; subst; clear H end.
  match goal with H : call_plan _ _ _ _ _ _ _ _ |- _ => inversion H; subst end.
  match goal with H : reserve _ _ _ _ _ _ = Some _ |- _ => discriminate H end.
Qed.

(* Hold the source facts and signature fixed, changing only the moved root. *)
Definition two_pairs := initial_facts ++ initial_facts.
Definition borrow_take := [(ByBorrow,pair_ty);(ByTake,pair_ty)].

Example disjoint_move :
  operands two_pairs borrow_take [Lend name_xs;TakeMove (1,[])]
    (initial_facts ++ [mark false pair_ty]).
Proof.
  exists receiver_mask,[xs_grant Shared;None]. split; [reflexivity|].
  eapply OwnParam_lend; [reflexivity|].
  eapply OwnParam_take_expr; [reflexivity| |constructor].
  apply OwnMove_atom. split; [reflexivity|].
  eapply Core1Typing.OwnMove_owner with (old:=mark true pair_ty);
    try reflexivity; cbn; auto.
Qed.

Example shared_then_move_rejected : forall G,
  ~ operands two_pairs borrow_take [Lend name_xs;TakeMove xs] G.
Proof.
  expose_second.
  match goal with H : expr_type2 _ _ _ _ _ (Atom _) _ _ |- _ =>
    inversion H; subst; clear H end.
  match goal with H : atom_type _ _ _ _ (Move _) _ _ |- _ =>
    destruct H as [Allowed _]; discriminate Allowed end.
Qed.

(* Observe the snapshot in the caller. The writer replaces xs with (10,11)
   before the outer function returns its first slot into xs.second. *)
Definition keep_first :=
  Def [(ByTake,int_ty);(ByTake,int_ty)] (Owned int_ty) [] Skip1
      (ReturnOwned (Atom (CopyInt (Owner (0,[]))))).
Definition copy_program :=
  Program [keep_first;len;writer]
    (Assign1 (Owner (0,[Snd])) (Call 0 [snapshot;mutate])).

Example copy_result a b :
  replay 40 (start copy_program [occupied (pair_val a b)]) =
  Done [occupied (pair_val 10 a)].
Proof. reflexivity. Qed.

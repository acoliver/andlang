From Stdlib Require Import List Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing Core2Soundness Core2Examples
  ArgumentLoan NestedTake.
From Core0 Require Core1 Core1Typing Core1Soundness.
Import ListNotations Core1 Core2 Core2Typing Core2Examples.

(* Membership rather than a particular position: intervening arguments
   may change facts, but they cannot change the enclosing protection. *)
Lemma owned_operand_typed T I C P F ps args G e :
  arguments_type T I C P F ps args G -> In (TakeExpr e) args ->
  exists U t V, expr_type2 T I C P U e t V.
Proof.
  intros Args. induction Args; simpl.
  - contradiction.
  - intros [Bad|Later]; [discriminate|auto].
  - intros [Eq|Later]; [|auto]. subst a.
    match goal with H : owned_argument _ = Some _ |- _ =>
      inversion H; subst end. eauto.
Qed.

(* Every directly nested call taking a mutable first parameter must
   resolve its operand to a place disjoint from every planned lend.
   Neither argument list is restricted to two operands. *)
Theorem nested_change_disjoint T I C P F ps args G L gs g f a rest d t more :
  reserve I C true [] ps args = Some (L,gs) -> In (Some g) gs ->
  arguments_type T I (protect C L) P F ps args G ->
  In (TakeExpr (Call f (Lend a::rest))) args ->
  nth_error T f = Some d -> parameters d = (ByMut,t)::more ->
  exists p via, Core1.authorize I (granted C) Change a = Some (p,via) /\
    overlaps p (target g) = false.
Proof.
  intros Plan Grant Args Member Lookup Params.
  destruct (owned_operand_typed _ _ _ _ _ _ _ _ _ Args Member) as [U [u [V CallTy]]].
  inversion CallTy; subst.
  match goal with N : nth_error T f = Some ?inner,
                  H : call_plan _ _ _ _ ?inner _ _ _ |- _ =>
    rewrite Lookup in N; inversion N; subst; inversion H; subst end.
  match goal with R : reserve _ _ _ _ (parameters _) _ = Some _ |- _ =>
    rewrite Params in R;
    destruct (reserve_receiver _ _ _ _ _ _ _ _ R) as [p [via [later [tail [A _]]]]]
  end.
  exists p,via. split.
  - exact (proj1 (authorize_parts _ _ _ _ _ _ A)).
  - exact (proj1 (argument_protected _ _ _ _ _ _ _ Plan Grant) _ _ _ A).
Qed.

(* The third argument owns a pair independently of either caller root.
   The outer call reads it only if the borrowed first field is nonzero. *)
Definition third_outer :=
  Def [(ByBorrow,pair_ty);(ByTake,int_ty);(ByTake,pair_ty)] (Owned int_ty) [] Skip1
    (ReturnIf (Atom (CopyInt (Via 0 [Fst])))
       (ReturnOwned (Atom (CopyInt (Owner (2,[Fst])))))
       (ReturnOwned (Atom (Lit (int_val 0))))).
Definition third_functions : table := [third_outer;writer].
Definition second_root : place := (1,[]).
Definition third_grants := [xs_grant Shared;None;None].
Definition third_writer p := TakeExpr (Call 1 [Lend (Owner p)]).
Definition store_third e c d :=
  Assign1 (Owner (0,[Snd]))
    (Call 0 [Lend name_xs;TakeExpr e;TakeLiteral (pair_val c d)]).
Definition third_example p c d :=
  Program third_functions (store_third (Call 1 [Lend (Owner p)]) c d).

Lemma third_outer_typed : function_type third_functions third_outer.
Proof.
  split; [exact Logic.I|]. intros P C gs Inputs.
  destruct (proj2 (proj2 Inputs) 0 ByBorrow pair_ty Shared eq_refl eq_refl)
    as [g [via [_ [_ [A Ready]]]]].
  exists (entry_facts third_outer). split; [constructor|].
  eapply OwnInit_tail_if with (G:=entry_facts third_outer).
  - eapply read_typed.
    + exact (authorized_via_field _ _ _ _ _ _ [Fst] A).
    + apply int_ready_get, ready_at_append.
      exact (Core1Soundness.ready_subplace _ _ _ [Fst] int_ty Ready eq_refl).
  - eapply OwnMove_return; [reflexivity|].
    eapply read_slot with (d:=third_outer) (gs:=gs); [exact Inputs|reflexivity|reflexivity].
  - eapply OwnMove_return; [reflexivity|]. apply OwnMove_atom. split; [reflexivity|constructor].
Qed.

Lemma third_functions_typed : table_type third_functions.
Proof.
  constructor; [exact third_outer_typed|]. constructor; [apply writer_typed|constructor].
Qed.

Lemma third_outer_inputs : inputs_ok two_pairs empty_scope third_outer third_grants.
Proof.
  split; [repeat constructor; cbn; lia|]. split; [constructor|].
  intros [|[|[|n]]] pm t m Nth Mode; try (destruct n; discriminate).
  - inversion Nth; subst. inversion Mode; subst. eexists _,[0]; repeat split; try reflexivity.
    eexists; repeat split; reflexivity.
  - inversion Nth; subst. discriminate.
  - inversion Nth; subst. discriminate.
Qed.

Lemma second_writer_inputs :
  inputs_ok two_pairs (protect empty_scope receiver_mask) writer
    [Some (lend_grant Exclusive second_root [])].
Proof.
  split; [repeat constructor; cbn; lia|]. split; [repeat constructor; cbn; lia|].
  intros [|n] pm t m Nth Mode; [|destruct n; discriminate].
  inversion Nth; subst. inversion Mode; subst. eexists _,[0]; repeat split; try reflexivity.
  eexists; repeat split; reflexivity.
Qed.

Lemma second_writer_typed :
  expr_type2 third_functions main_layout (protect empty_scope receiver_mask) [] two_pairs
    (Call 1 [Lend (Owner second_root)]) int_ty two_pairs.
Proof.
  eapply OwnParam_call_owned with (d:=writer) (L:=[(Shared,second_root)])
    (gs:=[Some (lend_grant Exclusive second_root [])]).
  - reflexivity.
  - reflexivity.
  - apply OwnExcl_reserve; [reflexivity|exact second_writer_inputs].
  - eapply OwnParam_lend; [reflexivity|constructor].
  - exact second_writer_inputs.
Qed.

Lemma store_third_typed e c d :
  expr_type2 third_functions main_layout (protect empty_scope receiver_mask) [] two_pairs
    e int_ty two_pairs ->
  stmt_type2 third_functions main_layout empty_scope [] two_pairs (store_third e c d) two_pairs.
Proof.
  intro Operand.
  eapply OwnInit_assign with (G:=two_pairs) (t:=int_ty).
  - eapply OwnParam_call_owned with (d:=third_outer) (L:=receiver_mask) (gs:=third_grants).
    + reflexivity.
    + reflexivity.
    + apply OwnExcl_reserve; [reflexivity|exact third_outer_inputs].
    + eapply OwnParam_lend; [reflexivity|].
      eapply OwnParam_take_expr; [reflexivity| |].
      * exact Operand.
      * eapply OwnParam_take_expr; [reflexivity| |constructor].
        apply OwnMove_atom. split; [reflexivity|constructor].
    + exact third_outer_inputs.
  - split; [eexists _,[]; reflexivity|].
    eapply Core1Typing.OwnInit_assign_owner with (old:=Int true) (via:=[]); reflexivity.
Qed.

Theorem third_disjoint_typed c d : program_type (third_example second_root c d) two_pairs.
Proof.
  split; [exact third_functions_typed|]. exists two_pairs.
  apply store_third_typed, second_writer_typed.
Qed.

Theorem third_disjoint_result a b c d u v :
  replay 48 (start (third_example second_root c d)
    [occupied (pair_val a b);occupied (pair_val u v)]) =
  Done [occupied (pair_val a (if Z.eqb a 0 then 0%Z else c));
       occupied (pair_val 10 11)].
Proof. destruct a; reflexivity. Qed.

(* The outer reservation itself succeeds for either writer target. Reject
   the overlapping case at argument typing, not by assuming a bad suffix. *)
Lemma third_plan p c d :
  call_plan main_layout empty_scope [] two_pairs third_outer
    [Lend name_xs;third_writer p;TakeLiteral (pair_val c d)] receiver_mask third_grants.
Proof. apply OwnExcl_reserve; [reflexivity|exact third_outer_inputs]. Qed.

Theorem third_same_root_rejected F c d : ~ program_type (third_example xs c d) F.
Proof.
  intros [_ [G S]].
  change (stmt_type2 third_functions main_layout empty_scope [] F
    (Assign1 (Owner (0,[Snd]))
      (Call 0 [Lend name_xs;third_writer xs;TakeLiteral (pair_val c d)])) G) in S.
  inversion S; subst; clear S.
  match goal with E : expr_type2 _ _ _ _ _ (Call _ _) _ _ |- _ =>
    inversion E; subst; clear E end.
  match goal with N : nth_error third_functions 0 = Some _ |- _ =>
    cbn in N; inversion N; subst; clear N end.
  match goal with H : call_plan _ _ _ _ _ _ _ _ |- _ => inversion H; subst end.
  match goal with R : reserve _ _ _ _ _ _ = Some _ ,
                  A : arguments_type _ _ _ _ _ _ _ _ |- _ =>
    inversion R; subst;
    destruct (nested_change_disjoint third_functions main_layout empty_scope [] F
      (parameters third_outer) [Lend name_xs;third_writer xs;TakeLiteral (pair_val c d)]
      _ receiver_mask third_grants (lend_grant Shared xs []) 1 name_xs [] writer pair_ty []
      eq_refl (or_introl eq_refl) A (or_intror (or_introl eq_refl)) eq_refl eq_refl)
      as [p [via [Auth Disjoint]]]
  end.
  inversion Auth; subst. discriminate Disjoint.
Qed.

(* Same-root repair: first save the nested result into a separate field.
   The read of this temporary is now the second operand, not the writer. *)
Definition saved : place := (1,[Fst]).
Definition sequenced c d := Program third_functions
  (Seq1 (Assign1 (Owner saved) (Call 1 [Lend name_xs]))
        (store_third (read_int (Owner saved)) c d)).

Theorem sequenced_typed c d : program_type (sequenced c d) two_pairs.
Proof.
  split; [exact third_functions_typed|]. exists two_pairs.
  eapply OwnInit_seq with (G:=two_pairs).
  - assert (Inputs : inputs_ok two_pairs empty_scope writer [xs_grant Exclusive]).
    { split; [repeat constructor; cbn; lia|]. split; [constructor|].
      intros [|n] pm t m Nth Mode; [|destruct n; discriminate].
      inversion Nth; subst. inversion Mode; subst. eexists _,[0]; repeat split; try reflexivity.
      eexists; repeat split; reflexivity. }
    eapply OwnInit_assign with (G:=two_pairs) (t:=int_ty).
    + eapply OwnParam_call_owned with (d:=writer) (L:=receiver_mask) (gs:=[xs_grant Exclusive]).
      * reflexivity.
      * reflexivity.
      * apply OwnExcl_reserve; [reflexivity|exact Inputs].
      * eapply OwnParam_lend; [reflexivity|constructor].
      * exact Inputs.
    + split; [eexists _,[]; reflexivity|].
      eapply Core1Typing.OwnInit_assign_owner with (old:=Int true) (via:=[]); reflexivity.
  - apply store_third_typed. eapply read_typed; reflexivity.
Qed.

Theorem sequenced_result a b c d u v :
  replay 48 (start (sequenced c d)
    [occupied (pair_val a b);occupied (pair_val u v)]) =
  Done [occupied (pair_val 10 c);occupied (pair_val 0 v)].
Proof. reflexivity. Qed.

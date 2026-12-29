From Stdlib Require Import List ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing Core2Soundness Core2Examples ArgumentLoan.
From Core0 Require Core1 Core1Typing.
Import ListNotations Core1 Core2 Core2Typing Core2Examples.

(* Pair each actual lend with its own formal, even when a place occurs
   more than once. A successful plan contains its authorized grant. *)
Lemma planned_lend I C ps args first seen L gs pm t a m :
  reserve I C first seen ps args = Some (L,gs) ->
  In ((pm,t),Lend a) (combine ps args) -> loan_mode pm = Some m ->
  exists p via, authorize I C (borrow_intent m) a = Some (p,via) /\
    In (Some (lend_grant m p via)) gs.
Proof.
  revert first seen args L gs.
  induction ps as [|[mode ty] ps IH]; intros first seen [|arg args] L gs Plan At Mode;
    cbn [combine] in At; try contradiction.
  cbn [reserve] in Plan.
  destruct (loan_mode mode) as [k|] eqn:K; destruct arg as [src|loc|val|expr]; try discriminate.
  { destruct (authorize I C (borrow_intent k) src) as [[q path]|] eqn:Auth; try discriminate.
    destruct (clear_of (borrow_intent k) q seen); try discriminate.
    destruct (reserve I C false ((k,q)::seen) ps args) as [[locks rest]|] eqn:Tail; try discriminate.
    injection Plan as <- <-. destruct At as [Here|Later].
    + inversion Here; subst. rewrite Mode in K. inversion K; subst.
      exists q,path. split; [exact Auth|now left].
    + destruct (IH _ _ _ _ _ Tail Later Mode) as [p [via [A Entry]]].
      exists p,via. split; [exact A|now right]. }
  all: destruct (reserve I C false seen ps args) as [[locks rest]|] eqn:Tail; try discriminate;
    injection Plan as <- <-; destruct At as [Bad|Later]; [discriminate|];
    destruct (IH _ _ _ _ _ Tail Later Mode) as [p [via [A Entry]]];
    exists p,via; split; [exact A|now right].
Qed.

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

(* Every directly nested call must reserve in the same protected scope,
   even though earlier operands may have changed the facts. *)
Lemma operand_reservation T I C P F ps args G f inner d :
  arguments_type T I C P F ps args G ->
  In (TakeExpr (Call f inner)) args -> nth_error T f = Some d ->
  exists L gs, reserve I C true [] (parameters d) inner = Some (L,gs).
Proof.
  intros Args At Lookup.
  destruct (owned_operand_typed _ _ _ _ _ _ _ _ _ Args At) as [U [u [V Typed]]].
  inversion Typed; subst.
  match goal with N : nth_error T f = Some ?def,
                  Plan : call_plan _ _ _ _ ?def _ _ _ |- _ =>
    rewrite Lookup in N; inversion N; subst; inversion Plan; subst; eauto end.
Qed.

Theorem nested_mut_disjoint T I C P F ps args G L gs g f inner d t a :
  reserve I C true [] ps args = Some (L,gs) -> In (Some g) gs ->
  arguments_type T I (protect C L) P F ps args G ->
  In (TakeExpr (Call f inner)) args -> nth_error T f = Some d ->
  In ((ByMut,t),Lend a) (combine (parameters d) inner) ->
  exists p via, authorize I (protect C L) Change a = Some (p,via) /\
    overlaps p (target g) = false.
Proof.
  intros Plan Entry Args At Lookup Mut.
  destruct (operand_reservation _ _ _ _ _ _ _ _ _ _ _ Args At Lookup) as [locks [grants Nested]].
  destruct (planned_lend _ _ _ _ _ _ _ _ _ _ _ Exclusive Nested Mut eq_refl)
    as [p [via [Auth _]]].
  exists p,via. split; [exact Auth|].
  exact (proj1 (argument_protected _ _ _ _ _ _ _ Plan Entry) a p via Auth).
Qed.

(* Any intervening and trailing operands, any incoming and outgoing
   facts. The outer call has to keep its first shared lend. *)
Example shared_writer_any_arity F G ps args :
  In mutate args ->
  ~ operands F ((ByBorrow,pair_ty)::ps) (Lend name_xs::args) G.
Proof.
  intros Writer [L [gs [Plan Args]]].
  destruct (planned_lend _ _ _ _ _ _ _ _ ByBorrow pair_ty name_xs Shared
              Plan (or_introl eq_refl) eq_refl) as [q [path [Read Entry]]].
  inversion Read; subst.
  destruct (nested_mut_disjoint _ _ _ _ _ _ _ _ _ _ _ 2 [Lend name_xs] writer pair_ty name_xs
              Plan Entry Args (or_intror Writer) eq_refl (or_introl eq_refl))
    as [p [via [Write Apart]]].
  pose proof (proj1 (authorize_parts _ _ _ _ _ _ Write)) as Raw.
  inversion Raw; subst. discriminate Apart.
Qed.

(* Keep a third, non-call operand in both cases. Only the nested
   callee changes, from a writer to a reader of the same pair. *)
Definition three_slots := borrowed ++ [(ByTake,pair_ty)].
Definition extra := TakeLiteral (pair_val 3 4).

Example three_slot_writer G :
  ~ operands initial_facts three_slots [Lend name_xs;mutate;extra] G.
Proof. apply shared_writer_any_arity. now left. Qed.

Example three_slot_reader :
  operands initial_facts three_slots [Lend name_xs;TakeExpr len_xs;extra] initial_facts.
Proof.
  exists receiver_mask,[xs_grant Shared;None;None]. split; [reflexivity|].
  eapply OwnParam_lend; [reflexivity|].
  eapply OwnParam_take_expr; [reflexivity| |].
  - eapply OwnParam_call_owned with (d:=len) (L:=receiver_mask) (gs:=[xs_grant Shared]).
    + reflexivity.
    + reflexivity.
    + apply OwnExcl_reserve; [reflexivity|exact len_inputs].
    + eapply OwnParam_lend; [reflexivity|constructor].
    + exact len_inputs.
  - eapply OwnParam_take_expr; [reflexivity| |constructor].
    apply OwnMove_atom. split; [reflexivity|constructor].
Qed.

(* The mutable lend is between two owned arguments, not a receiver.
   Only its root changes between the two cases. *)
Definition middle_args p := [TakeLiteral (int_val 1); Lend (Owner p); TakeLiteral (int_val 2)].
Definition middle_slots := [(ByBorrow,pair_ty); (ByTake,shape unit_val); (ByTake,pair_ty)].
Definition middle_call p := [Lend name_xs; TakeExpr (Call 3 (middle_args p)); extra].

Example middle_conflict F G : ~ operands F middle_slots (middle_call xs) G.
Proof.
  intros [L [gs [Plan Args]]]. inversion Plan; subst.
  destruct (nested_mut_disjoint defs main_layout empty_scope [] F middle_slots (middle_call xs)
    G receiver_mask [xs_grant Shared;None;None] (lend_grant Shared xs [])
    3 (middle_args xs) late_mut pair_ty name_xs eq_refl (or_introl eq_refl)
    Args (or_intror (or_introl eq_refl)) eq_refl (or_intror (or_introl eq_refl)))
    as [p [via [Auth Apart]]].
  pose proof (proj1 (authorize_parts _ _ _ _ _ _ Auth)) as Raw.
  inversion Raw; subst. discriminate Apart.
Qed.

Example middle_disjoint : operands two_pairs middle_slots (middle_call (1,[])) two_pairs.
Proof.
  assert (Inputs : inputs_ok two_pairs (protect empty_scope receiver_mask) late_mut
    [None;Some (lend_grant Exclusive (1,[]) []);None]).
  { split; [repeat constructor; cbn; lia|]. split; [repeat constructor; cbn; lia|].
    intros [|[|[|n]]] pm t m Nth Mode; try (destruct n; discriminate);
      inversion Nth; subst; try discriminate.
    inversion Mode; subst. eexists _,[0]; repeat split; try reflexivity.
    eexists; repeat split; reflexivity. }
  exists receiver_mask,[xs_grant Shared;None;None]. split; [reflexivity|].
  eapply OwnParam_lend; [reflexivity|].
  eapply OwnParam_take_expr; [reflexivity| |].
  - eapply OwnParam_call_owned with (d:=late_mut) (L:=[(Exclusive,(1,[]))])
      (gs:=[None;Some (lend_grant Exclusive (1,[]) []);None]).
    + reflexivity.
    + reflexivity.
    + apply OwnExcl_reserve; [reflexivity|exact Inputs].
    + eapply OwnParam_take_expr; [reflexivity|apply OwnMove_atom; split; [reflexivity|constructor]|].
      eapply OwnParam_lend; [reflexivity|].
      eapply OwnParam_take_expr; [reflexivity| |constructor].
      apply OwnMove_atom. split; [reflexivity|constructor].
    + exact Inputs.
  - eapply OwnParam_take_expr; [reflexivity| |constructor].
    apply OwnMove_atom. split; [reflexivity|constructor].
Qed.

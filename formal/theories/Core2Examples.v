From Stdlib Require Import List Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing Core2Soundness.
From Core0 Require Core1 Core1Typing Core1Soundness.
Import ListNotations.
Import Core1 Core1Typing Core1Soundness Core2 Core2Typing Core2Soundness.

Definition xs : place := (0,[]).
Definition xs_first : place := (0,[Fst]).
Definition pair_ty : ty := Record int_ty int_ty.
Definition pair_val l r : value := Record (int_val l) (int_val r).
Definition initial_facts : facts := [Record (Int true) (Int true)].
Definition initial_store : store := [occupied (pair_val 7 9)].
Definition xs_grant m := Some (lend_grant m xs []).
Definition receiver_mask : loans := [(Shared,xs)].
Definition strict_mask : loans := [(Exclusive,xs)].
Definition name_xs := Owner xs.

(* Push and set both model updating the second field with an owned integer. *)
Definition push := Def [(ByMut,pair_ty); (ByTake,int_ty)] (Owned (shape unit_val)) []
  (Assign1 (Via 0 [Snd]) (Atom (CopyInt (Owner (1,[]))))) (ReturnOwned (Atom (Lit unit_val))).
Definition len := Def [(ByBorrow,pair_ty)] (Owned int_ty) [] Skip1
  (ReturnOwned (Atom (CopyInt (Via 0 [Fst])))).
Definition writer := Def [(ByMut,pair_ty)] (Owned int_ty) []
  (Assign1 (Via 0 []) (Atom (Lit (pair_val 10 11)))) (ReturnOwned (Atom (Lit (int_val 0)))).
Definition late_mut := Def [(ByTake,int_ty); (ByMut,pair_ty); (ByTake,int_ty)]
  (Owned (shape unit_val)) [] Skip1 (ReturnOwned (Atom (Lit unit_val))).
Definition push_lend mode := Def [(ByMut,pair_ty); (mode,int_ty)] (Owned (shape unit_val))
  [] Skip1 (ReturnOwned (Atom (Lit unit_val))).
Definition defs : table := [push;len;writer;late_mut;push_lend ByBorrow;push_lend ByMut].

Lemma copy_owned : forall I C P F a p via,
    authorize I C Read a = Some (p,via) -> get (P++F) p = Some (Int true) ->
    expr_type2 defs I C P F (Atom (CopyInt a)) int_ty F.
Proof.
  intros I C P F a p via A Get. apply OwnMove_atom. split.
  - unfold atom_allowed, copy_allowed. now rewrite A.
  - eapply Core1Typing.OwnCopy_read; [exact (proj1 (authorize_parts _ _ _ _ _ _ A))|exact Get].
Qed.

Lemma int_ready_get : forall F p,
    Core1Typing.ready_at F p int_ty -> get F p = Some (Int true).
Proof.
  intros F p [a [Get [R S]]]. destruct a; cbn in S; try discriminate.
  simpl in R. now subst.
Qed.

Lemma push_typed : function_type defs push.
Proof.
  split; [exact Logic.I|]. intros P C gs [Bound [Mask Inp]].
  destruct (Inp 0 ByMut pair_ty Exclusive eq_refl eq_refl) as [g [via [_ [_ [A R]]]]].
  pose proof (authorized_via_field _ _ _ _ _ _ [Snd] A) as Field.
  pose proof (ready_at_append P (entry_facts push) _ _ (ready_subplace _ _ _ [Snd] int_ty R eq_refl)) as Live.
  exists (entry_facts push). split.
  - eapply OwnInit_assign with (G := entry_facts push) (t := int_ty).
    + set (I := callee_layout (length P) push). set (D := callee_scope C gs).
      eapply copy_owned with (p := local I (1,[])) (via := []).
      * assert (Fresh : length P <= fst (local I (1,[]))) by (unfold local, I; cbn; lia).
        assert (Raw : Core1.authorize I (granted D) Read (Owner (1,[])) = Some (local I (1,[]),[])).
        { change ((if permit (granted D) Read (local I (1,[])) [] then Some (local I (1,[]),@nil nat)
                   else None) = Some (local I (1,[]),[])).
          now rewrite (fresh_permitted (granted D) (length P) Read _ [] Bound Fresh). }
        unfold authorize. rewrite Raw. change (pending D) with (pending C).
        now rewrite (fresh_pending _ (length P) Read _ Mask Fresh).
      * change (get (P ++ entry_facts push) (local I (1,[])) = Some (Int true)).
        rewrite get_local_base; reflexivity.
    + split; [now eauto|]. eapply Core1Typing.OwnRef_assign_mut;
        [exact (proj1 (authorize_parts _ _ _ _ _ _ Field))|exact Live].
  - eapply OwnMove_return; [reflexivity|]. apply OwnMove_atom. split; [reflexivity|constructor].
Qed.

Lemma len_typed : function_type defs len.
Proof.
  split; [exact Logic.I|]. intros P C gs [_ [_ Inp]].
  destruct (Inp 0 ByBorrow pair_ty Shared eq_refl eq_refl) as [g [via [_ [_ [A R]]]]].
  exists (entry_facts len). split; [constructor|].
  eapply OwnMove_return; [reflexivity|]. eapply copy_owned.
  - exact (authorized_via_field _ _ _ _ _ _ [Fst] A).
  - apply int_ready_get, ready_at_append. exact (ready_subplace _ _ _ [Fst] int_ty R eq_refl).
Qed.

Lemma writer_typed {T : table} : function_type T writer.
Proof.
  split; [exact Logic.I|]. intros P C gs [_ [_ Inp]].
  destruct (Inp 0 ByMut pair_ty Exclusive eq_refl eq_refl) as [g [via [_ [_ [A R]]]]].
  exists (entry_facts writer). split.
  - eapply OwnInit_assign with (G := entry_facts writer) (t := pair_ty).
    + apply OwnMove_atom. split; [reflexivity|constructor].
    + split; [now eauto|]. eapply Core1Typing.OwnRef_assign_mut;
        [exact (proj1 (authorize_parts _ _ _ _ _ _ A))|now apply ready_at_append].
  - eapply OwnMove_return; [reflexivity|]. apply OwnMove_atom. split; [reflexivity|constructor].
Qed.

Lemma defs_typed : table_type defs.
Proof.
  unfold table_type, defs. repeat constructor; try apply push_typed; try apply len_typed; try apply writer_typed.
  all: try exact Logic.I.
  all: intros; eexists; split; [constructor|eapply OwnMove_return; [reflexivity|];
    apply OwnMove_atom; split; [reflexivity|constructor]].
Qed.

Lemma push_inputs : inputs_ok initial_facts empty_scope push [xs_grant Exclusive;None].
Proof.
  split; [repeat constructor; cbn; lia|]. split; [constructor|].
  intros [|[|n]] pm t m Nth Mode; try (destruct n; discriminate).
  - inversion Nth; subst. inversion Mode; subst. eexists _,[0]; repeat split; try reflexivity.
    eexists; repeat split; reflexivity.
  - inversion Nth; subst. discriminate.
Qed.

Lemma len_inputs : inputs_ok initial_facts (protect empty_scope receiver_mask) len [xs_grant Shared].
Proof.
  split; [repeat constructor; cbn; lia|]. split; [constructor; [cbn; lia|constructor]|].
  intros [|n] pm t m Nth Mode; [|destruct n; discriminate].
  inversion Nth; subst. inversion Mode; subst. eexists _,[0]; repeat split; try reflexivity.
  eexists; repeat split; reflexivity.
Qed.

Definition len_xs := Call 1 [Lend name_xs].
Definition push_arg a := Call 0 [Lend name_xs; a].

Lemma push_owned_typed : forall e,
    expr_type2 defs main_layout (protect empty_scope receiver_mask) [] initial_facts e int_ty initial_facts ->
    program_type (Program defs (Eval1 (push_arg (TakeExpr e)))) initial_facts.
Proof.
  intros e E. split; [exact defs_typed|]. exists initial_facts.
  eapply OwnMove_eval, OwnParam_call_owned with (d := push) (L := receiver_mask) (gs := [xs_grant Exclusive;None]).
  - reflexivity.
  - reflexivity.
  - apply OwnExcl_reserve; [reflexivity|exact push_inputs].
  - eapply OwnParam_lend; [reflexivity|]. eapply OwnParam_take_expr;
      [reflexivity|exact E|constructor].
  - exact push_inputs.
Qed.

Example push_len_typable :
    program_type (Program defs (Eval1 (push_arg (TakeExpr len_xs)))) initial_facts.
Proof.
  apply push_owned_typed.
  eapply OwnParam_call_owned with (d := len) (L := receiver_mask) (gs := [xs_grant Shared]).
  - reflexivity.
  - reflexivity.
  - apply OwnExcl_reserve; [reflexivity|exact len_inputs].
  - eapply OwnParam_lend; [reflexivity|constructor].
  - exact len_inputs.
Qed.

Definition set_copy := push_arg (TakeExpr (Atom (CopyInt (Owner xs_first)))).
Example set_copy_typable : program_type (Program defs (Eval1 set_copy)) initial_facts.
Proof. apply push_owned_typed. eapply copy_owned; reflexivity. Qed.

Fixpoint replay fuel cfg :=
  match fuel with
  | O => More cfg
  | S n => match advance cfg with More next => replay n next | o => o end
  end.

Example push_len_executes :
    replay 40 (start (Program defs (Eval1 (push_arg (TakeExpr len_xs)))) initial_store) =
    Done [occupied (pair_val 7 7)].
Proof. reflexivity. Qed.

Example set_copy_executes : replay 40 (start (Program defs (Eval1 set_copy)) initial_store) =
    Done [occupied (pair_val 7 7)].
Proof. reflexivity. Qed.

(* Invert just the source call rules; the failing premise is different in
   each case. The function table used here is itself well typed. *)
Local Ltac invert_eval_call :=
  match goal with E : stmt_type2 _ _ _ _ _ (Eval1 _) _ |- _ => inversion E; subst; clear E end;
  match goal with E : expr_type2 _ _ _ _ _ (Call _ _) _ _ |- _ => inversion E; subst; clear E end;
  match goal with E : nth_error defs _ = Some _ |- _ => vm_compute in E; inversion E; subst; clear E end.

Local Ltac invert_reservation :=
  match goal with E : call_plan _ _ _ _ _ _ _ _ |- _ => inversion E; subst; clear E end;
  match goal with E : reserve _ _ _ _ _ _ = Some _ |- _ =>
    vm_compute in E; first [discriminate E | (inversion E; subst; clear E)]
  end.

Local Ltac invert_argument :=
  match goal with E : arguments_type _ _ _ _ _ _ (_::_) _ |- _ =>
    inversion E; subst; clear E
  end;
  repeat match goal with E : owned_argument _ = Some _ |- _ =>
    cbn in E; inversion E; subst; clear E
  end.

Definition push_lends f := Eval1 (Call f [Lend name_xs; Lend (Owner xs_first)]).
Example later_shared_lend_rejected : forall G,
    ~ stmt_type2 defs main_layout empty_scope [] initial_facts (push_lends 4) G.
Proof. intros G T. unfold push_lends in T. invert_eval_call. invert_reservation. Qed.

Example later_exclusive_lend_rejected : forall G,
    ~ stmt_type2 defs main_layout empty_scope [] initial_facts (push_lends 5) G.
Proof. intros G T. unfold push_lends in T. invert_eval_call. invert_reservation. Qed.

Example receiver_field_move_rejected : forall G,
    ~ stmt_type2 defs main_layout empty_scope [] initial_facts
                 (Eval1 (push_arg (TakeMove xs_first))) G.
Proof.
  intros G T. unfold push_arg in T. invert_eval_call. invert_reservation. invert_argument. invert_argument.
  match goal with E : expr_type2 _ _ _ _ _ (Atom (Move _)) _ _ |- _ =>
    inversion E; subst; clear E
  end.
  match goal with E : atom_type _ _ _ _ (Move _) _ _ |- _ =>
    destruct E as [Clear _]; discriminate Clear
  end.
Qed.

Definition late_mut_with_len := Eval1 (Call 3 [TakeLiteral (int_val 1); Lend name_xs; TakeExpr len_xs]).
Example nonreceiver_mut_rejects_copyout : forall G,
    ~ stmt_type2 defs main_layout empty_scope [] initial_facts late_mut_with_len G.
Proof.
  intros G T. unfold late_mut_with_len, len_xs in T. invert_eval_call. invert_reservation.
  do 3 invert_argument.
  match goal with E : expr_type2 _ _ _ _ _ (Call 1 _) _ _ |- _ => inversion E; subst; clear E end.
  match goal with E : nth_error defs 1 = Some _ |- _ => vm_compute in E; inversion E; subst; clear E end.
  invert_reservation.
Qed.

Example nested_receiver_writer_rejected : forall G,
    ~ stmt_type2 defs main_layout empty_scope [] initial_facts
        (Eval1 (push_arg (TakeExpr (Call 2 [Lend name_xs])))) G.
Proof.
  intros G T. unfold push_arg in T. invert_eval_call. invert_reservation. do 2 invert_argument.
  match goal with E : expr_type2 _ _ _ _ _ (Call 2 _) _ _ |- _ => inversion E; subst; clear E end.
  match goal with E : nth_error defs 2 = Some _ |- _ => vm_compute in E; inversion E; subst; clear E end.
  invert_reservation.
Qed.

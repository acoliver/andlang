From Stdlib Require Import List Bool Arith.
From Core0 Require Import Syntax Origins Witness.
Import ListNotations.

(* E below A means that A may prohibit more writes. Names line up,
   including shadowed entries. This preserves both availability for
   Use and protection for Write. The order is a preorder. *)
Definition covers (o a : origin) :=
  forall p, excludes p a = true -> excludes p o = true.
Inductive below : env -> env -> Prop :=
| Empty : below [] []
| Slot : forall n o a E A, covers o a -> below E A ->
    below ((n,o)::E) ((n,a)::A).

Lemma reflexive : forall E, below E E.
Proof. induction E as [|[n o] E IH]; constructor; auto. unfold covers. auto. Qed.
Lemma transitive : forall E A B, below E A -> below A B -> below E B.
Proof.
  intros E A B H. revert B. induction H; intros B J; inversion J; subst.
  - constructor.
  - constructor; [unfold covers in *; eauto|auto].
Qed.
Lemma forget_below : forall n E A, below E A -> below (forget n E) (forget n A).
Proof.
  intros n E A H. induction H; [constructor|].
  unfold forget in *. simpl. destruct (negb (n =? n0)); auto using Slot.
Qed.
Lemma insert_below : forall n o a E A, covers o a -> below E A ->
    below (insert n o E) (insert n a A).
Proof.
  intros n o a E A C H. induction H; simpl; [auto using Slot, Empty|].
  destruct (n <? n0); auto using Slot.
Qed.
Lemma bind_below : forall n o a E A, covers o a -> below E A ->
    below (bind n o E) (bind n a A).
Proof. intros. apply insert_below; auto using forget_below. Qed.
Lemma lookup_below : forall n E A, below E A -> forall a,
    lookup n A = Some a -> exists o, lookup n E = Some o /\ covers o a.
Proof.
  intros n E A H. induction H; intros x K; simpl in *; [discriminate|].
  destruct (n =? n0); [inversion K; subst; eauto|eauto].
Qed.
Lemma write_below : forall p E A, below E A ->
  forallb (fun b => excludes p (snd b)) A = true ->
  forallb (fun b => excludes p (snd b)) E = true.
Proof.
  intros p E A H. induction H; simpl; [auto|].
  rewrite !andb_true_iff. unfold covers in *. intuition eauto.
Qed.

(* Successful transfer on the conservative state simulates every
   represented state. Failure on the conservative state says less. *)
Theorem monotone : forall E A, below E A -> forall op B,
  transfer A op = Some B ->
  exists F, transfer E op = Some F /\ below F B.
Proof.
  intros E A H [n o|n k|n|n|p| |] B T; simpl in *.
  - inversion T; subst. eexists. split; [reflexivity|].
    apply bind_below; [unfold covers; auto|assumption].
  - destruct (lookup k A) eqn:K; inversion T; subst.
    destruct (lookup_below _ _ _ H _ K) as [x [J P]].
    rewrite J. simpl. eauto using bind_below.
  - inversion T; subst. eauto using forget_below.
  - destruct (lookup n A) eqn:K; inversion T; subst.
    destruct (lookup_below _ _ _ H _ K) as [x [J _]]. rewrite J. eauto.
  - destruct (forallb _ A) eqn:K; inversion T; subst.
    rewrite (write_below _ _ _ H K). eauto.
  - inversion T; subst. eauto.
  - discriminate.
Qed.

(* A compressed invariant can cover the successor with a larger state.
   Check the fixed exit obligation on every represented state. This also
   works for non-monotone postconditions about exact returned origins. *)
Definition represented (I : invariant) : invariant :=
  fun p E => exists A, I p A /\ below E A.
Theorem compressed : forall g entry post I,
  represented I entry [] ->
  (forall p A, I p A ->
    exists es, g p = Some es /\
      (es = [] -> forall E, below E A -> post E) /\
      forall a q, In (a,q) es ->
        exists B, transfer A a = Some B /\ represented I q B) ->
  certificate g entry post (represented I).
Proof.
  intros g entry post I start edges. split; [assumption|].
  intros p E [A [ok sub]]. destruct (edges p A ok) as [es [G [exit all]]].
  exists es. split; [exact G|]. split; [eauto|].
  intros a q member. destruct (all a q member) as [B [T [U [J K]]]].
  destruct (monotone _ _ sub _ _ T) as [F [step L]].
  exists F. split; [exact step|]. exists U. eauto using transitive.
Qed.

Module Cases.
Definition x : place := (0,[]).
Definition y : place := (1,[]).
Definition slot o : env := [(0,o)].
Example scalar_into_loan : below (slot Scalar) (slot (Loan x)).
Proof. constructor; [unfold covers; reflexivity|constructor]. Qed.
Example reverse_fails :
  transfer (slot Scalar) (Write x) = Some (slot Scalar) /\
  transfer (slot (Loan x)) (Write x) = None.
Proof. split; reflexivity. Qed.

(* A single origin cannot protect two unrelated roots. *)
Lemma protects_root : forall n a, covers (Loan (n,[])) a ->
  exists fs, a = Loan (n,fs).
Proof.
  intros n a H. specialize (H (n,[])).
  unfold excludes, overlaps in H. simpl in H. rewrite Nat.eqb_refl in H.
  destruct a as [|[k fs]].
  { specialize (H eq_refl). discriminate. }
  simpl in H. destruct (n =? k) eqn:E.
  - apply Nat.eqb_eq in E. subst. eauto.
  - specialize (H eq_refl). discriminate.
Qed.
Theorem no_common_state : forall A,
  below (slot (Loan x)) A -> below (slot (Loan y)) A -> False.
Proof.
  intros A X Y. inversion X; subst. inversion Y; subst.
  match goal with
  | H : covers (Loan x) ?a, J : covers (Loan y) ?a |- _ =>
      destruct (protects_root 0 a H) as [? P];
      destruct (protects_root 1 a J) as [? Q]; congruence
  end.
Qed.
Example dropping_is_unsafe :
  transfer [] (Write x) = Some [] /\ transfer (slot (Loan x)) (Write x) = None.
Proof. split; reflexivity. Qed.
Example inventing_is_unsafe :
  transfer (slot Scalar) (Use 0) = Some (slot Scalar) /\ transfer [] (Use 0) = None.
Proof. split; reflexivity. Qed.
End Cases.

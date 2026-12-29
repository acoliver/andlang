From Stdlib Require Import List Bool Arith Lia Sorting.Permutation Sorting.Sorted.
From Core0 Require Import Origins Validator Generate.
Import ListNotations.

Definition unique (E : env) := NoDup (map fst E).
Lemma lookup_of_member : forall E n o, unique E -> In (n,o) E -> lookup n E = Some o.
Proof.
  induction E as [|[k a] E IH]; intros n o D H; [contradiction|].
  inversion D as [|? ? fresh tail]; subst. simpl.
  destruct H as [eq|member].
  - inversion eq; subst. now rewrite Nat.eqb_refl.
  - destruct (n =? k) eqn:N; [|now apply IH].
    apply Nat.eqb_eq in N. subst. exfalso. apply fresh. apply in_map_iff.
    exists (k,o). auto.
Qed.
Lemma lookup_perm : forall E F, unique E -> Permutation E F ->
  forall n, lookup n E = lookup n F.
Proof.
  intros E F D P n. assert (J : unique F).
  { eapply Permutation_NoDup; [apply Permutation_map; exact P|exact D]. }
  destruct (lookup n E) eqn:A.
  - symmetry. apply lookup_of_member; [exact J|].
    eapply Permutation_in; [exact P|now apply Origins.lookup_member].
  - destruct (lookup n F) eqn:B; [|reflexivity].
    assert (K : In (n,o) E).
    { eapply Permutation_in; [apply Permutation_sym; exact P|now apply Origins.lookup_member]. }
    rewrite (lookup_of_member E n o D K) in A; discriminate.
Qed.
Lemma forget_perm : forall n E F, Permutation E F ->
  Permutation (forget n E) (forget n F).
Proof.
  intros n E F P. unfold forget. induction P; simpl.
  - constructor.
  - destruct (negb _); auto using perm_skip.
  - destruct (negb (n =? fst y)), (negb (n =? fst x)); auto using perm_swap.
  - eapply perm_trans; eassumption.
Qed.
Lemma bind_perm : forall n o E F, Permutation E F ->
  Permutation (bind n o E) (bind n o F).
Proof.
  intros. unfold bind. eapply perm_trans; [apply inserted|].
  eapply perm_trans; [apply perm_skip, forget_perm; eassumption|].
  apply Permutation_sym, inserted.
Qed.
Lemma all_perm : forall (f : nat * origin -> bool) E F,
  Permutation E F -> forallb f E = forallb f F.
Proof.
  intros f E F P. induction P; simpl; try congruence.
  destruct (f x), (f y); reflexivity.
Qed.
Definition same (x y : option env) :=
  match x,y with
  | Some E,Some F => Permutation E F
  | None,None => True
  | _,_ => False
  end.
Theorem transfer_perm : forall E F, unique E -> Permutation E F ->
  forall a, same (transfer E a) (transfer F a).
Proof.
  intros E F D P [n o|n k|n|n|p| |]; simpl.
  - now apply bind_perm.
  - rewrite (lookup_perm E F D P k). destruct (lookup k F); simpl; auto using bind_perm.
  - now apply forget_perm.
  - rewrite (lookup_perm E F D P n). destruct (lookup n F); simpl; auto.
  - rewrite (all_perm _ _ _ P). destruct (forallb _ F); simpl; auto.
  - exact P.
  - exact I.
Qed.

Definition earlier (a b : nat * origin) := fst a < fst b.
Definition ordered := StronglySorted earlier.
Lemma insert_ordered : forall n o E, ordered E -> ~ In n (map fst E) ->
  ordered (insert n o E).
Proof.
  intros n o E H. induction H as [|[k v] E tail IH later]; intro fresh.
  - repeat constructor.
  - simpl in fresh. cbn [insert]. destruct (n <? k) eqn:N.
    + apply Nat.ltb_lt in N. constructor; [now constructor|].
      constructor; [exact N|]. rewrite Forall_forall in *.
      intros x K. specialize (later x K). unfold earlier in *. simpl in *. lia.
    + apply Nat.ltb_ge in N. constructor; [apply IH; tauto|].
      apply Forall_forall. intros x K. apply (Permutation_in _ (inserted n o E)) in K.
      destruct K as [eq|K]; [subst x; unfold earlier; simpl; lia|].
      rewrite Forall_forall in later. auto.
Qed.
Lemma forget_ordered : forall n E, ordered E -> ordered (forget n E).
Proof.
  intros n E H. induction H as [|a E tail IH later]; [constructor|].
  unfold forget in *. simpl. destruct (negb _); [|assumption].
  constructor; [assumption|]. rewrite Forall_forall in *.
  intros x K. apply filter_In in K. apply later. tauto.
Qed.
Theorem transfer_ordered : forall E a F, ordered E ->
  transfer E a = Some F -> ordered F.
Proof.
  intros E [n o|n k|n|n|p| |] F D H; simpl in H.
  - inversion H; subst. apply insert_ordered; auto using forget_ordered, absent.
  - destruct (lookup k E); inversion H; subst.
    apply insert_ordered; auto using forget_ordered, absent.
  - inversion H; subst. now apply forget_ordered.
  - destruct (lookup n E); congruence.
  - destruct (forallb _ E); congruence.
  - congruence.
  - discriminate.
Qed.
Theorem canonical : forall E F, ordered E -> ordered F -> Permutation E F -> E = F.
Proof.
  intros E F H. revert F. induction H as [|a E tail IH later]; intros F J P.
  - now apply Permutation_nil in P.
  - inversion J as [|b B rest after]; subst.
    + apply Permutation_sym, Permutation_nil in P. discriminate.
    + assert (A : In a (b::B)) by (eapply Permutation_in; [exact P|now left]).
      assert (K : In b (a::E)) by (eapply Permutation_in; [symmetry; exact P|now left]).
      assert (eq : a = b).
      { destruct A as [eq|A], K as [same|K]; try congruence.
        rewrite Forall_forall in later,after. specialize (later b K).
        specialize (after a A). unfold earlier in *. lia. }
      subst b. f_equal. apply IH; [assumption|now apply Permutation_cons_inv in P].
Qed.

(* Four nodes per diamond. The arms bind the same two fresh names in
   opposite orders, then rejoin. Exact table membership now shares them. *)
Fixpoint diamonds n (p : nat) : code :=
  match n with
  | 0 => [[]]
  | S k =>
      let a := Bind p Scalar in let b := Bind (S p) Scalar in
      [(a,p+1);(b,p+2)] :: [(b,p+3)] :: [(a,p+3)] ::
      [(Pass,p+4)] :: diamonds k (p+4)
  end.

Definition count n :=
  match generate (4*n) (diamonds n 0) 0 (fun _ => true) with
  | Accepted t => Some (length t) | _ => None end.
Example shared_rows : map count [1;2;3;4] = map (@Some nat) [5;9;13;17].
Proof. vm_compute. reflexivity. Qed.


Theorem generated_ordered : forall fuel g entry post t,
  generate fuel g entry post = Accepted t ->
  forall p E, In (p,E) t -> ordered E.
Proof.
  intros fuel g entry post t H.
  destruct (generated _ _ _ _ _ H) as [valid least_rows].
  apply validate_exact in valid. destruct valid as [first all].
  assert (C : models g entry post (fun p E => In (p,E) t /\ ordered E)).
  { split; [split; [exact first|constructor]|].
    intros p E [K O]. destruct (all p E K) as [es [G [exit edges]]].
    exists es. split; [exact G|]. split; [exact exit|].
    intros a q member. destruct (edges a q member) as [F [T J]].
    exists F. split; [exact T|]. split; [exact J|eapply transfer_ordered; eassumption]. }
  intros p E K. exact (proj2 (least_rows _ C p E K)).
Qed.

Example duplicate_names_are_observable :
  transfer [(0,Scalar);(0,Loan Validator.Cases.p)] (AssignView 1 0) <>
  transfer [(0,Loan Validator.Cases.p);(0,Scalar)] (AssignView 1 0).
Proof. discriminate. Qed.

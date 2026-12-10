From Stdlib Require Import List Bool Arith NArith Lia.
From ContractPilot Require Import Fragment SameBytesBoundary SameBytesSpec SameBytesCore SameBytesProof.
Import ListNotations.

Lemma suffix_bit_true s i p k :
  suffix_bit s i p k = true <-> source_suffix s i p k = skipn k p.
Proof.
  unfold suffix_bit. destruct list_eq_dec; intuition discriminate.
Qed.

Lemma suffix_bit_base s i p : suffix_bit s i p (length p) = true.
Proof.
  apply suffix_bit_true. unfold source_suffix.
  now rewrite Nat.sub_diag, skipn_all.
Qed.

Lemma skipn_read (xs : list nat) n x :
  nth_error xs n = Some x -> skipn n xs = x :: skipn (S n) xs.
Proof.
  revert xs. induction n; intros [|y ys] H; cbn in *; try discriminate.
  - now injection H as ->.
  - now apply IHn.
Qed.

Lemma suffix_cons s i p k x y : k < length p ->
  nth_error s (i + k) = Some x -> nth_error p k = Some y ->
  (source_suffix s i p k = skipn k p <->
   x = y /\ source_suffix s i p (S k) = skipn (S k) p).
Proof.
  intros Hlt Hs Hp. unfold source_suffix.
  replace (length p - k) with (S (length p - S k)) by lia.
  rewrite (skipn_read p k y Hp), (skipn_read s (i + k) x Hs).
  rewrite Nat.add_succ_r. cbn [firstn].
  split; [inversion 1; auto | intros [-> ->]; reflexivity].
Qed.

Lemma suffix_bit_step s i p k x y : k < length p ->
  nth_error s (i + k) = Some x -> nth_error p k = Some y ->
  suffix_bit s i p k = (x =? y) && suffix_bit s i p (S k).
Proof.
  intros Hlt Hs Hp. apply eq_true_iff_eq.
  rewrite andb_true_iff, Nat.eqb_eq, !suffix_bit_true.
  now apply suffix_cons.
Qed.

Lemma recursive_step fuel checks f pc s v :
  run_block (S fuel) checks None true f pc s v =
  step_block checks (fun _ => invalid)
    (fun src i pat k => full_run fuel checks f src i pat k)
    (run_block fuel checks None true f) f pc s v.
Proof. reflexivity. Qed.

Lemma recursive_timeout checks f pc s v :
  run_block 0 checks None true f pc s v = Stopped Timeout.
Proof. reflexivity. Qed.

Ltac reduce_full :=
  cbn [start step_block same_bytes parameters slot_count value_count
       entry blocks length forallb andb bind put empty nth_error exec eq_value
       option_map Nat.eqb Nat.ltb Nat.leb negb].

Ltac resolve_callee :=
  lazymatch goal with
  | IH : forall n : nat, (full_run n _ same_bytes _ _ _ _ = Stopped Timeout /\ _) \/ _
    |- context [full_run ?subfuel _ same_bytes _ _ _ (S _)] =>
      let Hcall := fresh "Hcall" in
      destruct (IH subfuel) as [[Hcall ?]|Hcall]; rewrite Hcall
  end.

Ltac execute_full :=
  (* Expose the outer frame only. Leave the recursive [full_run] from
     [recursive_step] intact so it can be handled by the induction hypothesis. *)
  unfold full_run, run_recursive; reduce_full;
  repeat (first
    [ progress rewrite recursive_timeout
    | progress resolve_callee
    | match goal with
      | H : _ = true |- _ => progress rewrite H
      | H : _ = false |- _ => progress rewrite H
      | H : _ = Some _ |- _ => progress rewrite H
      end
    | progress rewrite recursive_step ]; reduce_full).

Ltac classify_full :=
  first [left; split; [reflexivity | lia] | right; reflexivity].

Ltac finish_full fuel :=
  do 15 (destruct fuel as [|fuel]; [execute_full; classify_full |]);
  execute_full; classify_full.

(* A timeout carries a strict upper bound, including when it originates in
   a deeper frame. The caller's post-call blocks also consume depth. *)
Lemma same_bytes_full_steps checks s i p k : entry_wf s i p k -> requires s i p k ->
  forall fuel,
    (full_run fuel checks same_bytes s i p k = Stopped Timeout /\
       fuel < 15 * S (length p - k)) \/
    full_run fuel checks same_bytes s i p k = Returned (suffix_bit s i p k).
Proof.
  remember (length p - k) as distance eqn:Hdistance.
  revert k Hdistance. induction distance as [|distance IH]; intros k Hdistance Hwf Hreq fuel.
  all: destruct Hwf as [Hs [Hi [Hp Hkwf]]], Hreq as [Hk [Hile Hroom]].
  all: assert (Hguardk : (k <=? length p) = true) by (apply Nat.leb_le; lia);
       assert (Hguardi : (i <=? length s) = true) by (apply Nat.leb_le; lia);
       assert (Hguardp : (length p <=? length s - i) = true) by (apply Nat.leb_le; lia);
       pose proof (sub_fits _ _ Hile (proj1 Hs)) as Hsub.
  - assert (Htest : (k =? length p) = true) by (apply Nat.eqb_eq; lia).
    replace (suffix_bit s i p k) with true by (replace k with (length p) by lia; symmetry; apply suffix_bit_base).
    destruct checks.
    all: finish_full fuel.
  - assert (Htest : (k =? length p) = false) by (apply Nat.eqb_neq; lia).
    assert (Hlt : k < length p) by lia.
    assert (Hindex : i + k < length s) by lia.
    pose proof (add_fits i k (usize64_down (i + k) (length s) ltac:(lia) (proj1 Hs))) as Hadd.
    assert (Hnext : checked_add k (N.to_nat 1) = Some (S k)).
    { change (N.to_nat 1) with 1. replace (S k) with (k + 1) by lia.
      apply add_fits, (usize64_down (k + 1) (length p) ltac:(lia) (proj1 Hp)). }
    assert (Hconst : (1 <? usize_limit)%N = true) by reflexivity.
    assert (Hread_s : nth_error s (i + k) <> None) by (now apply nth_error_Some).
    assert (Hread_p : nth_error p k <> None) by (now apply nth_error_Some).
    destruct (nth_error s (i + k)) as [x|] eqn:E_s; [|contradiction].
    destruct (nth_error p k) as [y|] eqn:E_p; [|contradiction].
    rewrite (suffix_bit_step s i p k x y Hlt E_s E_p).
    destruct (Nat.eqb_spec x y) as [<-|Hdiff].
    + assert (Hbyte : (x =? x) = true) by apply Nat.eqb_refl.
      cbn [andb].
      specialize (IH (S k) ltac:(lia)
        (conj Hs (conj Hi (conj Hp (usize64_down (S k) (length p) ltac:(lia) (proj1 Hp)))))
        ltac:(unfold requires; lia)).
      destruct checks.
      all: finish_full fuel.
    + assert (Hbyte : (x =? y) = false) by (now apply Nat.eqb_neq).
      cbn [andb]. destruct checks.
      all: finish_full fuel.
Qed.

Theorem same_bytes_full : u0_lexer_same_bytes_full.
Proof.
  unfold u0_lexer_same_bytes_full, full_correct.
  intros checks s i p k Hwf Hreq.
  pose proof (same_bytes_full_steps checks s i p k Hwf Hreq) as Hsteps.
  split.
  - intro fuel. destruct (Hsteps fuel) as [[H _]|H]; auto.
  - split.
    + intros fuel Hfuel. cbn [blocks same_bytes length] in Hfuel.
      destruct (Hsteps fuel) as [[_ H]|H]; [lia|exact H].
    + intros fuel b Hret. destruct (Hsteps fuel) as [[H _]|H];
        rewrite Hret in H; [discriminate|injection H as ->].
      apply suffix_bit_true.
Qed.

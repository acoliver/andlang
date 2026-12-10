From Stdlib Require Import List Bool Arith NArith Lia.
From ContractPilot Require Import Fragment SameBytesBoundary SameBytesCore.

Lemma usize64_down n m : n <= m -> usize64 m -> usize64 n.
Proof. unfold usize64; lia. Qed.

Lemma add_fits x y : usize64 (x + y) -> checked_add x y = Some (x + y).
Proof.
  unfold usize64, checked_add, fits_usize.
  intros H; now rewrite (proj2 (N.ltb_lt _ _) H).
Qed.

Lemma sub_fits x y : y <= x -> usize64 x -> checked_sub x y = Some (x - y).
Proof.
  intros Hle Hx.
  pose proof (usize64_down (x - y) x ltac:(lia) Hx) as Hfit.
  unfold usize64 in Hfit.
  unfold checked_sub, fits_usize.
  now rewrite (proj2 (Nat.leb_le _ _) Hle), (proj2 (N.ltb_lt _ _) Hfit).
Qed.

Lemma cut_step fuel checks f pc s v :
  run_block (S fuel) checks None false f pc s v =
  step_block checks (fun _ => invalid) AtSelfCall (run_block fuel checks None false f) f pc s v.
Proof. reflexivity. Qed.

Lemma cut_timeout checks f pc s v :
  run_block 0 checks None false f pc s v = Stopped Timeout.
Proof. reflexivity. Qed.

Ltac reduce_boundary :=
  cbn [boundary_run run start step_block same_bytes parameters slot_count value_count
       entry blocks length forallb andb bind put empty nth_error exec eq_value
       option_map Nat.eqb Nat.ltb Nat.leb negb].

Ltac execute_boundary :=
  reduce_boundary;
  repeat (first
    [ progress rewrite cut_timeout
    | match goal with
      | H : _ = true |- _ => progress rewrite H
      | H : _ = false |- _ => progress rewrite H
      | H : _ = Some _ |- _ => progress rewrite H
      end
    | progress rewrite cut_step ]; reduce_boundary).

Ltac finish_fuels fuel execute classify :=
  do 15 (destruct fuel as [|fuel];
    [execute; first [left; split; [reflexivity | lia] | right; classify] |]);
  execute; right; classify.

(* The checks and operand links are executed from same_bytes, not assumed
   by the evaluator. The hypotheses below only simplify scalar decisions. *)
Lemma same_bytes_steps checks s i p k : entry_wf s i p k -> requires s i p k ->
  forall fuel,
    (boundary_run fuel checks same_bytes s i p k = Stopped Timeout /\ fuel < 15) \/
    boundary_case s i p k (boundary_run fuel checks same_bytes s i p k).
Proof.
  intros [[Hs _] [_ [[Hp _] _]]] [Hk [Hi Hroom]] fuel.
  assert (Hguardk : (k <=? length p) = true) by (apply Nat.leb_le; lia).
  assert (Hguardi : (i <=? length s) = true) by (apply Nat.leb_le; lia).
  assert (Hguardp : (length p <=? length s - i) = true) by (apply Nat.leb_le; lia).
  pose proof (sub_fits _ _ Hi Hs) as Hsub.
  assert (Hconst : (1 <? usize_limit)%N = true) by reflexivity.
  destruct (Nat.eqb_spec k (length p)) as [Hbase | Hmore].
  - assert (Htest : (k =? length p) = true) by (apply Nat.eqb_eq; exact Hbase).
    destruct checks.
    all: finish_fuels fuel ltac:(execute_boundary)
                           ltac:(now apply Base).
  - assert (Htest : (k =? length p) = false) by (apply Nat.eqb_neq; exact Hmore).
    assert (Hlt : k < length p) by lia.
    assert (Hindex : i + k < length s) by lia.
    pose proof (add_fits i k (usize64_down (i + k) (length s) ltac:(lia) Hs)) as Hadd.
    assert (Hnext : checked_add k (N.to_nat 1) = Some (S k)).
    { change (N.to_nat 1) with 1. replace (S k) with (k + 1) by lia.
      apply add_fits, (usize64_down (k + 1) (length p) ltac:(lia) Hp). }
    assert (Hread_s : nth_error s (i + k) <> None) by (now apply nth_error_Some).
    assert (Hread_p : nth_error p k <> None) by (now apply nth_error_Some).
    destruct (nth_error s (i + k)) as [x|] eqn:E_s; [|contradiction].
    destruct (nth_error p k) as [y|] eqn:E_p; [|contradiction].
    destruct (Nat.eqb_spec x y) as [<-|Hdiff].
    + assert (Hbyte : (x =? x) = true) by apply Nat.eqb_refl.
      destruct checks.
      all: finish_fuels fuel
        ltac:(execute_boundary)
        ltac:(eapply EqualByte; eassumption).
    + assert (Hbyte : (x =? y) = false) by (now apply Nat.eqb_neq).
      destruct checks.
      all: finish_fuels fuel
        ltac:(execute_boundary)
        ltac:(eapply Mismatch; eassumption).
Qed.

Theorem same_bytes_boundary : u0_lexer_same_bytes_boundary.
Proof.
  unfold u0_lexer_same_bytes_boundary, boundary_correct.
  intros checks s i p k Hwf Hreq.
  pose proof (same_bytes_steps checks s i p k Hwf Hreq) as Hsteps.
  split.
  - intro fuel. destruct (Hsteps fuel) as [[H _]|H]; auto.
  - split.
    + intros fuel Hfuel. cbn [blocks same_bytes length] in Hfuel.
      destruct (Hsteps fuel) as [[_ H]|H]; [lia|exact H].
    + intros fuel s' i' p' k' Hedge.
      destruct (Hsteps fuel) as [[H _]|H]; rewrite Hedge in H; [discriminate|].
      inversion H; subst.
      destruct Hwf as [Hs [Hi [Hp _]]], Hreq as [_ [Hi' Hroom]].
      refine (conj eq_refl (conj eq_refl (conj eq_refl (conj eq_refl _)))).
      split; [|split; [unfold requires; lia|lia]].
      unfold entry_wf. refine (conj Hs (conj Hi (conj Hp _))).
      apply (usize64_down (S k) (length p') ltac:(lia) (proj1 Hp)).
Qed.

From Stdlib Require Import List Bool Arith NArith Lia.
From ContractPilot Require Import Fragment SameBytesBoundary SameBytesSpec SameBytesCore
  SameBytesProof SameBytesFullProof BytesAtSpec BytesAtCore.
Import ListNotations.

Lemma window_bit_true s i p :
  window_bit s i p = true <-> i + length p <= length s /\ window s i p = p.
Proof.
  unfold window_bit. rewrite andb_true_iff, Nat.leb_le.
  destruct list_eq_dec; intuition discriminate.
Qed.

Lemma window_bit_suffix s i p :
  i + length p <= length s -> window_bit s i p = suffix_bit s i p 0.
Proof.
  intro H. apply eq_true_iff_eq. rewrite window_bit_true, suffix_bit_true.
  unfold source_suffix, window. rewrite Nat.sub_0_r, Nat.add_0_r. cbn [skipn]. tauto.
Qed.

Lemma max_facts :
  (usize_max <? usize_limit)%N = true /\ N.succ usize_max = usize_limit.
Proof. split; reflexivity. Qed.

Lemma max_fit n : usize64 n <-> n <= N.to_nat usize_max.
Proof.
  unfold usize64. rewrite <- (proj2 max_facts).
  pose proof (N2Nat.id usize_max). lia.
Qed.

Lemma entry_arithmetic i p : bytes64 p -> bytes_at_requires i p ->
  checked_sub (N.to_nat usize_max) (length p) = Some (N.to_nat usize_max - length p) /\
  checked_add i (length p) = Some (i + length p).
Proof.
  intros [Hp _] Hr. unfold bytes_at_requires in Hr. apply max_fit in Hp.
  split.
  - apply sub_fits; [exact Hp | apply max_fit; lia].
  - apply add_fits, max_fit. lia.
Qed.

Local Abbreviation at_block fuel checks pc s v :=
  (run_block fuel checks [(bytes_at_ensures_0, false); (same_bytes, true)] false bytes_at pc s v).

Lemma linked_step fuel checks pc s v :
  at_block (S fuel) checks pc s v =
  step_block checks
    (run_linked fuel checks same_bytes bytes_at_ensures_0)
    AtSelfCall (run_block fuel checks [(bytes_at_ensures_0, false); (same_bytes, true)] false bytes_at)
    bytes_at pc s v.
Proof. reflexivity. Qed.

Lemma linked_timeout checks pc s v : at_block 0 checks pc s v = Stopped Timeout.
Proof. reflexivity. Qed.

Local Abbreviation pred_block fuel checks pc s v :=
  (run_block fuel checks [(same_bytes, true)] false bytes_at_ensures_0 pc s v).

Lemma predicate_step fuel checks pc s v :
  pred_block (S fuel) checks pc s v =
  step_block checks (run_recursive fuel checks same_bytes) AtSelfCall
    (run_block fuel checks [(same_bytes, true)] false bytes_at_ensures_0)
    bytes_at_ensures_0 pc s v.
Proof. reflexivity. Qed.

Lemma predicate_timeout checks pc s v : pred_block 0 checks pc s v = Stopped Timeout.
Proof. reflexivity. Qed.

Definition completes (r : outcome) (fuel budget : nat) (bit : bool) : Prop :=
  (r = Stopped Timeout /\ fuel < budget) \/ r = Returned bit.

Lemma completes_weaken r fuel budget fuel' budget' bit :
  completes r fuel budget bit -> (fuel < budget -> fuel' < budget') ->
  completes r fuel' budget' bit.
Proof. unfold completes; intros [[? ?]|?] ?; auto. Qed.

(* Resolve proof cutpoints from the reflected operations. Only the
   instruction shapes below are supported. Neither block order nor a
   particular temporary number identifies a binding. An ambiguous match,
   even an identical second occurrence, must stop replay. *)
Local Fixpoint candidates {A : Type} (pick : nat -> block -> option A)
    (pc : nat) (bs : list block) : list A :=
  match bs with
  | [] => []
  | b :: rest =>
      let tail := candidates pick (S pc) rest in
      match pick pc b with Some x => x :: tail | None => tail end
  end.

Local Definition unique_binding {A : Type} (pick : nat -> block -> option A) bs :=
  match candidates pick 0 bs with [x] => Some x | _ => None end.

Local Definition loop_binding (pattern_slot pc : nat) (b : block) :=
  match b with
  | Block [ConstUsize z 0; Load p src; Len n arg;
           Store counter init; Store limit bound;
           Load x i; Load y stop; Lt test lhs rhs] (Branch cond body _) =>
      if (src =? pattern_slot) && (arg =? p) && (init =? z) && (bound =? n)
         && (counter =? i) && (limit =? stop) && negb (counter =? limit)
         && (lhs =? x) && (rhs =? y) && (cond =? test)
      then Some (pc, body, counter, limit) else None
  | _ => None
  end.

Local Definition return_binding (pc : nat) (b : block) :=
  match b with
  | Block [Load x result; Store _ v; ContractsOn flag] (Branch test _ _) =>
      if (v =? x) && (test =? flag) then Some (pc, result) else None
  | _ => None
  end.

(* A failed search has no numeric fallback. The public theorems still
   execute the original code, including every branch and slot read. *)
Local Ltac resolve_binding t :=
  let result := eval cbv in t in
  lazymatch result with
  | Some ?x => exact x
  | None => fail "missing or ambiguous bytes_at proof binding"
  end.

Local Definition arguments_at : nat * nat * nat.
Proof.
  resolve_binding (match parameters bytes_at with
                   | [s; i; p] => Some (s, i, p)
                   | _ => None
                   end).
Defined.
Local Definition receiver_slot := Eval cbv in fst (fst arguments_at).
Local Definition index_slot := Eval cbv in snd (fst arguments_at).
Local Definition pattern_slot := Eval cbv in snd arguments_at.

Local Definition loop_sites : nat * nat * nat * nat.
Proof. resolve_binding (unique_binding (loop_binding pattern_slot) (blocks bytes_at)). Defined.
Local Definition return_site : nat * nat.
Proof. resolve_binding (unique_binding return_binding (blocks bytes_at)). Defined.

Local Definition init_pc := Eval cbv in fst (fst (fst loop_sites)).
Local Definition body_pc := Eval cbv in snd (fst (fst loop_sites)).
Local Definition offset_slot := Eval cbv in snd (fst loop_sites).
Local Definition limit_slot := Eval cbv in snd loop_sites.
Local Definition return_pc := Eval cbv in fst return_site.
Local Definition result_slot := Eval cbv in snd return_site.

(* Changing identifiers preserves the selected roles. A disconnected
   operand or a second candidate must never silently select a site. *)
Local Example binding_controls :
  let pre := Block [] (Goto 1) in
  let head := fun arg => Block
    [ConstUsize 33 0; Load 21 4; Len 18 arg; Store 2 33; Store 9 18;
     Load 3 2; Load 5 9; Lt 7 3 5] (Branch 7 6 8) in
  let ret := Block [Load 31 13; Store 4 31; ContractsOn 8] (Branch 8 3 5) in
  unique_binding (loop_binding 4) [pre; head 21] = Some (1, 6, 2, 9) /\
  unique_binding (loop_binding 4) [head 22] = None /\
  unique_binding (loop_binding 4) [head 21; head 21] = None /\
  unique_binding return_binding [pre; pre; ret] = Some (2, 13) /\
  unique_binding return_binding [pre] = None /\
  unique_binding return_binding [ret; ret] = None.
Proof. repeat split. Qed.

Definition receiver_frame (slots : bank) s i p : Prop :=
  slots receiver_slot = Some (VLexer s) /\ slots index_slot = Some (VInt i) /\
  slots pattern_slot = Some (VText p).

Ltac reduce_bytes :=
  cbn [receiver_slot index_slot pattern_slot init_pc body_pc return_pc offset_slot limit_slot result_slot
       start step_block bytes_at bytes_at_ensures_0 parameters slot_count value_count entry blocks length
       forallb andb bind put empty nth_error exec eq_value option_map
       Nat.eqb Nat.ltb Nat.leb negb].

Ltac execute_bytes :=
  reduce_bytes;
  repeat (first
    [ progress rewrite linked_timeout
    | progress rewrite predicate_timeout
    | match goal with
      | H : (_ <=? _) = _ |- _ => progress rewrite H
      | H : int_lt _ _ = _ |- _ => progress rewrite H
      | H : (_ =? _) = _ |- _ => progress rewrite H
      | H : (_ <? _)%N = _ |- _ => progress rewrite H
      | H : Bool.eqb _ _ = _ |- _ => progress rewrite H
      | H : _ = Some _ |- _ => progress rewrite H
      end
    | progress rewrite linked_step
    | progress rewrite predicate_step ]; reduce_bytes;
      change (N.to_nat 0) with 0;
      change 18446744073709551615%N with usize_max).

Ltac classify_bytes :=
  first [left; split; [reflexivity | lia] | right; reflexivity].

Tactic Notation "accept_bound" integer(n) ident(fuel) :=
  do n (destruct fuel as [|fuel]; [execute_bytes; classify_bytes |]); execute_bytes.

Lemma bytes_at_predicate_steps checks s i p result fuel :
  bytes_at_wf s i p -> bytes_at_requires i p ->
  completes (bytes_at_predicate_run fuel checks bytes_at_ensures_0 same_bytes s i p result)
    fuel (bytes_at_predicate_fuel p) (Bool.eqb result (window_bit s i p)).
Proof.
  intros (Hs & Hi & Hp) Hreq.
  pose proof (proj2 (entry_arithmetic i p Hp Hreq)) as Hadd.
  unfold bytes_at_predicate_run, run_linked, bytes_at_predicate_fuel.
  reduce_bytes.
  destruct (le_dec (i + length p) (length s)) as [Hroom|Hroom].
  - assert (Hle : (i + length p <=? length s) = true) by now apply Nat.leb_le.
    assert (Hoff : usize64 0) by reflexivity.
    pose proof (same_bytes_full_steps checks s i p 0
      (conj Hs (conj Hi (conj Hp Hoff))) ltac:(unfold requires; lia)) as Hcallee.
    rewrite Nat.sub_0_r, <- (window_bit_suffix s i p Hroom) in Hcallee.
    assert (Hconst : (0 <? usize_limit)%N = true) by reflexivity.
    accept_bound 2 fuel.
    change (run_recursive fuel checks same_bytes [VText s; VInt i; VText p; VInt 0])
      with (full_run fuel checks same_bytes s i p 0).
    destruct (Hcallee fuel) as [[Hcall Hbudget]|Hcall]; rewrite Hcall.
    + classify_bytes.
    + accept_bound 1 fuel. classify_bytes.
  - assert (Hle : (i + length p <=? length s) = false) by (apply Nat.leb_gt; lia).
    replace (window_bit s i p) with false by (symmetry; unfold window_bit; now rewrite Hle).
    accept_bound 2 fuel. classify_bytes.
Qed.

Lemma bytes_at_return checks s i p slots values fuel :
  bytes_at_wf s i p -> bytes_at_requires i p ->
  receiver_frame slots s i p -> slots result_slot = Some (VBool (window_bit s i p)) ->
  completes (at_block fuel checks return_pc slots values) fuel (10 + 15 * S (length p)) (window_bit s i p).
Proof.
  intros Hwf Hreq (H0 & H1 & H2) H5.
  unfold receiver_slot in H0. unfold index_slot in H1. unfold pattern_slot in H2.
  unfold result_slot in H5.
  destruct checks.
  - accept_bound 2 fuel.
    change (run_linked fuel true same_bytes bytes_at_ensures_0
      [VBool (window_bit s i p); VInt i; VText p; VText s])
      with (bytes_at_predicate_run fuel true bytes_at_ensures_0 same_bytes s i p (window_bit s i p)).
    pose proof (bytes_at_predicate_steps true s i p (window_bit s i p) fuel Hwf Hreq) as Hpred.
    unfold bytes_at_predicate_fuel in Hpred. rewrite Bool.eqb_reflx in Hpred.
    destruct Hpred as [[Hcall Hbudget]|Hcall]; rewrite Hcall.
    + classify_bytes.
    + accept_bound 3 fuel. classify_bytes.
  - accept_bound 3 fuel. classify_bytes.
Qed.

Ltac use_return :=
  lazymatch goal with
  | |- completes (at_block ?fuel ?checks ?pc ?slots ?values) _ _ _ =>
      eapply completes_weaken;
      [ eapply (bytes_at_return checks _ _ _ slots values fuel);
        [assumption | assumption | unfold receiver_frame; reduce_bytes; auto | reduce_bytes; congruence]
      | lia ]
  end.

(* At the comparison block, the current offset is below the limit.
   The receiver and arguments are unchanged. Every byte before k matched,
   and the remaining suffix bit is the initial window bit. Banks may otherwise contain arbitrary stale loop temporaries. *)
Definition loop_invariant slots s i p k : Prop :=
  receiver_frame slots s i p /\
  slots offset_slot = Some (VInt k) /\ slots limit_slot = Some (VInt (length p)) /\
  k < length p /\ i + length p <= length s /\
  (forall j, j < k -> nth_error s (i + j) = nth_error p j) /\
  suffix_bit s i p k = window_bit s i p.

Lemma bytes_at_loop checks s i p : bytes_at_wf s i p -> bytes_at_requires i p ->
  forall k slots values fuel, loop_invariant slots s i p k ->
  completes (at_block fuel checks body_pc slots values) fuel
    (4 * (length p - k) + 11 + 15 * S (length p)) (window_bit s i p).
Proof.
  intros Hwf Hreq k. remember (length p - k) as distance eqn:Hdistance.
  revert k Hdistance. induction distance as [|distance IH];
    intros k Hdistance slots values fuel ((H0 & H1 & H2) & H6 & H7 & Hlt & Hroom & Hprefix & Hbit).
  - lia.
  - unfold receiver_slot in H0. unfold index_slot in H1. unfold pattern_slot in H2.
    unfold offset_slot in H6. unfold limit_slot in H7.
    assert (Hindex : i + k < length s) by lia.
    pose proof (add_fits i k (usize64_down (i + k) (length s) ltac:(lia) (proj1 (proj1 Hwf)))) as Hadd.
    assert (Hnext : checked_add k (N.to_nat 1) = Some (S k)).
    { change (N.to_nat 1) with 1. replace (S k) with (k + 1) by lia.
      apply add_fits, (usize64_down (k + 1) (length p) ltac:(lia) (proj1 (proj2 (proj2 Hwf)))). }
    assert (Hconst : (1 <? usize_limit)%N = true) by reflexivity.
    assert (Hread_s : nth_error s (i + k) <> None) by (now apply nth_error_Some).
    assert (Hread_p : nth_error p k <> None) by (now apply nth_error_Some).
    destruct (nth_error s (i + k)) as [x|] eqn:Es; [|contradiction].
    destruct (nth_error p k) as [y|] eqn:Ep; [|contradiction].
    rewrite (suffix_bit_step s i p k x y Hlt Es Ep) in Hbit.
    destruct (x =? y) eqn:Hbyte; cbn [andb] in Hbit.
    + destruct (S k <? length p) eqn:Hmore; fold int_lt in Hmore.
      * accept_bound 4 fuel.
        eapply completes_weaken; [eapply (IH (S k) ltac:(lia)) | lia].
        unfold loop_invariant, receiver_frame. reduce_bytes.
        repeat split; auto.
        -- now apply Nat.ltb_lt.
        -- intros j Hj. destruct (Nat.eq_dec j k) as [->|Hne].
           ++ apply Nat.eqb_eq in Hbyte. now rewrite Es, Ep, Hbyte.
           ++ apply Hprefix; lia.
      * assert (Hend : S k = length p) by (unfold int_lt in Hmore; apply Nat.ltb_ge in Hmore; lia).
        rewrite Hend, suffix_bit_base in Hbit.
        accept_bound 5 fuel. use_return.
    + accept_bound 2 fuel. use_return.
Qed.

Lemma bytes_at_init checks s i p slots values fuel :
  bytes_at_wf s i p -> bytes_at_requires i p -> receiver_frame slots s i p ->
  i + length p <= length s ->
  completes (at_block fuel checks init_pc slots values) fuel
    (4 * length p + 12 + 15 * S (length p)) (window_bit s i p).
Proof.
  intros Hwf Hreq (H0 & H1 & H2) Hroom.
  unfold receiver_slot in H0. unfold index_slot in H1. unfold pattern_slot in H2.
  assert (Hconst : (0 <? usize_limit)%N = true) by reflexivity.
  pose proof (window_bit_suffix s i p Hroom) as Hbit.
  destruct (0 <? length p) eqn:Hmore; fold int_lt in Hmore.
  - accept_bound 1 fuel.
    eapply completes_weaken; [eapply (bytes_at_loop checks s i p Hwf Hreq 0) | lia].
    unfold loop_invariant, receiver_frame. reduce_bytes.
    repeat split; auto.
    + now apply Nat.ltb_lt.
    + intros; lia.
  - assert (Hend : 0 = length p) by (unfold int_lt in Hmore; apply Nat.ltb_ge in Hmore; lia).
    rewrite Hend in Hbit.
    rewrite suffix_bit_base in Hbit.
    accept_bound 2 fuel. use_return.
Qed.

Lemma bytes_at_body_steps checks s i p fuel : bytes_at_wf s i p -> bytes_at_requires i p ->
  completes (bytes_at_run fuel checks bytes_at bytes_at_ensures_0 same_bytes s i p) fuel (bytes_at_fuel p) (window_bit s i p).
Proof.
  intros Hwf Hreq.
  unfold bytes_at_run, bytes_at_fuel. reduce_bytes.
  destruct (entry_arithmetic i p (proj2 (proj2 Hwf)) Hreq) as [Hsub Hadd].
  assert (Hpre : (i <=? N.to_nat usize_max - length p) = true) by now apply Nat.leb_le.
  pose proof (proj1 max_facts) as Hconst.
  destruct (le_dec (i + length p) (length s)) as [Hroom|Hroom].
  - assert (Hbound : int_lt (length s) (i + length p) = false) by now apply Nat.ltb_ge.
    destruct checks; [accept_bound 7 fuel | accept_bound 5 fuel].
    all: eapply completes_weaken; [eapply bytes_at_init; try eassumption; repeat split | lia].
  - assert (Hbound : int_lt (length s) (i + length p) = true) by (apply Nat.ltb_lt; lia).
    assert (Hle : (i + length p <=? length s) = false) by (apply Nat.leb_gt; lia).
    assert (Hbit : window_bit s i p = false) by (unfold window_bit; now rewrite Hle).
    destruct checks; [accept_bound 7 fuel; use_return | accept_bound 5 fuel; use_return].
Qed.

Theorem bytes_at_body : u0_lexer_Lexer_bytes_at_body.
Proof.
  unfold u0_lexer_Lexer_bytes_at_body, bytes_at_correct.
  intros checks s i p Hwf Hreq.
  pose proof (fun fuel => bytes_at_body_steps checks s i p fuel Hwf Hreq) as Hsteps.
  split.
  - intro fuel. destruct (Hsteps fuel) as [[H _]|H]; auto.
  - split.
    + intros fuel Hfuel. destruct (Hsteps fuel) as [[_ H]|H]; [lia|exact H].
    + intros fuel b Hret. destruct (Hsteps fuel) as [[H _]|H];
        rewrite Hret in H; [discriminate|injection H as ->].
      apply window_bit_true.
Qed.

Theorem bytes_at_predicate : u0_lexer_Lexer_bytes_at_ensures_0.
Proof.
  unfold u0_lexer_Lexer_bytes_at_ensures_0, bytes_at_predicate_exact.
  intros checks s i p r Hwf Hreq.
  pose proof (fun fuel => bytes_at_predicate_steps checks s i p r fuel Hwf Hreq) as Hsteps.
  split.
  - intro fuel. destruct (Hsteps fuel) as [[H _]|H]; auto.
  - intros fuel Hfuel. destruct (Hsteps fuel) as [[_ H]|H]; [lia|exact H].
Qed.

Theorem bytes_at_ensures : u0_lexer_Lexer_bytes_at_ensures_0_on_return.
Proof.
  unfold u0_lexer_Lexer_bytes_at_ensures_0_on_return, bytes_at_ensures_on_return.
  intros checks s i p fuel r Hwf Hreq Hret.
  destruct (proj1 (bytes_at_body checks s i p Hwf Hreq) fuel) as [H|H];
    rewrite H in Hret; [discriminate | injection Hret as <-].
  rewrite (proj2 (bytes_at_predicate checks s i p _ Hwf Hreq)) by reflexivity.
  apply f_equal, Bool.eqb_reflx.
Qed.

Theorem bytes_at_adequate : u0_lexer_Lexer_bytes_at_ensures_0_determined.
Proof.
  unfold u0_lexer_Lexer_bytes_at_ensures_0_determined, bytes_at_determined.
  intros s i p r1 r2 c1 c2 f1 f2 Hwf Hreq H1 H2.
  destruct (proj1 (bytes_at_predicate c1 s i p r1 Hwf Hreq) f1) as [H|H];
    rewrite H in H1; [discriminate|injection H1 as H1].
  destruct (proj1 (bytes_at_predicate c2 s i p r2 Hwf Hreq) f2) as [Hprime|Hprime];
    rewrite Hprime in H2; [discriminate|injection H2 as H2].
  apply (proj1 (Bool.eqb_true_iff _ _)) in H1, H2. now rewrite H1, H2.
Qed.

Theorem bytes_at_rejects_requires : u0_lexer_Lexer_bytes_at_requires_0_rejects.
Proof.
  unfold u0_lexer_Lexer_bytes_at_requires_0_rejects, bytes_at_requires_rejects.
  intros s i p fuel (_ & _ & Hp & _) Hreq.
  apply max_fit in Hp.
  pose proof (sub_fits (N.to_nat usize_max) (length p) Hp
    (proj2 (max_fit (N.to_nat usize_max)) (Nat.le_refl _))) as Hsub.
  assert (Hpre : (i <=? N.to_nat usize_max - length p) = false) by
    (apply Nat.leb_gt; unfold bytes_at_requires in Hreq; lia).
  pose proof (proj1 max_facts) as Hconst.
  unfold bytes_at_run. reduce_bytes.
  destruct fuel as [|[|[|fuel]]]; execute_bytes; reflexivity.
Qed.

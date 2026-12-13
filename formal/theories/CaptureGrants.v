From Stdlib Require Import List Lia ZArith.
From Core0 Require Import Syntax Memory Core2 CallGraph CapturePrefix.
From Core0 Require Core1.
Import ListNotations Core1 Core2 CallGraph.

(* Unlike the pending mask, the grant vector has one position per
   operand, including a vacant position for each owned argument. *)
Lemma reserved_lend I C first seen ps args L gs i pm t m a :
  reserve I C first seen ps args = Some (L,gs) ->
  nth_error ps i = Some (pm,t) -> nth_error args i = Some (Lend a) ->
  loan_mode pm = Some m ->
  exists p via, authorize I C (borrow_intent m) a = Some (p,via) /\
    nth_error gs i = Some (Some (lend_grant m p via)).
Proof.
  revert first seen ps args L gs.
  induction i as [|i IH]; intros first seen [|[q u] ps] [|arg args] L gs Plan P A Mode;
    try discriminate; cbn [reserve] in Plan.
  - inversion P; inversion A; subst. rewrite Mode in Plan.
    destruct (authorize I C (borrow_intent m) a) as [[p via]|] eqn:Auth; try discriminate.
    destruct (clear_of (borrow_intent m) p seen); try discriminate.
    destruct (reserve I C false ((m,p)::seen) ps args) as [[locks rest]|]; try discriminate.
    injection Plan as <- <-. exists p,via. auto.
  - destruct (loan_mode q) as [k|]; destruct arg as [src|loc|v|e]; try discriminate.
    { destruct (authorize I C (borrow_intent k) src) as [[p via]|]; try discriminate.
      destruct (clear_of (borrow_intent k) p seen); try discriminate.
      destruct (reserve I C false ((k,p)::seen) ps args) as [[locks rest]|] eqn:R;
        try discriminate. injection Plan as <- <-. exact (IH _ _ _ _ _ _ R P A Mode). }
    all: destruct (reserve I C false seen ps args) as [[locks rest]|] eqn:R;
      try discriminate; injection Plan as <- <-; exact (IH _ _ _ _ _ _ R P A Mode).
Qed.

(* There are no owned holes in the capture prefix. The name is relative
   to the receiver, while its grant index counts the enclosing grants. *)
Lemma install_prefix base gs i g :
  (forall j, j < i -> exists h, nth_error gs j = Some (Some h)) ->
  nth_error gs i = Some (Some g) ->
  let '(live,ns) := install base gs in
  nth_error live i = Some g /\ nth_error ns i = Some (Some (base + i)).
Proof.
  revert base gs. induction i as [|i IH]; intros base [|[h|] gs] Earlier Here;
    try discriminate.
  - injection Here as ->. cbn [install]. destruct (install (S base) gs).
    replace (base + 0) with base by lia. split; reflexivity.
  - assert (Tail : forall j, j < i -> exists k, nth_error gs j = Some (Some k)).
    { intros j J. apply (Earlier (S j)). lia. }
    specialize (IH (S base) gs Tail Here). cbn [install].
    destruct (install (S base) gs). replace (base + S i) with (S base + i) by lia.
    exact IH.
  - destruct (Earlier 0 ltac:(lia)) as [k K]. discriminate.
Qed.

Lemma lookup_prefix C gs i g :
  (forall j, j < i -> exists h, nth_error gs j = Some (Some h)) ->
  nth_error gs i = Some (Some g) ->
  lookup_grant (granted (callee_scope C gs)) i =
    Some (length (active (granted C)) + i,g).
Proof.
  intros Earlier Here. pose proof (install_prefix (length (active (granted C))) gs i g Earlier Here) as H.
  unfold callee_scope, Core1.callee_scope.
  destruct (install (length (active (granted C))) gs) as [live ns]. destruct H as [G N].
  unfold lookup_grant. cbn [granted names active]. rewrite N, nth_error_app2 by lia.
  replace (length (active (granted C)) + i - length (active (granted C))) with i by lia.
  now rewrite G.
Qed.

Lemma receiver_slot I C ps qs caps args L gs i :
  capture_prefix (length caps) ps qs = true ->
  reserve I C true [] ps (map Lend caps ++ args) = Some (L,gs) ->
  i < length caps ->
  exists a pm t m p via,
    nth_error caps i = Some a /\
    nth_error ps i = Some (pm,t) /\ nth_error qs i = Some (pm,t) /\
    loan_mode pm = Some m /\ authorize I C (borrow_intent m) a = Some (p,via) /\
    nth_error gs i = Some (Some (lend_grant m p via)).
Proof.
  intros Prefix Plan Bound.
  destruct (proj1 (capture_prefix_spec _ _ _) Prefix i Bound) as [pm [t [m [P [Q Mode]]]]].
  destruct (nth_error caps i) as [a|] eqn:At.
  - assert (Arg : nth_error (map Lend caps ++ args) i = Some (Lend a)).
    { rewrite nth_error_app1 by now rewrite length_map. now rewrite nth_error_map, At. }
    destruct (reserved_lend _ _ _ _ _ _ _ _ _ _ _ _ _ Plan P Arg Mode) as [p [via [Auth G]]].
    exists a,pm,t,m,p,via. auto 8.
  - apply nth_error_None in At. lia.
Qed.

(* The callback can have new pending protections. They can deny the
   reborrow but cannot redirect it to a different place or ancestor. *)
Lemma reborrow_path J D i m p via k g :
  lookup_grant (granted D) i = Some (k,g) ->
  authorize J D (borrow_intent m) (Via i []) = Some (p,via) ->
  p = target g /\ via = k :: ancestors g.
Proof.
  intros Lookup Auth. unfold authorize, Core1.authorize in Auth. rewrite Lookup in Auth.
  destruct (_ && _)%bool; try discriminate. destruct (clear_of _ _ _); try discriminate.
  inversion Auth; subst. unfold subplace. rewrite app_nil_r. destruct (target g). auto.
Qed.

(* Both plans must succeed. The receiver may acquire additional pending
   protections, but forwarding requires its installed grant namespace. *)
Theorem forwarded_grant I C J D ps qs caps args extra L gs K hs i :
  capture_prefix (length caps) ps qs = true ->
  reserve I C true [] ps (map Lend caps ++ args) = Some (L,gs) ->
  granted D = granted (callee_scope C gs) ->
  reserve J D true [] qs (forward (length caps) ++ extra) = Some (K,hs) ->
  i < length caps ->
  let k := length (active (granted C)) + i in
  exists a pm t m p via,
    nth_error caps i = Some a /\
    nth_error ps i = Some (pm,t) /\ nth_error qs i = Some (pm,t) /\
    loan_mode pm = Some m /\ authorize I C (borrow_intent m) a = Some (p,via) /\
    nth_error gs i = Some (Some (lend_grant m p via)) /\
    lookup_grant (granted D) i = Some (k,lend_grant m p via) /\
    nth_error hs i = Some (Some (lend_grant m p (k::via))).
Proof.
  intros Prefix Receiver Namespace Callback Bound k.
  pose proof (receiver_slot I C ps qs caps args L gs) as Slot.
  destruct (Slot i Prefix Receiver Bound) as
    [a [pm [t [m [p [via [At [P [Q [Mode [Auth Grant]]]]]]]]]]].
  assert (Lookup : lookup_grant (granted D) i = Some (k,lend_grant m p via)).
  { rewrite Namespace. apply lookup_prefix; [|exact Grant].
    intros j Earlier. destruct (Slot j Prefix Receiver ltac:(lia)) as
      [? [? [? [? [? [? [_ [_ [_ [_ [_ G]]]]]]]]]]]. eauto. }
  destruct (proj1 (forwarded_slots _ _ _ extra) Prefix i Bound) as [Arg _].
  destruct (reserved_lend _ _ _ _ _ _ _ _ _ _ _ _ _ Callback Q Arg Mode)
    as [q [path [Reborrow Forward]]].
  destruct (reborrow_path _ _ _ _ _ _ _ _ Lookup Reborrow) as [-> ->].
  exists a,pm,t,m,p,via. repeat split; assumption.
Qed.

Module Controls.
(* Slot 1 reborrows an existing exclusive grant. The older grant shifts
   the receiver's installed indices to 1 and 2, not 0 and 1. *)
Definition x : place := (0,[]).
Definition y : place := (1,[]).
Definition outer := extend empty_scope (lend_grant Exclusive y []).
Definition caps := [Owner x; Via 0 []].
Definition ps := [(ByBorrow,int_ty); (ByMut,int_ty)].
Definition qs := ps ++ [(ByTake,int_ty)].
Definition gs := [Some (lend_grant Shared x []); Some (lend_grant Exclusive y [0])].
Definition inner := callee_scope outer gs.
Definition args := forward 2 ++ [TakeLiteral (int_val 9)].
Definition locks := [(Shared,x); (Exclusive,y)].

Example offset_and_ancestry :
  capture_prefix (length caps) ps qs = true /\
  reserve main_layout outer true [] ps (map Lend caps) = Some (locks,gs) /\
  reserve (Layout 2 (map fst ps)) inner true [] qs args =
    Some (locks,[Some (lend_grant Shared x [1]); Some (lend_grant Exclusive y [2;0]); None]).
Proof. repeat split. Qed.

(* Same signatures and granted namespace. The pending shared loan
   conflicts with the second capture, not the first. *)
Example pending_blocks_forwarding :
  let blocked := protect inner [(Shared,y)] in
  granted blocked = granted inner /\
  authorize (Layout 2 (map fst ps)) blocked Read (Via 0 []) = Some (x,[1]) /\
  authorize (Layout 2 (map fst ps)) blocked Change (Via 1 []) = None /\
  reserve (Layout 2 (map fst ps)) blocked true [] qs args = None.
Proof. repeat split. Qed.

(* The first pending mask permits reads during argument evaluation.
   It does not downgrade the grant at either call. *)
Example first_exclusive :
  let signature := [(ByMut,int_ty)] in
  let grants := [Some (lend_grant Exclusive x [])] in
  capture_prefix 1 signature signature = true /\
  reserve main_layout empty_scope true [] signature [Lend (Owner x)] =
    Some ([(Shared,x)],grants) /\
  reserve (Layout 1 [ByMut]) (callee_scope empty_scope grants) true [] signature (forward 1) =
    Some ([(Shared,x)],[Some (lend_grant Exclusive x [0])]).
Proof. repeat split. Qed.
End Controls.

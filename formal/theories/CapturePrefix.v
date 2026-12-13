From Stdlib Require Import List Bool Lia.
From Core0 Require Import Syntax Memory CallGraph Callbacks.
From Core0 Require Core1 Core2.
Import ListNotations Core1 Core2 CallGraph.

Lemma shape_eqb_spec (t u : ty) : shape_eqb t u = true <-> t = u.
Proof.
  split; [|intros ->; apply shape_eqb_refl].
  revert u. induction t as [[]|[]|l IHl r IHr]; intros [[]|[]|a b] H;
    try discriminate; try reflexivity.
  apply andb_true_iff in H as [L R]. now rewrite (IHl _ L), (IHr _ R).
Qed.

(* A missing slot on either side is a failure, even if both are missing.
   Matching ByTake slots do not denote a loan. *)
Definition agrees_at (ps qs : formals) i :=
  exists p t m, nth_error ps i = Some (p,t) /\ nth_error qs i = Some (p,t) /\
    loan_mode p = Some m.

Theorem capture_prefix_spec n ps qs :
  capture_prefix n ps qs = true <-> forall i, i < n -> agrees_at ps qs i.
Proof.
  revert ps qs. induction n as [|n IH]; intros ps qs.
  - split; [intros _ i H; lia|reflexivity].
  - split.
    + destruct ps as [|[p t] ps]; [discriminate|].
      destruct p; destruct qs as [|[q u] qs]; try discriminate; destruct q;
        try discriminate; cbn [capture_prefix];
        intros H; apply andb_true_iff in H as [Shape Tail];
        apply shape_eqb_spec in Shape; subst u; intros [|i] Bound.
      all: try (do 3 eexists; repeat split; reflexivity).
      all: apply (proj1 (IH ps qs) Tail i); lia.
    + intro Slots. destruct (Slots 0 ltac:(lia)) as [p [t [m [P [Q Mode]]]]].
      destruct ps as [|a ps], qs as [|b qs]; try discriminate.
      inversion P; inversion Q; subst a b.
      assert (Tail : capture_prefix n ps qs = true).
      { apply IH. intros i H. apply (Slots (S i)). lia. }
      destruct p; try discriminate; cbn [capture_prefix]; now rewrite shape_eqb_refl, Tail.
Qed.

Corollary prefix_lengths n ps qs : capture_prefix n ps qs = true ->
  n <= length ps /\ n <= length qs.
Proof.
  rewrite capture_prefix_spec. intros Slots. destruct n as [|n]; [lia|].
  destruct (Slots n ltac:(lia)) as [p [t [m [P [Q _]]]]].
  split; apply nth_error_Some; congruence.
Qed.

(* The boundary must already be present on both sides. Otherwise
   appending an argument could fill a missing capture slot. *)
Theorem prefix_suffixes n ps qs xs ys :
  n <= length ps -> n <= length qs ->
  capture_prefix n (ps ++ xs) (qs ++ ys) = capture_prefix n ps qs.
Proof.
  intros P Q. apply eq_true_iff_eq. rewrite !capture_prefix_spec.
  split; intros Slots i Bound; specialize (Slots i Bound);
    unfold agrees_at in *; rewrite !nth_error_app1 in * by lia; exact Slots.
Qed.

(* ApplyCallback builds exactly this operand list, even when explicit
   arguments name other grants. *)
Theorem forwarded_slots n ps qs args :
  capture_prefix n ps qs = true <->
  forall i, i < n ->
    nth_error (forward n ++ args) i = Some (Lend (Via i [])) /\ agrees_at ps qs i.
Proof.
  rewrite capture_prefix_spec. split; intros H i Bound.
  - split; [|now apply H]. rewrite nth_error_app1; [now apply forwarded|].
    unfold forward. now rewrite length_map, length_seq.
  - exact (proj2 (H i Bound)).
Qed.

(* Keep the other dispatch guards explicit. This is a characterization
   of passage, not of the success of a later call or reservation. *)
Theorem passage_iff g f stack body recv fn caps args dst d entry lifted target :
  nth_error (functions g) recv = Some (d,entry) ->
  nth_error (functions g) fn = Some (lifted,target) ->
  dispatch_node g f stack (PassCallback body recv fn caps args dst) =
    Effects.Next (State f stack (Compute (Call recv (map Lend caps ++ args))
      (Carry fn (length caps) dst))) <->
  public_sink dst = true /\ owned_signature d = true /\ owned_signature lifted = true /\
  (forall i, i < length caps -> agrees_at (parameters d) (parameters lifted) i) /\
  receiver_ok g (length caps) body entry = true.
Proof.
  intros Receiver Target. unfold dispatch_node. rewrite Receiver, Target.
  rewrite <- capture_prefix_spec.
  match goal with
  | |- (if ?guard then _ else _) = _ <-> _ =>
      transitivity (guard = true); [destruct guard; split; congruence|]
  end.
  rewrite !andb_true_iff. tauto.
Qed.

(* The second slot exercises both mode equality and a nested field. *)
Definition mixed : formals :=
  [(ByBorrow,int_ty); (ByMut,Record int_ty (Record (Unit tt) int_ty))].

Example mixed_suffixes :
  capture_prefix 2 (mixed ++ [(ByTake,int_ty)])
    (mixed ++ [(ByBorrow,Unit tt); (ByTake,int_ty)]) = true.
Proof. reflexivity. Qed.

Example boundary_cases :
  capture_prefix 0 [] mixed = true /\
  capture_prefix 2 [(ByBorrow,int_ty)] mixed = false /\
  capture_prefix 2 mixed [(ByBorrow,int_ty)] = false /\
  capture_prefix 3 mixed mixed = false /\
  capture_prefix 3 (mixed ++ [(ByTake,int_ty)]) (mixed ++ [(ByTake,int_ty)]) = false.
Proof. repeat split. Qed.

Example later_mismatch :
  let shared := [(ByBorrow,int_ty); (ByBorrow,Record int_ty (Record (Unit tt) int_ty))] in
  capture_prefix 2 mixed shared = false /\ capture_prefix 2 shared mixed = false /\
  capture_prefix 2 mixed [(ByBorrow,int_ty); (ByMut,Record int_ty (Record int_ty int_ty))] = false.
Proof. repeat split. Qed.

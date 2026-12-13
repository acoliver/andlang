From Stdlib Require Import List Lia.
From Core0 Require Import Syntax Core2 Core2Typing CallGraph CapturePrefix OperandFrame.
From Core0 Require Core1.
Import ListNotations Core1 Core2 Core2Typing CallGraph.

(* A generated lend consumes one borrowed formal and no local facts.
   The protection scope is held fixed across the entire list. *)
Lemma lend_cons T I C P F pm t ps a args G m :
  loan_mode pm = Some m ->
  (arguments_type T I C P F ((pm,t)::ps) (Lend a::args) G <->
   arguments_type T I C P F ps args G).
Proof.
  intro Mode. split.
  - intro Typed. inversion Typed; subst; try discriminate. assumption.
  - intro Tail. eapply OwnParam_lend; eassumption.
Qed.

Lemma lend_prefix T I C P F ps qs caps args G :
  capture_prefix (length caps) ps qs = true ->
  (arguments_type T I C P F qs (map Lend caps ++ args) G <->
   arguments_type T I C P F (skipn (length caps) qs) args G).
Proof.
  revert ps qs. induction caps as [|a caps IH]; intros ps qs Prefix; [reflexivity|].
  destruct ps as [|[p t] ps]; [discriminate|].
  destruct p; destruct qs as [|[q u] qs]; try discriminate; destruct q; try discriminate;
    apply Bool.andb_true_iff in Prefix as [_ Tail]; cbn [map app length skipn];
    (transitivity (arguments_type T I C P F qs (map Lend caps ++ args) G);
     [eapply lend_cons; reflexivity|now apply (IH ps)]).
Qed.

Theorem forward_arguments T I C P F ps qs n args G :
  capture_prefix n ps qs = true ->
  (arguments_type T I C P F qs (forward n ++ args) G <->
   arguments_type T I C P F (skipn n qs) args G).
Proof.
  intro Prefix.
  pose proof (lend_prefix T I C P F ps qs (map (fun i => Via i []) (seq 0 n)) args G) as L.
  rewrite length_map, length_seq, map_map in L. exact (L Prefix).
Qed.

(* Drop the generated operands only from the argument judgment. The
   plan still covers the whole call, including every forwarded grant. *)
Theorem forwarded_call_iff T I C P F fn d t ps n args G :
  base_ok I P -> nth_error T fn = Some d ->
  capture_prefix n ps (parameters d) = true ->
  (expr_type2 T I C P F (Call fn (forward n ++ args)) t G <->
   returns d = Owned t /\ exists L gs,
     call_plan I C P F d (forward n ++ args) L gs /\
     arguments_type T I (protect C L) P F (skipn n (parameters d)) args G).
Proof.
  intros Base Lookup Prefix. split.
  - intro Typed. inversion Typed; subst.
    match goal with
    | H : nth_error T fn = Some ?other, Plan : call_plan _ _ _ _ ?other _ ?L ?gs |- _ =>
      rewrite Lookup in H; injection H as <-; split; [assumption|];
      exists L,gs; split; [exact Plan|];
      apply (proj1 (forward_arguments _ _ _ _ _ _ _ _ _ _ Prefix)); assumption
    end.
  - intros [Result [L [gs [Plan Explicit]]]].
    eapply typed_owned_call; [exact Base|exact Lookup|exact Result|exact Plan|].
    now apply (proj2 (forward_arguments _ _ _ _ _ _ _ _ _ _ Prefix)).
Qed.

From Core0 Require CallCases CaptureGrants Core1Typing.
Module Controls.
Import CaptureGrants.Controls.

(* The receiver has one shared and one exclusive capture. The callback
   takes an extra integer. Keep the full grant offset and ancestry. *)
Definition lifted := CallCases.descriptor qs (Owned int_ty).
Definition frame := Layout 2 (map fst ps).
Definition caller : facts := [Int true;Int true].
Definition holes : facts := [Int false;Int false].
Definition grants0 :=
  [Some (lend_grant Shared x [1]); Some (lend_grant Exclusive y [2;0]); None].

Lemma checked : inputs_ok (caller ++ holes) inner lifted grants0.
Proof.
  split; [repeat constructor; simpl; lia|]. split; [constructor|].
  intros [|[|[|[|i]]]] pm t m H J; try discriminate; inversion H; subst; try discriminate;
    inversion J; subst.
  - exists (lend_grant Shared x [1]),[3;1].
    split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
    exists (Int true). repeat split.
  - exists (lend_grant Exclusive y [2;0]),[4;2;0].
    split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
    exists (Int true). repeat split.
Qed.

Lemma literal_plan v :
  call_plan frame inner caller holes lifted (forward 2 ++ [TakeLiteral v]) locks grants0.
Proof. constructor; [reflexivity|exact checked]. Qed.

Example mixed_call z :
  expr_type2 [lifted] frame inner caller holes (Call 0 (forward 2 ++ [TakeLiteral (int_val z)]))
    int_ty holes.
Proof.
  apply (proj2 (forwarded_call_iff [lifted] frame inner caller holes 0 lifted int_ty ps 2
    [TakeLiteral (int_val z)] holes eq_refl eq_refl eq_refl)).
  split; [reflexivity|]. exists locks,grants0. split; [apply literal_plan|].
  eapply OwnParam_take_expr; [reflexivity| |constructor]. constructor.
  split; [reflexivity|constructor].
Qed.

(* Reservation checks the lends, not the type of the owned literal. *)
Example wrong_literal G :
  ~ expr_type2 [lifted] frame inner caller holes
    (Call 0 (forward 2 ++ [TakeLiteral unit_val])) int_ty G.
Proof.
  intro Typed.
  destruct (proj1 (forwarded_call_iff [lifted] frame inner caller holes 0 lifted int_ty ps 2
    [TakeLiteral unit_val] G eq_refl eq_refl eq_refl) Typed) as [_ [L [gs0 [_ Suffix]]]].
  change (skipn 2 (parameters lifted)) with [(ByTake,int_ty)] in Suffix.
  inversion Suffix; subst.
  match goal with E : owned_argument _ = Some _ |- _ => inversion E; subst end.
  match goal with E : expr_type2 _ _ _ _ _ (Atom _) _ _ |- _ => inversion E; subst end.
  match goal with E : atom_type _ _ _ _ _ _ _ |- _ => destruct E as [_ Atom]; inversion Atom end.
Qed.
End Controls.

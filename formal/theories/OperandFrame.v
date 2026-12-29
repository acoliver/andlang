From Stdlib Require Import List Bool Arith Lia.
From Core0 Require Import Syntax Memory Core2 Core2Typing Core2Soundness.
From Core0 Require Core1 Core1Typing Core1Soundness.
Import ListNotations Core1 Core2 Core2Typing.

(* An update can clear one field without clearing its siblings. *)
Lemma other_fields fs qs (old new updated : tree bit) :
  set_fields fs old new = Some updated -> path_overlap fs qs = false ->
  get_fields updated qs = get_fields old qs.
Proof.
  revert old updated qs. induction fs as [|f fs IH]; intros old updated qs Put Apart;
    [discriminate|].
  destruct f, old as [b|b|l r]; cbn [set_fields] in Put; try discriminate;
    destruct (set_fields fs _ new) eqn:Rest; try discriminate;
    inversion Put; subst; destruct qs as [|[|] qs]; try discriminate; try reflexivity;
    cbn [get_fields]; eapply IH; eassumption.
Qed.

Lemma replace_frame n (F : facts) a G :
  replace_local n F a = Some G ->
  length F = length G /\
  forall j, nth_error G j = if n =? j then Some a else nth_error F j.
Proof.
  revert F G. induction n as [|n IH]; intros [|b F] G H; try discriminate.
  - inversion H; subst. split; [reflexivity|intros [|j]; reflexivity].
  - cbn [replace_local] in H. destruct (replace_local n F a) as [R|] eqn:Tail; try discriminate.
    inversion H; subst. destruct (IH _ _ Tail) as [Len Lookup].
    split; [simpl; now rewrite Len|]. intros [|j]; [reflexivity|apply Lookup].
Qed.

Lemma put_frame (F : facts) p a G : put F p a = Some G ->
  length F = length G /\ forall q, overlaps p q = false -> get G q = get F q.
Proof.
  destruct p as [n fs]. unfold put. cbn [fst snd].
  destruct (nth_error F n) as [old|] eqn:At; try discriminate.
  destruct (set_fields fs old a) as [v|] eqn:Put; try discriminate.
  intro H. destruct (replace_frame _ _ _ _ H) as [Len Lookup]. split; [exact Len|].
  intros [j qs]. unfold overlaps, get. cbn [fst snd]. rewrite Lookup.
  destruct (n =? j) eqn:E; [|reflexivity]. apply Nat.eqb_eq in E. subst j.
  rewrite At. now apply (other_fields _ _ _ _ _ Put).
Qed.

(* The comparison is between initialization facts, not runtime values.
   Only an aligned layout lets us interpret a move at its absolute place. *)
Definition preserves I C (P F G : facts) :=
  length F = length G /\
  (base_ok I P -> forall m q, In (m,q) (pending C) -> get (P ++ G) q = get (P ++ F) q).

Lemma atom_frame I C P F e t G : atom_type I C P F e t G -> preserves I C P F G.
Proof.
  intros [Allowed Atom]. inversion Atom; subst; try (split; [reflexivity|intros; reflexivity]).
  match goal with Put : put F ?p ?a = Some G |- _ =>
    split; [exact (proj1 (put_frame _ _ _ _ Put))|];
    intros Base m q Guard;
    pose proof (Core1Soundness.put_local_base I P F p a G Base Put) as Shift;
    apply (proj2 (put_frame _ _ _ _ Shift) q);
    eapply pending_change_disjoint; [now left|exact Allowed|exact Guard]
  end.
Qed.

Scheme expr_frame_ind := Induction for expr_type2 Sort Prop
with args_frame_ind := Induction for arguments_type Sort Prop.

Theorem operands_preserve T I C P F ps args G :
  arguments_type T I C P F ps args G -> preserves I C P F G.
Proof.
  intro Typed. refine (args_frame_ind T I
    (fun D Q A _ _ B _ => preserves I D Q A B)
    (fun D Q A _ _ B _ => preserves I D Q A B) _ _ _ _ _ C P F ps args G Typed).
  - intros. now apply atom_frame with (e:=e) (t:=t).
  - intros D Q A f inner d t B L gs _ _ _ _ [Len Keep] _.
    split; [exact Len|]. intros Base m p Guard. apply (Keep Base m p).
    apply in_or_app. now right.
  - intros. split; [reflexivity|intros; reflexivity].
  - intros D Q A pm t a m rest tail B _ _ IH. exact IH.
  - intros D Q A t a e rest tail B H _ _ [AB First] _ [BH Later].
    split; [now rewrite AB|]. intros Base m p Guard.
    now rewrite (Later Base m p Guard), (First Base m p Guard).
Qed.

(* Every planned grant has a pending guard, including a mutable first
   operand whose pending mode is only Shared. Either mode bars moves. *)
Theorem activation_inputs T I C P F d args L gs G :
  base_ok I P -> call_plan I C P F d args L gs ->
  arguments_type T I (protect C L) P F (parameters d) args G ->
  inputs_ok (P ++ G) C d gs.
Proof.
  intros Base Plan Typed.
  destruct (operands_preserve _ _ _ _ _ _ _ _ Typed) as [Len Keep].
  destruct Plan as [L gs Reserve [Scope [Pending Before]]].
  unfold inputs_ok.
  replace (length (P ++ G)) with (length (P ++ F)) by now rewrite !length_app, Len.
  split; [exact Scope|]. split; [exact Pending|]. intros i pm t m Formal Mode.
  destruct (Before i pm t m Formal Mode) as [g [via [At [M [Auth Ready]]]]].
  exists g,via. split; [exact At|]. split; [exact M|]. split; [exact Auth|].
  destruct (reserve_footprints _ _ _ _ _ _ _ _ Reserve g (nth_error_In _ _ At)) as [_ Mask].
  assert (Guard : exists k, In (k,target g) (pending (protect C L))).
  { destruct Mask as [H|H]; eexists; apply in_or_app; left; exact H. }
  destruct Guard as [k H]. unfold Core1Typing.ready_at.
  rewrite (Keep Base k _ H). exact Ready.
Qed.

Corollary typed_owned_call T I C P F f args d t G L gs :
  base_ok I P -> nth_error T f = Some d -> returns d = Owned t ->
  call_plan I C P F d args L gs ->
  arguments_type T I (protect C L) P F (parameters d) args G ->
  expr_type2 T I C P F (Call f args) t G.
Proof.
  intros Base Lookup Result Plan Typed.
  eapply OwnParam_call_owned; [exact Lookup|exact Result|exact Plan|exact Typed|].
  exact (activation_inputs _ _ _ _ _ _ _ _ _ _ Base Plan Typed).
Qed.

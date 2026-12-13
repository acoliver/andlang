From Stdlib Require Import List Bool Arith.
From Core0 Require Import Adequacy.
Import ListNotations.

(* The clauses, domain and law come from Finite. Determination is
   optional and compares only the observation selected by the caller. *)
Module Bounded.
Section Search.
Context {X Y : Type}.
Variables (inputs : list X) (outputs : list Y).
Variables (required admitted : X -> bool).
Variable law : X -> Y -> bool.
Variable rules : list (@Finite.clause X Y).
Variable observe : X -> Y -> nat.

Definition candidate := (X * (Y * Y))%type.
Definition output_pairs :=
  flat_map (fun y => map (fun z => (y,z)) outputs) outputs.
Definition candidates :=
  flat_map (fun x => map (fun yz => (x,yz)) output_pairs) inputs.
Definition candidate_ok (w : candidate) : bool :=
  let '(x,(y,z)) := w in
  required x && admitted x && Finite.active rules x &&
  Finite.allows rules x y && Finite.allows rules x z &&
  negb (Nat.eqb (observe x y) (observe x z)).
Definition search := find candidate_ok candidates.
Definition real_witness (w : candidate) : Prop :=
  let '(x,(y,z)) := w in
  In x inputs /\ required x = true /\ admitted x = true /\
  Finite.active rules x = true /\ In y outputs /\ In z outputs /\
  Finite.allows rules x y = true /\ Finite.allows rules x z = true /\
  observe x y <> observe x z.
Definition universally_determined : Prop :=
  forall x y z, In x inputs -> required x = true -> admitted x = true ->
  Finite.active rules x = true -> In y outputs -> In z outputs ->
  Finite.allows rules x y = true -> Finite.allows rules x z = true ->
  observe x y = observe x z.
Definition no_witness :=
  match search with Some _ => false | None => true end.
Definition accept (requested : bool) :=
  Finite.adequate inputs outputs required admitted law rules &&
  (negb requested || no_witness).

Lemma output_pairs_iff : forall y z,
  In (y,z) output_pairs <-> In y outputs /\ In z outputs.
Proof.
  intros y z. unfold output_pairs. rewrite in_flat_map. split.
  - intros [a [Ha Hp]]. apply in_map_iff in Hp as [b [E Hb]].
    inversion E; subst. auto.
  - intros [Hy Hz]. exists y. split; [exact Hy|]. now apply in_map.
Qed.

Lemma candidates_iff : forall x y z,
  In (x,(y,z)) candidates <->
  In x inputs /\ In y outputs /\ In z outputs.
Proof.
  intros x y z. unfold candidates. rewrite in_flat_map. split.
  - intros [a [Ha Hp]]. apply in_map_iff in Hp as [[b c] [E Hb]].
    inversion E; subst. apply output_pairs_iff in Hb. tauto.
  - intros [Hx [Hy Hz]]. exists x. split; [exact Hx|].
    apply in_map. apply output_pairs_iff. auto.
Qed.

Lemma candidate_ok_iff : forall x y z,
  candidate_ok (x,(y,z)) = true <->
  required x = true /\ admitted x = true /\
  Finite.active rules x = true /\
  Finite.allows rules x y = true /\ Finite.allows rules x z = true /\
  observe x y <> observe x z.
Proof.
  intros. unfold candidate_ok. simpl.
  rewrite !andb_true_iff, negb_true_iff, Nat.eqb_neq. tauto.
Qed.

Theorem search_sound : forall w, search = Some w -> real_witness w.
Proof.
  intros [x [y z]] H. unfold search in H.
  apply find_some in H as [Hmember Hok].
  apply candidates_iff in Hmember as [Hx [Hy Hz]].
  apply candidate_ok_iff in Hok.
  unfold real_witness. simpl. tauto.
Qed.

Theorem no_witness_iff_universal :
  search = None <-> universally_determined.
Proof.
  split.
  - intros Hnone x y z Hx Hr Ha Hc Hy Hz Ay Az.
    unfold search in Hnone.
    assert (Hmember : In (x,(y,z)) candidates).
    { apply candidates_iff. tauto. }
    pose proof (find_none _ _ Hnone _ Hmember) as Hfalse.
    destruct (Nat.eq_dec (observe x y) (observe x z)) as [Heq|Hneq].
    + exact Heq.
    + assert (Hok : candidate_ok (x,(y,z)) = true).
      { apply candidate_ok_iff. tauto. }
      congruence.
  - intro Hall. destruct search as [[x [y z]]|] eqn:H; [|reflexivity].
    apply search_sound in H. unfold real_witness in H. simpl in H.
    destruct H as [Hx [Hr [Ha [Hc [Hy [Hz [Ay [Az Hneq]]]]]]]].
    exfalso. apply Hneq. now apply Hall.
Qed.

Lemma no_witness_iff_none : no_witness = true <-> search = None.
Proof. unfold no_witness. destruct search; simpl; intuition discriminate. Qed.

Theorem strict_acceptance : forall requested,
  accept requested = true <->
  Finite.meaning inputs outputs required admitted law rules /\
  (requested = true -> universally_determined).
Proof.
  intro requested. unfold accept. rewrite andb_true_iff.
  rewrite (@Finite.exact X Y inputs outputs required admitted law rules).
  rewrite Finite.implication, no_witness_iff_none, no_witness_iff_universal.
  reflexivity.
Qed.
End Search.
End Bounded.

Module DebitControls.
Import Debit.
Definition input := (nat * nat * nat)%type.
Definition transaction : input := (100,30,2).
Definition input_universe : list input := [transaction].
Definition outputs : list outcome := [Paid 68; Paid 70].
Definition required (_ : input) := true.
Definition admitted (_ : input) := true.
Definition weakb (x : input) (r : outcome) :=
  let '(b,_,_) := x in
  match r with Paid n => n <? b | NSF n => Nat.eqb n b end.
Definition exact_money (x : input) (r : outcome) :=
  let '(b,w,f) := x in
  match r with
  | Paid n => Nat.eqb n (b - (w + f)) && (w + f <=? b)
  | NSF n => Nat.eqb n b && (b <? w + f)
  end.
Lemma weakb_spec : forall b w f r,
  weakb (b,w,f) r = true <-> weak b r.
Proof. intros b w f [n|n]; simpl; [apply Nat.ltb_lt|apply Nat.eqb_eq]. Qed.
Lemma exact_money_spec : forall b w f r,
  exact_money (b,w,f) r = true <-> requirement b w f r.
Proof.
  intros b w f [n|n]; unfold requirement; simpl;
    rewrite andb_true_iff, Nat.eqb_eq, ?Nat.leb_le, ?Nat.ltb_lt.
  - split.
    + intros [-> H]. now left.
    + intros [[H E]|[_ E]]; inversion E; auto.
  - split.
    + intros [-> H]. now right.
    + intros [[_ E]|[H E]]; inversion E; auto.
Qed.

(* Keep the same output universe even for the exact and wrong clauses. *)
Definition amount (_ : input) (r : outcome) :=
  match r with Paid n | NSF n => n end.
Definition tag_only (_ : input) (r : outcome) := if tag r then 1 else 0.
Definition success (_ : input) (r : outcome) := tag r.
Definition wrong (_ : input) (r : outcome) :=
  match r with Paid n => n =? 70 | NSF _ => false end.
Definition rules (post : input -> outcome -> bool) := [Finite.Rule admitted post].
Definition search post :=
  Bounded.search input_universe outputs required admitted (rules post).
Definition accept post law :=
  Bounded.accept input_universe outputs required admitted law (rules post).

Example fee_pair_pinned :
  search weakb amount = Some (transaction,(Paid 68,Paid 70)).
Proof. reflexivity. Qed.
Example fee_law_rejects_even_without_determination :
  accept weakb exact_money amount false = false.
Proof. reflexivity. Qed.
Example forgetting_amount_hides_pair :
  search weakb tag_only = None /\
  accept weakb success amount true = false /\
  accept weakb success tag_only true = true /\
  accept weakb exact_money tag_only true = false.
Proof. repeat split; reflexivity. Qed.
Example positive_exact_contract :
  search exact_money amount = None /\ accept exact_money exact_money amount true = true.
Proof. split; reflexivity. Qed.
Example deterministic_but_wrong :
  search wrong amount = None /\ accept wrong exact_money amount true = false.
Proof. split; reflexivity. Qed.
End DebitControls.

Module ChoiceControl.
Import Finite.Boundary.
Definition observe (_ y : bool) := if y then 1 else 0.
Definition accept := Bounded.accept both both all all (fun _ _ => true) [loose] observe.
Example intentional_choice :
  Bounded.search both both all all [loose] observe = Some (false,(false,true)) /\
  accept false = true /\ accept true = false.
Proof. repeat split; reflexivity. Qed.

(* No pair is not enough: require an inhabited domain, admission,
   coverage, feasibility and the independent law even for strict checks. *)
Definition strict xs ys admit_input clauses :=
  Bounded.accept xs ys all admit_input Bool.eqb clauses observe true.
Example no_vacuous_acceptance :
  strict [] both all [right] = false /\
  Bounded.accept both both none all Bool.eqb [right] observe true = false /\
  strict both both none [right] = false /\
  strict both both all [] = false /\
  strict both [] all [right] = false /\
  strict both both all [yes;no;wrong] = false /\
  strict both both all [yes;no] = true.
Proof. repeat split; reflexivity. Qed.
End ChoiceControl.

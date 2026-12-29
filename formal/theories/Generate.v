From Stdlib Require Import List Bool Arith Lia Sorting.Permutation.
From Core0 Require Import Origins Witness Validator.
Import ListNotations.

(* Explore only successful transfers. A missing node or failed transfer
   stays visible to validate, which reads the original graph independently. *)
Definition next_row E (edge : op * nat) : table :=
  match transfer E (fst edge) with
  | Some F => [(snd edge,F)]
  | None => []
  end.
Definition successors g (r : row) :=
  match graph_of g (fst r) with
  | Some es => flat_map (next_row (snd r)) es
  | None => []
  end.
Definition frontier g t :=
  find (fun r => negb (present t (fst r) (snd r))) (flat_map (successors g) t).
Fixpoint explore fuel g t :=
  match frontier g t with
  | None => Some t
  | Some r => match fuel with 0 => None | S n => explore n g (r::t) end
  end.
Inductive answer := Accepted (t : table) | Rejected | Exhausted.
Definition generate fuel g entry post :=
  match explore fuel g [(entry,[])] with
  | None => Exhausted
  | Some t => if validate g entry post t then Accepted t else Rejected
  end.

Definition edge_step g (r d : row) :=
  exists es a, graph_of g (fst r) = Some es /\ In (a,fst d) es /\
               transfer (snd r) a = Some (snd d).
Lemma next_exact : forall g r d, In d (successors g r) <-> edge_step g r d.
Proof.
  intros g [p E] [q F]. unfold successors, edge_step. simpl.
  destruct (graph_of g p) as [es|].
  - rewrite in_flat_map. split.
    + intros [[a k] [member H]]. unfold next_row in H. simpl in H.
      destruct (transfer E a) eqn:T; [|contradiction].
      destruct H as [H|H]; [inversion H; subst; eauto|contradiction].
    + intros [xs [a [H [member T]]]]. inversion H; subst.
      exists (a,q). split; [assumption|]. unfold next_row. simpl. rewrite T. now left.
  - split; [contradiction|intros [? [? [H _]]]; discriminate].
Qed.
Lemma fresh : forall g t d, frontier g t = Some d ->
  ~ In d t /\ exists r, In r t /\ edge_step g r d.
Proof.
  intros g t [q F] H. apply find_some in H as [K B].
  apply negb_true_iff in B. split.
  - intro J. apply present_exact in J. simpl in B. congruence.
  - apply in_flat_map in K as [r [P Q]]. exists r. split; [exact P|now apply next_exact].
Qed.
Lemma saturated : forall g t, frontier g t = None ->
  forall r d, In r t -> edge_step g r d -> In d t.
Proof.
  intros g t H r [q F] R D. apply present_exact.
  assert (K : In (q,F) (flat_map (successors g) t)).
  { apply in_flat_map. exists r. split; [exact R|now apply next_exact]. }
  unfold frontier in H. pose proof (find_none _ _ H _ K) as B.
  now apply negb_false_iff in B.
Qed.
Definition models g entry post I :=
  certificate (graph_of g) entry (fun E => post E = true) I.
Definition inside (I : invariant) (t : table) :=
  forall p E, In (p,E) t -> I p E.
Lemma forward : forall g entry post I, models g entry post I ->
  forall p E q F, I p E -> edge_step g (p,E) (q,F) -> I q F.
Proof.
  intros g entry post I [_ all] p E q F P [es [a [G [K T]]]].
  simpl in *. destruct (all p E P) as [xs [J [_ step]]].
  rewrite G in J. inversion J; subst.
  destruct (step a q K) as [B [R L]]. congruence.
Qed.

(* The least closed set must itself certify whenever any invariant can.
   This quantifies over arbitrary propositional invariants, not just tables. *)
Lemma least : forall fuel g t u, explore fuel g t = Some u ->
  incl t u /\ frontier g u = None /\
  forall entry post I, models g entry post I -> inside I t -> inside I u.
Proof.
  induction fuel as [|n IH]; intros g t u H; cbn [explore] in H;
    destruct (frontier g t) as [[q F]|] eqn:K; try discriminate;
    try (inversion H; subst; split; [apply incl_refl|auto]).
  destruct (fresh _ _ _ K) as [_ [[p E] [P D]]].
  destruct (IH _ _ _ H) as [sub [fixed min]]. split.
  - intros x member. apply sub. now right.
  - split; [exact fixed|]. intros entry post I cert old.
    apply (min entry post I cert). intros k B [eq|member].
    + inversion eq; subst. eapply forward; [exact cert|apply old; exact P|exact D].
    + now apply old.
Qed.
Theorem generated : forall fuel g entry post t,
  generate fuel g entry post = Accepted t ->
  validate g entry post t = true /\
  forall I, models g entry post I -> inside I t.
Proof.
  intros * H. unfold generate in H.
  destruct (explore fuel g [(entry,[])]) eqn:E; [|discriminate].
  destruct (validate g entry post t0) eqn:V; inversion H; subst.
  split; [assumption|]. intros I cert.
  destruct (least _ _ _ _ E) as [_ [_ min]]. apply (min entry post I cert).
  intros p F [K|K]; [inversion K; subst; exact (starts _ _ _ _ cert)|contradiction].
Qed.
Theorem rejection : forall fuel g entry post,
  generate fuel g entry post = Rejected -> forall I, ~ models g entry post I.
Proof.
  intros * H I cert. unfold generate in H.
  destruct (explore fuel g [(entry,[])]) as [t|] eqn:E; [|discriminate].
  destruct (validate g entry post t) eqn:V; [discriminate|].
  destruct (least _ _ _ _ E) as [sub [fixed min]].
  assert (small : inside I t).
  { apply (min entry post I cert). intros p F [K|K];
      [inversion K; subst; exact (starts _ _ _ _ cert)|contradiction]. }
  assert (ok : validate g entry post t = true).
  { apply validate_exact. split.
    - apply sub. now left.
    - intros p F member.
      destruct (closed _ _ _ _ cert p F (small p F member)) as [es [G [exit all]]].
      exists es. split; [exact G|]. split; [exact exit|].
      intros a q K. destruct (all a q K) as [B [T _]]. exists B.
      split; [exact T|]. apply (saturated _ _ fixed (p,F) (q,B) member).
      exists es,a. auto. }
  congruence.
Qed.

(* A finiteness argument for this instruction set only. Writes cannot
   manufacture origins. AssignView copies an existing origin. Bind and
   assignment remove every prior occurrence of the destination. *)
Definition edges (g : code) := concat g.
Definition dst (e : op * nat) :=
  match fst e with Bind n _ | AssignView n _ => n | _ => 0 end.
Definition literal (e : op * nat) :=
  match fst e with Bind _ o => o | _ => Scalar end.
Definition names g := map dst (edges g).
Definition origins g := map literal (edges g).
Definition bounded g (E : env) :=
  NoDup (map fst E) /\
  forall n o, In (n,o) E -> In n (names g) /\ In o (origins g).
Lemma forgotten : forall n E k o,
  In (k,o) (forget n E) <-> In (k,o) E /\ n <> k.
Proof.
  intros. unfold forget. rewrite filter_In. simpl.
  now rewrite negb_true_iff, Nat.eqb_neq.
Qed.
Lemma distinct_forget : forall n E, NoDup (map fst E) ->
  NoDup (map fst (forget n E)).
Proof.
  intros n E. induction E as [|[k o] E IH]; simpl; [auto|].
  intro H. inversion H as [|? ? absent tail]; subst.
  unfold forget in *. simpl. destruct (negb (n =? k)); [|auto].
  constructor; [|auto]. intro bad. apply absent.
  apply in_map_iff in bad as [x [eq K]]. apply filter_In in K.
  apply in_map_iff. exists x. tauto.
Qed.
Lemma bounded_forget : forall g n E, bounded g E -> bounded g (forget n E).
Proof.
  intros g n E [D B]. split; [now apply distinct_forget|].
  intros k o H. apply forgotten in H. apply B. tauto.
Qed.
Lemma bounded_bind : forall g n o E, bounded g E ->
  In n (names g) -> In o (origins g) -> bounded g (bind n o E).
Proof.
  intros g n o E H N O. destruct (bounded_forget g n E H) as [D B].
  unfold bind. pose proof (inserted n o (forget n E)) as P. split.
  - eapply Permutation_NoDup; [apply Permutation_sym, Permutation_map; exact P|].
    constructor; [apply absent|assumption].
  - intros k b K. apply (Permutation_in _ P) in K.
    destruct K as [eq|member]; [inversion eq; subst; auto|now apply B].
Qed.
Lemma lookup_member : forall k E o, lookup k E = Some o -> In (k,o) E.
Proof.
  intros k E. induction E as [|[n b] E IH]; intros o H; simpl in *; [discriminate|].
  destruct (k =? n) eqn:N; [apply Nat.eqb_eq in N; left; congruence|right; auto].
Qed.
Lemma bounded_transfer : forall g a q E F, In (a,q) (edges g) ->
  bounded g E -> transfer E a = Some F -> bounded g F.
Proof.
  intros g a q E F K B T. pose proof (in_map dst _ _ K) as N.
  pose proof (in_map literal _ _ K) as O.
  destruct a; simpl in T.
  - inversion T; subst. now apply bounded_bind.
  - destruct (lookup src E) eqn:J; inversion T; subst.
    apply bounded_bind; [assumption|exact N|].
    exact (proj2 (proj2 B _ _ (lookup_member _ _ _ J))).
  - inversion T; subst. now apply bounded_forget.
  - destruct (lookup name E); congruence.
  - destruct (forallb _ E); congruence.
  - congruence.
  - discriminate.
Qed.

(* Enumerate a finite superset for the proof only. The search never
   enumerates non-reachable environments to discover its next row. *)
Fixpoint words {A : Type} (alphabet : list A) n : list (list A) :=
  match n with
  | 0 => [[]]
  | S k => [] :: flat_map (fun x => map (cons x) (words alphabet k)) alphabet
  end.
Lemma in_words : forall (A : Type) (alphabet : list A) n xs,
  length xs <= n -> incl xs alphabet -> In xs (words alphabet n).
Proof.
  intros A alphabet n. induction n; intros [|x xs] len sub; simpl in *; auto; try lia.
  right. apply in_flat_map. exists x. split; [apply sub; now left|].
  apply in_map. apply IHn; [lia|]. intros y H. apply sub. now right.
Qed.
Definition universe g entry :=
  list_prod (entry :: map snd (edges g))
    (words (list_prod (names g) (origins g)) (length (names g))).
Definition bounded_row g entry (r : row) :=
  In (fst r) (entry :: map snd (edges g)) /\ bounded g (snd r).
Lemma within : forall g entry r, bounded_row g entry r -> In r (universe g entry).
Proof.
  intros g entry [p E] [P [D B]]. apply in_prod; [exact P|]. apply in_words.
  - rewrite <- (length_map fst E). apply NoDup_incl_length; [exact D|].
    intros n H. apply in_map_iff in H as [[k o] [eq K]]. simpl in eq. subst.
    exact (proj1 (B _ _ K)).
  - intros [n o] K. apply in_prod; apply (B _ _ K).
Qed.
Lemma stays : forall g entry r d, bounded_row g entry r ->
  edge_step g r d -> bounded_row g entry d.
Proof.
  intros g entry [p E] [q F] [_ B] [es [a [G [K T]]]]. simpl in *.
  assert (member : In (a,q) (edges g)).
  { apply in_concat. exists es. split; [eapply nth_error_In; exact G|exact K]. }
  split.
  - right. exact (in_map snd _ _ member).
  - eapply bounded_transfer; eassumption.
Qed.
Lemma enough : forall fuel g entry t,
  NoDup t -> Forall (bounded_row g entry) t ->
  length (universe g entry) <= fuel + length t ->
  exists u, explore fuel g t = Some u.
Proof.
  induction fuel as [|n IH]; intros g entry t D B len; cbn [explore];
    destruct (frontier g t) as [d|] eqn:K; try eauto;
    destruct (fresh _ _ _ K) as [new [r [member step]]];
    assert (D' : NoDup (d::t)) by (constructor; auto);
    assert (B' : Forall (bounded_row g entry) (d::t)) by
      (constructor; [eapply stays; [rewrite Forall_forall in B; apply B; exact member|exact step]|exact B]).
  - assert (L : length (d::t) <= length (universe g entry)).
    { apply NoDup_incl_length; [assumption|]. intros x H. apply within.
      rewrite Forall_forall in B'. now apply B'. }
    change (S (length t) <= length (universe g entry)) in L. lia.
  - apply (IH g entry); [exact D'|exact B'|change (length (universe g entry) <= n + S (length t)); lia].
Qed.
Definition bound g entry := length (universe g entry).
Theorem terminates : forall g entry post,
  generate (bound g entry) g entry post <> Exhausted.
Proof.
  intros g entry post.
  destruct (enough (bound g entry) g entry [(entry,[])]) as [u H].
  - constructor; [intro K; inversion K|constructor].
  - constructor; [split; [now left|split; [constructor|contradiction]]|constructor].
  - unfold bound. lia.
  - unfold generate. rewrite H. destruct (validate _ _ _ _); discriminate.
Qed.
Theorem complete : forall g entry post,
  (exists I, models g entry post I) <->
  exists t, generate (bound g entry) g entry post = Accepted t.
Proof.
  intros g entry post. split.
  - intros [I C]. pose proof (terminates g entry post) as T.
    destruct (generate (bound g entry) g entry post) eqn:R; [eauto| |contradiction].
    exfalso. exact (rejection _ _ _ _ R I C).
  - intros [t R]. exists (table_invariant t). apply validate_exact.
    exact (proj1 (generated _ _ _ _ _ R)).
Qed.


Module Tests.
Import Validator.Cases.
Example discovers_join_and_loop :
  match generate 4 choices 0 clean with
  | Accepted t => validate choices 0 clean t = true /\ length t = 5
  | _ => False
  end.
Proof. split; reflexivity. Qed.
Example budget_is_unknown : generate 3 choices 0 clean = Exhausted.
Proof. reflexivity. Qed.
Example closed_self_loop : generate 0 [[(Pass,0)]] 0 clean = Accepted [(0,[])].
Proof. reflexivity. Qed.
Example unreachable_unknown :
  generate 0 [[];[(Unknown,1)]] 0 clean = Accepted [(0,[])].
Proof. reflexivity. Qed.
Example reachable_unknown : generate 0 [[(Unknown,0)]] 0 clean = Rejected.
Proof. reflexivity. Qed.
Example missing_node : generate 1 [[(Pass,1)]] 0 clean = Rejected.
Proof. reflexivity. Qed.
Example failed_exit : generate 1 [[(Bind 0 loan,1)];[]] 0 clean = Rejected.
Proof. reflexivity. Qed.
Definition bad_join : code :=
  [[(Bind 0 Scalar,1);(Bind 0 loan,1)];[(Write p,2)];[]].
Example one_bad_arm : generate 4 bad_join 0 (fun _ => true) = Rejected.
Proof. reflexivity. Qed.
Example no_invariant : forall I, ~ models bad_join 0 (fun _ => true) I.
Proof. exact (rejection _ _ _ _ one_bad_arm). Qed.
End Tests.

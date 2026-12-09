From Stdlib Require Import List Bool Arith ZArith.
From Core0 Require Import Syntax Index.
From Core0 Require Core1 Core2 Core2Typing Core2Soundness.
Import ListNotations.

(* The footprint survives delegation. Even access through an older Core2
   grant cannot bypass it. This includes paths above the collection. *)
Lemma masked_access : forall I C L i a p via m q j,
    In (m,q,j) L -> (i = Change \/ m = Exclusive) ->
    Core2.authorize I (protected C L) i a = Some (p,via) ->
    overlaps p q = false.
Proof.
  intros I C L i a p via m q j H conflict auth.
  eapply Core2Soundness.authorized_pending_disjoint with (m:=m); eauto.
  simpl. apply in_or_app. left. apply in_map_iff. exists (m,q,j). auto.
Qed.

Lemma masked_move : forall I C L P F p t G m q j,
    In (m,q,j) L ->
    Core2Typing.atom_type I (protected C L) P F (Move p) t G ->
    overlaps (Core1.local I p) q = false.
Proof.
  intros I C L P F p t G m q j H typed.
  eapply Core2Soundness.moving_pending_disjoint with (m:=m); eauto.
  simpl. apply in_or_app. left. apply in_map_iff. exists (m,q,j). auto.
Qed.

Lemma allowed_clear : forall D L i p,
    allowed D L i p = true -> clear_of i p L = true.
Proof.
  intros D L i [x fs]. unfold allowed, Core2.authorize, Core1.authorize.
  simpl. destruct (_ && _); [|discriminate].
  unfold clear_of. rewrite forallb_app.
  destruct (forallb _ L) eqn:E; [reflexivity|discriminate].
Qed.

Lemma mask_nth : forall L n,
    nth_error (mask L) n =
      option_map (@fst (mode * place) nat) (nth_error L n).
Proof. intros. unfold mask. apply nth_error_map. Qed.

(* A live stack has valid offsets and every entry was acquired without
   conflicting with any older one. No address validity is assumed at entry. *)
Inductive separated : list address -> Prop :=
| Empty : separated []
| Push : forall m p i L,
    clear_of (borrow_intent m) p (mask L) = true ->
    separated L -> separated ((m,p,i)::L).

Definition live (M : heap) (L : list address) :=
  Forall (fun '(m,p,i) => i < length (M p)) L.
Definition valid D c :=
  check D (mask (views c)) (code c) = true /\
  separated (views c) /\ live (mem c) (views c).

Lemma overlap_self : forall p, overlaps p p = true.
Proof.
  intros p. apply overlaps_prefix. split; [reflexivity|].
  left. exists []. now rewrite app_nil_r.
Qed.

Lemma apart : forall L m q j i p,
    clear_of i p (mask L) = true -> In (m,q,j) L ->
    (i = Change \/ m = Exclusive) -> overlaps p q = false.
Proof.
  intros L m q j i p ok H conflict.
  eapply Core2Soundness.pending_change_disjoint with (m:=m); eauto.
  apply in_map_iff. exists (m,q,j). auto.
Qed.

Lemma put_other : forall M p xs q, p <> q -> put M p xs q = M q.
Proof. intros. unfold put. destruct (same_place p q); congruence. Qed.

Lemma replace_live : forall M L p xs,
    live M L -> clear_of Change p (mask L) = true ->
    live (put M p xs) L.
Proof.
  intros M L p xs H ok. unfold live in *. rewrite Forall_forall in *.
  intros [[m q] j] mem. specialize (H _ mem). simpl in *.
  rewrite put_other; [exact H|].
  intro E. subst q. pose proof (apart _ _ _ _ _ _ ok mem (or_introl eq_refl)) as bad.
  rewrite overlap_self in bad. discriminate.
Qed.

Lemma set_at_length : forall xs i z, length (set_at xs i z) = length xs.
Proof.
  induction xs; intros [|i] z; simpl; auto.
Qed.

Lemma set_at_here : forall xs i z,
    i < length xs -> nth_error (set_at xs i z) i = Some z.
Proof.
  induction xs as [|x xs IH]; intros [|i] z H; simpl in *.
  - inversion H.
  - inversion H.
  - reflexivity.
  - apply IH. now apply Nat.succ_lt_mono.
Qed.

Lemma store_live : forall M L p i z,
    live M L -> live (put M p (set_at (M p) i z)) L.
Proof.
  intros M L p i z H. unfold live in *. rewrite Forall_forall in *.
  intros [[m q] j] mem. specialize (H _ mem). simpl in *.
  unfold put. destruct (same_place p q); [subst q; now rewrite set_at_length|exact H].
Qed.

Lemma selected : forall M L n m p i,
    live M L -> nth_error L n = Some (m,p,i) ->
    exists z, nth_error (M p) i = Some z.
Proof.
  intros M L n m p i H get. apply nth_error_In in get.
  unfold live in H. rewrite Forall_forall in H. specialize (H _ get).
  simpl in H. apply nth_error_Some in H.
  destruct (nth_error (M p) i); [eauto|contradiction].
Qed.

(* A bounds outcome must identify the exact failing fresh access. *)
Definition safe_step D args c :=
  match advance args c with
  | More d => valid D d
  | Done _ _ => True
  | Bounds p i size _ => size <= i /\ size = length (mem c p)
  | Wrong => False
  end.

Lemma preserve : forall D args c, valid D c -> safe_step D args c.
Proof.
  intros D args [M L todo log] [typed [sep alive]].
  unfold safe_step. simpl in *.
  destruct todo as [|op k].
  - destruct L; [exact I|discriminate].
  - destruct op as [m p slot| |n|n z|p xs]; simpl in *.
    + apply andb_true_iff in typed as [both tail].
      apply andb_true_iff in both as [_ clear]. apply allowed_clear in clear.
      destruct (nth_error (M p) (args slot)) eqn:E.
      * split; [exact tail|]. split; simpl.
        -- now constructor.
        -- constructor; [|exact alive]. apply nth_error_Some. congruence.
      * split; [now apply nth_error_None|reflexivity].
    + destruct L as [|a L]; [discriminate|].
      inversion sep; subst. inversion alive; subst. unfold valid. simpl. auto.
    + rewrite mask_nth in typed.
      destruct (nth_error L n) as [[[m p] i]|] eqn:E; simpl in typed; [|discriminate].
      destruct (selected _ _ _ _ _ _ alive E) as [z H]. rewrite H.
      exact (conj typed (conj sep alive)).
    + rewrite mask_nth in typed.
      destruct (nth_error L n) as [[[m p] i]|] eqn:E; simpl in typed; [|discriminate].
      destruct m; [discriminate|].
      destruct (selected _ _ _ _ _ _ alive E) as [v H]. rewrite H.
      split; [exact typed|]. split; [exact sep|]. now apply store_live.
    + apply andb_true_iff in typed as [both tail].
      apply andb_true_iff in both as [_ clear]. apply allowed_clear in clear.
      split; [exact tail|]. split; [exact sep|]. now apply replace_live.
Qed.

Theorem index_safety : forall D args M code c,
    check D [] code = true ->
    reaches args (Run M [] code []) c ->
    valid D c /\ safe_step D args c.
Proof.
  intros D args M todo c typed path.
  assert (valid D c) as V.
  { induction path as [|d e path IH step].
    - split; [exact typed|]. split; constructor.
    - pose proof (preserve D args d IH) as H.
      unfold safe_step in H. now rewrite step in H. }
  exact (conj V (preserve D args c V)).
Qed.

(* No exclusive view can coexist with another view of the same
   collection, even at a different offset. In particular an element
   store cannot alter the contents observed by a shared view. *)
Lemma exclusive_apart : forall L p i q j,
    separated L -> In (Exclusive,p,i) L -> In (Shared,q,j) L -> p <> q.
Proof.
  intros L p i q j sep. induction sep as [|m r k L ok sep IH].
  - contradiction.
  - intros [E|A] [F|B].
    + congruence.
    + inversion E; subst. intro Eq. subst q.
      pose proof (apart _ _ _ _ _ _ ok B (or_introl eq_refl)) as bad.
      now rewrite overlap_self in bad.
    + inversion F; subst. intro Eq. subst q.
      pose proof (apart _ _ _ _ _ _ ok A (or_intror eq_refl)) as bad.
      now rewrite overlap_self in bad.
    + now apply IH.
Qed.

Theorem shared_stable : forall D args c d p j,
    valid D c -> In (Shared,p,j) (views c) ->
    advance args c = More d -> mem d p = mem c p.
Proof.
  intros D args [M L todo log] d p j [typed [sep alive]] seen step.
  destruct todo as [|op k]; simpl in *.
  - destruct L; discriminate.
  - destruct op as [m q slot| |n|n z|q xs]; simpl in *.
    + destruct (nth_error (M q) (args slot)); inversion step. reflexivity.
    + destruct L; inversion step. reflexivity.
    + destruct (nth_error L n) as [[[m q] i]|]; [|discriminate].
      destruct (nth_error (M q) i); inversion step. reflexivity.
    + destruct (nth_error L n) as [[[m q] i]|] eqn:E; [|discriminate].
      destruct m; [discriminate|]. destruct (nth_error (M q) i); inversion step.
      simpl. apply put_other. eapply exclusive_apart; eauto using nth_error_In.
    + inversion step. simpl. apply put_other.
      apply andb_true_iff in typed as [both _].
      apply andb_true_iff in both as [_ clear]. apply allowed_clear in clear.
      intro Eq. subst q. pose proof (apart _ _ _ _ _ _ clear seen (or_introl eq_refl)) as bad.
      now rewrite overlap_self in bad.
Qed.

(* A successful store really updates the selected element. *)
Lemma store_here : forall M p i z,
    i < length (M p) ->
    nth_error (put M p (set_at (M p) i z) p) i = Some z.
Proof.
  intros. unfold put. destruct (same_place p p); [now apply set_at_here|congruence].
Qed.

(* The fragment has no loops. Each successful step consumes one op. *)
Lemma shorter : forall args c d, advance args c = More d ->
    length (code c) = S (length (code d)).
Proof.
  intros args [M L todo log] d H. simpl in H.
  repeat match type of H with
         | context [match ?x with _ => _ end] => destruct x
         end; inversion H; reflexivity.
Qed.

Definition finished (r : outcome) :=
  match r with
  | Done _ _ => True
  | Bounds _ i size _ => size <= i
  | _ => False
  end.

Lemma finishes : forall fuel D args c,
    valid D c -> length (code c) < fuel -> finished (run fuel args c).
Proof.
  induction fuel as [|fuel IH]; intros D args c V len.
  - inversion len.
  - pose proof (preserve D args c V) as H. unfold safe_step in H.
    cbn [run]. destruct (advance args c) eqn:E; simpl in *.
    + eapply IH; [exact H|]. rewrite (shorter _ _ _ E) in len.
      now apply Nat.succ_lt_mono.
    + exact I.
    + exact (proj1 H).
    + contradiction.
Qed.

Theorem checked_run : forall D args M todo, check D [] todo = true ->
    finished (run (S (length todo)) args (Run M [] todo [])).
Proof.
  intros. eapply finishes with (D:=D).
  - split; [assumption|]. split; constructor.
  - simpl. apply Nat.lt_succ_diag_r.
Qed.

(* The erasure to Core2 protects exactly the collection, irrespective
   of the index. Include both bridge results in the audited theorem. *)
Lemma other_offset : forall xs i j z, i <> j ->
    nth_error (set_at xs i z) j = nth_error xs j.
Proof.
  induction xs; intros [|i] [|j] z H; simpl; try reflexivity; try congruence.
  apply IHxs. congruence.
Qed.

(* Check the actual successor, including dispatch to the right view. *)
Definition store_effect := forall args M (L : list address) k log n p i z d,
  nth_error L n = Some (Exclusive,p,i) ->
  advance args (Run M L (Store n z::k) log) = More d ->
  nth_error (mem d p) i = Some z /\
  (forall j, i <> j -> nth_error (mem d p) j = nth_error (M p) j) /\
  (forall q, p <> q -> mem d q = M q).
Lemma store_frame : store_effect.
Proof.
  intros args M L k log n p i z d at_view step.
  unfold advance in step. simpl in step. rewrite at_view in step.
  destruct (nth_error (M p) i) eqn:E; inversion step; subst. simpl.
  split.
  - apply store_here. apply nth_error_Some. congruence.
  - split; [|intros; now apply put_other].
    unfold put. destruct (same_place p p); [intros; now apply other_offset|congruence].
Qed.

Theorem index_guarantees :
  store_effect /\

  (forall D args M todo, check D [] todo = true ->
     finished (run (S (length todo)) args (Run M [] todo []))) /\
  (forall D args M todo c, check D [] todo = true ->
     reaches args (Run M [] todo []) c -> valid D c /\ safe_step D args c) /\
  (forall D args c d p j, valid D c -> In (Shared,p,j) (views c) ->
     advance args c = More d -> mem d p = mem c p) /\
  (forall I C L i a p via m q j, In (m,q,j) L ->
     (i = Change \/ m = Exclusive) ->
     Core2.authorize I (protected C L) i a = Some (p,via) ->
     overlaps p q = false) /\
  (forall I C L P F p t G m q j, In (m,q,j) L ->
     Core2Typing.atom_type I (protected C L) P F (Move p) t G ->
     overlaps (Core1.local I p) q = false).
Proof.
  split; [exact store_frame|].
  exact (conj checked_run (conj index_safety (conj shared_stable (conj masked_access masked_move)))).
Qed.

From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory Semantics Typing.
Import ListNotations.

Lemma ready_load_tree : forall t u,
    tree_rel present t u -> ready_tree t ->
    exists v, load_tree u = Some v /\ shape v = shape t.
Proof.
  intros t u H. induction H as [a b H|a b H|l l' r r' Hl IHl Hr IHr].
  - intro R. destruct (H R) as [x ->]. eexists; split; reflexivity.
  - intro R. destruct (H R) as [x ->]. eexists; split; reflexivity.
  - intros [Rl Rr]. destruct (IHl Rl) as [vl [El Sl]].
    destruct (IHr Rr) as [vr [Er Sr]].
    exists (Record vl vr). split.
    + cbn [load_tree]. now rewrite El, Er.
    + cbn [shape tree_map]. now rewrite Sl, Sr.
Qed.

Lemma ready_load : forall F M p,
    matches F M -> place_ready F p -> exists v, load M p = Some v.
Proof.
  intros F M p H [t [E R]].
  destruct (related_get _ _ _ _ _ _ _ H E) as [u [Eu Hu]].
  destruct (ready_load_tree _ _ Hu R) as [v [Ev _]].
  exists v. unfold load. now rewrite Eu.
Qed.

Lemma ready_anchor : forall F M base,
    matches F M -> anchor_ready F base -> anchor_live M base = true.
Proof.
  intros F M [p|] H A; [|reflexivity].
  destruct (ready_load _ _ _ H A) as [v Ev]. cbn [anchor_live]. now rewrite Ev.
Qed.

Lemma blank_matches : forall t, tree_rel present (mark false t) (empty_cells t).
Proof.
  induction t; cbn [mark empty_cells tree_map]; constructor;
    try assumption; intros E; discriminate E.
Qed.

Lemma filled_matches : forall v, tree_rel present (mark true (shape v)) (occupied v).
Proof.
  induction v; cbn [shape mark occupied tree_map]; constructor;
    try assumption; intros _; eexists; reflexivity.
Qed.

Lemma weakened_tree_matches : forall t u,
    tree_rel (fun _ (s w : bool) => w = true -> s = true) t u ->
    forall cells, tree_rel present t cells -> tree_rel present u cells.
Proof.
  intros t u H. induction H; intros cells HM; inversion HM; subst;
    constructor; unfold present in *; eauto.
Qed.

Lemma weakened_matches : forall F G M,
    forgets F G -> matches F M -> matches G M.
Proof.
  intros F G M H. unfold forgets, matches, mem_rel in *. revert M. induction H; intros M HM; inversion HM; subst;
    constructor; eauto using weakened_tree_matches.
Qed.

Lemma eval_sound : forall L F e t G M,
    expr_type L F e t G -> matches F M ->
    exists v N, eval M L e = Some (v, N) /\ shape v = t /\ matches G N.
Proof.
  intros L F e t G M T HM. destruct T as
    [F v | F a p base Eresolve A Eget | F p t G C Eget R Eput].
  - exists v, M. auto.
  - destruct (related_get _ _ _ _ _ _ _ HM Eget) as [u [Eu Hu]].
    inversion Hu as [b cells Hpresent | |]; subst.
    destruct (Hpresent eq_refl) as [x ->].
    exists (int_val x), M. split; [|auto].
    cbn [eval]. rewrite Eresolve, (ready_anchor _ _ _ HM A).
    unfold load. now rewrite Eu.
  - destruct (related_get _ _ _ _ _ _ _ HM Eget) as [u [Eu Hu]].
    destruct (ready_load_tree _ _ Hu R) as [v [Ev Sv]].
    destruct (related_put _ _ _ _ _ _ _ _ _ HM (blank_matches (shape t)) Eput)
      as [N [EN HN]].
    exists v, N. split; [|auto].
    cbn [eval]. rewrite C. unfold load. now rewrite Eu, Ev, Sv, EN.
Qed.

Lemma write_sound : forall L F a p base old v G M,
    matches F M -> resolve L Change a = Some (p, base) ->
    anchor_ready F base -> get F p = Some old -> shape old = shape v ->
    put F p (mark true (shape v)) = Some G ->
    exists N, write M L a v = Some N /\ matches G N.
Proof.
  intros L F a p base old v G M HM Eresolve A Eget S Eput.
  destruct (related_get _ _ _ _ _ _ _ HM Eget) as [u [Eu Hu]].
  pose proof (related_shape _ _ _ _ _ Hu) as Su.
  destruct (related_put _ _ _ _ _ _ _ _ _ HM (filled_matches v) Eput) as [N [EN HN]].
  exists N. split; [|assumption].
  unfold write. rewrite Eresolve, (ready_anchor _ _ _ HM A), Eu.
  now rewrite <- Su, S, shape_eqb_refl.
Qed.

Lemma guard_sound : forall L F test G M,
    expr_type L F test int_ty G -> matches F M ->
    exists z N, eval M L test = Some (int_val z, N) /\ matches G N.
Proof.
  intros L F test G M T HM.
  destruct (eval_sound _ _ _ _ _ _ T HM) as [v [N [Ev [Sv HN]]]].
  destruct v; cbn [shape tree_map int_ty] in Sv; try discriminate. eauto.
Qed.

(* Local progress/preservation, specialized to an outcome. Determinism then
   makes this apply to every successor, not just a chosen execution. *)
Definition safe_outcome (o : outcome) : Prop :=
  match o with Done _ => True | More c => well_typed c | Wrong => False end.

Lemma resume_sound : forall L F k M,
    cont_type L F k -> matches F M -> safe_outcome (resume M L k).
Proof.
  intros L F k M K. induction K; intro HM; cbn [resume safe_outcome].
  - exact I.
  - exists F, G. auto.
  - exists F, F. auto using TySkip.
  - apply IHK. eapply weakened_matches; eassumption.
Qed.

Lemma advance_sound : forall c, well_typed c -> safe_outcome (advance c).
Proof.
  intros [M L s k] [F [H [HM [T K]]]].
  destruct T as
    [F | F e t G Te | F a e t G p base old H Te Eresolve A Eget S Eput
    | F s1 G s2 H T1 T2 | F test G yes no Y N H Ttest Ty Tn Wy Wn
    | F test G body B Ttest Tb Wb | F m p body G C A Tb]; cbn [advance].
  - eauto using resume_sound.
  - destruct (eval_sound _ _ _ _ _ _ Te HM) as [v [M' [Ev [_ HM']]]].
    rewrite Ev. exists G, G. auto using TySkip.
  - destruct (eval_sound _ _ _ _ _ _ Te HM) as [v [M' [Ev [Sv HM']]]].
    rewrite Ev. rewrite <- Sv in S, Eput.
    destruct (write_sound _ _ _ _ _ _ _ _ _ HM' Eresolve A Eget S Eput)
      as [M'' [Ew HM'']].
    rewrite Ew. exists H, H. auto using TySkip.
  - exists F, G. eauto using TyNext.
  - destruct (guard_sound _ _ _ _ _ Ttest HM) as [z [M' [Ev HM']]].
    unfold choose. rewrite Ev. cbn [int_val]. destruct (Z.eqb z 0).
    + exists G, N. eauto using TyForget.
    + exists G, Y. eauto using TyForget.
  - destruct (guard_sound _ _ _ _ _ Ttest HM) as [z [M' [Ev HM']]].
    unfold choose. rewrite Ev. cbn [int_val]. destruct (Z.eqb z 0).
    + exists G, G. auto using TySkip.
    + exists G, B. repeat split; try assumption.
      eapply TyForget; [exact Wb|].
      eapply TyNext; [eapply TyWhile; eassumption|exact K].
  - destruct (ready_load _ _ _ HM A) as [v Ev]. rewrite C, Ev.
    exists F, G. auto using TyEndLoan.
Qed.

Theorem progress : forall c,
    well_typed c -> (exists M, advance c = Done M) \/ (exists c', step c c').
Proof.
  intros c T. pose proof (advance_sound c T) as H.
  destruct (advance c) eqn:E; cbn [safe_outcome] in H.
  - right. exists c0. exact E.
  - left. eauto.
  - contradiction.
Qed.

Theorem preservation : forall c c',
    well_typed c -> step c c' -> well_typed c'.
Proof.
  intros c c' T E. pose proof (advance_sound c T) as H.
  unfold step in E. now rewrite E in H.
Qed.

Theorem core0_safety : forall initial reachable,
    well_typed initial -> reaches initial reachable ->
    well_typed reachable /\
    ((exists M, advance reachable = Done M) \/ (exists next, step reachable next)).
Proof.
  intros initial reachable T R. induction R.
  - split; auto using progress.
  - apply IHR. eauto using preservation.
Qed.

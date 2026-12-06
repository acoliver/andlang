From Stdlib Require Import List Bool Arith ZArith.
From Core0 Require Import Syntax Memory Typing Core1 Core1Typing.
From Core0 Require Semantics Soundness.
Import ListNotations.

Lemma related_app : forall A B (R : A -> B -> Prop) P Q F M,
    Forall2 R P Q -> Forall2 R F M -> Forall2 R (P++F) (Q++M).
Proof. intros A B R P Q F M H K. induction H; simpl; auto using Forall2. Qed.

Lemma matches_pop : forall P F M, matches (P++F) M -> matches P (firstn (length P) M).
Proof.
  induction P; intros F M H.
  - constructor.
  - inversion H; subst. simpl. constructor; [assumption|eapply IHP; eassumption].
Qed.

Lemma matches_length : forall F M, matches F M -> length F = length M.
Proof. intros F M H. induction H; simpl; congruence. Qed.

Lemma forgets_prefix : forall P F G, forgets F G -> forgets (P++F) (P++G).
Proof.
  intros P F G H. apply related_app; [|exact H].
  induction P as [|p P IH]; constructor; [|exact IH]. induction p; constructor; auto.
Qed.

Lemma nth_error_shift : forall A (P F : list A) n,
    nth_error (P++F) (length P+n) = nth_error F n.
Proof. intros A P. induction P; simpl; auto. Qed.

Lemma get_local_base : forall I P F p,
    base_ok I P -> get (P++F) (local I p) = @get bit F p.
Proof.
  intros [b ms] P F [n fs] E. unfold base_ok in E; simpl in E; subst b.
  unfold get, local; simpl. now rewrite nth_error_shift.
Qed.

Lemma replace_local_shift : forall A (P F : list A) n a,
    replace_local (length P+n) (P++F) a = option_map (app P) (replace_local n F a).
Proof.
  intros A P. induction P; intros; simpl.
  - now destruct (replace_local n F a).
  - rewrite IHP. now destruct (replace_local n F a0).

Qed.

Lemma put_local_base : forall I P F p a G,
    base_ok I P -> put F p a = Some G -> put (P++F) (local I p) a = Some (P++G).
Proof.
  intros [b ms] P F [n fs] a G E H. unfold base_ok in E; simpl in E; subst b.
  unfold put, local in *; simpl in *. rewrite nth_error_shift.
  destruct (nth_error F n); try discriminate. destruct (set_fields fs t a); try discriminate.
  now rewrite replace_local_shift, H.
Qed.

Lemma put_get_same_fields : forall F fs (t u : tree F),
    get_fields t fs = Some u -> set_fields fs t u = Some t.
Proof.
  intros F fs. induction fs as [|f fs IH]; intros t u H.
  - simpl in *. now inversion H.
  - destruct f, t; simpl in *; try discriminate; now rewrite (IH _ _ H).
Qed.

Lemma replace_local_same : forall A (xs : list A) n a,
    nth_error xs n = Some a -> replace_local n xs a = Some xs.
Proof.
  intros A xs. induction xs; intros [|n] a' H; simpl in *; try discriminate.
  - now inversion H.
  - now rewrite (IHxs _ _ H).
Qed.

Lemma put_get_same : forall F (M : list (tree F)) p a, get M p = Some a -> put M p a = Some M.
Proof.
  intros F M p a H. unfold get, put in *.
  destruct (nth_error M (fst p)) eqn:E; try discriminate.
  rewrite (put_get_same_fields _ _ _ _ H). now apply replace_local_same.
Qed.

Lemma ready_mark : forall a, ready_tree a -> mark true (shape a) = a.
Proof.
  induction a; simpl; intros H; try now rewrite H.
  destruct H as [L R]. change (Record (mark true (shape a1)) (mark true (shape a2)) = Record a1 a2). now rewrite IHa1, IHa2.
Qed.

Lemma load_shape : forall F p t M, ready_at F p t -> matches F M ->
    exists v, Semantics.load M p = Some v /\ shape v = t.
Proof.
  intros F p t M [a [E [R <-]]] HM.
  destruct (related_get _ _ _ _ _ _ _ HM E) as [u [Eu Hu]].
  unfold Semantics.load. rewrite Eu. exact (Soundness.ready_load_tree _ _ Hu R).
Qed.

Lemma authorized_owner : forall I C i q p via,
    authorize I C i (Owner q) = Some (p,via) -> p = local I q.
Proof. intros. cbn [authorize] in H. destruct (_ && _) eqn:E; congruence. Qed.

Lemma atom_sound : forall I C P F e t G M,
    base_ok I P -> matches (P++F) M -> atom_type I C P F e t G ->
    exists v N, atom_eval I C M e = Some (v,N) /\ shape v = t /\ matches (P++G) N.
Proof.
  intros I C P F e t G M Base HM T. destruct T as [F v|F a p via A E|F p old G A E R U].
  - exists v,M. auto.
  - cbn [atom_eval]. rewrite A. eapply Soundness.eval_sound; [|exact HM].
    eapply TyCopyInt with (base := None); [reflexivity|exact Logic.I|exact E].
  - cbn [atom_eval]. rewrite A. eapply Soundness.eval_sound; [|exact HM].
    eapply TyMove; [reflexivity|rewrite (get_local_base _ _ _ _ Base); exact E|exact R|].
    eapply put_local_base; eassumption.
Qed.

Lemma write1_sound : forall I C P F a v G M,
    base_ok I P -> matches (P++F) M -> write_type I C P F a (shape v) G ->
    exists N, assign_value I C M a v = Some N /\ matches (P++G) N.
Proof.
  intros I C P F a v G M Base HM T. inversion T as
    [F' q p via old t G' A E S U|F' n fs p via t A [old [E [R S]]]]; subst.
  - unfold assign_value. rewrite A. rewrite (authorized_owner _ _ _ _ _ _ A).
    eapply Soundness.write_sound; [exact HM|reflexivity|exact Logic.I| |exact S|].
    + now rewrite (get_local_base _ _ _ _ Base).
    + eapply put_local_base; eassumption.
  - unfold assign_value. rewrite A.
    eapply Soundness.write_sound; [exact HM|reflexivity|exact Logic.I|exact E|exact S|].
    rewrite <- S, (ready_mark _ R). now apply put_get_same.
Qed.

Lemma argument_sound : forall I C P seen F p a seen' G g M,
    base_ok I P -> matches (P++F) M -> argument_type I C P seen F p a seen' G g ->
    exists N c, next_argument I C M seen p a = Some (N,c,g,seen') /\
                tree_rel present (param_fact p) c /\ matches (P++G) N.
Proof.
  intros I C P seen F p a seen' G g M Base HM A. destruct A.
  - exists M,(occupied v). cbn [next_argument]. rewrite shape_eqb_refl.
    split; [reflexivity|split; [apply Soundness.filled_matches|assumption]].
  - destruct (atom_sound _ _ _ _ _ _ _ _ Base HM H0) as [v [N [Ev [Sv HN]]]].
    exists N,(occupied v). cbn [next_argument]. rewrite H, Ev, Sv, shape_eqb_refl.
    rewrite <- Sv. split; [reflexivity|split; [apply Soundness.filled_matches|assumption]].
  - destruct (load_shape _ _ _ _ H2 HM) as [v [Ev Sv]].
    destruct pm; inversion H; subst m; cbn [next_argument loan_mode];
      rewrite H0, H1, Ev, Sv, shape_eqb_refl;
      exists M,(empty_cells t); (split; [reflexivity|split; [apply Soundness.blank_matches|exact HM]]).

Qed.

Lemma prepare_sound : forall I C P seen F ps args G gs M,
    base_ok I P -> matches (P++F) M -> arguments_type I C P seen F ps args G gs ->
    exists N slots, prepare I C M seen ps args = Some (N,slots,gs) /\
      matches (P++G) N /\ matches (map param_fact ps) slots.
Proof.
  intros I C P seen F ps args G gs M Base HM A. revert M HM.
  induction A; intros M HM; simpl.
  - exists M,[]. repeat split; auto. constructor.
  - destruct (argument_sound _ _ _ _ _ _ _ _ _ _ _ Base HM H0) as [N [c [E [Rc RN]]]].
    destruct (IHA _ RN) as [K [cs [E' [RK Rcs]]]].
    rewrite E, E'. eexists K,(c::cs). repeat split; auto. now constructor.
Qed.

Lemma empty_locals_match : forall ts, matches (map (mark false) ts) (map empty_cells ts).
Proof. induction ts; simpl; constructor; auto using Soundness.blank_matches. Qed.

Lemma program_start : forall p F M,
    program_type p F -> matches F M -> well_typed (start p M).
Proof.
  intros p F M [TT [G H]] HM. split; [exact TT|].
  exists [], F, None. split; [reflexivity|]. split; [exact HM|].
  split; [eapply CRun; [exact H|apply KStop]|apply Bottom].

Qed.

Definition safe (o : outcome) : Prop :=
  match o with More c => well_typed c | Done _ => True | Wrong => False end.

Lemma run_well_typed : forall T M I C s k stack P F G r,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P r stack ->
    stmt_type1 T I C P F s G -> kont_type T I P C G k r ->
    well_typed (Running T M I C (Run s k) stack).
Proof. intros. split; [assumption|]. exists P,F,r. repeat split; try assumption. eapply CRun; eassumption. Qed.

Lemma config_well_typed : forall T M I C c stack P F r,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P r stack ->
    control_type T I C P F c r -> well_typed (Running T M I C c stack).
Proof. intros. split; [assumption|]. exists P,F,r. auto. Qed.

Lemma enter_sound : forall T M I C f args dst stack P F G d gs dst',
    table_type T -> base_ok I P -> matches (P++F) M ->
    nth_error T f = Some d -> arguments_type I C P [] F (parameters d) args G gs ->
    inputs_ok (P++G) C d gs -> dst d gs = Some dst' ->
    stack_type T (P++G) (Some d) (Frame I C dst'::stack) ->
    safe (enter T M I C f args dst stack).
Proof.
  intros T M I C f args dst stack P F G d gs dst' TT Base HM Find Args Inp Dest Stack.
  destruct (prepare_sound _ _ _ _ _ _ _ _ _ _ Base HM Args) as [N [slots [E [HN Hslots]]]].
  pose proof (proj1 (Forall_forall _ _) TT d (nth_error_In _ _ Find)) as [_ Check].
  destruct (Check _ _ _ Inp) as [H [Body Tail]].
  unfold enter. rewrite Find, E, Dest. cbn [safe].
  rewrite <- (matches_length _ _ HN).
  eapply run_well_typed; [exact TT|reflexivity| |exact Stack|exact Body|now constructor].
  apply related_app; [exact HN|]. unfold entry_facts. apply related_app; [exact Hslots|apply empty_locals_match].
Qed.

Create HintDb core1.
#[local] Hint Resolve OwnInit_skip KNext KScope KBody CFinish CCompute CDeliver
  UDiscard UPlace UChoose URepeat UReturn UChooseReturn : core1.

Lemma resume_sound : forall T M I P C F k r stack,
    kont_type T I P C F k r -> table_type T -> base_ok I P -> matches (P++F) M ->
    stack_type T P r stack -> safe (advance (Running T M I C (Run Skip1 k) stack)).
Proof.
  intros T M I P C F k r stack K TT Base HM Stack. induction K; cbn [advance safe].
  - inversion Stack; exact Logic.I.
  - eapply run_well_typed; eassumption.
  - eapply run_well_typed; eauto with core1.
  - eapply config_well_typed; eauto with core1.
  - apply IHK; [|exact Stack]. eapply Soundness.weakened_matches; [eapply forgets_prefix; eassumption|exact HM].
Qed.

Lemma run_sound : forall T M I C P F s G k r stack,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P r stack ->
    stmt_type1 T I C P F s G -> kont_type T I P C G k r ->
    safe (advance (Running T M I C (Run s k) stack)).
Proof.
  intros T M I C P F s G k r stack TT Base HM Stack S K.
  destruct S as [C P F | C P F e t G E | C P F a e t G H E W |
                 C P F a G b H A B | C P F e G y n Y N H E Yt Nt Wy Wn |
                 C P F e G b B E Bt W | C P F m a s p via G A R B |
                 C P F f args s d m t o G gs H Find Sig Args Input Scope]; cbn [advance safe].
  - eapply resume_sound; eassumption.
  - eapply config_well_typed; eauto with core1.
  - eapply config_well_typed; eauto with core1.
  - eapply run_well_typed; eauto with core1.
  - eapply config_well_typed; eauto with core1.
  - eapply config_well_typed; [exact TT|exact Base|exact HM|exact Stack|].
    eapply CCompute; [exact E|]. eapply URepeat; eassumption.
  - destruct (Soundness.ready_load _ _ _ HM R) as [v Ev]. rewrite A, Ev.
    eapply run_well_typed; eauto with core1.
  - eapply enter_sound with (d := d) (gs := gs); try eassumption.
    + unfold do_view_call. now rewrite Sig.
    + eapply SaveView; eassumption.
Qed.

Lemma compute_sound : forall T M I C P F e t G u r stack,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P r stack ->
    expr_type1 T I C P F e t G -> consumer_type T I C P G t u r ->
    safe (advance (Running T M I C (Compute e u) stack)).
Proof.
  intros T M I C P F e t G u r stack TT Base HM Stack E U.
  destruct E as [F e t G A | F f args d t G gs Find Sig Args Input]; cbn [advance safe].
  - destruct (atom_sound _ _ _ _ _ _ _ _ Base HM A) as [v [N [Ev [Sv HN]]]].
    rewrite Ev. eapply config_well_typed; try eassumption. apply CDeliver. now rewrite Sv.
  - eapply enter_sound with (d := d) (gs := gs); try eassumption.
    + unfold do_owned_call. now rewrite Sig.
    + eapply SaveValue; eassumption.
Qed.

Lemma deliver_sound : forall T M I C P F v u r stack,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P r stack ->
    consumer_type T I C P F (shape v) u r ->
    safe (advance (Running T M I C (Deliver v u) stack)).
Proof.
  intros T M I C P F v u r stack TT Base HM Stack U.
  inversion U as [F' t k r' K | F' a t G k r' W K | F' y n Y N H k r' Yt Nt Wy Wn K |
                  F0 e G b B k r' E Bt W K | F' d t Sig | F' d y n Yt Nt]; subst; cbn [advance safe].
  - eapply run_well_typed; eauto with core1.
  - destruct (write1_sound _ _ _ _ _ _ _ _ Base HM W) as [N [Ev HN]]. rewrite Ev.
    eapply run_well_typed; eauto with core1.
  - destruct v as [z|x|l rr]; try discriminate. destruct (Z.eqb z 0).
    + eapply run_well_typed; try eassumption. eapply KForget; eassumption.
    + eapply run_well_typed; try eassumption. eapply KForget; eassumption.
  - destruct v as [z|x|l rr]; try discriminate. destruct (Z.eqb z 0).
    + eapply run_well_typed; eauto with core1.
    + eapply run_well_typed; try eassumption.
      eapply KForget; [exact W|]. eapply KNext; [eapply OwnInit_while; eassumption|exact K].
  - inversion Stack; subst; try congruence. cbn [safe].
    eapply config_well_typed; [exact TT|eassumption| |eassumption|].
    + unfold base_ok in Base. rewrite Base. eapply matches_pop; exact HM.
    + apply CDeliver. replace (shape v) with t by congruence. assumption.
  - destruct v as [z|x|l rr]; try discriminate. destruct (Z.eqb z 0);
      eapply config_well_typed; eauto with core1.
Qed.

Lemma get_fields_app : forall F (a : tree F) xs ys,
    get_fields a (xs++ys) =
    match get_fields a xs with Some b => get_fields b ys | None => None end.
Proof. intros F a xs. revert a. induction xs as [|f xs IH]; intros a ys; simpl; auto. destruct f, a; simpl; auto. Qed.

Lemma shaped_ready_field : forall fs (a : tree bit) t,
    ready_tree a -> get_fields (shape a) fs = Some t ->
    exists b, get_fields a fs = Some b /\ ready_tree b /\ shape b = t.
Proof.
  induction fs as [|f fs IH]; intros a t R E.
  - simpl in E. exists a. now inversion E.
  - destruct a; destruct f; simpl in *; try discriminate; destruct R; eauto.
Qed.

Lemma ready_subplace : forall P p t fs u,
    ready_at P p t -> get_fields t fs = Some u -> ready_at P (subplace p fs) u.
Proof.
  intros P [n xs] t fs u [a [E [R S]]] Path. rewrite <- S in Path.
  unfold ready_at, get, subplace in *; simpl in *. destruct (nth_error P n); try discriminate.
  rewrite get_fields_app, E. eauto using shaped_ready_field.
Qed.

Lemma return_live_sound : forall P M C d gs m t o n fs,
    matches P M -> inputs_ok P C d gs -> selector (parameters d) m t o n fs ->
    return_live M gs n fs t = true.
Proof.
  intros P M C d gs m t o n fs HM [_ Inputs] [_ [pm [input [md [E [L [_ Path]]]]]]].
  destruct (Inputs _ _ _ _ E L) as [g [via [Nth [_ [_ R]]]]].
  destruct (load_shape _ _ _ _ (ready_subplace _ _ _ _ _ R Path) HM) as [v [Ev Sv]].
  unfold return_live. now rewrite Nth, Ev, Sv, shape_eqb_refl.
Qed.

Lemma finish_sound : forall T M I C P F d z stack,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P (Some d) stack ->
    tail_type T I C P F d z -> safe (advance (Running T M I C (Finish z) stack)).
Proof.
  intros T M I C P F d z stack TT Base HM Stack End.
  destruct End as [F d e t G Sig E | F d m t o n fs Sig Sel | F d e G y n E Y N]; cbn [advance safe].
  - eapply config_well_typed; eauto with core1.
  - inversion Stack as [| |J D P' F' d' m' t' o' gs s G k r rest B St Sig' Inp Scope K]; subst; try congruence.
    rewrite Sig in Sig'. inversion Sig'; subst m' t' o'.
    unfold base_ok in Base. rewrite Base.
    pose proof (matches_pop _ _ _ HM) as Prefix.
    destruct (Scope n fs Sel) as [D' [E Body]].
    rewrite Sig, (return_live_sound _ _ _ _ _ _ _ _ _ _ Prefix Inp Sel), E. cbn [safe].
    eapply run_well_typed; [exact TT|exact B|exact Prefix|exact St|exact Body|now apply KScope].
  - eapply config_well_typed; eauto with core1.
Qed.

Lemma advance_sound : forall c, well_typed c -> safe (advance c).
Proof.
  intros [T M I C c stack] [TT [P [F [r [Base [HM [Ctrl Stack]]]]]]].
  destruct Ctrl; eauto using run_sound, compute_sound, deliver_sound, finish_sound.
Qed.

Theorem progress : forall c, well_typed c ->
    (exists M, advance c = Done M) \/ (exists c', step c c').
Proof.
  intros c T. pose proof (advance_sound _ T) as H.
  destruct (advance c) eqn:E; cbn [safe] in H; [right; now exists c0|left; eauto|contradiction].
Qed.

Theorem preservation : forall c c', well_typed c -> step c c' -> well_typed c'.
Proof. intros c c' T E. pose proof (advance_sound _ T) as H. unfold step in E. now rewrite E in H. Qed.

Theorem core1_safety : forall initial reachable,
    well_typed initial -> reaches initial reachable ->
    well_typed reachable /\
    ((exists M, advance reachable = Done M) \/ (exists next, step reachable next)).
Proof.
  intros initial reachable T R. induction R.
  - split; auto using progress.
  - apply IHR. eauto using preservation.
Qed.

(* A physical check, independent of how the source named a place. Delegated
   access exempts its own grant and its source chain, never a sibling grant. *)
Lemma exclusions_contains : forall L i n g via guard,
    nth_error L i = Some g -> ~ In (n+i) via -> In guard (footprint g) ->
    In guard (exclusions L via n).
Proof.
  induction L as [|h L IH]; intros [|i] n g via guard E Out InFoot; try discriminate.
  - inversion E; subst h. simpl. rewrite Nat.add_0_r in Out.
    assert (existsb (Nat.eqb n) via = false) as Miss.
    { destruct (existsb (Nat.eqb n) via) eqn:H; [|reflexivity].
      apply existsb_exists in H as [k [K Eq]]. apply Nat.eqb_eq in Eq; subst k. contradiction. }
    rewrite Miss. apply in_or_app; auto.
  - simpl. apply in_or_app. right. eapply IH; [exact E| |exact InFoot].
    now rewrite Nat.add_succ_r in Out.
Qed.

Lemma permitted_change_disjoint : forall C p via i g m q,
    permit C Change p via = true -> nth_error (active C) i = Some g ->
    ~ In i via -> In (m,q) (footprint g) -> overlaps p q = false.
Proof.
  intros C p via i g m q Allowed Entry Out InFoot.
  pose proof (exclusions_contains _ _ 0 _ _ _ Entry Out InFoot) as H.
  unfold permit, clear_of in Allowed.
  pose proof (proj1 (forallb_forall _ _) Allowed _ H) as Clear.
  now apply negb_true_iff in Clear.
Qed.

Lemma authorized_change_disjoint : forall I C a p via i g m q,
    authorize I C Change a = Some (p,via) -> nth_error (active C) i = Some g ->
    ~ In i via -> In (m,q) (footprint g) -> overlaps p q = false.
Proof.
  intros I C [p'|n fs] p via i g m q A Entry Out Fp; cbn [authorize] in A.
  - destruct (_ && _) eqn:E; try discriminate. inversion A; subst.
    apply andb_true_iff in E as [_ E]. eapply permitted_change_disjoint; eassumption.
  - destruct (lookup_grant C n) as [[k h]|]; try discriminate.
    destruct (_ && _) eqn:E; try discriminate. inversion A; subst.
    apply andb_true_iff in E as [_ E]. eapply permitted_change_disjoint; eassumption.
Qed.

Lemma moving_owner_disjoint : forall I C p i g m q,
    owner_move_ok I C p = true -> nth_error (active C) i = Some g ->
    In (m,q) (footprint g) -> overlaps (local I p) q = false.
Proof.
  intros I C p i g m q A Entry Fp. apply andb_true_iff in A as [_ A].
  eapply permitted_change_disjoint; [exact A|exact Entry|simpl; tauto|exact Fp].
Qed.

Lemma fresh_permitted : forall C n i p via,
    scope_bounded n C -> n <= fst p -> permit C i p via = true.
Proof.
  intros C n i [p fs] via Bound Ge. unfold permit, clear_of.
  apply forallb_forall. intros [m [q path]] Entry.
  unfold scope_bounded in Bound.
  assert (Below : forall L k q',
      Forall (fun g => Forall (fun guard => fst (snd guard) < n) (footprint g)) L ->
      In q' (exclusions L via k) -> fst (snd q') < n).
  { intros L k q' B. revert k. induction B; intros k E; cbn in E; [contradiction|].
    apply in_app_or in E as [Here|There].
    - destruct (existsb (Nat.eqb k) via) in Here; [contradiction|].
      exact (proj1 (Forall_forall _ _) H _ Here).
    - eauto. }
  specialize (Below _ _ _ Bound Entry). cbn in Below, Ge.
  assert (Ne : p <> q) by (intros ->; exact (Nat.lt_irrefl _ (Nat.lt_le_trans _ _ _ Below Ge))).
  apply Nat.eqb_neq in Ne. destruct i,m; try reflexivity; unfold overlaps; simpl; now rewrite Ne.
Qed.

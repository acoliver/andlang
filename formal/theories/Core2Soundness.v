From Stdlib Require Import List Bool Arith ZArith.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing.
From Core0 Require Semantics Soundness Core1 Core1Typing Core1Soundness.
Import ListNotations.
Import Core1 Core1Typing Core1Soundness Core2 Core2Typing.

Lemma authorize_parts : forall I C i a p via,
    authorize I C i a = Some (p,via) ->
    Core1.authorize I (granted C) i a = Some (p,via) /\ clear_of i p (pending C) = true.
Proof.
  intros I C i a p via A. unfold authorize in A.
  destruct (Core1.authorize I (granted C) i a) as [[q ks]|]; try discriminate.
  destruct (clear_of i q (pending C)) eqn:E; inversion A; subst; auto.
Qed.

Lemma guarded_atom_sound : forall I C P F e t G M,
    base_ok I P -> matches (P++F) M -> atom_type I C P F e t G ->
    exists v N, atom_eval I C M e = Some (v,N) /\ shape v = t /\ matches (P++G) N.
Proof.
  intros I C P F e t G M Base HM [Guard Atom].
  unfold atom_eval. rewrite Guard. eapply Core1Soundness.atom_sound; eassumption.
Qed.

Lemma guarded_write_sound : forall I C P F a v G M,
    base_ok I P -> matches (P++F) M -> write_type I C P F a (shape v) G ->
    exists N, assign_value I C M a v = Some N /\ matches (P++G) N.
Proof.
  intros I C P F a v G M Base HM [[p [via Auth]] Write].
  pose proof (proj1 (authorize_parts _ _ _ _ _ _ Auth)) as Raw.
  unfold assign_value. rewrite Auth.
  destruct (write1_sound _ _ _ _ _ _ _ _ Base HM Write) as [N [Step Match]].
  unfold Core1.assign_value in Step. rewrite Raw in Step. eauto.
Qed.

Lemma live_selector_sound : forall P M C d gs n pm input m fs t,
    matches P M -> inputs_ok P C d gs -> nth_error (parameters d) n = Some (pm,input) ->
    loan_mode pm = Some m -> get_fields input fs = Some t -> return_live M gs n fs t = true.
Proof.
  intros P M C d gs n pm input m fs t HM [_ [_ Inputs]] Nth Mode Path.
  destruct (Inputs _ _ _ _ Nth Mode) as [g [via [Entry [_ [_ Ready]]]]].
  destruct (load_shape _ _ _ _ (ready_subplace _ _ _ _ _ Ready Path) HM) as [v [E S]].
  unfold return_live. now rewrite Entry, E, S, shape_eqb_refl.
Qed.

Lemma live_inputs_sound : forall P M C d gs,
    matches P M -> inputs_ok P C d gs -> live_inputs M gs (parameters d) 0 = true.
Proof.
  intros P M C d gs HM Inputs.
  assert (All : forall n pm t m, nth_error (parameters d) n = Some (pm,t) ->
      loan_mode pm = Some m -> return_live M gs n [] t = true).
  { intros. eapply live_selector_sound; try eassumption. reflexivity. }
  (* The counter carried by [live_inputs] is the absolute formal index. *)
  assert (Rest : forall ps n, (forall k pm t m,
      nth_error ps k = Some (pm,t) -> loan_mode pm = Some m ->
      return_live M gs (n+k) [] t = true) -> live_inputs M gs ps n = true).
  { induction ps as [|[pm t] ps IH]; intros n Check; cbn [live_inputs]; [reflexivity|].
    apply andb_true_iff. split.
    - destruct (loan_mode pm) eqn:E; [|reflexivity].
      rewrite <- (Nat.add_0_r n). eapply Check; [reflexivity|exact E].
    - apply IH. intros k p u m E Mode. rewrite (Nat.add_succ_comm n k).
      eapply (Check (S k)); eassumption. }
  apply Rest. exact All.
Qed.

Lemma assemble_one : forall d slots pm t ps c,
    assembled d slots ((pm,t)::ps) -> tree_rel present (param_fact (pm,t)) c ->
    assembled d (slots++[c]) ps.
Proof.
  intros d slots pm t ps c [done [Sig Cells]] Cell.
  exists (done++[(pm,t)]). split.
  - now rewrite <- app_assoc.
  - rewrite map_app. apply related_app; [exact Cells|]. now constructor.
Qed.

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
    stmt_type2 T I C P F s G -> kont_type T I P C G k r ->
    well_typed (Running T M I C (Run s k) stack).
Proof. intros. split; [assumption|]. exists P,F,r. repeat split; try assumption. eapply CRun; eassumption. Qed.

Lemma config_well_typed : forall T M I C c stack P F r,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P r stack ->
    control_type T I C P F c r -> well_typed (Running T M I C c stack).
Proof. intros. split; [assumption|]. exists P,F,r. auto. Qed.

Lemma begin_call_sound : forall T M I C f args dst stack P F G d L gs r,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P r stack ->
    nth_error T f = Some d -> call_plan I C P F d args L gs ->
    arguments_type T I (protect C L) P F (parameters d) args G ->
    inputs_ok (P++G) C d gs -> request_type T I P C G d gs dst r ->
    safe (begin_call T M I C f args dst stack).
Proof.
  intros T M I C f args dst stack P F G d L gs r TT Base HM Stack Find Plan Args Inp Dest.
  inversion Plan as [L' gs' Reserve Initial]; subst L' gs'.
  unfold begin_call. rewrite Find, Reserve, (live_inputs_sound _ _ _ _ _ HM Initial).
  eapply config_well_typed; try eassumption.
  eapply OwnExcl_activate; try eassumption.
  - eapply nth_error_In; exact Find.
  - exists []. split; constructor.
Qed.

Lemma activate_sound : forall T M I C d slots gs dst stack P F r,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P r stack ->
    In d T -> assembled d slots [] -> inputs_ok (P++F) C d gs ->
    request_type T I P C F d gs dst r -> safe (activate T M I C d slots gs dst stack).
Proof.
  intros T M I C d slots gs dst stack P F r TT Base HM Stack InTable [done [Sig Slots]] Inp Dest.
  rewrite app_nil_r in Sig. rewrite <- Sig in Slots.
  pose proof (proj1 (Forall_forall _ _) TT d InTable) as [_ Check].
  destruct (Check _ _ _ Inp) as [H [Body Tail]].
  assert (Enter : forall dst', call_destination d gs dst = Some dst' ->
      stack_type T (P++F) (Some d) (Frame I C dst' :: stack) ->
      safe (activate T M I C d slots gs dst stack)).
  { intros dst' D Saved. unfold activate. rewrite (live_inputs_sound _ _ _ _ _ HM Inp), D.
    cbn [safe]. rewrite <- (matches_length _ _ HM).
    eapply run_well_typed; [exact TT|reflexivity| |exact Saved|exact Body|now apply KBody].
    apply related_app; [exact HM|]. unfold entry_facts.
    apply related_app; [exact Slots|apply empty_locals_match]. }
  destruct Dest as [C F d gs u t r OwnedSig U | C F d gs s k m t o G r ViewSig Scope K].
  - eapply Enter; [unfold call_destination; now rewrite OwnedSig|eapply SaveValue; eassumption].
  - eapply Enter; [unfold call_destination; now rewrite ViewSig|eapply SaveView; eassumption].
Qed.

Lemma arguments_sound : forall T M I C P F d ps args slots gs outer dst G r stack,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P r stack ->
    In d T -> assembled d slots ps -> arguments_type T I C P F ps args G ->
    inputs_ok (P++G) outer d gs -> request_type T I P outer G d gs dst r ->
    safe (advance (Running T M I C (Arguments d ps args slots gs outer dst) stack)).
Proof.
  intros T M I C P F d ps args slots gs outer dst G r stack TT Base HM Stack Find Slots Args Inp Dest.
  destruct Args as [F | F pm t a m ps args G Mode Rest | F t a e ps args G H E Eval Rest]; cbn [advance].
  - eapply activate_sound; eassumption.
  - destruct pm; try discriminate; cbn [safe];
      eapply config_well_typed; try eassumption;
      eapply OwnExcl_activate; try eassumption;
      (eapply assemble_one; [exact Slots|apply Soundness.blank_matches]).
  - rewrite E. cbn [safe]. eapply config_well_typed; try eassumption.
    eapply CCompute; [exact Eval|]. eapply OwnParam_take_result; eassumption.
Qed.

Create HintDb core2.
#[local] Hint Resolve OwnInit_skip KNext KScope KBody CFinish CCompute CDeliver
  UDiscard UPlace UChoose URepeat UReturn UChooseReturn : core2.

Lemma resume_sound : forall T M I P C F k r stack,
    kont_type T I P C F k r -> table_type T -> base_ok I P -> matches (P++F) M ->
    stack_type T P r stack -> safe (advance (Running T M I C (Run Skip1 k) stack)).
Proof.
  intros T M I P C F k r stack K TT Base HM Stack. induction K; cbn [advance safe].
  - inversion Stack; exact Logic.I.
  - eapply run_well_typed; eassumption.
  - eapply run_well_typed; eauto with core2.
  - eapply config_well_typed; eauto with core2.
  - apply IHK; [|exact Stack]. eapply Soundness.weakened_matches; [eapply forgets_prefix; eassumption|exact HM].
Qed.

Lemma run_sound : forall T M I C P F s G k r stack,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P r stack ->
    stmt_type2 T I C P F s G -> kont_type T I P C G k r ->
    safe (advance (Running T M I C (Run s k) stack)).
Proof.
  intros T M I C P F s G k r stack TT Base HM Stack S K.
  destruct S as [C P F | C P F e t G E | C P F a e t G H E W |
                 C P F a G b H A B | C P F e G y n Y N H E Yt Nt Wy Wn |
                 C P F e G b B E Bt W | C P F m a s p via G A R B |
                 C P F f args s d m t o G L gs H Find Sig Plan Args Input Scope]; cbn [advance safe].
  - eapply resume_sound; eassumption.
  - eapply config_well_typed; eauto with core2.
  - eapply config_well_typed; eauto with core2.
  - eapply run_well_typed; eauto with core2.
  - eapply config_well_typed; eauto with core2.
  - eapply config_well_typed; [exact TT|exact Base|exact HM|exact Stack|].
    eapply CCompute; [exact E|]. eapply URepeat; eassumption.
  - destruct (Soundness.ready_load _ _ _ HM R) as [v Ev]. rewrite A, Ev.
    eapply run_well_typed; eauto with core2.
  - eapply begin_call_sound with (d := d) (gs := gs); try eassumption.
    eapply OwnRefReturn_view_destination; eassumption.
Qed.

Lemma compute_sound : forall T M I C P F e t G u r stack,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P r stack ->
    expr_type2 T I C P F e t G -> consumer_type T I P C G t u r ->
    safe (advance (Running T M I C (Compute e u) stack)).
Proof.
  intros T M I C P F e t G u r stack TT Base HM Stack E U.
  destruct E as [F e t G A | F f args d t G L gs Find Sig Plan Args Input]; cbn [advance safe].
  - destruct (guarded_atom_sound _ _ _ _ _ _ _ _ Base HM A) as [v [N [Ev [Sv HN]]]].
    rewrite Ev. eapply config_well_typed; try eassumption. apply CDeliver. now rewrite Sv.
  - eapply begin_call_sound with (d := d) (gs := gs); try eassumption.
    eapply OwnParam_owned_destination; eassumption.
Qed.

Lemma deliver_sound : forall T M I C P F v u r stack,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P r stack ->
    consumer_type T I P C F (shape v) u r ->
    safe (advance (Running T M I C (Deliver v u) stack)).
Proof.
  intros T M I C P F v u r stack TT Base HM Stack U.
  inversion U as
    [D F' t k r' K | D F' a t G k r' W K | D F' y n Y N H k r' Yt Nt Wy Wn K |
     D F0 e G b B k r' E Bt W K | D F' d t Sig | D F' d y n Yt Nt |
     D F' t d ps args slots gs outer dst G r' Find Slots Args Inp Dest];
    subst; cbn [advance safe].
  - eapply run_well_typed; eauto with core2.
  - destruct (guarded_write_sound _ _ _ _ _ _ _ _ Base HM W) as [N [Ev HN]]. rewrite Ev.
    eapply run_well_typed; eauto with core2.
  - destruct v as [z|x|l rr]; try discriminate. destruct (Z.eqb z 0).
    + eapply run_well_typed; try eassumption. eapply KForget; eassumption.
    + eapply run_well_typed; try eassumption. eapply KForget; eassumption.
  - destruct v as [z|x|l rr]; try discriminate. destruct (Z.eqb z 0).
    + eapply run_well_typed; eauto with core2.
    + eapply run_well_typed; try eassumption.
      eapply KForget; [exact W|]. eapply KNext; [eapply OwnInit_while; eassumption|exact K].
  - inversion Stack; subst; try congruence. cbn [safe].
    eapply config_well_typed; [exact TT|eassumption| |eassumption|].
    + unfold base_ok in Base. rewrite Base. eapply matches_pop; exact HM.
    + apply CDeliver. replace (shape v) with t by congruence. assumption.
  - destruct v as [z|x|l rr]; try discriminate. destruct (Z.eqb z 0);
      eapply config_well_typed; eauto with core2.
  - eapply config_well_typed; try eassumption.
    eapply OwnExcl_activate; try eassumption.
    eapply assemble_one; [exact Slots|apply Soundness.filled_matches].
Qed.

Lemma finish_sound : forall T M I C P F d z stack,
    table_type T -> base_ok I P -> matches (P++F) M -> stack_type T P (Some d) stack ->
    tail_type T I C P F d z -> safe (advance (Running T M I C (Finish z) stack)).
Proof.
  intros T M I C P F d z stack TT Base HM Stack End.
  destruct End as [F d e t G Sig E | F d m t o n fs Sig Sel | F d e G y n E Y N]; cbn [advance safe].
  - eapply config_well_typed; eauto with core2.
  - inversion Stack as [| |J D P' F' d' m' t' o' gs s G k r rest B St Sig' Inp Scope K]; subst; try congruence.
    rewrite Sig in Sig'. inversion Sig'; subst m' t' o'.
    unfold base_ok in Base. rewrite Base.
    pose proof (matches_pop _ _ _ HM) as Prefix.
    destruct (Scope n fs Sel) as [D' [E Body]].
    assert (Live : return_live (firstn (length (P'++F')) M) gs n fs t = true).
    { destruct Sel as [_ [pm [input [source [Nth [Mode [_ Path]]]]]]].
      eapply live_selector_sound; eassumption. }
    rewrite Sig, Live, E. cbn [safe].
    eapply run_well_typed; [exact TT|exact B|exact Prefix|exact St|exact Body|now apply KScope].
  - eapply config_well_typed; eauto with core2.
Qed.

Lemma advance_sound : forall c, well_typed c -> safe (advance c).
Proof.
  intros [T M I C c stack] [TT [P [F [r [Base [HM [Ctrl Stack]]]]]]].
  destruct Ctrl; eauto using run_sound, compute_sound, deliver_sound, finish_sound, arguments_sound.
Qed.

Theorem progress : forall c, well_typed c ->
    (exists M, advance c = Done M) \/ (exists c', step c c').
Proof.
  intros c T. pose proof (advance_sound _ T) as H.
  destruct (advance c) eqn:E; cbn [safe] in H; [right; now exists c0|left; eauto|contradiction].
Qed.

Theorem preservation : forall c c', well_typed c -> step c c' -> well_typed c'.
Proof. intros c c' T E. pose proof (advance_sound _ T) as H. unfold step in E. now rewrite E in H. Qed.

Theorem core2_safety : forall initial reachable,
    well_typed initial -> reaches initial reachable ->
    well_typed reachable /\
    ((exists M, advance reachable = Done M) \/ (exists next, step reachable next)).
Proof.
  intros initial reachable T R. induction R.
  - split; auto using progress.
  - apply IHR. eauto using preservation.
Qed.

(* The mask check never consults a delegation chain. In particular, both a
   write and the acquisition of an exclusive grant use [Change]. *)
Lemma pending_change_disjoint : forall i p L m q,
    (i = Change \/ m = Exclusive) -> clear_of i p L = true ->
    In (m,q) L -> overlaps p q = false.
Proof.
  intros i p L m q Which Clear InMask.
  unfold clear_of in Clear. apply forallb_forall with (x := (m,q)) in Clear; [|exact InMask].
  destruct i, m; simpl in Clear; try now apply negb_true_iff in Clear.
  destruct Which; discriminate.
Qed.

Lemma authorized_pending_disjoint : forall I C i a p via m q,
    (i = Change \/ m = Exclusive) -> authorize I C i a = Some (p,via) ->
    In (m,q) (pending C) -> overlaps p q = false.
Proof.
  intros I C i a p via m q Which Auth InMask.
  destruct (authorize_parts _ _ _ _ _ _ Auth) as [_ Check].
  eapply pending_change_disjoint; eassumption.
Qed.

Lemma moving_pending_disjoint : forall I C p t P F G m q,
    atom_type I C P F (Move p) t G -> In (m,q) (pending C) ->
    overlaps (local I p) q = false.
Proof.
  intros I C p t P F G m q [Check _] InMask.
  eapply pending_change_disjoint; [now left|exact Check|exact InMask].
Qed.

(* Every planned lend both honors the prior activation modes and leaves a
   protection for its physical target, even when named via an older grant. *)
Lemma reserve_footprints : forall I C first seen ps args L gs,
    reserve I C first seen ps args = Some (L,gs) ->
    forall g, In (Some g) gs ->
      clear_of (borrow_intent (grant_mode g)) (target g) seen = true /\
      (In (grant_mode g,target g) L \/ In (Shared,target g) L).
Proof.
  intros I C first seen ps. revert first seen.
  induction ps as [|[pm t] ps IH]; intros first seen [|a args] L gs Plan g Entry;
    cbn [reserve] in Plan; try discriminate.
  - inversion Plan; subst; contradiction.
  - destruct (loan_mode pm) as [m|] eqn:Mode; destruct a; try discriminate.
    { destruct (authorize I C (borrow_intent m) a) as [[p via]|] eqn:Auth; try discriminate.
      destruct (clear_of (borrow_intent m) p seen) eqn:Clear; try discriminate.
      destruct (reserve I C false ((m,p)::seen) ps args) as [[Ls Gs]|] eqn:Rest; try discriminate.
      injection Plan as <- <-. destruct Entry as [Same|Later].
      - injection Same as <-. split; [exact Clear|]. destruct first; [right|left]; now left.
      - destruct (IH _ _ _ _ _ Rest _ Later) as [Both Locks].
        split.
        + now apply andb_true_iff in Both as [_ After].
        + destruct Locks; [left|right]; now right. }
    all: destruct (reserve I C false seen ps args) as [[Ls Gs]|] eqn:Rest; try discriminate;
         injection Plan as <- <-; destruct Entry as [Bad|Later]; [discriminate|]; eauto.
Qed.

Lemma reserve_receiver : forall I C t a ps args L gs,
    reserve I C true [] ((ByMut,t)::ps) (Lend a::args) = Some (L,gs) ->
    exists p via later rest,
      authorize I C Change a = Some (p,via) /\
      L = (Shared,p)::later /\ gs = Some (lend_grant Exclusive p via)::rest /\
      reserve I C false [(Exclusive,p)] ps args = Some (later,rest) /\
      (forall g, In (Some g) rest -> overlaps (target g) p = false).
Proof.
  intros I C t a ps args L gs Plan. cbn [reserve loan_mode borrow_intent] in Plan.
  destruct (authorize I C Change a) as [[p via]|] eqn:Auth; try discriminate.
  cbn [clear_of forallb] in Plan.
  destruct (reserve I C false [(Exclusive,p)] ps args) as [[later rest]|] eqn:Rest; try discriminate.
  inversion Plan; subst L gs. exists p, via, later, rest. repeat split; auto.
  intros g Entry. destruct (reserve_footprints _ _ _ _ _ _ _ _ Rest _ Entry) as [Clear _].
  eapply pending_change_disjoint; [now right|exact Clear|now left].
Qed.

Lemma overlap_subplace : forall p q fs,
    overlaps (subplace p fs) q = true -> overlaps p q = true.
Proof.
  intros [n xs] [k ys] fs. unfold overlaps, subplace; simpl.
  intros E. apply andb_true_iff in E as [Local Path]. rewrite Local. simpl.
  revert ys Path. induction xs as [|x xs IH]; intros [|y ys] Path; simpl in *; auto.
  destruct x,y; simpl in *; auto.
Qed.

Lemma clear_subplace : forall i p L fs,
    clear_of i p L = true -> clear_of i (subplace p fs) L = true.
Proof.
  unfold clear_of. intros i p L fs Clear. apply forallb_forall. intros [m q] InMask.
  pose proof (proj1 (forallb_forall _ _) Clear _ InMask) as Before.
  destruct i,m; try reflexivity; apply negb_true_iff; apply negb_true_iff in Before;
    destruct (overlaps (subplace p fs) q) eqn:H; try reflexivity; apply overlap_subplace in H; congruence.
Qed.

Lemma authorized_via_field : forall I C i n p via fs,
    authorize I C i (Via n []) = Some (p,via) ->
    authorize I C i (Via n fs) = Some (subplace p fs,via).
Proof.
  intros I C i n p via fs Auth.
  destruct (authorize_parts _ _ _ _ _ _ Auth) as [Raw Guard].
  unfold Core1.authorize in Raw. destruct (lookup_grant (granted C) n) as [[k g]|] eqn:Name;
    try discriminate.
  assert (Root : subplace (target g) [] = target g).
  { destruct (target g) as [j fields]. unfold subplace. cbn. now rewrite app_nil_r. }
  rewrite Root in Raw. destruct (_ && _) eqn:Permit; try discriminate.
  inversion Raw; subst p via. apply andb_true_iff in Permit as [Use Clear].
  unfold authorize. cbn [Core1.authorize]. rewrite Name, Use.
  unfold permit in Clear |- *. rewrite (clear_subplace _ _ _ fs Clear). cbn [andb]. rewrite (clear_subplace _ _ _ fs Guard).
  reflexivity.
Qed.

Lemma ready_at_append : forall P F p t,
    ready_at P p t -> ready_at (P++F) p t.
Proof.
  intros P F [n fs] t [a [E [Ready Shape]]]. exists a. repeat split; auto.
  unfold get in *. simpl in *. destruct (nth_error P n) eqn:Nth; try discriminate.
  now rewrite nth_error_app1; [rewrite Nth|apply nth_error_Some; rewrite Nth].
Qed.

Lemma fresh_pending : forall L bound i p,
    Forall (fun guard => fst (snd guard) < bound) L -> bound <= fst p -> clear_of i p L = true.
Proof.
  intros L bound i [n fs] Bound Fresh. apply forallb_forall. intros [m [q qs]] Entry.
  pose proof (proj1 (Forall_forall _ _) Bound _ Entry) as Below. cbn in Below, Fresh.
  assert (Ne : n <> q) by (intros ->; exact (Nat.lt_irrefl _ (Nat.lt_le_trans _ _ _ Below Fresh))).
  apply Nat.eqb_neq in Ne. destruct i,m; try reflexivity; unfold overlaps; simpl; now rewrite Ne.
Qed.

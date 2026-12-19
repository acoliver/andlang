From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphCall.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Soundness.
Import ListNotations Core1 Core2.

(* Two installed grants conflict only if one is exclusive and their targets
   overlap. Callers establish this for each activation; it is what lets a
   callee lend two of its borrowed parameters onward in the same call. *)
Definition grant_compat (a b : grant) := compat (grant_mode a, target a) (grant_mode b, target b).
Definition disjoint_grants (gs : list (option grant)) :=
  forall i j a b, i <> j -> nth_error gs i = Some (Some a) -> nth_error gs j = Some (Some b) ->
    grant_compat a b = true.

Lemma path_overlap_sym (xs ys : path) : path_overlap xs ys = path_overlap ys xs.
Proof.
  revert ys. induction xs as [|a xs IH]; intros [|b ys].
  - reflexivity.
  - destruct b; reflexivity.
  - destruct a; reflexivity.
  - destruct a, b; cbn [path_overlap]; auto.
Qed.

Lemma overlaps_sym p q : overlaps p q = overlaps q p.
Proof.
  destruct p as [n xs], q as [k ys]. unfold overlaps. cbn [fst snd].
  now rewrite Nat.eqb_sym, path_overlap_sym.
Qed.

Lemma compat_sym x y : compat x y = compat y x.
Proof.
  destruct x as [[] p], y as [[] q]; unfold compat; cbn [clear_of forallb fst snd borrow_intent];
    rewrite ?andb_true_r; try reflexivity; now rewrite (overlaps_sym p q).
Qed.

Lemma reserve_compat I C first seen ps args L gs :
  reserve I C first seen ps args = Some (L,gs) ->
  forall i j a b, i < j -> nth_error gs i = Some (Some a) -> nth_error gs j = Some (Some b) ->
    grant_compat b a = true.
Proof.
  revert first seen args L gs. induction ps as [|[pm t] ps IH];
    intros first seen [|arg args] L gs Plan i j a b Lt Gi Gj; cbn [reserve] in Plan;
    try discriminate.
  - injection Plan as <- <-. destruct i; discriminate.
  - destruct (loan_mode pm) as [m|]; destruct arg as [src|loc|v|e]; try discriminate.
    { destruct (authorize I C (borrow_intent m) src) as [[p via]|]; [|discriminate].
      destruct (clear_of (borrow_intent m) p seen); [|discriminate].
      destruct (reserve I C false ((m,p)::seen) ps args) as [[locks rest]|] eqn:R;
        [|discriminate]. injection Plan as <- <-.
      destruct i as [|i], j as [|j]; [lia| |lia|].
      - cbn in Gi, Gj. injection Gi as <-. apply nth_error_In in Gj.
        destruct (Core2Soundness.reserve_footprints _ _ _ _ _ _ _ _ R _ Gj) as [Clear _].
        unfold grant_compat, compat. cbn [fst snd lend_grant grant_mode target].
        cbn [clear_of forallb] in Clear |- *. apply andb_true_iff in Clear as [H _].
        now rewrite H.
      - cbn in Gi, Gj. apply (IH _ _ _ _ _ R i j); auto; lia. }
    all: destruct (reserve I C false seen ps args) as [[locks rest]|] eqn:R; try discriminate;
      injection Plan as <- <-; destruct i as [|i], j as [|j]; try lia; try discriminate;
      cbn in Gi, Gj; apply (IH _ _ _ _ _ R i j); auto; lia.
Qed.

Theorem reserve_disjoint I C first seen ps args L gs :
  reserve I C first seen ps args = Some (L,gs) -> disjoint_grants gs.
Proof.
  intros Plan i j a b Ne Gi Gj. destruct (Nat.lt_ge_cases i j) as [Lt|Ge].
  - unfold grant_compat. rewrite compat_sym. exact (reserve_compat _ _ _ _ _ _ _ _ Plan _ _ _ _ Lt Gi Gj).
  - exact (reserve_compat _ _ _ _ _ _ _ _ Plan j i b a ltac:(lia) Gj Gi).
Qed.

Lemma lookup_installed C gs n g : nth_error gs n = Some (Some g) ->
  lookup_grant (granted (callee_scope C gs)) n =
    Some (length (active (granted C)) + length (somes (firstn n gs)), g).
Proof.
  intros Gn. set (A := active (granted C)).
  destruct (install_name (length A) gs n g Gn) as [Name Live].
  unfold lookup_grant. cbn [granted callee_scope]. unfold Core1.callee_scope. fold A.
  pose proof (install_live (length A) gs) as L.
  destruct (install (length A) gs) as [live ns]. cbn [fst snd] in L, Name. subst live.
  cbn [names active]. rewrite Name. cbn [option_map].
  rewrite nth_error_app2 by lia.
  replace (length A + length (somes (firstn n gs)) - length A) with (length (somes (firstn n gs)))
    by lia.
  now rewrite Live.
Qed.

(* Entry authorization of a borrowed parameter, with the grant itself. *)
Lemma param_grant P c d gs n pm t m :
  inputs_ok P c d gs -> nth_error (parameters d) n = Some (pm,t) -> loan_mode pm = Some m ->
  exists g, nth_error gs n = Some (Some g) /\ grant_mode g = m /\
    lookup_grant (granted (callee_scope c gs)) n =
      Some (length (active (granted c)) + length (somes (firstn n gs)), g) /\
    authorize (callee_layout (length P) d) (callee_scope c gs) (borrow_intent m) (Via n []) =
      Some (target g, length (active (granted c)) + length (somes (firstn n gs)) :: ancestors g) /\
    Core1Typing.ready_at P (target g) t.
Proof.
  intros [_ [_ Inputs]] Formal Mode.
  destruct (Inputs n pm t m Formal Mode) as [g [via [Gn [Gm [Auth Ready]]]]].
  pose proof (lookup_installed c gs n g Gn) as Look.
  exists g. repeat split; try assumption.
  unfold authorize, Core1.authorize in *. rewrite Look in Auth |- *.
  destruct (_ && _) eqn:A1; [|discriminate].
  destruct (clear_of _ _ _) eqn:A2; [|discriminate].
  injection Auth as E <-. now rewrite subplace_nil.
Qed.

Lemma compat_value m p m' q :
  compat (m,p) (m',q) = match m, m' with Shared, Shared => true | _, _ => negb (overlaps p q) end.
Proof. destruct m, m'; unfold compat; cbn; now rewrite ?andb_true_r. Qed.

Lemma no_overlap_sub p q fs fs' :
  overlaps p q = false -> overlaps (subplace p fs) (subplace q fs') = false.
Proof.
  intros No. destruct (overlaps (subplace p fs) (subplace q fs')) eqn:E; [|reflexivity].
  apply Core2Soundness.overlap_subplace in E. rewrite overlaps_sym in E.
  apply Core2Soundness.overlap_subplace in E. rewrite overlaps_sym in E. congruence.
Qed.

Lemma path_overlap_app xs a b : path_overlap (xs ++ a) (xs ++ b) = path_overlap a b.
Proof. induction xs as [|x xs IH]; [reflexivity|]. destruct x; exact IH. Qed.

Lemma overlaps_sub t fs fs' : overlaps (subplace t fs) (subplace t fs') = overlaps (0,fs) (0,fs').
Proof.
  destruct t as [n xs]. unfold overlaps, subplace. cbn [fst snd].
  now rewrite !Nat.eqb_refl, path_overlap_app.
Qed.

Lemma overlaps_apart p q : fst p <> fst q -> overlaps p q = false.
Proof. intro Ne. unfold overlaps. apply Nat.eqb_neq in Ne. now rewrite Ne. Qed.

Inductive src := Loc (q : place) | Par (n : nat) (fs : path).

Definition rplace I C s :=
  match s with
  | Loc q => local I q
  | Par n fs => match lookup_grant (granted C) n with
                | Some (_,g) => subplace (target g) fs | None => (0,[]) end
  end.
Definition rvia C s :=
  match s with
  | Loc _ => []
  | Par n _ => match lookup_grant (granted C) n with Some (k,g) => k :: ancestors g | None => [] end
  end.
Definition rgrant I C (x : mode * src) := lend_grant (fst x) (rplace I C (snd x)) (rvia C (snd x)).
Definition realG I C (gs : list (option (mode * src))) := map (option_map (rgrant I C)) gs.
Definition realL I C (L : list (mode * src)) := map (fun x => (fst x, rplace I C (snd x))) L.

(* A forwarded lend must not ask for more than its parameter holds. *)
Definition valid d0 (x : mode * src) :=
  match snd x with
  | Loc _ => true
  | Par n _ =>
      match nth_error (parameters d0) n with
      | Some (pn,_) => match loan_mode pn with
                       | Some mn => may_use (borrow_intent (fst x)) mn | None => false end
      | None => false
      end
  end.

(* Locals and caller places never meet; lends of one parameter compare
   their paths; distinct parameters rely on the activation's disjointness. *)
Definition compat_src (x y : mode * src) :=
  match snd x, snd y with
  | Loc q, Loc q' => compat (fst x, q) (fst y, q')
  | Par n fs, Par n' fs' => if Nat.eqb n n' then compat (fst x, (0,fs)) (fst y, (0,fs')) else true
  | _, _ => true
  end.

Lemma valid_par d0 m n fs : valid d0 (m, Par n fs) = true ->
  exists pn tn mn, nth_error (parameters d0) n = Some (pn,tn) /\ loan_mode pn = Some mn /\
    may_use (borrow_intent m) mn = true.
Proof.
  unfold valid. cbn [snd fst]. destruct (nth_error (parameters d0) n) as [[pn tn]|]; [|discriminate].
  destruct (loan_mode pn) as [mn|] eqn:Mode; [|discriminate]. intro U. now exists pn, tn, mn.
Qed.

Section Real.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Let I := callee_layout (length P) d0.
Let C := callee_scope c gs0.

Lemma par_place m n fs : valid d0 (m, Par n fs) = true ->
  exists g, nth_error gs0 n = Some (Some g) /\
    rplace I C (Par n fs) = subplace (target g) fs /\
    rvia C (Par n fs) = length (active (granted c)) + length (somes (firstn n gs0)) :: ancestors g /\
    fst (target g) < length P /\
    may_use (borrow_intent m) (grant_mode g) = true /\
    authorize I C (borrow_intent m) (Via n fs) = Some (subplace (target g) fs, rvia C (Par n fs)).
Proof.
  intro V. destruct (valid_par _ _ _ _ V) as [pn [tn [mn [Formal [Mode Use]]]]].
  destruct (param_grant P c d0 gs0 n pn tn mn Inputs Formal Mode)
    as [g [Gn [Gm [Look [Auth [a [Get _]]]]]]].
  exists g. unfold C, I in *. cbn [rplace rvia]. rewrite Look. repeat split; try assumption.
  - destruct (target g) as [j xs]. unfold get in Get. cbn in Get |- *.
    apply nth_error_Some. destruct (nth_error P j); congruence.
  - now rewrite Gm.
  - apply (Core2Soundness.authorized_via_field _ _ _ _ _ _ fs) in Auth.
    destruct m, mn; try discriminate; try exact Auth. exact (read_from_change _ _ _ _ Auth).
Qed.

Lemma local_place q : length P <= fst (rplace I C (Loc q)).
Proof. destruct q. cbn. lia. Qed.

Theorem compat_real x y : valid d0 x = true -> valid d0 y = true -> compat_src x y = true ->
  compat (fst x, rplace I C (snd x)) (fst y, rplace I C (snd y)) = true.
Proof.
  destruct x as [m [q|n fs]], y as [m' [q'|n' fs']]; cbn [fst snd compat_src]; intros Vx Vy Cs.
  - cbn [rplace]. unfold compat in *. cbn [fst snd] in *.
    change [(m', local I q')] with (shiftL I [(m',q')]). rewrite clear_shift. exact Cs.
  - destruct (par_place _ _ _ Vy) as [g [_ [-> [_ [Below _]]]]].
    rewrite compat_value, overlaps_apart; [destruct m, m'; reflexivity|].
    pose proof (local_place q). destruct (target g). cbn in *. lia.
  - destruct (par_place _ _ _ Vx) as [g [_ [-> [_ [Below _]]]]].
    rewrite compat_value, overlaps_apart; [destruct m, m'; reflexivity|].
    pose proof (local_place q'). destruct (target g). cbn in *. lia.
  - destruct (par_place _ _ _ Vx) as [g [Gn [-> [_ [_ [Ux _]]]]]].
    destruct (par_place _ _ _ Vy) as [h [Hn [-> [_ [_ [Uy _]]]]]].
    destruct (Nat.eqb_spec n n') as [<-|Ne].
    + rewrite Gn in Hn. injection Hn as <-. rewrite !compat_value, overlaps_sub.
      rewrite compat_value in Cs. exact Cs.
    + pose proof (Disjoint n n' g h Ne Gn Hn) as Gc. unfold grant_compat in Gc.
      rewrite compat_value in Gc |- *.
      destruct m, m'; try reflexivity;
        destruct (grant_mode g), (grant_mode h); try discriminate;
        apply negb_true_iff in Gc; apply negb_true_iff; now apply no_overlap_sub.
Qed.
End Real.

Definition source (a : access) := match a with Owner q => Loc q | Via n fs => Par n fs end.
Definition lend_ok d0 m (a : access) :=
  match a with Owner q => local_usable (callee_layout 0 d0) (borrow_intent m) q | Via _ _ => true end.

Fixpoint sym_reserve2 (d0 : definition) (first : bool) (seen : list (mode * src)) (ps : formals)
    (args : list argument) : option (list (mode * src) * list (option (mode * src))) :=
  match ps, args with
  | [], [] => Some ([], [])
  | (pm,_) :: ps', a :: args' =>
      match loan_mode pm, a with
      | Some m, Lend acc =>
          if lend_ok d0 m acc && valid d0 (m, source acc) &&
             forallb (compat_src (m, source acc)) seen then
            match sym_reserve2 d0 false ((m, source acc) :: seen) ps' args' with
            | Some (L,gs) => Some ((pending_mode first m, source acc) :: L, Some (m, source acc) :: gs)
            | None => None
            end
          else None
      | None, TakeMove _ | None, TakeLiteral _ =>
          match sym_reserve2 d0 false seen ps' args' with
          | Some (L,gs) => Some (L, None :: gs)
          | None => None
          end
      | _, _ => None
      end
  | _, _ => None
  end.

Lemma clear_each i p L : (forall y, In y L -> clear_of i p [y] = true) -> clear_of i p L = true.
Proof.
  intro H. unfold clear_of. apply forallb_forall. intros y Iny. specialize (H y Iny).
  unfold clear_of in H. cbn [forallb] in H. now rewrite andb_true_r in H.
Qed.

Lemma valid_pending d0 first m s : valid d0 (m,s) = true -> valid d0 (pending_mode first m, s) = true.
Proof.
  destruct first; [|easy]. unfold valid. cbn [snd fst].
  destruct s; [reflexivity|]. destruct (nth_error _ _) as [[pn tn]|]; [|easy].
  destruct (loan_mode pn); [|easy]. intros _. reflexivity.
Qed.

Section Reserve.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Let I := callee_layout (length P) d0.
Let C := callee_scope c gs0.

Lemma lend_real m a : lend_ok d0 m a = true -> valid d0 (m, source a) = true ->
  authorize I C (borrow_intent m) a =
    Some (rplace I C (source a), rvia C (source a)).
Proof.
  destruct a as [q|n fs]; cbn [lend_ok source]; intros Ok V.
  - exact (local_access P c d0 gs0 (borrow_intent m) q Inputs Ok).
  - destruct (par_place P c d0 gs0 Inputs m n fs V) as [g [_ [Pl [_ [_ [_ Auth]]]]]].
    fold I C in Pl, Auth. rewrite Pl. exact Auth.
Qed.

Theorem reserve_real first seen ps args L gs :
  Forall (fun x => valid d0 x = true) seen ->
  sym_reserve2 d0 first seen ps args = Some (L,gs) ->
  reserve I C first (realL I C seen) ps args = Some (realL I C L, realG I C gs) /\
  Forall (fun x => valid d0 x = true) L.
Proof.
  revert first seen args L gs.
  induction ps as [|[pm t] ps IH]; intros first seen [|a args] L gs Seen Plan;
    cbn [sym_reserve2] in Plan; try discriminate.
  - injection Plan as <- <-. split; [reflexivity|constructor].
  - destruct (loan_mode pm) as [m|] eqn:Mode; destruct a as [acc|q|v|e]; try discriminate.
    + destruct (lend_ok d0 m acc && valid d0 (m, source acc) &&
                forallb (compat_src (m, source acc)) seen) eqn:Ok; [|discriminate].
      rewrite !andb_true_iff in Ok. destruct Ok as [[Lend V] Cs].
      rewrite forallb_forall in Cs.
      destruct (sym_reserve2 d0 false ((m, source acc) :: seen) ps args) as [[L' gs']|] eqn:Rest;
        [|discriminate].
      injection Plan as <- <-.
      destruct (IH false ((m, source acc) :: seen) args L' gs' (Forall_cons _ V Seen) Rest)
        as [R Vs].
      split; [|constructor; [now apply valid_pending|exact Vs]].
      cbn [reserve]. rewrite Mode, (lend_real m acc Lend V).
      assert (Clear : clear_of (borrow_intent m) (rplace I C (source acc)) (realL I C seen) = true).
      { apply clear_each. intros y Iny. unfold realL in Iny.
        apply in_map_iff in Iny as [[m' s'] [<- In']].
        pose proof (proj1 (Forall_forall _ _) Seen _ In') as V'.
        exact (compat_real P c d0 gs0 Inputs Disjoint (m, source acc) (m',s') V V' (Cs _ In')). }
      rewrite Clear. change ((m, rplace I C (source acc)) :: realL I C seen)
        with (realL I C ((m, source acc) :: seen)). rewrite R. reflexivity.
    + destruct (sym_reserve2 d0 false seen ps args) as [[L' gs']|] eqn:Rest; [|discriminate].
      injection Plan as <- <-. destruct (IH false seen args L' gs' Seen Rest) as [R Vs].
      split; [|exact Vs]. cbn [reserve]. rewrite Mode, R. reflexivity.
    + destruct (sym_reserve2 d0 false seen ps args) as [[L' gs']|] eqn:Rest; [|discriminate].
      injection Plan as <- <-. destruct (IH false seen args L' gs' Seen Rest) as [R Vs].
      split; [|exact Vs]. cbn [reserve]. rewrite Mode, R. reflexivity.
Qed.
End Reserve.

Lemma exclusions_more L skip x n i p :
  clear_of i p (exclusions L skip n) = true -> clear_of i p (exclusions L (x :: skip) n) = true.
Proof.
  revert n. induction L as [|h L IH]; intros n H; [reflexivity|]. cbn [exclusions] in *.
  rewrite clear_app in *. apply andb_true_iff in H as [Here Rest].
  rewrite (IH _ Rest), andb_true_r. cbn [existsb].
  destruct (Nat.eqb n x); [reflexivity|]. cbn [orb]. exact Here.
Qed.

Lemma exclusions_skip_in live skip s n i p : In s skip ->
  (forall j h, n + j <> s -> nth_error live j = Some h -> clear_of i p (footprint h) = true) ->
  clear_of i p (exclusions live skip n) = true.
Proof.
  intros Ins. revert n. induction live as [|h live IH]; intros n H; [reflexivity|].
  cbn [exclusions]. rewrite clear_app, andb_true_iff. split.
  - destruct (existsb (Nat.eqb n) skip) eqn:E; [reflexivity|].
    apply (H 0); [|reflexivity]. intro Eq. rewrite Nat.add_0_r in Eq. subst s.
    assert (T : existsb (Nat.eqb n) skip = true) by (apply existsb_exists; exists n; split;
      [exact Ins|apply Nat.eqb_refl]). congruence.
  - apply IH. intros j h' Ne E. apply (H (S j)); [lia|exact E].
Qed.

Lemma somes_index {A} (l : list (option A)) j a : nth_error (somes l) j = Some a ->
  exists i, nth_error l i = Some (Some a) /\ length (somes (firstn i l)) = j.
Proof.
  revert j. induction l as [|[x|] l IH]; intros j E; [destruct j; discriminate| |].
  - destruct j as [|j]; cbn in E.
    + injection E as <-. now exists 0.
    + destruct (IH j E) as [i [Ei Li]]. exists (S i). cbn. auto.
  - destruct (IH j E) as [i [Ei Li]]. exists (S i). cbn. auto.
Qed.

Lemma disjoint_somes gs j1 j2 a b : disjoint_grants gs -> j1 <> j2 ->
  nth_error (somes gs) j1 = Some a -> nth_error (somes gs) j2 = Some b -> grant_compat a b = true.
Proof.
  intros Dis Ne E1 E2. destruct (somes_index _ _ _ E1) as [i1 [G1 L1]].
  destruct (somes_index _ _ _ E2) as [i2 [G2 L2]].
  apply (Dis i1 i2); [intros ->; congruence|exact G1|exact G2].
Qed.

Lemma auth_permit I C0 i n fs p via :
  Core1.authorize I C0 i (Via n fs) = Some (p,via) ->
  exists k g, lookup_grant C0 n = Some (k,g) /\ via = k :: ancestors g /\ permit C0 i p via = true.
Proof.
  cbn [Core1.authorize]. destruct (lookup_grant C0 n) as [[k g]|]; [|discriminate].
  destruct (may_use i (grant_mode g) && permit C0 i (subplace (target g) fs) (k :: ancestors g))
    eqn:Ok; [|discriminate].
  intro E. injection E as <- <-. apply andb_true_iff in Ok as [_ Pm]. eauto.
Qed.

Definition ready_src d0 G s t :=
  match s with
  | Loc q => ready_b G q t
  | Par n fs => match nth_error (parameters d0) n with
                | Some (_,tn) => match get_fields tn fs with Some u => shape_eqb u t | None => false end
                | None => false
                end
  end.

Fixpoint aligned2 d0 (G : facts) (ps : formals) (gs : list (option (mode * src))) : bool :=
  match ps, gs with
  | [], [] => true
  | (pm,t) :: ps', o :: gs' =>
      match loan_mode pm, o with
      | None, None => true
      | Some m, Some (m',s) => mode_eqb m m' && valid d0 (m',s) && ready_src d0 G s t
      | _, _ => false
      end && aligned2 d0 G ps' gs'
  | _, _ => false
  end.

Lemma aligned2_spec d0 G ps gs n pm t m : aligned2 d0 G ps gs = true ->
  nth_error ps n = Some (pm,t) -> loan_mode pm = Some m ->
  exists s, nth_error gs n = Some (Some (m,s)) /\ valid d0 (m,s) = true /\ ready_src d0 G s t = true.
Proof.
  revert ps gs. induction n as [|n IH]; intros [|[pm' t'] ps] [|o gs] Al E Mode;
    try discriminate; cbn [aligned2] in Al; apply andb_true_iff in Al as [Here Rest].
  - injection E as -> ->. rewrite Mode in Here. destruct o as [[m' s]|]; [|discriminate].
    rewrite !andb_true_iff in Here. destruct Here as [[Me V] R].
    destruct m, m'; try discriminate; exists s; auto.
  - exact (IH ps gs Rest E Mode).
Qed.

Lemma somes_in {A} (l : list (option A)) x : In x (somes l) -> In (Some x) l.
Proof. induction l as [|[y|] l IH]; cbn; intuition congruence. Qed.

Lemma aligned2_in d0 G ps gs m s : aligned2 d0 G ps gs = true -> In (Some (m,s)) gs ->
  valid d0 (m,s) = true /\ exists t, ready_src d0 G s t = true.
Proof.
  revert gs. induction ps as [|[pm t] ps IH]; intros [|o gs] Al Ins; try discriminate;
    [destruct Ins|]. cbn [aligned2] in Al. apply andb_true_iff in Al as [Here Rest].
  destruct Ins as [E|Ins]; [subst o|exact (IH gs Rest Ins)].
  destruct (loan_mode pm); [|discriminate]. rewrite !andb_true_iff in Here.
  destruct Here as [[_ V] R]. split; [exact V|now exists t].
Qed.

Lemma ready_b_bound G q t : ready_b G q t = true -> fst q < length G.
Proof.
  unfold ready_b. destruct q as [k fs]. destruct (get G (k,fs)) eqn:Get; [|discriminate].
  intros _. unfold get in Get. cbn in *. apply nth_error_Some. destruct (nth_error G k); congruence.
Qed.

Section Inputs2.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Let I := callee_layout (length P) d0.
Let C := callee_scope c gs0.

Lemma rplace_bound G m s : valid d0 (m,s) = true -> (exists t, ready_src d0 G s t = true) ->
  fst (rplace I C s) < length (P ++ G).
Proof.
  intros V [t R]. rewrite length_app. destruct s as [q|n fs].
  - cbn [ready_src] in R. apply ready_b_bound in R. destruct q. cbn in *. lia.
  - destruct (par_place P c d0 gs0 Inputs m n fs V) as [g [_ [Pl [_ [Below _]]]]].
    fold I C in Pl. rewrite Pl. destruct (target g). cbn in *. lia.
Qed.

(* The entry authorization of the source, for every caller. *)
Lemma source_clear m s :
  valid d0 (m,s) = true ->
  clear_of (borrow_intent m) (rplace I C s) (exclusions (active (granted C)) (rvia C s) 0) = true /\
  clear_of (borrow_intent m) (rplace I C s) (pending C) = true.
Proof.
  intro V. pose proof Inputs as [Bounded [Pending _]].
  destruct s as [q|n fs].
  - assert (Fresh : length P <= fst (rplace I C (Loc q))) by apply local_place.
    split; [apply (Core2Soundness.fresh_pending _ _ _ _ (exclusions_bounded _ _ _ _ Bounded) Fresh)|].
    exact (Core2Soundness.fresh_pending _ _ _ _ Pending Fresh).
  - destruct (par_place P c d0 gs0 Inputs m n fs V) as [g [_ [Pl [_ [_ [_ Auth]]]]]].
    fold I C in Pl, Auth. rewrite Pl.
    destruct (Core2Soundness.authorize_parts _ _ _ _ _ _ Auth) as [Raw Pend].
    split; [|exact Pend].
    destruct (auth_permit _ _ _ _ _ _ _ Raw) as [k [g' [_ [Via Pm]]]].
    unfold permit in Pm. exact Pm.
Qed.

Theorem sym_inputs2_sound d G gs :
  disjoint_grants (realG I C gs) -> aligned2 d0 G (parameters d) gs = true ->
  inputs_ok (P ++ G) C d (realG I C gs).
Proof.
  intros DisR Al. pose proof Inputs as [Bounded [Pending _]]. set (A := active (granted C)).
  assert (Live : fst (install (length A) (realG I C gs)) = map (rgrant I C) (somes gs)).
  { rewrite install_live. unfold realG. apply somes_map. }
  split; [|split].
  - unfold Core1Typing.scope_bounded. cbn [granted callee_scope]. unfold Core1.callee_scope.
    fold A. destruct (install (length A) (realG I C gs)) as [live ns] eqn:Inst.
    cbn [fst] in Live. subst live. cbn [active]. apply Forall_app. split.
    + eapply Forall_impl; [|exact Bounded]. intros g' H. eapply Forall_impl; [|exact H].
      intros guard Lt'. cbv beta in *. rewrite length_app. lia.
    + apply Forall_forall. intros g' Ing. apply in_map_iff in Ing as [[m s] [<- Ins]].
      apply somes_in in Ins.
      destruct (aligned2_in _ _ _ _ _ _ Al Ins) as [V R].
      constructor; [|constructor]. exact (rplace_bound G m s V R).
  - eapply Forall_impl; [|exact Pending]. intros guard Lt'. cbv beta in *. rewrite length_app. lia.
  - intros j pm t m Formal Mode.
    destruct (aligned2_spec _ _ _ _ _ _ _ _ Al Formal Mode) as [s [Gj [V R]]].
    set (rg := rgrant I C (m,s)).
    assert (Gj' : nth_error (realG I C gs) j = Some (Some rg)).
    { unfold realG. now rewrite nth_error_map, Gj. }
    pose proof (lookup_installed C (realG I C gs) j rg Gj') as Look. fold A in Look.
    set (cnt := length (somes (firstn j (realG I C gs)))) in Look.
    destruct (install_name (length A) _ _ _ Gj') as [_ Self]. fold cnt in Self.
    exists rg, (length A + cnt :: rvia C s). split; [exact Gj'|]. split; [reflexivity|].
    destruct (source_clear m s V) as [Outer Pend].
    split.
    + unfold Core2.authorize, Core1.authorize. rewrite Look.
      cbn [rg rgrant lend_grant grant_mode target ancestors fst snd].
      rewrite subplace_nil, may_use_own. cbn [andb].
      unfold permit. cbn [granted callee_scope]. unfold Core1.callee_scope. fold A.
      destruct (install (length A) (realG I C gs)) as [live ns] eqn:Inst.
      cbn [fst] in Live. subst live. cbn [active].
      rewrite exclusions_app, clear_app, (exclusions_more _ _ _ _ _ _ Outer). cbn [andb].
      change (pending (callee_scope C (realG I C gs))) with (pending C).
      rewrite (exclusions_skip_in _ _ (length A + cnt)); [now rewrite Pend|now left|].
      intros j' h Ne E. rewrite <- somes_map in E. change (map _ (somes gs)) with
        (somes (realG I C gs)) in E.
      assert (Ne' : j' <> cnt) by lia.
      pose proof (disjoint_somes _ cnt j' rg h DisR (not_eq_sym Ne') Self E) as Gc.
      unfold grant_compat in Gc. unfold rgrant in E.
      apply somes_index in E as [i [Ei _]]. unfold realG in Ei. rewrite nth_error_map in Ei.
      destruct (nth_error gs i) as [[[m' s']|]|]; try discriminate.
      injection Ei as <-. cbn [rgrant lend_grant footprint grant_mode target fst snd] in Gc |- *.
      exact Gc.
    + cbn [rg rgrant lend_grant target fst snd]. destruct s as [q|n fs].
      * cbn [ready_src] in R. unfold ready_b in R. destruct (get G q) as [x|] eqn:Get; [|discriminate].
        apply andb_true_iff in R as [Rd Sh]. apply shape_eqb_spec in Sh.
        exists x. split; [|split; [now apply ready_treeb_spec|exact Sh]].
        cbn [rplace]. rewrite (Core1Soundness.get_local_base I P G q eq_refl). exact Get.
      * destruct (valid_par _ _ _ _ V) as [pn [tn [mn [Fn [Mn _]]]]].
        cbn [ready_src] in R. rewrite Fn in R.
        destruct (get_fields tn fs) as [u|] eqn:Path; [|discriminate]. apply shape_eqb_spec in R.
        subst u.
        destruct (param_access P c d0 gs0 n fs pn tn mn t Inputs Fn Mn Path) as [p [via [b [A1 Reach]]]].
        assert (Vm : valid d0 (mn, Par n fs) = true).
        { unfold valid. cbn [snd fst]. rewrite Fn, Mn. apply may_use_own. }
        destruct (par_place P c d0 gs0 Inputs mn n fs Vm) as [g [_ [Pl [_ [_ [_ A2]]]]]].
        fold I C in Pl, A2, A1. rewrite A1 in A2. injection A2 as Ep _. rewrite Pl, <- Ep.
        destruct (Reach G) as [Get [Rd Sh]]. exists b. auto.
Qed.
End Inputs2.

Definition locs (L : list (mode * src)) : loans :=
  flat_map (fun x => match snd x with Loc q => [(fst x,q)] | Par _ _ => [] end) L.

Definition arg_atom2 (d : definition) (S : list (mode * src)) (G : facts) (e : expr) :=
  match e with
  | Lit _ => sym_atom d G e
  | Move q => if clear_of Change q (locs S) then sym_atom d G e else None
  | _ => None
  end.

Section Arg2.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Let I := callee_layout (length P) d0.
Let C := callee_scope c gs0.

Lemma clear_real_local q L : Forall (fun x => valid d0 x = true) L ->
  clear_of Change q (locs L) = true -> clear_of Change (local I q) (realL I C L) = true.
Proof.
  intros V Cl. induction L as [|[m s] L IH]; [reflexivity|].
  inversion V as [|? ? Vx VL]; subst.
  change (realL I C ((m,s) :: L)) with ([(m, rplace I C s)] ++ realL I C L).
  rewrite clear_app, andb_true_iff. destruct s as [q'|n fs].
  - change (locs ((m, Loc q') :: L)) with ([(m,q')] ++ locs L) in Cl.
    rewrite clear_app, andb_true_iff in Cl. destruct Cl as [Here Rest].
    split; [|exact (IH VL Rest)].
    pose proof (clear_shift I Change q [(m,q')]) as E. rewrite Here in E. exact E.
  - change (locs ((m, Par n fs) :: L)) with (locs L) in Cl. split; [|exact (IH VL Cl)].
    destruct (par_place P c d0 gs0 Inputs m n fs Vx) as [g [_ [Pl [_ [Below _]]]]].
    fold I C in Pl. rewrite Pl. unfold clear_of. cbn [forallb].
    rewrite overlaps_apart; [destruct m; reflexivity|]. destruct q, (target g). cbn in *. lia.
Qed.

Theorem arg_atom2_sound S G e t G' : Forall (fun x => valid d0 x = true) S ->
  arg_atom2 d0 S G e = Some (t,G') ->
  atom_type I (protect C (realL I C S)) P G e t G'.
Proof.
  intros V Arg. destruct e as [v| |q|]; cbn [arg_atom2] in Arg; try discriminate.
  - destruct (sym_atom_sound _ _ _ _ _ _ _ _ Inputs Arg) as [_ Typed].
    split; [reflexivity|exact Typed].
  - destruct (clear_of Change q (locs S)) eqn:Cl; [|discriminate].
    destruct (sym_atom_sound _ _ _ _ _ _ _ _ Inputs Arg) as [Allowed Typed].
    split; [|exact Typed]. cbn [atom_allowed pending protect] in *.
    rewrite clear_app, (clear_real_local q S V Cl). exact Allowed.
Qed.
End Arg2.

Fixpoint gather_ok2 (d0 : definition) (S : list (mode * src)) (G : facts) (ps : formals)
    (args : list argument) (final : facts -> bool) : bool :=
  match ps, args with
  | [], [] => final G
  | (ByTake,t) :: ps', a :: args' =>
      match owned_argument a with
      | Some (Atom e) =>
          match arg_atom2 d0 S G e with
          | Some (u,G') => shape_eqb u t && gather_ok2 d0 S G' ps' args' final
          | None => false
          end
      | _ => false
      end
  | (_,t) :: ps', Lend _ :: args' => gather_ok2 d0 S G ps' args' final
  | _, _ => false
  end.

(* Every activation this validator creates has pairwise compatible grants,
   so functions may assume it of their own inputs. *)
Import Effects Modular.

Definition disj : domain := fun _ _ _ _ gs _ => disjoint_grants gs.

Definition call3_ok g d0 rows give (G : facts) (fn : nat) (args : list argument) k :=
  match nth_error (CallGraph.functions g) fn with
  | Some (d,_) =>
      match returns d with
      | Owned tr =>
          match sym_reserve2 d0 true [] (parameters d) args with
          | Some (L,gsym) =>
              aligned2 d0 G (parameters d) gsym &&
              gather_ok2 d0 L G (parameters d) args
                (fun G' => aligned2 d0 G' (parameters d) gsym && sinkG give d0 rows k tr G')
          | None => false
          end
      | _ => false
      end
  | None => false
  end.

Definition node3_ok g d0 rows give (r : row) :=
  let '(pc,G) := r in
  match code g pc with
  | Some (Eval (Atom e) k) =>
      match sym_atom d0 G e with Some (t,G') => sinkG give d0 rows k t G' | None => false end
  | Some (Eval (Call fn args) k) => public_sink k && call3_ok g d0 rows give G fn args k
  | _ => false
  end.

Section Frame.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool) (D : domain) (post : spec) (exit : pred).

Definition I3 := callee_layout (length P) d0.
Definition C3 := callee_scope c gs0.
Definition fr3 := CallGraph.Frame I3 C3 [] Live.empty.
Definition hold3 S := CallGraph.Frame I3 (protect C3 (realL I3 C3 S)) [] Live.empty.
Definition final3 d gsym k tr := fun G' => aligned2 d0 G' (parameters d) gsym && sinkG give d0 rows k tr G'.

Inductive inv3 : pred :=
| JAt pc G : In (pc,G) rows -> inv3 (State fr3 stack (CallGraph.At pc)) (P ++ G)
| JAtom e k G t G' : sym_atom d0 G e = Some (t,G') -> sinkG give d0 rows k t G' = true ->
    inv3 (State fr3 stack (CallGraph.Compute (Atom e) k)) (P ++ G)
| JDeliver v k G : sinkG give d0 rows k (shape v) G = true ->
    inv3 (State fr3 stack (CallGraph.Deliver v k)) (P ++ G)
| JReturn v G : give (shape v) G = true ->
    inv3 (State fr3 stack (CallGraph.Unwind (Return v) [])) (P ++ G)
| JCall fn args k G d entry tr L gsym :
    nth_error (CallGraph.functions g) fn = Some (d,entry) -> returns d = Owned tr ->
    sym_reserve2 d0 true [] (parameters d) args = Some (L,gsym) ->
    aligned2 d0 G (parameters d) gsym = true -> gather_ok2 d0 L G (parameters d) args (final3 d gsym k tr) = true ->
    inv3 (State fr3 stack (CallGraph.Compute (Call fn args) k)) (P ++ G)
| JGather d entry done ps args slots k G tr L gsym :
    Forall (fun x => valid d0 x = true) L -> disjoint_grants (realG I3 C3 gsym) ->
    In (d,entry) (CallGraph.functions g) -> returns d = Owned tr -> done ++ ps = parameters d ->
    matches (map Core1Typing.param_fact done) slots ->
    gather_ok2 d0 L G ps args (final3 d gsym k tr) = true ->
    inv3 (State (hold3 L) stack (Gather d entry ps args slots (realG I3 C3 gsym) C3 k)) (P ++ G)
| JArg d entry done t ps args slots k G e u G' tr L gsym :
    Forall (fun x => valid d0 x = true) L -> disjoint_grants (realG I3 C3 gsym) ->
    In (d,entry) (CallGraph.functions g) -> returns d = Owned tr ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    arg_atom2 d0 L G e = Some (u,G') -> u = t ->
    gather_ok2 d0 L G' ps args (final3 d gsym k tr) = true ->
    inv3 (State (hold3 L) stack (CallGraph.Compute (Atom e)
      (Argument d entry ps args slots (realG I3 C3 gsym) C3 k))) (P ++ G)
| JArgVal d entry done t ps args slots k G v tr L gsym :
    Forall (fun x => valid d0 x = true) L -> disjoint_grants (realG I3 C3 gsym) ->
    In (d,entry) (CallGraph.functions g) -> returns d = Owned tr ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    shape v = t -> gather_ok2 d0 L G ps args (final3 d gsym k tr) = true ->
    inv3 (State (hold3 L) stack (CallGraph.Deliver v
      (Argument d entry ps args slots (realG I3 C3 gsym) C3 k))) (P ++ G).
End Frame.

Section Stable.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool) (post : spec) (exit : pred).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Hypothesis Nodes : forallb (node3_ok g d0 rows give) rows = true.
Hypothesis RetH : forall v G X, give (shape v) G = true ->
  checks post (route g disj exit X (return_step (fr3 d0 P c gs0) stack (Return v)) (P ++ G))
    (return_step (fr3 d0 P c gs0) stack (Return v)) (P ++ G).

Abbreviation J := (inv3 g d0 rows P c gs0 stack give).
Abbreviation I := (I3 d0 P).
Abbreviation C := (C3 c gs0).

Theorem frame3_stable : stable g disj post exit J.
Proof.
  intros k F Inv. unfold obligation.
  destruct Inv as [pc G In|e k G t G' Checked Sink|v k G Sink|v G Gv
    |fn args k G d entry tr L gsym Fn Ret Plan Ins Gat
    |d entry done ps args slots k G tr L gsym Lv Dis InF Ret Done Slots Gat
    |d entry done t ps args slots k G e u G' tr L gsym Lv Dis InF Ret Done Slots Arg Eu Gat
    |d entry done t ps args slots k G v tr L gsym Lv Dis InF Ret Done Slots Sv Gat].
  - pose proof (proj1 (forallb_forall _ _) Nodes _ In) as Node. cbn [node3_ok] in Node.
    destruct (code g pc) as [op|] eqn:Code; [|discriminate].
    destruct op; try discriminate. destruct e as [a|fn args].
    + destruct (sym_atom d0 G a) as [[t G']|] eqn:Checked; [|discriminate].
      assert (Step : decode g (State (fr3 d0 P c gs0) stack (CallGraph.At pc)) =
        Next (State (fr3 d0 P c gs0) stack (CallGraph.Compute (Atom a) dst))).
      { unfold decode. cbn [here callers doing]. rewrite Code.
        cbn [dispatch_node node_step]. now rewrite (sinkG_public _ _ _ _ _ _ Node). }
      rewrite Step. cbn [route checks]. econstructor; eassumption.
    + apply andb_true_iff in Node as [Public Call]. unfold call3_ok in Call.
      destruct (nth_error (CallGraph.functions g) fn) as [[d entry]|] eqn:Fn; [|discriminate].
      destruct (returns d) as [tr| |] eqn:Ret; [|discriminate|discriminate].
      destruct (sym_reserve2 d0 true [] (parameters d) args) as [[L gsym]|] eqn:Plan; [|discriminate].
      apply andb_true_iff in Call as [Ins Gat].
      assert (Step : decode g (State (fr3 d0 P c gs0) stack (CallGraph.At pc)) =
        Next (State (fr3 d0 P c gs0) stack (CallGraph.Compute (Call fn args) dst))).
      { unfold decode. cbn [here callers doing]. rewrite Code.
        cbn [dispatch_node node_step]. now rewrite Public. }
      rewrite Step. cbn [route checks]. eapply JCall; eassumption.
  - change (decode g (State (fr3 d0 P c gs0) stack (CallGraph.Compute (Atom e) k))) with
      (ReadAtom I C e (fun v => State (fr3 d0 P c gs0) stack (CallGraph.Deliver v k))).
    cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
    split; [exact (sym_atom_sound _ _ _ _ _ _ _ _ Inputs Checked)|].
    intros v Sv _. apply JDeliver. now rewrite Sv.
  - change (decode g (State (fr3 d0 P c gs0) stack (CallGraph.Deliver v k))) with
      (deliver_step (fr3 d0 P c gs0) stack v k).
    destruct k; cbn [sinkG sink_ok] in Sink; try discriminate; cbn [deliver_step route checks].
    + econstructor. now apply present_in.
    + destruct (sym_write d0 G a (shape v)) as [G'|] eqn:W; [|discriminate].
      exists P, G, G'. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (sym_write_sound _ _ _ _ _ _ _ _ Inputs W)|].
      econstructor. now apply present_in.
    + apply andb_true_iff in Sink as [Sink No]. apply andb_true_iff in Sink as [Int Yes].
      destruct v as [z|u|l r]; try discriminate. cbn [route checks].
      destruct (Z.eqb z 0); econstructor; now apply present_in.
    + now apply JReturn.
  - change (decode g (State (fr3 d0 P c gs0) stack (CallGraph.Unwind (Return v) []))) with
      (return_step (fr3 d0 P c gs0) stack (Return v)).
    exact (RetH v G J Gv).
  - change (decode g (State (fr3 d0 P c gs0) stack (CallGraph.Compute (Call fn args) k))) with
      (match nth_error (CallGraph.functions g) fn with
       | None => Bad
       | Some (d,entry) =>
           match reserve I C true [] (parameters d) args with
           | None => Bad
           | Some (L,gs) => Reserve C d gs (State (rescope (fr3 d0 P c gs0) (protect C L)) stack
                              (Gather d entry (parameters d) args [] gs C k))
           end
       end).
    destruct (reserve_real P c d0 gs0 Inputs Disjoint true [] (parameters d) args L gsym
      (Forall_nil _) Plan) as [R Lv].
    change (reserve I C true [] (parameters d) args = Some (realL I C L, realG I C gsym)) in R.
    pose proof (reserve_disjoint _ _ _ _ _ _ _ _ R) as Dis.
    rewrite Fn, R. cbn [route checks].
    split; [exact (sym_inputs2_sound P c d0 gs0 Inputs d G gsym Dis Ins)|].
    apply (JGather g d0 rows P c gs0 stack give d entry [] (parameters d) args [] k G tr L gsym);
      [exact Lv|exact Dis|now apply nth_error_In in Fn|exact Ret|reflexivity|constructor|exact Gat].
  - change (decode g (State (hold3 d0 P c gs0 L) stack
      (Gather d entry ps args slots (realG I C gsym) C k))) with
      (gather_step (hold3 d0 P c gs0 L) stack d entry ps args slots (realG I C gsym) C k).
    destruct ps as [|[[] t] ps], args as [|a args]; cbn [gather_ok2] in Gat; try discriminate.
    + unfold final3 in Gat. apply andb_true_iff in Gat as [Ins Sink].
      rewrite app_nil_r in Done.
      assert (Fin : forall t' v, returns d = Owned t' -> shape v = t' ->
        J (State (fr3 d0 P c gs0) stack (CallGraph.Deliver v k)) (P ++ G)).
      { intros t' v R Sv. rewrite Ret in R. injection R as <-. apply JDeliver. now rewrite Sv. }
      destruct k; cbn [sinkG sink_ok] in Sink; try discriminate;
        cbn [gather_step]; rewrite Ret; cbn [route checks];
        (split; [exact (sym_inputs2_sound P c d0 gs0 Inputs d G gsym Dis Ins)|]);
        (split; [unfold valid_origin; rewrite Ret; exact Logic.I|]);
        (split; [rewrite <- Done; exact Slots|]);
        eexists entry, (Saved _ d _ _), stack;
        (split; [exact InF|]); (split; [exact Dis|]);
        (split; [exact (sym_inputs2_sound P c d0 gs0 Inputs d G gsym Dis Ins)|]);
        (split; [reflexivity|]); (split; [reflexivity|]); (split; [reflexivity|]);
        (split; [reflexivity|]); (split; [unfold compatible; cbn [signature]; now rewrite Ret|]);
        intros k' F' R; destruct R as [t' v R Sv|m t' o n fs q c' R|t3 o3 n3 ns3 u3 v3 x3 q3 c3 R]; cbn [signature] in R;
        first [exact (Fin t' v R Sv)|congruence].
    + destruct a; try discriminate. cbn [gather_step route checks].
      apply (JGather g d0 rows P c gs0 stack give d entry (done ++ [(ByBorrow,t)]) ps args
        (slots ++ [empty_cells t]) k G tr L gsym); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        apply Soundness.blank_matches.
    + destruct a; try discriminate. cbn [gather_step route checks].
      apply (JGather g d0 rows P c gs0 stack give d entry (done ++ [(ByMut,t)]) ps args
        (slots ++ [empty_cells t]) k G tr L gsym); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        apply Soundness.blank_matches.
    + destruct (owned_argument a) as [[e|]|] eqn:Own; try discriminate.
      destruct (arg_atom2 d0 L G e) as [[u G']|] eqn:Arg; [|discriminate].
      apply andb_true_iff in Gat as [U Gat]. apply shape_eqb_spec in U.
      cbn [gather_step]. rewrite Own. cbn [route checks].
      eapply JArg; eassumption.
  - change (decode g (State (hold3 d0 P c gs0 L) stack (CallGraph.Compute (Atom e)
      (Argument d entry ps args slots (realG I C gsym) C k)))) with
      (ReadAtom I (protect C (realL I C L)) e (fun v => State (hold3 d0 P c gs0 L) stack
        (CallGraph.Deliver v (Argument d entry ps args slots (realG I C gsym) C k)))).
    cbn [route checks]. exists P, G, u, G'. split; [reflexivity|]. split; [reflexivity|].
    split; [exact (arg_atom2_sound P c d0 gs0 Inputs L G e u G' Lv Arg)|].
    intros v Sv _. eapply JArgVal; try eassumption. congruence.
  - change (decode g (State (hold3 d0 P c gs0 L) stack (CallGraph.Deliver v
      (Argument d entry ps args slots (realG I C gsym) C k)))) with
      (deliver_step (hold3 d0 P c gs0 L) stack v
        (Argument d entry ps args slots (realG I C gsym) C k)).
    cbn [deliver_step route checks].
    apply (JGather g d0 rows P c gs0 stack give d entry (done ++ [(ByTake,t)]) ps args
      (slots ++ [occupied v]) k G tr L gsym); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      subst t. apply Soundness.filled_matches.
Qed.
End Stable.

Definition give3_fn d t (G : facts) :=
  match returns d with Owned u => shape_eqb t u | _ => false end.

Definition validate3_fn g d entry rows :=
  present rows entry (Core2Typing.entry_facts d) && forallb (node3_ok g d rows (give3_fn d)) rows.

Theorem validated3_fn g d entry rows :
  validate3_fn g d entry rows = true -> function_ok g disj d entry.
Proof.
  intros V P c gs s tail Disj Inputs Sig _ _. apply andb_true_iff in V as [Entry Nodes].
  exists (inv3 g d rows P c gs (s::tail) (give3_fn d)). split.
  - exact (JAt g d rows P c gs (s::tail) (give3_fn d) entry _ (present_in _ _ _ Entry)).
  - apply frame3_stable; [exact Inputs|exact Disj|exact Nodes|].
    intros v G X Give. unfold give3_fn in Give.
    destruct (returns d) as [u| |] eqn:Ret; [|discriminate|discriminate]. apply shape_eqb_spec in Give.
    cbn [return_step]. rewrite Sig, Ret, Give, shape_eqb_refl. cbn [route checks].
    split; [cbn; rewrite length_app; lia|].
    replace (firstn (bottom (layout_of (fr3 d P c gs))) (P ++ G)) with P.
    + apply (ByValue P s tail u v); [now rewrite Sig|exact Give].
    + cbn. now rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r, firstn_all.
Qed.

Definition give3_main t0 G0 t (G : facts) := shape_eqb t t0 && facts_eqb G G0.

Definition validate3 (g : CallGraph.program) (evidence : list (list row)) pc F0 main_rows t0 G0 :=
  Nat.eqb (length evidence) (length (CallGraph.functions g)) &&
  forallb (fun x => let '((d,entry),rows) := x in validate3_fn g d entry rows)
    (combine (CallGraph.functions g) evidence) &&
  present main_rows pc F0 &&
  forallb (node3_ok g (main_d t0) main_rows (give3_main t0 G0)) main_rows.

Theorem validated3_certified g evidence pc F0 main_rows t0 G0 :
  validate3 g evidence pc F0 main_rows t0 G0 = true ->
  certified g (spec_of t0 G0) pc F0.
Proof.
  unfold validate3. intro V. rewrite !andb_true_iff in V.
  destruct V as [[[Len Fns] Entry] Nodes]. apply Nat.eqb_eq in Len.
  apply Modular.link with (D:=disj).
  - intros d entry In.
    destruct (in_combine_left _ _ _ In (eq_sym Len)) as [rows Hr].
    pose proof (proj1 (forallb_forall _ _) Fns _ Hr) as V. cbn in V.
    exact (validated3_fn g d entry rows V).
  - exists (inv3 g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0)). split.
    + exact (JAt g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0) pc F0
        (present_in _ _ _ Entry)).
    + apply frame3_stable; [apply main_inputs|intros [|i] ? ? ? _ E; discriminate|exact Nodes|].
      intros v G X Give. apply andb_true_iff in Give as [St Fa].
      apply shape_eqb_spec in St. apply facts_eqb_spec in Fa.
      cbn [return_step route checks]. split; [exact St|exact Fa].
Qed.


Module Controls.
(* fwd receives two exclusive integers and lends both onward to set2,
   which writes 7 and 8 through them. read2 takes two shared lends. *)
Definition two (m : passing) := CallCases.descriptor [(m,int_ty);(m,int_ty)] (Owned int_ty).
Definition x : place := (0,[]).
Definition y : place := (1,[]).
Definition z : place := (2,[]).
Definition body (at4 : node) := [
  CallGraph.Eval (Atom (Lit (int_val 5))) (Store (Owner x) 1);
  CallGraph.Eval (Atom (Lit (int_val 6))) (Store (Owner y) 2);
  CallGraph.Eval (Call 0 [Lend (Owner x); Lend (Owner y)]) (Store (Owner z) 3);
  CallGraph.Eval (Atom (CopyInt (Owner x))) Give;
  at4;
  CallGraph.Eval (Atom (Lit (int_val 7))) (Store (Via 0 []) 6);
  CallGraph.Eval (Atom (Lit (int_val 8))) (Store (Via 1 []) 7);
  CallGraph.Eval (Atom (Lit (int_val 1))) Give;
  CallGraph.Eval (Atom (CopyInt (Via 0 []))) Give].
Definition graph_with (outer : passing) at4 :=
  CallGraph.Program [(two outer,4);(two ByMut,5);(two ByBorrow,8)] (nth_error (body at4)) (fun _ => None).
Definition forward_to fn (a b : access) := CallGraph.Eval (Call fn [Lend a; Lend b]) Give.
Definition graph := graph_with ByMut (forward_to 1 (Via 0 []) (Via 1 [])).
Definition two_rows pc : list row := [(pc,[Int false;Int false])].
Definition evidence : list (list row) :=
  [two_rows 4; two_rows 5 ++ two_rows 6 ++ two_rows 7; two_rows 8].
Definition main_rows : list row :=
  [(0,[Int false;Int false;Int false]);(1,[Int true;Int false;Int false]);
   (2,[Int true;Int true;Int false]);(3,[Int true;Int true;Int true])].
Definition check g :=
  validate3 g evidence 0 [Int false;Int false;Int false] main_rows int_ty [Int true;Int true;Int true].

Example accepted : check graph = true.
Proof. reflexivity. Qed.

Theorem certified_graph :
  certified graph (spec_of int_ty [Int true;Int true;Int true]) 0 [Int false;Int false;Int false].
Proof. exact (validated3_certified _ _ _ _ _ _ _ accepted). Qed.

Example runs : CallCases.run graph CallCases.never
    [empty_cells int_ty; empty_cells int_ty; empty_cells int_ty] =
  Some (Done (int_val 7) [occupied (int_val 7); occupied (int_val 8); occupied (int_val 1)] []).
Proof. reflexivity. Qed.

(* With identical tables: one parameter lent exclusively twice is
   rejected, while lending it twice as shared is accepted. *)
Example alias_boundary :
  check (graph_with ByMut (forward_to 1 (Via 0 []) (Via 0 []))) = false /\
  check (graph_with ByMut (forward_to 2 (Via 0 []) (Via 0 []))) = true.
Proof. split; reflexivity. Qed.

(* Both forwarding functions take shared parameters; only the target of
   the forwarded call changes. Lending them onward exclusively is
   rejected, lending them onward as shared is accepted. *)
Example upgrade_boundary :
  check (graph_with ByBorrow (forward_to 1 (Via 0 []) (Via 1 []))) = false /\
  check (graph_with ByBorrow (forward_to 2 (Via 0 []) (Via 1 []))) = true.
Proof. split; reflexivity. Qed.

(* The caller's own two locals: lending x for both is rejected. *)
Example caller_alias :
  check (CallGraph.Program [(two ByMut,4);(two ByMut,5);(two ByBorrow,8)]
    (nth_error (firstn 2 (body (forward_to 1 (Via 0 []) (Via 1 []))) ++
      [CallGraph.Eval (Call 0 [Lend (Owner x); Lend (Owner x)]) (Store (Owner z) 3)] ++
      skipn 3 (body (forward_to 1 (Via 0 []) (Via 1 []))))) (fun _ => None)) = false.
Proof. reflexivity. Qed.
End Controls.

From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphCall GraphForward GraphNested.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Soundness Exit.
Import ListNotations Core1 Core2.

(* A symbolic frame lists its open regions from the innermost outward.
   A child's source is resolved to a caller local or a base parameter, so
   the existing compatibility reasoning applies to children of children.
   Its chain lists the live children it was borrowed through (positions
   counted from the bottom) and the base source it is rooted in. *)
Record chain := Chain { kids : list nat; root : src }.
Inductive level :=
| LOpen (b : Exit.boundary)
| LChild (m : mode) (s : src) (ch : chain) (fp : list (mode * src))
| LHidden.

Fixpoint live (ls : list level) : nat :=
  match ls with
  | [] => 0
  | LChild _ _ _ _ :: r => S (live r)
  | _ :: r => live r
  end.

Section Real.
Variables (I : layout) (C : scope).

Definition rvia_chain (ch : chain) :=
  map (fun j => length (active (granted C)) + j) (kids ch) ++ rvia C (root ch).
Definition kid_grant m s ch (fp : list (mode * src)) :=
  Grant m (rplace I C s) (rvia_chain ch) (realL I C fp).

Fixpoint rscope (ls : list level) : scope :=
  match ls with
  | [] => C
  | LOpen _ :: r => rscope r
  | LChild m s ch fp :: r => extend (rscope r) (kid_grant m s ch fp)
  | LHidden :: r => hide_child (rscope r)
  end.
Fixpoint rregions (ls : list level) : list region :=
  match ls with
  | [] => []
  | LOpen b :: r => Region b (rscope r) [] :: rregions r
  | _ :: r => Region Exit.Block (rscope r) [] :: rregions r
  end.
Fixpoint kidlist (ls : list level) : list grant :=
  match ls with
  | [] => []
  | LChild m s ch fp :: r => kidlist r ++ [kid_grant m s ch fp]
  | _ :: r => kidlist r
  end.

Lemma kidlist_length ls : length (kidlist ls) = live ls.
Proof.
  induction ls as [|[b|m s ch fp|] ls IH]; cbn; try lia.
  rewrite length_app. cbn. lia.
Qed.

Lemma rscope_shape ls :
  active (granted (rscope ls)) = active (granted C) ++ kidlist ls /\
  pending (rscope ls) = pending C.
Proof.
  induction ls as [|[b|m s ch fp|] ls [A P]]; cbn [rscope kidlist].
  - now rewrite app_nil_r.
  - split; assumption.
  - cbn [Core2.extend granted pending Core1.extend active]. now rewrite A, app_assoc.
  - cbn [hide_child granted pending active]. split; assumption.
Qed.
End Real.

Inductive sname := SPar (n : nat) | SKid (j : nat) (m : mode) (s : src) (ch : chain) (fp : list (mode * src)).

(* Lexical names: each child or hidden level adds one name in front. *)
Fixpoint slook (ls : list level) (n : nat) : option sname :=
  match ls with
  | [] => Some (SPar n)
  | LOpen _ :: r => slook r n
  | LChild m s ch fp :: r => match n with 0 => Some (SKid (live r) m s ch fp) | S n' => slook r n' end
  | LHidden :: r => match n with 0 => None | S n' => slook r n' end
  end.

Lemma lookup_extend (X : Core1.scope) g n k h :
  lookup_grant X n = Some (k,h) -> lookup_grant (Core1.extend X g) (S n) = Some (k,h).
Proof.
  unfold lookup_grant, Core1.extend. cbn [names active nth_error].
  destruct (nth_error (names X) n) as [[k'|]|]; try discriminate.
  destruct (nth_error (active X) k') eqn:E; try discriminate. intro H. injection H as <- <-.
  rewrite nth_error_app1; [now rewrite E|]. apply nth_error_Some. congruence.
Qed.

Section Look.
Variables (I : layout) (C : scope).

Lemma slook_par ls n n' k h : slook ls n = Some (SPar n') ->
  lookup_grant (granted C) n' = Some (k,h) -> lookup_grant (granted (rscope I C ls)) n = Some (k,h).
Proof.
  revert n. induction ls as [|[b|m s ch fp|] ls IH]; intros n Look Base; cbn [slook rscope] in *.
  - now injection Look as <-.
  - exact (IH n Look Base).
  - destruct n as [|n]; [discriminate|]. exact (lookup_extend _ _ _ _ _ (IH n Look Base)).
  - destruct n as [|n]; [discriminate|]. specialize (IH n Look Base).
    unfold lookup_grant in *. cbn [hide_child granted names active nth_error]. exact IH.
Qed.

Lemma slook_kid ls n j m s ch fp : slook ls n = Some (SKid j m s ch fp) ->
  lookup_grant (granted (rscope I C ls)) n =
    Some (length (active (granted C)) + j, kid_grant I C m s ch fp).
Proof.
  revert n. induction ls as [|[b|m' s' ch' fp'|] ls IH]; intros n Look; cbn [slook rscope] in *.
  - discriminate.
  - exact (IH n Look).
  - destruct n as [|n].
    + injection Look as <- <- <- <- <-. destruct (rscope_shape I C ls) as [A _].
      unfold Core2.extend. cbn [granted]. unfold lookup_grant, Core1.extend.
      cbn [names active nth_error option_map]. rewrite A, <- (kidlist_length I C ls).
      rewrite <- app_assoc, length_app, nth_error_app2 by lia.
      replace (length (active (granted C)) + length (kidlist I C ls) - length (active (granted C)))
        with (length (kidlist I C ls)) by lia.
      rewrite nth_error_app2 by lia. now rewrite Nat.sub_diag.
    + exact (lookup_extend _ _ _ _ _ (IH n Look)).
  - destruct n as [|n]; [discriminate|]. specialize (IH n Look).
    unfold lookup_grant in *. cbn [hide_child granted names active nth_error]. exact IH.
Qed.
End Look.

Definition sext (s : src) fs := match s with Loc q => Loc (subplace q fs) | Par n fs0 => Par n (fs0 ++ fs) end.

Definition found C (s : src) :=
  match s with Loc _ => True | Par n _ => lookup_grant (granted C) n <> None end.

Lemma rplace_sext I C s fs : found C s -> rplace I C (sext s fs) = subplace (rplace I C s) fs.
Proof.
  destruct s as [[n xs]|n fs0]; cbn [sext rplace found]; intro Found.
  - unfold local, subplace. cbn. reflexivity.
  - destruct (lookup_grant (granted C) n) as [[k g]|]; [|congruence].
    unfold subplace. now rewrite app_assoc.
Qed.

Lemma rvia_sext C s fs : rvia C (sext s fs) = rvia C s.
Proof. now destruct s. Qed.

Lemma may_use_trans m m' mn : may_use (borrow_intent m) m' = true ->
  may_use (borrow_intent m') mn = true -> may_use (borrow_intent m) mn = true.
Proof. destruct m, m', mn; cbn; congruence. Qed.

Lemma valid_sext d0 m m' s fs : may_use (borrow_intent m) m' = true ->
  valid d0 (m', s) = true -> valid d0 (m, sext s fs) = true.
Proof.
  intros U V. destruct s as [q|n fs0]; [reflexivity|]. unfold valid in *. cbn [snd fst sext] in *.
  destruct (nth_error (parameters d0) n) as [[pn tn]|]; [|discriminate].
  destruct (loan_mode pn) as [mn|]; [|discriminate]. exact (may_use_trans _ _ _ U V).
Qed.

Definition same_root (s r : src) :=
  match s, r with Loc _, Loc _ => True | Par n _, Par n' _ => n = n' | _, _ => False end.

Lemma same_root_rvia C s r : same_root s r -> rvia C s = rvia C r.
Proof.
  destruct s as [q|n fs], r as [q'|n' fs']; cbn [same_root]; intro H; try contradiction;
    [reflexivity|subst n'; reflexivity].
Qed.

Lemma same_root_sext s r fs : same_root s r -> same_root (sext s fs) r.
Proof. now destruct s, r. Qed.

(* Every live child has a valid source and footprint, rooted where its
   chain says. The validator establishes this whenever it pushes a level. *)
Fixpoint wfl d0 (ls : list level) : Prop :=
  match ls with
  | [] => True
  | LChild m s ch fp :: r =>
      valid d0 (m,s) = true /\ Forall (fun y => valid d0 y = true) fp /\ same_root s (root ch) /\ wfl d0 r
  | _ :: r => wfl d0 r
  end.

Fixpoint kclear (ls : list level) (x : mode * src) (ks : list nat) : bool :=
  match ls with
  | [] => true
  | LChild _ _ _ fp :: r =>
      (existsb (Nat.eqb (live r)) ks || forallb (compat_src x) fp) && kclear r x ks
  | _ :: r => kclear r x ks
  end.

Definition sres d0 (ls : list level) (acc : access) : option (mode * src * chain) :=
  match acc with
  | Owner q => Some (Exclusive, Loc q, Chain [] (Loc q))
  | Via n fs =>
      match slook ls n with
      | Some (SPar n') =>
          match nth_error (parameters d0) n' with
          | Some (pn,_) => match loan_mode pn with
                           | Some mn => Some (mn, Par n' fs, Chain [] (Par n' fs)) | None => None end
          | None => None
          end
      | Some (SKid j m' s ch _) => Some (m', sext s fs, Chain (j :: kids ch) (root ch))
      | None => None
      end
  end.
Definition owner_ok d0 m (acc : access) :=
  match acc with Owner q => local_usable (callee_layout 0 d0) (borrow_intent m) q | Via _ _ => true end.
Definition sauth d0 ls m acc : option (src * chain) :=
  match sres d0 ls acc with
  | Some (cap, s, ch) =>
      if may_use (borrow_intent m) cap && owner_ok d0 m acc && kclear ls (m,s) (kids ch)
      then Some (s,ch) else None
  | None => None
  end.

Lemma exclusions_sub L skip skip' n i p :
  (forall x, In x skip -> In x skip') ->
  clear_of i p (exclusions L skip n) = true -> clear_of i p (exclusions L skip' n) = true.
Proof.
  intro Sub. revert n. induction L as [|h L IH]; intros n H; [reflexivity|]. cbn [exclusions] in *.
  rewrite clear_app in *. apply andb_true_iff in H as [Here Rest]. rewrite (IH _ Rest), andb_true_r.
  destruct (existsb (Nat.eqb n) skip') eqn:E'; [reflexivity|].
  destruct (existsb (Nat.eqb n) skip) eqn:E; [|exact Here].
  apply existsb_exists in E as [x [Inx Eq]]. apply Nat.eqb_eq in Eq. subst x.
  assert (T : existsb (Nat.eqb n) skip' = true)
    by (apply existsb_exists; exists n; split; [now apply Sub|apply Nat.eqb_refl]). congruence.
Qed.

Lemma existsb_shift a j ks :
  existsb (Nat.eqb (a + j)) (map (fun k => a + k) ks) = existsb (Nat.eqb j) ks.
Proof.
  induction ks as [|k ks IH]; [reflexivity|]. cbn [map existsb]. rewrite IH.
  f_equal. destruct (Nat.eqb_spec j k), (Nat.eqb_spec (a + j) (a + k)); try reflexivity; lia.
Qed.

Lemma slook_wf d0 ls n j m s ch fp : wfl d0 ls -> slook ls n = Some (SKid j m s ch fp) ->
  valid d0 (m,s) = true /\ same_root s (root ch).
Proof.
  revert n. induction ls as [|[b|m' s' ch' fp'|] ls IH]; intros n W Look; cbn [slook wfl] in *;
    try discriminate.
  - exact (IH n W Look).
  - destruct W as [V [_ [Same W]]]. destruct n as [|n].
    + injection Look as <- <- <- <- <-. split; assumption.
    + exact (IH n W Look).
  - destruct n as [|n]; [discriminate|]. exact (IH n W Look).
Qed.

Section Auth.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Let I := callee_layout (length P) d0.
Let C := callee_scope c gs0.
Let A := length (active (granted C)).

Lemma kclear_sound ls x ks : wfl d0 ls -> valid d0 x = true -> kclear ls x ks = true ->
  clear_of (borrow_intent (fst x)) (rplace I C (snd x))
    (exclusions (kidlist I C ls) (map (fun j => A + j) ks) A) = true.
Proof.
  intros W V. induction ls as [|[b|m s ch fp|] ls IH]; cbn [kclear kidlist wfl] in *; intros K;
    [reflexivity|exact (IH W K)| |exact (IH W K)].
  destruct W as [_ [Vfp [_ W]]]. apply andb_true_iff in K as [Here K].
  rewrite exclusions_app, clear_app, (IH W K). cbn [exclusions].
  rewrite kidlist_length, existsb_shift.
  destruct (existsb (Nat.eqb (live ls)) ks) eqn:E; [reflexivity|]. cbn [orb] in Here.
  rewrite app_nil_r. unfold kid_grant. cbn [footprint].
  apply clear_each. intros y Iny. unfold realL in Iny. apply in_map_iff in Iny as [y' [<- In']].
  rewrite forallb_forall in Here.
  exact (compat_real P c d0 gs0 Inputs Disjoint x y' V (proj1 (Forall_forall _ _) Vfp _ In')
    (Here _ In')).
Qed.

(* The exclusions of the realized scope split into the base grants,
   skipped along the root's chain, and the live children. *)
Lemma permit_rscope ls m s r ks : wfl d0 ls -> valid d0 (m,s) = true -> same_root s r ->
  kclear ls (m,s) ks = true ->
  clear_of (borrow_intent m) (rplace I C s)
    (exclusions (active (granted (rscope I C ls))) (rvia_chain C (Chain ks r)) 0) = true /\
  clear_of (borrow_intent m) (rplace I C s) (pending (rscope I C ls)) = true.
Proof.
  intros W V Same K. destruct (rscope_shape I C ls) as [Act Pend]. rewrite Act, Pend.
  destruct (source_clear P c d0 gs0 Inputs m s V) as [Base Pnd]. split; [|exact Pnd].
  rewrite exclusions_app, clear_app, Nat.add_0_l. fold A. apply andb_true_iff. split.
  - apply (exclusions_sub _ (rvia C s)); [|exact Base]. intros x Inx. unfold rvia_chain.
    cbn [kids root]. apply in_or_app. right. now rewrite <- (same_root_rvia C s r Same).
  - apply (exclusions_sub _ (map (fun j => A + j) ks)); [|exact (kclear_sound ls (m,s) ks W V K)].
    intros x Inx. unfold rvia_chain. cbn [kids]. apply in_or_app. now left.
Qed.

Lemma found_valid m s : valid d0 (m,s) = true -> found C s.
Proof.
  destruct s as [q|n fs]; [exact (fun _ => Logic.I)|]. intro V.
  destruct (par_place P c d0 gs0 Inputs m n fs V) as [g [_ [_ [_ [_ [_ Auth]]]]]].
  destruct (Core2Soundness.authorize_parts _ _ _ _ _ _ Auth) as [Raw _].
  destruct (auth_permit _ _ _ _ _ _ _ Raw) as [k [g' [Look _]]]. cbn [found]. unfold C.
  rewrite Look. discriminate.
Qed.

Theorem sauth_sound ls m acc s ch : wfl d0 ls -> sauth d0 ls m acc = Some (s,ch) ->
  authorize I (rscope I C ls) (borrow_intent m) acc = Some (rplace I C s, rvia_chain C ch) /\
  valid d0 (m,s) = true /\ same_root s (root ch).
Proof.
  intros W Auth. unfold sauth in Auth.
  destruct (sres d0 ls acc) as [[[cap s'] ch']|] eqn:Res; [|discriminate].
  destruct (may_use (borrow_intent m) cap && owner_ok d0 m acc && kclear ls (m,s') (kids ch'))
    eqn:Ok; [|discriminate]. injection Auth as <- <-.
  rewrite !andb_true_iff in Ok. destruct Ok as [[Use Own] K].
  destruct acc as [q|n fs]; cbn [sres] in Res.
  - injection Res as <- <- <-.
    assert (V : valid d0 (m, Loc q) = true) by reflexivity.
    destruct (permit_rscope ls m (Loc q) (Loc q) [] W V Logic.I K) as [Ex Pn].
    split; [|split; [exact V|exact Logic.I]].
    unfold authorize, Core1.authorize. cbn [owner_ok] in Own.
    change (local_usable I (borrow_intent m) q) with (local_usable (callee_layout 0 d0) (borrow_intent m) q).
    rewrite Own. unfold permit. cbn [rplace] in Ex, Pn |- *. unfold rvia_chain in Ex. cbn in Ex.
    fold C I. rewrite Ex. cbn [andb]. rewrite Pn. reflexivity.
  - destruct (slook ls n) as [[n'|j m' s0 ch0 fp0]|] eqn:Look; [| |discriminate].
    + destruct (nth_error (parameters d0) n') as [[pn tn]|] eqn:Formal; [|discriminate].
      destruct (loan_mode pn) as [mn|] eqn:Mode; [|discriminate]. injection Res as <- <- <-.
      assert (V : valid d0 (m, Par n' fs) = true).
      { unfold valid. cbn [snd fst]. now rewrite Formal, Mode. }
      destruct (param_grant P c d0 gs0 n' pn tn mn Inputs Formal Mode) as [g [Gn [Gm [LookB _]]]].
      fold C in LookB.
      destruct (permit_rscope ls m (Par n' fs) (Par n' fs) [] W V eq_refl K) as [Ex Pn].
      split; [|split; [exact V|reflexivity]].
      unfold authorize, Core1.authorize. rewrite (slook_par I C ls n n' _ _ Look LookB).
      unfold rvia_chain in Ex |- *. cbn [kids root map app rplace rvia] in Ex, Pn |- *.
      rewrite LookB in Ex, Pn |- *. rewrite Gm, Use. cbn [andb]. unfold permit.
      rewrite Ex. cbn [andb]. rewrite Pn. reflexivity.
    + injection Res as <- <- <-.
      destruct (slook_wf d0 ls n j m' s0 ch0 fp0 W Look) as [V0 Same0].
      pose proof (valid_sext d0 m m' s0 fs Use V0) as V.
      pose proof (same_root_sext s0 (root ch0) fs Same0) as Same.
      destruct (permit_rscope ls m (sext s0 fs) (root ch0) (j :: kids ch0) W V Same K) as [Ex Pn].
      split; [|split; [exact V|exact Same]].
      pose proof (found_valid m' s0 V0) as F0.
      rewrite (rplace_sext I C s0 fs F0) in Ex, Pn |- *.
      change (rvia_chain C (Chain (j :: kids ch0) (root ch0))) with (A + j :: rvia_chain C ch0) in Ex |- *.
      unfold authorize, Core1.authorize. rewrite (slook_kid I C ls n j m' s0 ch0 fp0 Look).
      cbn [kid_grant target grant_mode ancestors]. rewrite Use. cbn [andb]. unfold permit.
      fold A. rewrite Ex. cbn [andb]. rewrite Pn. reflexivity.
Qed.
End Auth.

(* A planned lend records its resolved source and the chain it was
   authorized through, so the realized grant has exactly the real ancestors. *)
Definition plan := ((mode * src) * chain)%type.
Definition rg3 I C (x : plan) := lend_grant (fst (fst x)) (rplace I C (snd (fst x))) (rvia_chain C (snd x)).
Definition realG3 I C (gs : list (option plan)) := map (option_map (rg3 I C)) gs.
Definition proj (gs : list (option plan)) := map (option_map (@fst _ _)) gs.

Fixpoint sym_reserve3 d0 (ls : list level) (first : bool) (seen : list (mode * src)) (ps : formals)
    (args : list argument) : option (list (mode * src) * list (option plan)) :=
  match ps, args with
  | [], [] => Some ([], [])
  | (pm,_) :: ps', a :: args' =>
      match loan_mode pm, a with
      | Some m, Lend acc =>
          match sauth d0 ls m acc with
          | Some (s,ch) =>
              if forallb (compat_src (m,s)) seen then
                match sym_reserve3 d0 ls false ((m,s) :: seen) ps' args' with
                | Some (L,gs) => Some ((pending_mode first m, s) :: L, Some ((m,s),ch) :: gs)
                | None => None
                end
              else None
          | None => None
          end
      | None, TakeMove _ | None, TakeLiteral _ | None, TakeExpr _ =>
          match sym_reserve3 d0 ls false seen ps' args' with
          | Some (L,gs) => Some (L, None :: gs)
          | None => None
          end
      | _, _ => None
      end
  | _, _ => None
  end.

Definition entry_ok d0 ls (x : plan) :=
  valid d0 (fst x) = true /\ same_root (snd (fst x)) (root (snd x)) /\
  kclear ls (fst x) (kids (snd x)) = true.

Fixpoint kfps (ls : list level) : list (mode * src) :=
  match ls with
  | [] => []
  | LChild _ _ _ fp :: r => fp ++ kfps r
  | _ :: r => kfps r
  end.

Lemma wfl_fps d0 ls : wfl d0 ls -> Forall (fun y => valid d0 y = true) (kfps ls).
Proof.
  induction ls as [|[b|m s ch fp|] ls IH]; cbn [wfl kfps]; intro W; auto.
  destruct W as [_ [Vf [_ W]]]. apply Forall_app. auto.
Qed.

Lemma kidlist_fps I C ls g y : In g (kidlist I C ls) -> In y (footprint g) ->
  exists y', In y' (kfps ls) /\ y = (fst y', rplace I C (snd y')).
Proof.
  induction ls as [|[b|m s ch fp|] ls IH]; cbn [kidlist kfps]; intros Ing Iny; try contradiction;
    try exact (IH Ing Iny).
  apply in_app_or in Ing as [Ing|[<-|[]]].
  - destruct (IH Ing Iny) as [y' [In' E]]. exists y'. split; [apply in_or_app; now right|exact E].
  - cbn [kid_grant footprint] in Iny. unfold realL in Iny. apply in_map_iff in Iny as [y' [<- In']].
    exists y'. split; [apply in_or_app; now left|reflexivity].
Qed.

Section Reserve3.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Let I := callee_layout (length P) d0.
Let C := callee_scope c gs0.

Theorem reserve_real3 ls first seen ps args L gs :
  wfl d0 ls -> Forall (fun x => valid d0 x = true) seen ->
  sym_reserve3 d0 ls first seen ps args = Some (L,gs) ->
  reserve I (rscope I C ls) first (realL I C seen) ps args = Some (realL I C L, realG3 I C gs) /\
  Forall (fun x => valid d0 x = true) L /\ (forall x, In (Some x) gs -> entry_ok d0 ls x).
Proof.
  intros W. revert first seen args L gs.
  induction ps as [|[pm t] ps IH]; intros first seen [|a args] L gs Seen Plan;
    cbn [sym_reserve3] in Plan; try discriminate.
  - injection Plan as <- <-. split; [reflexivity|split; [constructor|intros x []]].
  - destruct (loan_mode pm) as [m|] eqn:Mode; destruct a as [acc|q|v|e]; try discriminate.
    + destruct (sauth d0 ls m acc) as [[s ch]|] eqn:Auth; [|discriminate].
      destruct (forallb (compat_src (m,s)) seen) eqn:Cs; [|discriminate].
      rewrite forallb_forall in Cs.
      destruct (sym_reserve3 d0 ls false ((m,s) :: seen) ps args) as [[L' gs']|] eqn:Rest;
        [|discriminate].
      injection Plan as <- <-.
      destruct (sauth_sound P c d0 gs0 Inputs Disjoint ls m acc s ch W Auth) as [Real [V Same]].
      destruct (IH false ((m,s) :: seen) args L' gs' (Forall_cons _ V Seen) Rest) as [R [Vs Ok]].
      split; [|split; [constructor; [now apply valid_pending|exact Vs]|]].
      * assert (Clear : clear_of (borrow_intent m) (rplace I C s) (realL I C seen) = true).
        { apply clear_each. intros y Iny. unfold realL in Iny.
          apply in_map_iff in Iny as [[m' s'] [<- In']].
          pose proof (proj1 (Forall_forall _ _) Seen _ In') as V'.
          exact (compat_real P c d0 gs0 Inputs Disjoint (m,s) (m',s') V V' (Cs _ In')). }
        change (realL I C ((m,s) :: seen)) with ((m, rplace I C s) :: realL I C seen) in R.
        cbn [reserve]. rewrite Mode. unfold I, C in *. rewrite Real, Clear, R. reflexivity.
      * intros x [E|Inx]; [|exact (Ok x Inx)]. injection E as <-.
        unfold sauth in Auth. destruct (sres d0 ls acc) as [[[cap s'] ch']|]; [|discriminate].
        destruct (_ && _ && _) eqn:K; [|discriminate]. injection Auth as <- <-.
        rewrite !andb_true_iff in K. destruct K as [_ K]. split; [exact V|split; [exact Same|exact K]].
    + destruct (sym_reserve3 d0 ls false seen ps args) as [[L' gs']|] eqn:Rest; [|discriminate].
      injection Plan as <- <-. destruct (IH false seen args L' gs' Seen Rest) as [R [Vs Ok]].
      split; [cbn [reserve]; rewrite Mode, R; reflexivity|split; [exact Vs|]].
      intros x [E|Inx]; [discriminate|exact (Ok x Inx)].
    + destruct (sym_reserve3 d0 ls false seen ps args) as [[L' gs']|] eqn:Rest; [|discriminate].
      injection Plan as <- <-. destruct (IH false seen args L' gs' Seen Rest) as [R [Vs Ok]].
      split; [cbn [reserve]; rewrite Mode, R; reflexivity|split; [exact Vs|]].
      intros x [E|Inx]; [discriminate|exact (Ok x Inx)].
    + destruct (sym_reserve3 d0 ls false seen ps args) as [[L' gs']|] eqn:Rest; [|discriminate].
      injection Plan as <- <-. destruct (IH false seen args L' gs' Seen Rest) as [R [Vs Ok]].
      split; [cbn [reserve]; rewrite Mode, R; reflexivity|split; [exact Vs|]].
      intros x [E|Inx]; [discriminate|exact (Ok x Inx)].
Qed.
End Reserve3.

Lemma proj_nth (gs : list (option plan)) n x :
  nth_error (proj gs) n = Some (Some x) -> exists ch, nth_error gs n = Some (Some (x,ch)).
Proof.
  revert n. induction gs as [|o gs IH]; intros [|n] E; cbn in E |- *; try discriminate.
  - destruct o as [[y ch]|]; cbn in E; try discriminate. injection E as ->. eauto.
  - exact (IH n E).
Qed.

Lemma proj_in (gs : list (option plan)) x ch : In (Some (x,ch)) gs -> In (Some x) (proj gs).
Proof. intro H. unfold proj. apply in_map_iff. exists (Some (x,ch)). auto. Qed.

Section Inputs3.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Let I := callee_layout (length P) d0.
Let C := callee_scope c gs0.

Theorem sym_inputs3_sound ls d G gs :
  wfl d0 ls -> disjoint_grants (realG3 I C gs) -> aligned2 d0 G (parameters d) (proj gs) = true ->
  (forall x, In (Some x) gs -> entry_ok d0 ls x) -> bounded G [kfps ls] = true ->
  inputs_ok (P ++ G) (rscope I C ls) d (realG3 I C gs).
Proof.
  intros W DisR Al Ok B. pose proof Inputs as [Bounded [Pending _]].
  destruct (rscope_shape I C ls) as [Act Pend].
  assert (Vk : Forall (fun y => valid d0 y = true) (concat [kfps ls])).
  { cbn [concat]. rewrite app_nil_r. exact (wfl_fps d0 ls W). }
  pose proof (bounded_real P c d0 gs0 Inputs G [kfps ls] Vk B) as Kb. fold I C in Kb.
  set (Bn := length (active (granted (rscope I C ls)))).
  assert (Live : fst (install Bn (realG3 I C gs)) = map (rg3 I C) (somes gs)).
  { rewrite install_live. unfold realG3. apply somes_map. }
  split; [|split].
  - unfold Core1Typing.scope_bounded. cbn [granted callee_scope]. unfold Core1.callee_scope. fold Bn.
    destruct (install Bn (realG3 I C gs)) as [live ns] eqn:Inst.
    cbn [fst] in Live. subst live. cbn [active]. rewrite Act. apply Forall_app. split; [apply Forall_app; split|].
    + eapply Forall_impl; [|exact Bounded]. intros g' H. eapply Forall_impl; [|exact H].
      intros guard Lt'. cbv beta in *. rewrite length_app. lia.
    + apply Forall_forall. intros g' Ing. apply Forall_forall. intros y Iny.
      destruct (kidlist_fps I C ls g' y Ing Iny) as [y' [In' ->]].
      apply (proj1 (Forall_forall _ _) Kb). unfold realL. cbn [concat]. rewrite app_nil_r.
      apply in_map_iff. exists y'. auto.
    + apply Forall_forall. intros g' Ing. apply in_map_iff in Ing as [[[m s] ch] [<- Ins]].
      apply somes_in in Ins. destruct (aligned2_in _ _ _ _ _ _ Al (proj_in _ _ _ Ins)) as [V R].
      constructor; [|constructor]. exact (rplace_bound P c d0 gs0 Inputs G m s V R).
  - change (pending (callee_scope (rscope I C ls) (realG3 I C gs))) with (pending (rscope I C ls)).
    rewrite Pend. eapply Forall_impl; [|exact Pending]. intros guard Lt'. cbv beta in *.
    rewrite length_app. lia.
  - intros j pm t m Formal Mode.
    destruct (aligned2_spec _ _ _ _ _ _ _ _ Al Formal Mode) as [s [Gj [V R]]].
    destruct (proj_nth gs j (m,s) Gj) as [[ks r] Gj2].
    destruct (Ok _ (nth_error_In _ _ Gj2)) as [_ [Same K]]. cbn [fst snd kids root] in Same, K.
    destruct (permit_rscope P c d0 gs0 Inputs Disjoint ls m s r ks W V Same K) as [Ex Pn].
    fold I C in Ex, Pn.
    set (rg := rg3 I C ((m,s),Chain ks r)).
    assert (Gj' : nth_error (realG3 I C gs) j = Some (Some rg)).
    { unfold realG3. now rewrite nth_error_map, Gj2. }
    pose proof (lookup_installed (rscope I C ls) (realG3 I C gs) j rg Gj') as Look. fold Bn in Look.
    set (cnt := length (somes (firstn j (realG3 I C gs)))) in Look.
    destruct (install_name Bn _ _ _ Gj') as [_ Self]. fold cnt in Self.
    exists rg, (Bn + cnt :: rvia_chain C (Chain ks r)). split; [exact Gj'|]. split; [reflexivity|].
    split.
    + unfold Core2.authorize, Core1.authorize. rewrite Look.
      cbn [rg rg3 lend_grant grant_mode target ancestors fst snd].
      rewrite subplace_nil, may_use_own. cbn [andb].
      unfold permit. cbn [granted callee_scope]. unfold Core1.callee_scope. fold Bn.
      destruct (install Bn (realG3 I C gs)) as [live ns] eqn:Inst.
      cbn [fst] in Live. subst live. cbn [active].
      rewrite exclusions_app, clear_app, (exclusions_more _ _ _ _ _ _ Ex). cbn [andb].
      change (pending (callee_scope (rscope I C ls) (realG3 I C gs))) with (pending (rscope I C ls)).
      rewrite (exclusions_skip_in _ _ (Bn + cnt)); [now rewrite Pn|now left|].
      intros j' h Ne E. rewrite <- somes_map in E.
      assert (Ne' : j' <> cnt) by (unfold Bn in Ne; lia).
      pose proof (disjoint_somes _ cnt j' rg h DisR (not_eq_sym Ne') Self E) as Gc.
      unfold grant_compat in Gc.
      apply somes_index in E as [i [Ei _]]. unfold realG3 in Ei. rewrite nth_error_map in Ei.
      destruct (nth_error gs i) as [[x|]|]; try discriminate.
      injection Ei as <-. cbn [rg3 rg lend_grant footprint grant_mode target fst snd] in Gc |- *.
      exact Gc.
    + cbn [rg rg3 lend_grant target fst snd]. destruct s as [q|n fs].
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
End Inputs3.

(* Readiness of a resolved source, read from the callee's facts. *)
Definition src_ready d0 G (s : src) :=
  match s with
  | Loc q => match get G q with Some x => ready_treeb x | None => false end
  | Par n fs => match nth_error (parameters d0) n with
                | Some (_,tn) => match get_fields tn fs with Some _ => true | None => false end
                | None => false
                end
  end.

Definition sym_atom3 d0 ls G (e : expr) : option (ty * facts) :=
  match e with
  | Lit v => Some (shape v, G)
  | CopyInt acc =>
      match sauth d0 ls Shared acc with
      | Some (s,_) => if ready_src d0 G s int_ty then Some (int_ty, G) else None
      | None => None
      end
  | Move q => if kclear ls (Exclusive, Loc q) [] then sym_atom d0 G (Move q) else None
  | _ => None
  end.

Definition sym_write3 d0 ls G (a : access) (t : ty) : option facts :=
  match sauth d0 ls Exclusive a with
  | Some (s,_) =>
      match a with
      | Owner q => sym_write d0 G (Owner q) t
      | Via _ _ => if ready_src d0 G s t then Some G else None
      end
  | None => None
  end.

Definition arg_atom3 d0 ls (S : list (mode * src)) G (e : expr) :=
  match e with
  | Lit _ => sym_atom3 d0 ls G e
  | Move q => if clear_of Change q (locs S) then sym_atom3 d0 ls G e else None
  | _ => None
  end.

Section Atoms3.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Let I := callee_layout (length P) d0.
Let C := callee_scope c gs0.

Lemma ready_src_sound G m s t : valid d0 (m,s) = true -> ready_src d0 G s t = true ->
  Core1Typing.ready_at (P ++ G) (rplace I C s) t.
Proof.
  intros V R. destruct s as [q|n fs].
  - cbn [ready_src] in R. unfold ready_b in R. destruct (get G q) as [x|] eqn:Get; [|discriminate].
    apply andb_true_iff in R as [Rd Sh]. apply shape_eqb_spec in Sh.
    exists x. split; [|split; [now apply ready_treeb_spec|exact Sh]].
    cbn [rplace]. rewrite (Core1Soundness.get_local_base I P G q eq_refl). exact Get.
  - destruct (valid_par _ _ _ _ V) as [pn [tn [mn [Fn [Mn _]]]]].
    cbn [ready_src] in R. rewrite Fn in R.
    destruct (get_fields tn fs) as [u|] eqn:Path; [|discriminate]. apply shape_eqb_spec in R. subst u.
    destruct (param_access P c d0 gs0 n fs pn tn mn t Inputs Fn Mn Path) as [p [via [b [A1 Reach]]]].
    assert (Vm : valid d0 (mn, Par n fs) = true).
    { unfold valid. cbn [snd fst]. rewrite Fn, Mn. apply may_use_own. }
    destruct (par_place P c d0 gs0 Inputs mn n fs Vm) as [g [_ [Pl [_ [_ [_ A2]]]]]].
    fold I C in Pl, A2, A1. rewrite A1 in A2. injection A2 as Ep _. rewrite Pl, <- Ep.
    destruct (Reach G) as [Get [Rd Sh]]. exists b. auto.
Qed.

Lemma src_ready_sound G m s : valid d0 (m,s) = true -> src_ready d0 G s = true ->
  place_ready (P ++ G) (rplace I C s).
Proof.
  intros V R. destruct s as [q|n fs].
  - cbn [src_ready] in R. destruct (get G q) as [x|] eqn:Get; [|discriminate].
    exists x. split; [|now apply ready_treeb_spec].
    cbn [rplace]. rewrite (Core1Soundness.get_local_base I P G q eq_refl). exact Get.
  - destruct (valid_par _ _ _ _ V) as [pn [tn [mn [Fn [Mn _]]]]].
    cbn [src_ready] in R. rewrite Fn in R.
    destruct (get_fields tn fs) as [u|] eqn:Path; [|discriminate].
    assert (Rs : ready_src d0 G (Par n fs) u = true).
    { cbn [ready_src]. rewrite Fn, Path. apply shape_eqb_refl. }
    destruct (ready_src_sound G m (Par n fs) u V Rs) as [b [Get [Rd _]]]. exists b. auto.
Qed.

Theorem sym_atom3_sound ls G e t G' : wfl d0 ls -> sym_atom3 d0 ls G e = Some (t,G') ->
  atom_type I (rscope I C ls) P G e t G'.
Proof.
  intros W. destruct e as [v|acc|q|]; cbn [sym_atom3]; try discriminate.
  - intro H. injection H as <- <-. split; [reflexivity|constructor].
  - destruct (sauth d0 ls Shared acc) as [[s ch]|] eqn:Auth; [|discriminate].
    destruct (ready_src d0 G s int_ty) eqn:R; [|discriminate]. intro H. injection H as <- <-.
    destruct (sauth_sound P c d0 gs0 Inputs Disjoint ls Shared acc s ch W Auth) as [Real [V _]].
    fold I C in Real. cbn [borrow_intent] in Real.
    destruct (Core2Soundness.authorize_parts _ _ _ _ _ _ Real) as [Raw _].
    split; [unfold atom_allowed, copy_allowed; now rewrite Real|].
    destruct (ready_src_sound G Shared s int_ty V R) as [b [Get [Rd Sh]]].
    destruct b as [x|x|l r]; cbn in Sh; try discriminate. cbn in Rd. subst x.
    econstructor; [exact Raw|exact Get].
  - destruct (kclear ls (Exclusive, Loc q) []) eqn:K; [|discriminate].
    cbn [sym_atom]. destruct (local_usable (callee_layout 0 d0) Read q) eqn:U; [|discriminate].
    destruct (get G q) as [old|] eqn:Get; [|discriminate].
    destruct (ready_treeb old) eqn:Ready; [|discriminate].
    destruct (put G q (mark false (shape old))) as [G''|] eqn:Put; [|discriminate].
    intro H. injection H as <- <-.
    destruct (permit_rscope P c d0 gs0 Inputs Disjoint ls Exclusive (Loc q) (Loc q) [] W eq_refl
      Logic.I K) as [Ex Pn]. fold I C in Ex, Pn. cbn [rplace borrow_intent] in Ex, Pn.
    split; [exact Pn|]. econstructor; try eassumption.
    + unfold owner_move_ok. change (local_usable I Read q) with (local_usable (callee_layout 0 d0) Read q).
      rewrite U. unfold permit. exact Ex.
    + now apply ready_treeb_spec.
Qed.

Theorem sym_write3_sound ls G a t G' : wfl d0 ls -> sym_write3 d0 ls G a t = Some G' ->
  write_type I (rscope I C ls) P G a t G'.
Proof.
  intros W. unfold sym_write3.
  destruct (sauth d0 ls Exclusive a) as [[s ch]|] eqn:Auth; [|discriminate].
  destruct (sauth_sound P c d0 gs0 Inputs Disjoint ls Exclusive a s ch W Auth) as [Real [V _]].
  fold I C in Real. cbn [borrow_intent] in Real.
  destruct (Core2Soundness.authorize_parts _ _ _ _ _ _ Real) as [Raw _].
  destruct a as [q|n fs].
  - cbn [sym_write]. destruct (local_usable (callee_layout 0 d0) Change q) eqn:U; [|discriminate].
    destruct (get G q) as [old|] eqn:Get; [|discriminate].
    destruct (shape_eqb (shape old) t) eqn:Shape; [|discriminate].
    apply shape_eqb_spec in Shape. intro Put.
    split; [eauto|]. econstructor; eassumption.
  - destruct (ready_src d0 G s t) eqn:R; [|discriminate]. intro H. injection H as <-.
    split; [eauto|]. econstructor; [exact Raw|]. exact (ready_src_sound G Exclusive s t V R).
Qed.

(* Under pending lends, owned arguments are literals or moves of locals
   clear of the pending local loans. *)
Theorem arg_atom3_sound ls S G e t G' : wfl d0 ls -> Forall (fun x => valid d0 x = true) S ->
  arg_atom3 d0 ls S G e = Some (t,G') ->
  atom_type I (protect (rscope I C ls) (realL I C S)) P G e t G'.
Proof.
  intros W Vs Arg. destruct e as [v| |q|]; cbn [arg_atom3] in Arg; try discriminate.
  - destruct (sym_atom3_sound ls G _ t G' W Arg) as [_ Typed]. split; [reflexivity|exact Typed].
  - destruct (clear_of Change q (locs S)) eqn:Cl; [|discriminate].
    destruct (sym_atom3_sound ls G _ t G' W Arg) as [Al Typed]. split; [|exact Typed].
    cbn [atom_allowed protect pending] in Al |- *. rewrite clear_app, Al, andb_true_r.
    exact (clear_real_local P c d0 gs0 Inputs q S Vs Cl).
Qed.
End Atoms3.

(* The frame scope: realized regions, then one pending layer per call
   whose arguments are running, exactly as the machine protects it. *)
Definition cur I C ls (Ss : list (list (mode * src))) :=
  fold_right (fun L X => protect X (realL I C L)) (rscope I C ls) Ss.

Lemma cur_flat I C ls Ss : cur I C ls Ss = protect (rscope I C ls) (realL I C (concat Ss)).
Proof.
  apply scope_ext.
  - induction Ss as [|L Ss IH]; [reflexivity|]. cbn [cur fold_right protect granted] in *. exact IH.
  - induction Ss as [|L Ss IH]; [reflexivity|]. cbn [cur fold_right protect pending concat] in *.
    fold (cur I C ls Ss). rewrite IH. unfold realL. now rewrite map_app, app_assoc.
Qed.

Lemma guarded_empty I X rs Y : guarded (CallGraph.Frame I X rs Live.empty) Y = Y.
Proof. apply scope_ext; reflexivity. Qed.

Definition ready5 d0 ls Ss d (gsym : list (option plan)) G :=
  aligned2 d0 G (parameters d) (proj gsym) && pend_ok Ss (proj gsym) && bounded G Ss &&
  bounded G [kfps ls].

Lemma realG3_entry I C gs g : In (Some g) (realG3 I C gs) ->
  exists x, In (Some x) gs /\ g = rg3 I C x.
Proof.
  unfold realG3. intro H. apply in_map_iff in H as [[x|] [E Hx]]; [|discriminate].
  injection E as <-. eauto.
Qed.

Section Nested5.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Let I := callee_layout (length P) d0.
Let C := callee_scope c gs0.

Lemma plan_clear Ss gsym x : Forall (fun y => valid d0 y = true) (concat Ss) ->
  In (Some x) gsym -> entry_ok d0 [] x \/ True -> valid d0 (fst x) = true ->
  pend_ok Ss (proj gsym) = true ->
  clear_of (borrow_intent (fst (fst x))) (rplace I C (snd (fst x))) (realL I C (concat Ss)) = true.
Proof.
  intros Vs Inx _ V Ok. destruct x as [y ch].
  exact (pend_clear P c d0 gs0 Inputs Disjoint Ss (proj gsym) y Vs V
    (in_somes _ _ (proj_in _ _ _ Inx)) Ok).
Qed.

Theorem nested_reserve5 ls Ss d args L gsym G :
  wfl d0 ls -> Forall (fun y => valid d0 y = true) (concat Ss) ->
  sym_reserve3 d0 ls true [] (parameters d) (map plain args) = Some (L,gsym) ->
  ready5 d0 ls Ss d gsym G = true ->
  reserve I (cur I C ls Ss) true [] (parameters d) args = Some (realL I C L, realG3 I C gsym) /\
  Forall (fun y => valid d0 y = true) L /\ (forall x, In (Some x) gsym -> entry_ok d0 ls x).
Proof.
  intros W Vs Plan Ready. unfold ready5 in Ready. rewrite !andb_true_iff in Ready.
  destruct Ready as [[[Al Ok] _] _].
  destruct (reserve_real3 P c d0 gs0 Inputs Disjoint ls true [] (parameters d) (map plain args) L gsym
    W (Forall_nil _) Plan) as [R [Lv Ent]]. rewrite reserve_plain in R. fold I C in R.
  split; [|split; [exact Lv|exact Ent]]. rewrite cur_flat. apply reserve_protect; [exact R|].
  intros g Ing. destruct (realG3_entry _ _ _ _ Ing) as [x [Inx ->]].
  destruct (Ent x Inx) as [V _].
  exact (plan_clear Ss gsym x Vs Inx (or_intror Logic.I) V Ok).
Qed.

Theorem nested_inputs5 ls Ss d gsym G :
  wfl d0 ls -> Forall (fun y => valid d0 y = true) (concat Ss) ->
  (forall x, In (Some x) gsym -> entry_ok d0 ls x) ->
  ready5 d0 ls Ss d gsym G = true -> disjoint_grants (realG3 I C gsym) ->
  inputs_ok (P ++ G) (cur I C ls Ss) d (realG3 I C gsym).
Proof.
  intros W Vs Ent Ready Dis. unfold ready5 in Ready. rewrite !andb_true_iff in Ready.
  destruct Ready as [[[Al Ok] B] Bk]. rewrite cur_flat.
  apply inputs_protect.
  - exact (sym_inputs3_sound P c d0 gs0 Inputs Disjoint ls d G gsym W Dis Al Ent Bk).
  - exact (bounded_real P c d0 gs0 Inputs G Ss Vs B).
  - intros n pm t m g Formal Mode Gn.
    destruct (aligned2_spec _ _ _ _ _ _ _ _ Al Formal Mode) as [s [Sn [V _]]].
    destruct (proj_nth gsym n (m,s) Sn) as [ch Gn2].
    unfold realG3 in Gn. rewrite nth_error_map, Gn2 in Gn. injection Gn as <-.
    exact (plan_clear Ss gsym ((m,s),ch) Vs (nth_error_In _ _ Gn2) (or_intror Logic.I) V Ok).
Qed.

Theorem nested_atom5 ls Ss G a t G' :
  wfl d0 ls -> Forall (fun y => valid d0 y = true) (concat Ss) ->
  match Ss with [] => sym_atom3 d0 ls G a | _ => arg_atom3 d0 ls (concat Ss) G a end = Some (t,G') ->
  atom_type I (cur I C ls Ss) P G a t G'.
Proof.
  intros W Vs Atom. destruct Ss as [|L Ss].
  - exact (sym_atom3_sound P c d0 gs0 Inputs Disjoint ls G a t G' W Atom).
  - rewrite cur_flat. exact (arg_atom3_sound P c d0 gs0 Inputs Disjoint ls _ G a t G' W Vs Atom).
Qed.
End Nested5.

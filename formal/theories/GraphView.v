From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphCall GraphForward GraphNested GraphScope GraphRegion.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Soundness Exit.
Import ListNotations Core1 Core2.

(* A view result may select any origin and any path inside it that has
   the declared type. There are finitely many such choices, so the caller
   enumerates them and gives a row for each. *)
Fixpoint paths_of (t : ty) : list path :=
  [] :: match t with
        | Record l r => map (cons Fst) (paths_of l) ++ map (cons Snd) (paths_of r)
        | _ => []
        end.

Lemma paths_of_complete (t u : ty) fs : get_fields t fs = Some u -> In fs (paths_of t).
Proof.
  revert t. induction fs as [|f fs IH]; intros t Get; [destruct t; now left|].
  destruct t as [x|x|l r]; [destruct f; discriminate|destruct f; discriminate|].
  cbn [paths_of]. right. apply in_or_app.
  destruct f; cbn in Get; [left|right]; apply in_map; exact (IH _ Get).
Qed.

Definition selectorb (ps : formals) m t o n fs :=
  existsb (Nat.eqb n) (origin_indices ps o) &&
  match nth_error ps n with
  | Some (pm,input) =>
      match loan_mode pm with
      | Some source => may_use (borrow_intent m) source &&
          match get_fields input fs with Some u => shape_eqb u t | None => false end
      | None => false
      end
  | None => false
  end.

Lemma existsb_nat n ns : existsb (Nat.eqb n) ns = true <-> In n ns.
Proof.
  rewrite existsb_exists. split.
  - intros [x [In E]]. apply Nat.eqb_eq in E. now subst.
  - intro In. exists n. split; [exact In|apply Nat.eqb_refl].
Qed.

Lemma selectorb_spec ps m t o n fs :
  selectorb ps m t o n fs = true <-> Core1Typing.selector ps m t o n fs.
Proof.
  unfold selectorb, Core1Typing.selector. rewrite andb_true_iff, existsb_nat. split.
  - intros [In Rest]. split; [exact In|].
    destruct (nth_error ps n) as [[pm input]|]; [|discriminate].
    destruct (loan_mode pm) as [source|] eqn:Mode; [|discriminate].
    apply andb_true_iff in Rest as [U Path].
    destruct (get_fields input fs) as [u|] eqn:G; [|discriminate]. apply shape_eqb_spec in Path. subst u.
    exists pm, input, source. auto.
  - intros [In [pm [input [source [N [Mode [U Path]]]]]]]. split; [exact In|].
    rewrite N, Mode, Path. unfold view_mode in U. rewrite U. apply shape_eqb_refl.
Qed.

Fixpoint nodupb (ns : list nat) : bool :=
  match ns with [] => true | n :: r => negb (existsb (Nat.eqb n) r) && nodupb r end.
Lemma nodupb_spec ns : nodupb ns = true -> NoDup ns.
Proof.
  induction ns as [|n ns IH]; cbn; intro H; [constructor|].
  apply andb_true_iff in H as [N D]. constructor; [|exact (IH D)].
  intro In. apply existsb_nat in In. now rewrite In in N.
Qed.

Definition borrowed_with (ps : formals) m i :=
  match nth_error ps i with
  | Some (pm,_) => match loan_mode pm with Some source => may_use (borrow_intent m) source | None => false end
  | None => false
  end.
Definition valid_originb (ps : formals) (r : result) :=
  match r with
  | Owned _ => true
  | View m _ o => let ns := origin_indices ps o in
      negb (Nat.eqb (length ns) 0) && nodupb ns && forallb (borrowed_with ps m) ns
  | Scoped _ o => let ns := origin_indices ps o in
      negb (Nat.eqb (length ns) 0) && nodupb ns && forallb (borrowed_with ps Shared) ns
  end.
Lemma valid_originb_spec ps r : valid_originb ps r = true -> valid_origin ps r.
Proof.
  destruct r as [t|m t o|t o]; cbn; [trivial| |]; intro H; rewrite !andb_true_iff in H;
  destruct H as [[Ne D] B]; (split; [|split; [exact (nodupb_spec _ D)|]]).
  1,3: intro E; rewrite E in Ne; discriminate.
  all: apply Forall_forall; intros i In; pose proof (proj1 (forallb_forall _ _) B i In) as Bi;
    unfold borrowed_with in Bi; destruct (nth_error ps i) as [[pm u]|]; [|discriminate];
    destruct (loan_mode pm) as [source|] eqn:Mode; [|discriminate];
    exists pm, u, source; split; [reflexivity|split; [exact Mode|exact Bi]].
Qed.

(* The symbolic origin footprint of a view built from a call plan. *)
Fixpoint vfp (gsym : list (option plan)) m (ns : list nat) : option (list (mode * src)) :=
  match ns with
  | [] => Some []
  | n :: r => match nth_error gsym n, vfp gsym m r with
              | Some (Some ((_,s),_)), Some L => Some ((m,s) :: L)
              | _, _ => None
              end
  end.

Lemma origin_locks_real I C gsym m ns :
  origin_locks (realG3 I C gsym) m ns = option_map (realL I C) (vfp gsym m ns).
Proof.
  induction ns as [|n ns IH]; [reflexivity|]. cbn [origin_locks vfp]. rewrite IH.
  unfold realG3. rewrite nth_error_map.
  destruct (nth_error gsym n) as [[[[mn sn] ch]|]|]; cbn; destruct (vfp gsym m ns); reflexivity.
Qed.

Lemma origin_locks_some gs m ns :
  (forall i, In i ns -> exists g, nth_error gs i = Some (Some g)) ->
  exists L, origin_locks gs m ns = Some L.
Proof.
  induction ns as [|n ns IH]; intro H; [now exists []|]. cbn [origin_locks].
  destruct (H n (or_introl eq_refl)) as [g G]. rewrite G.
  destruct (IH (fun i In => H i (or_intror In))) as [L E]. rewrite E. eauto.
Qed.

(* Callee side: a selector the signature allows, with all origins borrowed. *)
Definition view_ok d0 n fs :=
  match returns d0 with
  | View m t o => selectorb (parameters d0) m t o n fs && valid_originb (parameters d0) (returns d0)
  | Owned _ | Scoped _ _ => false
  end.

(* Caller side: every allowed selection lands on a row whose innermost
   level is the bound view, with the origins as its footprint. *)
Definition view_cont (rows : list row5) ls (d : definition) (gsym : list (option plan)) G q :=
  match returns d with
  | View m t o =>
      let ns := origin_indices (parameters d) o in
      match vfp gsym m ns with
      | Some fp => forallb (fun n =>
          match nth_error (parameters d) n, nth_error gsym n with
          | Some (_,input), Some (Some ((_,sn),chn)) =>
              forallb (fun fs => negb (selectorb (parameters d) m t o n fs) ||
                present5 rows q G (LChild m (sext sn fs) chn fp :: ls)) (paths_of input)
          | _, _ => false
          end) ns
      | None => false
      end
  | Owned _ | Scoped _ _ => false
  end.

Section Back.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Let I := callee_layout (length P) d0.
Let C := callee_scope c gs0.

(* Whatever origin and path the callee selects, the caller's new scope is
   one more child level, and the table has a row for it. *)
Lemma view_back (rows : list row5) ls d gsym G q m t o n fs c' :
  returns d = View m t o -> view_cont rows ls d gsym G q = true ->
  (forall x, In (Some x) gsym -> entry_ok d0 ls x) ->
  Core1Typing.selector (parameters d) m t o n fs ->
  return_scope (rscope I C ls) (realG3 I C gsym) (parameters d) m o n fs = Some c' ->
  exists sn chn fp, c' = rscope I C (LChild m (sext sn fs) chn fp :: ls) /\
    In (q, G, LChild m (sext sn fs) chn fp :: ls) rows.
Proof.
  intros Ret Cont Ent Sel Scope. pose proof Sel as Sel'.
  destruct Sel as [In [pm [input [source [N [Mode [U Path]]]]]]].
  unfold view_cont in Cont. rewrite Ret in Cont.
  destruct (vfp gsym m (origin_indices (parameters d) o)) as [fp|] eqn:Fp; [|discriminate].
  pose proof (proj1 (forallb_forall _ _) Cont n In) as Here. cbv beta in Here. rewrite N in Here.
  destruct (nth_error gsym n) as [[[[mn sn] chn]|]|] eqn:Gn; try discriminate.
  pose proof (proj1 (forallb_forall _ _) Here fs (paths_of_complete _ _ _ Path)) as Row.
  cbv beta in Row. rewrite (proj2 (selectorb_spec _ _ _ _ _ _) Sel') in Row. cbn [negb orb] in Row.
  exists sn, chn, fp. split; [|exact (present5_in _ _ _ _ Row)].
  destruct (Ent _ (nth_error_In _ _ Gn)) as [V _]. cbn [fst] in V.
  pose proof (found_valid P c d0 gs0 Inputs mn sn V) as Found. fold C in Found.
  unfold return_scope, Core1.return_scope in Scope.
  unfold realG3 in Scope. rewrite nth_error_map, Gn in Scope. fold (realG3 I C gsym) in Scope.
  rewrite origin_locks_real, Fp in Scope. cbn [option_map] in Scope.
  destruct (_ && _) eqn:Guard in Scope; [|discriminate]. injection Scope as <-.
  cbn [rscope kid_grant]. unfold Core2.extend. f_equal. f_equal.
  cbn [rg3 lend_grant target ancestors fst snd]. unfold kid_grant. now rewrite (rplace_sext I C sn fs Found).
Qed.
End Back.

Lemma callee_grants P c d0 gs0 i : inputs_ok P c d0 gs0 ->
  borrowed_with (parameters d0) Shared i = true \/ (exists m, borrowed_with (parameters d0) m i = true) ->
  exists g, nth_error gs0 i = Some (Some g) /\
    exists pm t source, nth_error (parameters d0) i = Some (pm,t) /\ loan_mode pm = Some source /\
      grant_mode g = source.
Proof.
  intros [_ [_ In]] B. assert (Bm : exists m, borrowed_with (parameters d0) m i = true)
    by (destruct B as [B|B]; [now exists Shared|exact B]).
  destruct Bm as [m Bm]. unfold borrowed_with in Bm.
  destruct (nth_error (parameters d0) i) as [[pm t]|] eqn:N; [|discriminate].
  destruct (loan_mode pm) as [source|] eqn:Mode; [|discriminate].
  destruct (In i pm t source N Mode) as [g [via [Gi [Gm _]]]].
  exists g. split; [exact Gi|]. exists pm, t, source. auto.
Qed.

(* Callee side: with its own inputs in hand, the selected view has an
   origin lock set and a return scope in any caller scope. *)
Lemma callee_view P c d0 gs0 n fs m t o : inputs_ok P c d0 gs0 -> returns d0 = View m t o ->
  view_ok d0 n fs = true ->
  Core1Typing.selector (parameters d0) m t o n fs /\
  valid_origin (parameters d0) (returns d0) /\
  (exists L, origin_locks gs0 m (origin_indices (parameters d0) o) = Some L) /\
  forall c', exists D, return_scope c' gs0 (parameters d0) m o n fs = Some D.
Proof.
  intros Inputs Ret Ok. unfold view_ok in Ok. rewrite Ret in Ok. apply andb_true_iff in Ok as [Sel Vo].
  pose proof Vo as Vo'. cbn [valid_originb] in Vo'.
  rewrite !andb_true_iff in Vo'. destruct Vo' as [_ Bs].
  assert (Each : forall i, In i (origin_indices (parameters d0) o) -> exists g, nth_error gs0 i = Some (Some g)).
  { intros i In. destruct (callee_grants P c d0 gs0 i Inputs
      (or_intror (ex_intro _ m (proj1 (forallb_forall _ _) Bs i In)))) as [g [Gi _]]. eauto. }
  apply selectorb_spec in Sel. pose proof Sel as Sel'.
  destruct Sel as [In [pm [input [source [N [Mode [U Path]]]]]]].
  destruct (origin_locks_some gs0 m _ Each) as [L Locks].
  split; [exact Sel'|split; [rewrite Ret; exact (valid_originb_spec _ _ Vo)|split; [eauto|]]].
  intro c'. destruct (callee_grants P c d0 gs0 n Inputs
      (or_intror (ex_intro _ m (proj1 (forallb_forall _ _) Bs n In)))) as [g [Gn [pm' [t' [src' [N' [M' Gm]]]]]]].
  rewrite N in N'. injection N' as <- <-. rewrite Mode in M'. injection M' as <-.
  unfold return_scope, Core1.return_scope. rewrite Gn, Locks.
  rewrite (proj2 (existsb_nat n _) In), Gm. unfold view_mode in U. rewrite U. cbn. eauto.
Qed.

Import Effects Modular.

Definition finV d0 rows ls d gsym q :=
  fun G' => ready5 d0 ls [] d gsym G' && view_cont rows ls d gsym G' q.

(* A view call is a top-level call bound by BindView. Its arguments are
   checked as in slice 2c; the continuation enumerates the selections. *)
Definition view_call g d0 rows ls G fn args q :=
  match nth_error (CallGraph.functions g) fn with
  | Some (d,_) =>
      match returns d with
      | View _ _ _ => valid_originb (parameters d) (returns d) &&
          match sym_reserve3 d0 ls true [] (parameters d) (map plain args) with
          | Some (L,gsym) => ready5 d0 ls [] d gsym G &&
              args5 (fun G' e' K' => eval5 g d0 ls [L] G' e' K') d0 ls [L] (parameters d) args G
                (finV d0 rows ls d gsym q)
          | None => false
          end
      | Owned _ | Scoped _ _ => false
      end
  | None => false
  end.

Definition node6_ok g d0 (rows : list row5) give (r : row5) :=
  let '(pc,G,ls) := r in
  wflb d0 ls &&
  match code g pc with
  | Some (Eval e k) =>
      match k with
      | BindView q => match e with Call fn args => view_call g d0 rows ls G fn args q | Atom _ => false end
      | _ => public_sink k && eval5 g d0 ls [] G e (fun t G' => sink5 give d0 rows ls k t G')
      end
  | Some (Open Exit.Block q) => present5 rows q G (LOpen Exit.Block :: ls)
  | Some (Borrow m a q) =>
      match sauth d0 ls m a with
      | Some (s,ch) => src_ready d0 G s && present5 rows q G (LChild m s ch [(m,s)] :: ls)
      | None => false
      end
  | Some (EndChild q) =>
      match ls with LChild _ _ _ _ :: r => present5 rows q G (LHidden :: r) | _ => false end
  | Some (FallTo q) => match ls with _ :: r => present5 rows q G r | [] => false end
  | Some (CallGraph.ReturnView n fs) => view_ok d0 n fs
  | _ => false
  end.

Section Frame6.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row5).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool).

Abbreviation FR ls Ss := (frame5 d0 P c gs0 ls Ss).
Abbreviation I := (I5 d0 P).
Abbreviation C := (C5 c gs0).

Inductive ctx6 (ls : list level) : list (list (mode * src)) -> sink -> (ty -> facts -> bool) -> Prop :=
| CTop6 k : ctx6 ls [] k (fun t G => sink5 give d0 rows ls k t G)
| CArg6 Ss k K d entry tr L gsym done t ps args slots :
    ctx6 ls Ss k K -> In (d,entry) (CallGraph.functions g) -> returns d = Owned tr ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 ls x) ->
    ctx6 ls (L :: Ss) (Argument d entry ps args slots (realG3 I C gsym) (cur I C ls Ss) k)
      (fun u G => shape_eqb u t &&
         args5 (fun G' e' K' => eval5 g d0 ls (L :: Ss) G' e' K') d0 ls (L :: Ss) ps args G
           (finK5 d0 ls Ss d gsym tr K))
| CArgV6 d entry m tv o L gsym done t ps args slots q :
    In (d,entry) (CallGraph.functions g) -> returns d = View m tv o ->
    valid_originb (parameters d) (returns d) = true ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 ls x) ->
    ctx6 ls [L] (Argument d entry ps args slots (realG3 I C gsym) (cur I C ls []) (BindView q))
      (fun u G => shape_eqb u t &&
         args5 (fun G' e' K' => eval5 g d0 ls [L] G' e' K') d0 ls [L] ps args G
           (finV d0 rows ls d gsym q)).

Inductive inv6 : pred :=
| SAt pc G ls : In (pc,G,ls) rows -> inv6 (State (FR ls []) stack (CallGraph.At pc)) (P ++ G)
| SCompute ls Ss e k K G : wfl d0 ls -> ctx6 ls Ss k K -> VS d0 Ss -> eval5 g d0 ls Ss G e K = true ->
    inv6 (State (FR ls Ss) stack (CallGraph.Compute e k)) (P ++ G)
| SComputeV ls fn args q G : wfl d0 ls -> view_call g d0 rows ls G fn args q = true ->
    inv6 (State (FR ls []) stack (CallGraph.Compute (Call fn args) (BindView q))) (P ++ G)
| SDeliver ls Ss v k K G : wfl d0 ls -> ctx6 ls Ss k K -> VS d0 Ss -> K (shape v) G = true ->
    inv6 (State (FR ls Ss) stack (CallGraph.Deliver v k)) (P ++ G)
| SReturn ls v G : give (shape v) G = true ->
    inv6 (State (FR ls []) stack (CallGraph.Unwind (Return v) [])) (P ++ G)
| SView ls n fs L G : view_ok d0 n fs = true ->
    inv6 (State (FR ls []) stack (CallGraph.Unwind (ViewResult n fs) L)) (P ++ G)
| SFall ls l q G : In (q,G,ls) rows ->
    inv6 (State (FR (l :: ls) []) stack (CallGraph.Unwind (Fall q) [])) (P ++ G)
| SGather ls Ss k K d entry tr L gsym done ps args slots G :
    wfl d0 ls -> ctx6 ls Ss k K -> VS d0 Ss -> In (d,entry) (CallGraph.functions g) ->
    returns d = Owned tr -> done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 ls x) ->
    args5 (fun G' e' K' => eval5 g d0 ls (L :: Ss) G' e' K') d0 ls (L :: Ss) ps args G
      (finK5 d0 ls Ss d gsym tr K) = true ->
    inv6 (State (FR ls (L :: Ss)) stack
      (Gather d entry ps args slots (realG3 I C gsym) (cur I C ls Ss) k)) (P ++ G)
| SGatherV ls d entry m tv o L gsym done ps args slots q G :
    wfl d0 ls -> In (d,entry) (CallGraph.functions g) -> returns d = View m tv o ->
    valid_originb (parameters d) (returns d) = true ->
    done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 ls x) ->
    args5 (fun G' e' K' => eval5 g d0 ls [L] G' e' K') d0 ls [L] ps args G (finV d0 rows ls d gsym q) = true ->
    inv6 (State (FR ls [L]) stack
      (Gather d entry ps args slots (realG3 I C gsym) (cur I C ls []) (BindView q))) (P ++ G).
End Frame6.

Lemma ctx6_settled g d0 rows P c gs0 give ls Ss k K t G :
  ctx6 g d0 rows P c gs0 give ls Ss k K -> K t G = true -> settled k.
Proof.
  intros Ctx Kt. destruct Ctx; [|exact Logic.I|exact Logic.I].
  destruct k; cbn [sink5] in Kt; try discriminate; exact Logic.I.
Qed.

Section Stable6.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row5).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool) (post : spec) (exit : pred).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Hypothesis Nodes : forallb (node6_ok g d0 rows give) rows = true.
Hypothesis RetH : forall v G X, give (shape v) G = true ->
  checks post (route g disj exit X (return_step (frame5 d0 P c gs0 [] []) stack (Return v)) (P ++ G))
    (return_step (frame5 d0 P c gs0 [] []) stack (Return v)) (P ++ G).
Hypothesis ViewH : forall n fs (G : facts) X, view_ok d0 n fs = true ->
  checks post (route g disj exit X (return_step (frame5 d0 P c gs0 [] []) stack (ViewResult n fs)) (P ++ G))
    (return_step (frame5 d0 P c gs0 [] []) stack (ViewResult n fs)) (P ++ G).
Hypothesis LockH : forall ls n fs, view_ok d0 n fs = true -> exists L,
  node_step (frame5 d0 P c gs0 ls []) stack (CallGraph.ReturnView n fs) =
    Next (State (frame5 d0 P c gs0 ls []) stack (CallGraph.Unwind (ViewResult n fs) L)).

Abbreviation J := (inv6 g d0 rows P c gs0 stack give).
Abbreviation FR ls Ss := (frame5 d0 P c gs0 ls Ss).
Abbreviation I := (I5 d0 P).
Abbreviation C := (C5 c gs0).
Abbreviation CU ls Ss := (cur (I5 d0 P) (C5 c gs0) ls Ss).
Abbreviation SAt' := (SAt g d0 rows P c gs0 stack give).
Abbreviation CArg' := (CArg6 g d0 rows P c gs0 give).
Abbreviation CArgV' := (CArgV6 g d0 rows P c gs0 give).

Lemma call_reserve ls Ss k fn args d entry L gsym :
  nth_error (CallGraph.functions g) fn = Some (d,entry) ->
  reserve I (CU ls Ss) true [] (parameters d) args = Some (realL I C L, realG3 I C gsym) ->
  decode g (State (FR ls Ss) stack (CallGraph.Compute (Call fn args) k)) =
    Reserve (CU ls Ss) d (realG3 I C gsym)
      (State (rescope (FR ls Ss) (protect (CU ls Ss) (realL I C L))) stack
        (Gather d entry (parameters d) args [] (realG3 I C gsym) (CU ls Ss) k)).
Proof.
  intros Fn R.
  change (decode g (State (FR ls Ss) stack (CallGraph.Compute (Call fn args) k))) with
    (match nth_error (CallGraph.functions g) fn with
     | None => Bad
     | Some (d,entry) =>
         match reserve (layout_of (FR ls Ss)) (effective (FR ls Ss)) true [] (parameters d) args with
         | None => Bad
         | Some (L,gs) => Reserve (effective (FR ls Ss)) d gs
             (State (rescope (FR ls Ss) (protect (CU ls Ss) L)) stack
               (Gather d entry (parameters d) args [] gs (CU ls Ss) k))
         end
     end).
  rewrite eff5, Fn. change (layout_of (FR ls Ss)) with I. now rewrite R.
Qed.

Theorem frame6_stable : stable g disj post exit J.
Proof.
  intros k F Inv. unfold obligation.
  destruct Inv as [pc G ls In|ls Ss e k K G W Ctx Vs Ev|ls fn args q G W V|ls Ss v k K G W Ctx Vs Kv
    |ls v G Gv|ls n fs L G Ok|ls l q G In
    |ls Ss k K d entry tr L gsym done ps args slots G W Ctx Vs InF Ret Done Slots Lv Dis Ent Args
    |ls d entry m tv o L gsym done ps args slots q G W InF Ret Vo Done Slots Lv Dis Ent Args].
  - pose proof (proj1 (forallb_forall _ _) Nodes _ In) as Node. cbn [node6_ok] in Node.
    apply andb_true_iff in Node as [Wb Node]. pose proof (wflb_spec _ _ Wb) as W.
    destruct (code g pc) as [op|] eqn:Code; [|discriminate].
    assert (Dec : decode g (State (FR ls []) stack (CallGraph.At pc)) = dispatch_node g (FR ls []) stack op).
    { unfold decode. cbn [here callers doing]. now rewrite Code. }
    rewrite Dec. destruct op; try discriminate.
    + destruct dst; try (apply andb_true_iff in Node as [Public Ev]; cbn [dispatch_node node_step];
        rewrite Public; cbn [route checks];
        exact (SCompute g d0 rows P c gs0 stack give ls [] e _ _ G W
          (CTop6 g d0 rows P c gs0 give ls _) (Forall_nil _) Ev)).
      destruct e as [a|fn args]; [discriminate|].
      cbn [dispatch_node node_step public_sink route checks].
      exact (SComputeV g d0 rows P c gs0 stack give ls fn args next G W Node).
    + destruct b; [|discriminate]. cbn [dispatch_node node_step route checks].
      exact (SAt' next G (LOpen Exit.Block :: ls) (present5_in _ _ _ _ Node)).
    + destruct (sauth d0 ls m a) as [[s ch]|] eqn:Auth; [|discriminate].
      apply andb_true_iff in Node as [Rs Pr].
      destruct (sauth_sound P c d0 gs0 Inputs Disjoint ls m a s ch W Auth) as [Real [V _]].
      change (authorize (layout_of (FR ls [])) (CU ls []) (borrow_intent m) a =
        Some (rplace I C s, rvia_chain C ch)) in Real.
      cbn [dispatch_node node_step]. rewrite eff5, Real. cbn [route checks].
      split; [exact (src_ready_sound P c d0 gs0 Inputs G m s V Rs)|].
      exact (SAt' next G (LChild m s ch [(m,s)] :: ls) (present5_in _ _ _ _ Pr)).
    + destruct ls as [|[b|m s ch fp|] r]; try discriminate.
      cbn [dispatch_node node_step]. rewrite end_child5. cbn [route checks].
      exact (SAt' next G (LHidden :: r) (present5_in _ _ _ _ Node)).
    + destruct ls as [|l r]; [discriminate|]. cbn [dispatch_node node_step route checks].
      exact (SFall g d0 rows P c gs0 stack give r l next G (present5_in _ _ _ _ Node)).
    + cbn [dispatch_node]. destruct (LockH ls n fs Node) as [L Step]. rewrite Step.
      cbn [route checks]. exact (SView g d0 rows P c gs0 stack give ls n fs L G Node).
  - destruct e as [a|fn args].
    + cbn [eval5] in Ev. unfold atomK5 in Ev.
      destruct (atom_in5 d0 ls Ss G a) as [[t G']|] eqn:A; [|discriminate].
      change (decode g (State (FR ls Ss) stack (CallGraph.Compute (Atom a) k))) with
        (ReadAtom (layout_of (FR ls Ss)) (effective (FR ls Ss)) a
          (fun v => State (FR ls Ss) stack (CallGraph.Deliver v k))).
      rewrite eff5. cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (nested_atom5 P c d0 gs0 Inputs Disjoint ls Ss G a t G' W Vs A)|].
      intros v Sv _. apply (SDeliver g d0 rows P c gs0 stack give ls Ss v k K G' W Ctx Vs).
      now rewrite Sv.
    + cbn [eval5] in Ev.
      destruct (nth_error (CallGraph.functions g) fn) as [[d entry]|] eqn:Fn; [|discriminate].
      destruct (returns d) as [tr| |] eqn:Ret; [|discriminate|discriminate].
      destruct (sym_reserve3 d0 ls true [] (parameters d) (map plain args)) as [[L gsym]|] eqn:Plan;
        [|discriminate].
      apply andb_true_iff in Ev as [Ready Args].
      destruct (nested_reserve5 P c d0 gs0 Inputs Disjoint ls Ss d args L gsym G W Vs Plan Ready)
        as [R [Lv Ent]].
      pose proof (reserve_disjoint _ _ _ _ _ _ _ _ R) as Dis.
      rewrite (call_reserve ls Ss k fn args d entry L gsym Fn R). cbn [route checks].
      split; [exact (nested_inputs5 P c d0 gs0 Inputs Disjoint ls Ss d gsym G W Vs Ent Ready Dis)|].
      exact (SGather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym [] (parameters d) args [] G
        W Ctx Vs (nth_error_In _ _ Fn) Ret eq_refl (Forall2_nil _) Lv Dis Ent Args).
  - unfold view_call in V.
    destruct (nth_error (CallGraph.functions g) fn) as [[d entry]|] eqn:Fn; [|discriminate].
    destruct (returns d) as [tr|m tv o|] eqn:Ret; [discriminate| |discriminate].
    apply andb_true_iff in V as [Vo V].
    destruct (sym_reserve3 d0 ls true [] (parameters d) (map plain args)) as [[L gsym]|] eqn:Plan;
      [|discriminate].
    apply andb_true_iff in V as [Ready Args].
    rewrite <- Ret in Vo.
    destruct (nested_reserve5 P c d0 gs0 Inputs Disjoint ls [] d args L gsym G W (Forall_nil _) Plan Ready)
      as [R [Lv Ent]].
    pose proof (reserve_disjoint _ _ _ _ _ _ _ _ R) as Dis.
    rewrite (call_reserve ls [] (BindView q) fn args d entry L gsym Fn R). cbn [route checks].
    split; [exact (nested_inputs5 P c d0 gs0 Inputs Disjoint ls [] d gsym G W (Forall_nil _) Ent Ready Dis)|].
    exact (SGatherV g d0 rows P c gs0 stack give ls d entry m tv o L gsym [] (parameters d) args [] q G
      W (nth_error_In _ _ Fn) Ret Vo eq_refl (Forall2_nil _) Lv Dis Ent Args).
  - destruct Ctx as [k0|Ss0 k0 K0 d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent
      |d entry m tv o L gsym done t ps args slots q InF Ret Vo Done Slots Lv Dis Ent].
    + change (decode g (State (FR ls []) stack (CallGraph.Deliver v k0))) with
        (deliver_step (FR ls []) stack v k0).
      destruct k0; cbn [sink5] in Kv; try discriminate; cbn [deliver_step].
      * cbn [route checks]. apply SAt'. now apply present5_in.
      * destruct (sym_write3 d0 ls G a (shape v)) as [G'|] eqn:Wr; [|discriminate].
        rewrite eff5. cbn [route checks].
        exists P, G, G'. split; [reflexivity|]. split; [reflexivity|].
        split; [exact (sym_write3_sound P c d0 gs0 Inputs Disjoint ls G a (shape v) G' W Wr)|].
        apply SAt'. now apply present5_in.
      * apply andb_true_iff in Kv as [Kv No]. apply andb_true_iff in Kv as [Int Yes].
        destruct v as [z|u|l r]; try discriminate. cbn [route checks].
        destruct (Z.eqb z 0); apply SAt'; now apply present5_in.
      * cbn [route checks]. now apply SReturn.
    + change (decode g (State (FR ls (L :: Ss0)) stack (CallGraph.Deliver v
        (Argument d entry ps args slots (realG3 I C gsym) (CU ls Ss0) k0)))) with
        (deliver_step (FR ls (L :: Ss0)) stack v
          (Argument d entry ps args slots (realG3 I C gsym) (CU ls Ss0) k0)).
      cbn [deliver_step route checks].
      apply andb_true_iff in Kv as [U Args]. apply shape_eqb_spec in U.
      unfold VS in Vs. cbn [concat] in Vs. apply valid_app in Vs as [_ Vs0].
      apply (SGather g d0 rows P c gs0 stack give ls Ss0 k0 K0 d entry tr L gsym (done ++ [(ByTake,t)])
        ps args (slots ++ [occupied v]) G W Ctx Vs0 InF Ret); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        subst t. apply Soundness.filled_matches.
    + change (decode g (State (FR ls [L]) stack (CallGraph.Deliver v
        (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q))))) with
        (deliver_step (FR ls [L]) stack v
          (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q))).
      cbn [deliver_step route checks].
      apply andb_true_iff in Kv as [U Args]. apply shape_eqb_spec in U.
      apply (SGatherV g d0 rows P c gs0 stack give ls d entry m tv o L gsym (done ++ [(ByTake,t)])
        ps args (slots ++ [occupied v]) q G W InF Ret Vo); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        subst t. apply Soundness.filled_matches.
  - destruct ls as [|l r].
    + change (decode g (State (FR [] []) stack (CallGraph.Unwind (Return v) []))) with
        (return_step (FR [] []) stack (Return v)).
      exact (RetH v G J Gv).
    + assert (Step : decode g (State (FR (l :: r) []) stack (CallGraph.Unwind (Return v) [])) =
        Next (State (FR r []) stack (CallGraph.Unwind (Return v) []))) by (destruct l; reflexivity).
      rewrite Step. cbn [route checks]. now apply SReturn.
  - destruct ls as [|l r].
    + change (decode g (State (FR [] []) stack (CallGraph.Unwind (ViewResult n fs) L))) with
        (return_step (FR [] []) stack (ViewResult n fs)).
      exact (ViewH n fs G J Ok).
    + assert (Step : decode g (State (FR (l :: r) []) stack (CallGraph.Unwind (ViewResult n fs) L)) =
        Next (State (FR r []) stack (CallGraph.Unwind (ViewResult n fs) L))) by (destruct l; reflexivity).
      rewrite Step. cbn [route checks]. now apply SView.
  - assert (Step : decode g (State (FR (l :: ls) []) stack (CallGraph.Unwind (Fall q) [])) =
      Next (State (FR ls []) stack (CallGraph.At q))) by (destruct l; reflexivity).
    rewrite Step. cbn [route checks]. now apply SAt'.
  - change (decode g (State (FR ls (L :: Ss)) stack
      (Gather d entry ps args slots (realG3 I C gsym) (CU ls Ss) k))) with
      (gather_step (FR ls (L :: Ss)) stack d entry ps args slots (realG3 I C gsym) (CU ls Ss) k).
    assert (VL : VS d0 (L :: Ss)).
    { unfold VS in *. cbn [concat]. apply valid_app. split; assumption. }
    destruct ps as [|[[] t] ps], args as [|a args]; try (cbn [args5] in Args; discriminate).
    + cbn [args5] in Args. unfold finK5 in Args. apply andb_true_iff in Args as [Ready Kt].
      rewrite app_nil_r in Done.
      pose proof (nested_inputs5 P c d0 gs0 Inputs Disjoint ls Ss d gsym G W Vs Ent Ready Dis) as Inp.
      assert (Back : sub (result_at (P ++ G)
          (Saved (rescope (FR ls (L :: Ss)) (CU ls Ss)) d (realG3 I C gsym) k) stack) J).
      { intros k' F' R. destruct R as [t' v R Sv|m t' o n fs q c' R|t3 o3 n3 ns3 u3 v3 x3 q3 c3 R]; cbn [signature] in R; [|congruence|congruence].
        rewrite Ret in R. injection R as <-.
        apply (SDeliver g d0 rows P c gs0 stack give ls Ss v k K G W Ctx Vs). now rewrite Sv. }
      pose proof (ctx6_settled _ _ _ _ _ _ _ _ _ _ _ tr G Ctx Kt) as Kind.
      destruct k; try contradiction; cbn [gather_step]; rewrite Ret, guarded5; cbn [route checks];
        (split; [exact Inp|]);
        (split; [unfold valid_origin; rewrite Ret; exact Logic.I|]);
        (split; [rewrite <- Done; exact Slots|]);
        eexists entry, (Saved _ d _ _), stack;
        (split; [exact InF|]); (split; [exact Dis|]);
        (split; [exact Inp|]);
        (split; [reflexivity|]); (split; [reflexivity|]); (split; [reflexivity|]);
        (split; [reflexivity|]); (split; [unfold compatible; cbn [signature]; now rewrite Ret|]);
        exact Back.
    + destruct a as [acc|q|v|e]; cbn [args5] in Args; try discriminate.
      cbn [gather_step route checks].
      apply (SGather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym (done ++ [(ByBorrow,t)])
        ps args (slots ++ [empty_cells t]) G W Ctx Vs InF Ret); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        apply Soundness.blank_matches.
    + destruct a as [acc|q|v|e]; cbn [args5] in Args; try discriminate.
      cbn [gather_step route checks].
      apply (SGather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym (done ++ [(ByMut,t)])
        ps args (slots ++ [empty_cells t]) G W Ctx Vs InF Ret); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        apply Soundness.blank_matches.
    + destruct a as [acc|q|v|e]; cbn [args5] in Args; try discriminate;
        cbn [gather_step owned_argument route checks].
      * exact (SCompute g d0 rows P c gs0 stack give ls (L :: Ss) (Atom (Move q)) _ _ G W
          (CArg' ls Ss k K d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent)
          VL Args).
      * exact (SCompute g d0 rows P c gs0 stack give ls (L :: Ss) (Atom (Lit v)) _ _ G W
          (CArg' ls Ss k K d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent)
          VL Args).
      * exact (SCompute g d0 rows P c gs0 stack give ls (L :: Ss) e _ _ G W
          (CArg' ls Ss k K d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent)
          VL Args).
  - change (decode g (State (FR ls [L]) stack
      (Gather d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q)))) with
      (gather_step (FR ls [L]) stack d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q)).
    assert (VL : VS d0 [L]).
    { unfold VS. cbn [concat]. now rewrite app_nil_r. }
    destruct ps as [|[[] t] ps], args as [|a args]; try (cbn [args5] in Args; discriminate).
    + cbn [args5] in Args. unfold finV in Args. apply andb_true_iff in Args as [Ready Cont].
      rewrite app_nil_r in Done.
      pose proof (nested_inputs5 P c d0 gs0 Inputs Disjoint ls [] d gsym G W (Forall_nil _) Ent Ready Dis)
        as Inp.
      assert (Back : sub (result_at (P ++ G)
          (Saved (rescope (FR ls [L]) (CU ls [])) d (realG3 I C gsym) (BindView q)) stack) J).
      { intros k' F' R. destruct R as [t' v R Sv|m' t' o' n fs q' c' R Dst Sel Scope|t3 o3 n3 ns3 u3 v3 x3 q3 c3 R];
          cbn [signature] in R; rewrite Ret in R; [discriminate| |discriminate].
        injection R as <- <- <-. cbn in Dst. injection Dst as <-. cbn in Scope.
        destruct (view_back P c d0 gs0 Inputs rows ls d gsym G q m tv o n fs c' Ret Cont Ent Sel Scope)
          as [sn [chn [fp [-> Row]]]].
        exact (SAt' q G (LChild m (sext sn fs) chn fp :: ls) Row). }
      cbn [gather_step]. rewrite Ret, guarded5. cbn [route checks].
      split; [exact Inp|].
      split; [rewrite Ret; apply valid_originb_spec; rewrite <- Ret; exact Vo|].
      split; [rewrite <- Done; exact Slots|].
      eexists entry, (Saved _ d _ _), stack.
      split; [exact InF|]. split; [exact Dis|]. split; [exact Inp|].
      split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
      split; [unfold compatible; cbn [signature]; rewrite Ret; split; [now exists q|exact Inp]|].
      exact Back.
    + destruct a as [acc|q'|v|e]; cbn [args5] in Args; try discriminate.
      cbn [gather_step route checks].
      apply (SGatherV g d0 rows P c gs0 stack give ls d entry m tv o L gsym (done ++ [(ByBorrow,t)])
        ps args (slots ++ [empty_cells t]) q G W InF Ret Vo); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        apply Soundness.blank_matches.
    + destruct a as [acc|q'|v|e]; cbn [args5] in Args; try discriminate.
      cbn [gather_step route checks].
      apply (SGatherV g d0 rows P c gs0 stack give ls d entry m tv o L gsym (done ++ [(ByMut,t)])
        ps args (slots ++ [empty_cells t]) q G W InF Ret Vo); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        apply Soundness.blank_matches.
    + destruct a as [acc|q'|v|e]; cbn [args5] in Args; try discriminate;
        cbn [gather_step owned_argument route checks].
      * exact (SCompute g d0 rows P c gs0 stack give ls [L] (Atom (Move q')) _ _ G W
          (CArgV' ls d entry m tv o L gsym done t ps args slots q InF Ret Vo Done Slots Lv Dis Ent)
          VL Args).
      * exact (SCompute g d0 rows P c gs0 stack give ls [L] (Atom (Lit v)) _ _ G W
          (CArgV' ls d entry m tv o L gsym done t ps args slots q InF Ret Vo Done Slots Lv Dis Ent)
          VL Args).
      * exact (SCompute g d0 rows P c gs0 stack give ls [L] e _ _ G W
          (CArgV' ls d entry m tv o L gsym done t ps args slots q InF Ret Vo Done Slots Lv Dis Ent)
          VL Args).
Qed.
End Stable6.

Definition validate6_fn g d entry (rows : list row5) :=
  present5 rows entry (Core2Typing.entry_facts d) [] && forallb (node6_ok g d rows (give3_fn d)) rows.

Theorem validated6_fn g d entry rows :
  validate6_fn g d entry rows = true -> function_ok g disj d entry.
Proof.
  intros V P c gs s tail Disj Inputs Sig Gr Compat. apply andb_true_iff in V as [Entry Nodes].
  exists (inv6 g d rows P c gs (s::tail) (give3_fn d)). split.
  - exact (SAt g d rows P c gs (s::tail) (give3_fn d) entry _ [] (present5_in _ _ _ _ Entry)).
  - apply frame6_stable; [exact Inputs|exact Disj|exact Nodes| | |].
    + intros v G X Give. unfold give3_fn in Give.
      destruct (returns d) as [u| |] eqn:Ret; [|discriminate|discriminate]. apply shape_eqb_spec in Give.
      cbn [return_step]. rewrite Sig, Ret, Give, shape_eqb_refl. cbn [route checks].
      split; [cbn; rewrite length_app; lia|].
      replace (firstn (bottom (layout_of (frame5 d P c gs [] []))) (P ++ G)) with P.
      * apply (ByValue P s tail u v); [now rewrite Sig|exact Give].
      * cbn. now rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r, firstn_all.
    + intros n fs G X Ok. unfold view_ok in Ok.
      destruct (returns d) as [u|m t o|] eqn:Ret; [discriminate| |discriminate].
      unfold compatible in Compat. rewrite Sig, Ret in Compat. destruct Compat as [[q Dst] InpC].
      rewrite Gr in InpC.
      destruct (callee_view P c d gs n fs m t o Inputs Ret) as [Sel [_ [_ Scope]]];
        [unfold view_ok; now rewrite Ret|].
      destruct (Scope (current (caller s))) as [D' Rs].
      cbn [return_step]. rewrite Dst, Sig, Ret. cbn [route checks]. rewrite Ret. cbn [handed].
      assert (Pre : firstn (bottom (layout_of (frame5 d P c gs [] []))) (P ++ G) = P).
      { cbn. now rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r, firstn_all. }
      rewrite Pre, Gr.
      split; [cbn; rewrite length_app; lia|]. split; [exact InpC|]. split; [exact Sel|].
      exists D'. split; [exact Rs|].
      apply (ByView P s tail m t o n fs q D'); [now rewrite Sig|exact Dst|now rewrite Sig|].
      now rewrite Sig, Gr.
    + intros ls n fs Ok. unfold view_ok in Ok.
      destruct (returns d) as [u|m t o|] eqn:Ret; [discriminate| |discriminate].
      destruct (callee_view P c d gs n fs m t o Inputs Ret) as [_ [_ [[L Locks] _]]];
        [unfold view_ok; now rewrite Ret|].
      exists L. cbn [node_step]. rewrite Sig, Ret, Gr, Locks. reflexivity.
Qed.

Definition validate6 (g : CallGraph.program) (evidence : list (list row5)) pc F0 main_rows t0 G0 :=
  Nat.eqb (length evidence) (length (CallGraph.functions g)) &&
  forallb (fun x => let '((d,entry),rows) := x in validate6_fn g d entry rows)
    (combine (CallGraph.functions g) evidence) &&
  present5 main_rows pc F0 [] &&
  forallb (node6_ok g (main_d t0) main_rows (give3_main t0 G0)) main_rows.

Theorem validated6_certified g evidence pc F0 main_rows t0 G0 :
  validate6 g evidence pc F0 main_rows t0 G0 = true ->
  certified g (spec_of t0 G0) pc F0.
Proof.
  unfold validate6. intro V. rewrite !andb_true_iff in V.
  destruct V as [[[Len Fns] Entry] Nodes]. apply Nat.eqb_eq in Len.
  apply Modular.link with (D:=disj).
  - intros d entry In.
    destruct (in_combine_left _ _ _ In (eq_sym Len)) as [rows Hr].
    pose proof (proj1 (forallb_forall _ _) Fns _ Hr) as V. cbn in V.
    exact (validated6_fn g d entry rows V).
  - exists (inv6 g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0)). split.
    + exact (SAt g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0) pc F0 []
        (present5_in _ _ _ _ Entry)).
    + apply frame6_stable; [apply main_inputs|intros [|i] ? ? ? _ E; discriminate|exact Nodes| | |].
      * intros v G X Give. apply andb_true_iff in Give as [St Fa].
        apply shape_eqb_spec in St. apply facts_eqb_spec in Fa.
        cbn [return_step route checks]. split; [exact St|exact Fa].
      * intros n fs G X Ok. discriminate.
      * intros ls n fs Ok. discriminate.
Qed.

Module Controls.
(* pick lends a pair mutably and returns a mutable view of one field.
   main binds pick(mut x) as a view, writes 7 through it, leaves the
   view's region and returns x.Snd. *)
Definition pair_ty : ty := Record int_ty int_ty.
Definition pick := CallCases.descriptor [(ByMut,pair_ty)] (View Exclusive int_ty (Default false)).
Definition x : place := (0,[]).
Definition body (dst : access) (sel : path) := [
  CallGraph.Eval (Atom (Lit (Record (int_val 3) (int_val 4)))) (Store (Owner x) 1);
  CallGraph.Eval (Call 0 [Lend (Owner x)]) (BindView 2);
  CallGraph.Eval (Atom (Lit (int_val 7))) (Store dst 3);
  CallGraph.FallTo 4;
  CallGraph.Eval (Atom (CopyInt (Owner (0,[Snd])))) Give;
  CallGraph.ReturnView 0 sel].
Definition graph_with dst sel := CallGraph.Program [(pick,5)] (nth_error (body dst sel)) (fun _ => None).
Definition graph := graph_with (Via 0 []) [Snd].
Definition view (f : field) :=
  LChild Exclusive (Loc (0,[f])) (Chain [] (Loc x)) [(Exclusive,Loc x)].
Definition evidence : list (list row5) := [[(5,Core2Typing.entry_facts pick,[])]].
Definition init : facts := [Record (Int true) (Int true)].
Definition main_rows : list row5 :=
  [(0,[Record (Int false) (Int false)],[]);(1,init,[]);
   (2,init,[view Fst]);(2,init,[view Snd]);(3,init,[view Fst]);(3,init,[view Snd]);(4,init,[])].
Definition check g rows := validate6 g evidence 0 [Record (Int false) (Int false)] rows int_ty init.

Example accepted : check graph main_rows = true.
Proof. reflexivity. Qed.

Theorem certified_graph :
  certified graph (spec_of int_ty init) 0 [Record (Int false) (Int false)].
Proof. exact (validated6_certified _ _ _ _ _ _ _ accepted). Qed.

(* The write through the view reaches x.Snd. *)
Example runs : CallCases.run graph CallCases.never [empty_cells pair_ty] =
  Some (Effects.Done (int_val 7) [Record (Int (Some 3%Z)) (Int (Some 7%Z))] []).
Proof. reflexivity. Qed.

(* Identical tables. While the view is live, x.Snd may be written through
   it but not through its owner. *)
Example view_boundary : check (graph_with (Via 0 []) [Snd]) main_rows = true /\
  check (graph_with (Owner (0,[Snd])) [Snd]) main_rows = false.
Proof. split; reflexivity. Qed.

(* The caller must cover every selection the signature allows, not only
   the one this callee makes. The callee may only select a path of the
   declared type. *)
Example every_selection :
  check graph (filter (fun r => negb (list_eqb level_eqb (snd r) [view Fst])) main_rows) = false /\
  check (graph_with (Via 0 []) []) main_rows = false.
Proof. split; reflexivity. Qed.

(* The slice-3a validator rejects this graph: it has no view results. *)
Example needs_views : validate5 graph evidence 0 [Record (Int false) (Int false)] main_rows int_ty init = false.
Proof. reflexivity. Qed.
End Controls.

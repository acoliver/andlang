From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphCall GraphForward GraphNested GraphScope GraphRegion GraphView.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Soundness Exit Panics.
Import ListNotations Core1 Core2.

(* Each open region now also carries its pending jobs: deferred work and
   the retirement of locals declared in it. The scope is unaffected. *)
Definition lj := (level * list job)%type.
Definition bnd (l : level) := match l with LOpen b => b | _ => Exit.Block end.
Fixpoint attach (rs : list region) (jss : list (list job)) : list region :=
  match rs, jss with
  | r :: rs', js :: jss' => Region (boundary r) (outside r) js :: attach rs' jss'
  | _, _ => rs
  end.

Definition frame7 d0 P c gs0 (ls : list lj) Ss :=
  CallGraph.Frame (I5 d0 P) (cur (I5 d0 P) (C5 c gs0) (map fst ls) Ss)
    (attach (rregions (I5 d0 P) (C5 c gs0) (map fst ls)) (map snd ls)) Live.empty.

Lemma frame7_cons d0 P c gs0 l js r Ss :
  frame7 d0 P c gs0 ((l,js) :: r) Ss =
  CallGraph.Frame (I5 d0 P) (cur (I5 d0 P) (C5 c gs0) (l :: map fst r) Ss)
    (Region (bnd l) (rscope (I5 d0 P) (C5 c gs0) (map fst r)) js
       :: attach (rregions (I5 d0 P) (C5 c gs0) (map fst r)) (map snd r)) Live.empty.
Proof. destruct l; reflexivity. Qed.

Lemma protect_nil X : protect X [] = X.
Proof. apply scope_ext; reflexivity. Qed.

Lemma eff7 d0 P c gs0 ls Ss :
  effective (frame7 d0 P c gs0 ls Ss) = cur (I5 d0 P) (C5 c gs0) (map fst ls) Ss.
Proof. unfold effective, frame7. apply guarded_empty. Qed.

Lemma guarded7 d0 P c gs0 ls Ss Y : guarded (frame7 d0 P c gs0 ls Ss) Y = Y.
Proof. unfold frame7. apply guarded_empty. Qed.

(* Decidable equality for rows with jobs. Only the jobs the validator
   accepts compare equal; any other job makes a row unmatchable. *)
Fixpoint value_eqb (a b : value) : bool :=
  match a, b with
  | Int x, Int y => Z.eqb x y
  | Unit _, Unit _ => true
  | Record l r, Record l' r' => value_eqb l l' && value_eqb r r'
  | _, _ => false
  end.
Lemma value_eqb_spec a b : value_eqb a b = true -> a = b.
Proof.
  revert b. induction a as [x|[]|l IHl r IHr]; intros [y|[]|l' r'] H; cbn in H; try discriminate.
  - apply Z.eqb_eq in H. now subst.
  - reflexivity.
  - apply andb_true_iff in H as [A B]. now rewrite (IHl _ A), (IHr _ B).
Qed.
Definition access_eqb (a b : access) :=
  match a, b with
  | Owner (n,fs), Owner (n',fs') | Via n fs, Via n' fs' => Nat.eqb n n' && path_eqb fs fs'
  | _, _ => false
  end.
Lemma access_eqb_spec a b : access_eqb a b = true -> a = b.
Proof.
  destruct a as [[n fs]|n fs], b as [[n' fs']|n' fs']; cbn; try discriminate;
    intro H; apply andb_true_iff in H as [N Fs]; apply Nat.eqb_eq in N; apply path_eqb_spec in Fs;
    now subst.
Qed.
Definition expr_eqb (a b : expr) :=
  match a, b with
  | Lit v, Lit w => value_eqb v w
  | CopyInt x, CopyInt y => access_eqb x y
  | Move (n,fs), Move (n',fs') => Nat.eqb n n' && path_eqb fs fs'
  | _, _ => false
  end.
Lemma expr_eqb_spec a b : expr_eqb a b = true -> a = b.
Proof.
  destruct a as [v|x|[n fs]|p], b as [w|y|[n' fs']|p']; cbn; try discriminate; intro H.
  - now rewrite (value_eqb_spec _ _ H).
  - now rewrite (access_eqb_spec _ _ H).
  - apply andb_true_iff in H as [N Fs]. apply Nat.eqb_eq in N. apply path_eqb_spec in Fs. now subst.
Qed.
Definition job_eqb (a b : job) :=
  match a, b with
  | Inspect e, Inspect e' => expr_eqb e e'
  | Assign x e, Assign x' e' => access_eqb x x' && expr_eqb e e'
  | RetireLocal n, RetireLocal n' => Nat.eqb n n'
  | Raise, Raise => true
  | Assert x, Assert y => Bool.eqb x y
  | Hook n, Hook n' => Nat.eqb n n'
  (* Shared-name jobs, which deferred reads of `str` views leave pending. *)
  | Watch n q fs, Watch n' q' fs' =>
      Nat.eqb n n' && Nat.eqb (fst q) (fst q') && path_eqb (snd q) (snd q') && path_eqb fs fs'
  | Alias d s, Alias d' s' => Nat.eqb d d' && Nat.eqb s s'
  | Last n, Last n' => Nat.eqb n n'
  | Touch n, Touch n' => Nat.eqb n n'
  | _, _ => false
  end.
Lemma job_eqb_spec a b : job_eqb a b = true -> a = b.
Proof.
  destruct a, b; cbn; try discriminate; intro H; try reflexivity.
  - rewrite !andb_true_iff in H. destruct H as [[[N Q] P] F].
    apply Nat.eqb_eq in N, Q. apply path_eqb_spec in P, F. destruct anchor, anchor0. cbn in *. now subst.
  - apply andb_true_iff in H as [D S]. apply Nat.eqb_eq in D, S. now subst.
  - apply Nat.eqb_eq in H. now subst.
  - apply Nat.eqb_eq in H. now subst.
  - now rewrite (expr_eqb_spec _ _ H).
  - apply andb_true_iff in H as [A E]. now rewrite (access_eqb_spec _ _ A), (expr_eqb_spec _ _ E).
  - apply Nat.eqb_eq in H. now subst.
  - apply Bool.eqb_prop in H. now subst.
  - apply Nat.eqb_eq in H. now subst.
Qed.
Definition lj_eqb (a b : lj) := level_eqb (fst a) (fst b) && list_eqb job_eqb (snd a) (snd b).
Lemma lj_eqb_spec a b : lj_eqb a b = true -> a = b.
Proof.
  destruct a, b. unfold lj_eqb. cbn. intro H. apply andb_true_iff in H as [L J].
  now rewrite (level_eqb_spec _ _ L), (list_eqb_spec _ job_eqb_spec _ _ J).
Qed.

Definition row7 := (nat * facts * list lj)%type.
Definition present7 (rows : list row7) q G ls :=
  existsb (fun r => Nat.eqb (fst (fst r)) q && facts_eqb (snd (fst r)) G && list_eqb lj_eqb (snd r) ls)
    rows.
Lemma present7_in rows q G ls : present7 rows q G ls = true -> In (q,G,ls) rows.
Proof.
  unfold present7. rewrite existsb_exists. intros [[[q' G'] ls'] [In Eq]].
  rewrite !andb_true_iff in Eq. destruct Eq as [[Hq HG] Hl]. cbn in *.
  apply Nat.eqb_eq in Hq. apply facts_eqb_spec in HG. apply (list_eqb_spec _ lj_eqb_spec) in Hl.
  now subst.
Qed.

(* Jobs are checked when the region holding them is left. A job that
   only emits, asserts or panics touches no memory; the others are
   allowed only when no origin locks are in force. *)
Fixpoint jobs_ok d0 (ls : list level) (free : bool) (js : list job) (G : facts) (K : facts -> bool)
    : bool :=
  match js with
  | [] => K G
  | a :: rest =>
      match a with
      | Hook _ => jobs_ok d0 ls free rest G K
      | Assert b => if b then jobs_ok d0 ls free rest G K else true
      | Raise => true
      | Inspect e =>
          if free then false else
          match sym_atom3 d0 ls G e with Some (_,G') => jobs_ok d0 ls free rest G' K | None => false end
      | Assign a e =>
          if free then false else
          match sym_atom3 d0 ls G e with
          | Some (t,G1) =>
              match sym_write3 d0 ls G1 a t with Some G2 => jobs_ok d0 ls free rest G2 K | None => false end
          | None => false
          end
      | RetireLocal slot =>
          if free then false else
          match sauth d0 ls Exclusive (Owner (slot,[])), Effects.clear_facts G (slot,[]) with
          | Some _, Some G' => jobs_ok d0 ls free rest G' K
          | _, _ => false
          end
      | _ => false
      end
  end.

(* Why the frame is unwinding, up to the shape of any carried value. *)
Inductive swhy := WFall (q : nat) | WAgain | WBreak (t : ty) | WReturn (t : ty) | WView (n : nat) (fs : path).
Definition sym_why (why : exit) :=
  match why with
  | Fall q => WFall q | Again => WAgain | Break v => WBreak (shape v) | Return v => WReturn (shape v)
  | ViewResult n fs => WView n fs
  end.
Definition is_view w := match w with WView _ _ => true | _ => false end.

Fixpoint unw (g : CallGraph.program) d0 (rows : list row7) give (ls : list lj) G (w : swhy) {struct ls} : bool :=
  match ls with
  | [] => match w with
          | WReturn t => give t G
          | WView n fs => view_ok d0 n fs
          | _ => false
          end
  | (l,js) :: r =>
      jobs_ok d0 (map fst ls) (is_view w) js G (fun G' =>
        match w, bnd l with
        | WFall q, _ => present7 rows q G' r
        | WAgain, Exit.Iter h _ => present7 rows h G' r
        | WBreak t, Exit.Iter _ dest =>
            match receive g dest with
            | Some (a,q) =>
                match sym_write3 d0 (map fst r) G' a t with Some G'' => present7 rows q G'' r | None => false end
            | None => false
            end
        | _, _ => unw g d0 rows give r G' w
        end)
  end.

Lemma jobs_ok_cons d0 ls free a rest G K :
  jobs_ok d0 ls free (a :: rest) G K = jobs_ok d0 ls free [a] G (fun G' => jobs_ok d0 ls free rest G' K).
Proof.
  destruct a; cbn [jobs_ok]; try reflexivity; try (destruct free; [reflexivity|]);
    repeat match goal with |- context [match ?x with _ => _ end] => destruct x end; reflexivity.
Qed.

Lemma sauth_owner d0 ls m q s ch : sauth d0 ls m (Owner q) = Some (s,ch) -> s = Loc q.
Proof.
  unfold sauth. cbn [sres]. destruct (_ && _ && _); [|discriminate]. intro H. now injection H as <- _.
Qed.

Section Retire.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.

Lemma retire_sound ls G slot s ch G' : wfl d0 ls ->
  sauth d0 ls Exclusive (Owner (slot,[])) = Some (s,ch) ->
  Effects.clear_facts G (slot,[]) = Some G' ->
  exists via, authorize (I5 d0 P) (rscope (I5 d0 P) (C5 c gs0) ls) Change (Owner (slot,[]))
      = Some (local (I5 d0 P) (slot,[]), via) /\
    Effects.clear_facts (P ++ G) (local (I5 d0 P) (slot,[])) = Some (P ++ G').
Proof.
  intros W Auth Clear. pose proof (sauth_owner _ _ _ _ _ _ Auth) as ->.
  destruct (sauth_sound P c d0 gs0 Inputs Disjoint ls Exclusive _ _ ch W Auth) as [Real _].
  cbn [borrow_intent rplace] in Real. exists (rvia_chain (C5 c gs0) ch). split; [exact Real|].
  assert (Base : Core1Typing.base_ok (I5 d0 P) P) by reflexivity.
  unfold Effects.clear_facts in *. rewrite (Core1Soundness.get_local_base _ _ _ _ Base).
  destruct (get G (slot,[])) as [x|]; [|discriminate].
  exact (Core1Soundness.put_local_base _ _ _ _ _ _ Base Clear).
Qed.
End Retire.

(* Views returned into a region stack with jobs: the bound view is a
   new child level with no jobs of its own. *)
Definition view_cont7 (rows : list row7) (ls : list lj) (d : definition) (gsym : list (option plan)) G q :=
  match returns d with
  | View m t o =>
      let ns := origin_indices (parameters d) o in
      match vfp gsym m ns with
      | Some fp => forallb (fun n =>
          match nth_error (parameters d) n, nth_error gsym n with
          | Some (_,input), Some (Some ((_,sn),chn)) =>
              forallb (fun fs => negb (selectorb (parameters d) m t o n fs) ||
                present7 rows q G ((LChild m (sext sn fs) chn fp, []) :: ls)) (paths_of input)
          | _, _ => false
          end) ns
      | None => false
      end
  | Owned _ | Scoped _ _ => false
  end.

Section Back7.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Let I := callee_layout (length P) d0.
Let C := callee_scope c gs0.

Lemma view_back7 (rows : list row7) ls d gsym G q m t o n fs c' :
  returns d = View m t o -> view_cont7 rows ls d gsym G q = true ->
  (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
  Core1Typing.selector (parameters d) m t o n fs ->
  return_scope (rscope I C (map fst ls)) (realG3 I C gsym) (parameters d) m o n fs = Some c' ->
  exists sn chn fp, c' = rscope I C (LChild m (sext sn fs) chn fp :: map fst ls) /\
    In (q, G, (LChild m (sext sn fs) chn fp, []) :: ls) rows.
Proof.
  intros Ret Cont Ent Sel Scope. pose proof Sel as Sel'.
  destruct Sel as [In [pm [input [source [N [Mode [U Path]]]]]]].
  unfold view_cont7 in Cont. rewrite Ret in Cont.
  destruct (vfp gsym m (origin_indices (parameters d) o)) as [fp|] eqn:Fp; [|discriminate].
  pose proof (proj1 (forallb_forall _ _) Cont n In) as Here. cbv beta in Here. rewrite N in Here.
  destruct (nth_error gsym n) as [[[[mn sn] chn]|]|] eqn:Gn; try discriminate.
  pose proof (proj1 (forallb_forall _ _) Here fs (paths_of_complete _ _ _ Path)) as Row.
  cbv beta in Row. rewrite (proj2 (selectorb_spec _ _ _ _ _ _) Sel') in Row. cbn [negb orb] in Row.
  exists sn, chn, fp. split; [|exact (present7_in _ _ _ _ Row)].
  destruct (Ent _ (nth_error_In _ _ Gn)) as [V _]. cbn [fst] in V.
  pose proof (found_valid P c d0 gs0 Inputs mn sn V) as Found. fold C in Found.
  unfold return_scope, Core1.return_scope in Scope.
  unfold realG3 in Scope. rewrite nth_error_map, Gn in Scope. fold (realG3 I C gsym) in Scope.
  rewrite origin_locks_real, Fp in Scope. cbn [option_map] in Scope.
  destruct (_ && _) eqn:Guard in Scope; [|discriminate]. injection Scope as <-.
  cbn [rscope kid_grant]. unfold Core2.extend. f_equal. f_equal.
  cbn [rg3 lend_grant target ancestors fst snd]. unfold kid_grant. now rewrite (rplace_sext I C sn fs Found).
Qed.
End Back7.

Definition sink7 g d0 rows give (ls : list lj) (k : sink) t G :=
  match k with
  | Ignore q => present7 rows q G ls
  | Store a q => match sym_write3 d0 (map fst ls) G a t with Some G' => present7 rows q G' ls | None => false end
  | Test y n => shape_eqb t int_ty && present7 rows y G ls && present7 rows n G ls
  | Give => unw g d0 rows give ls G (WReturn t)
  | Leave => unw g d0 rows give ls G (WBreak t)
  | _ => false
  end.

Definition finV7 d0 rows ls d gsym q :=
  fun G' => ready5 d0 (map fst ls) [] d gsym G' && view_cont7 rows ls d gsym G' q.

Definition view_call7 g d0 rows (ls : list lj) G fn args q :=
  match nth_error (CallGraph.functions g) fn with
  | Some (d,_) =>
      match returns d with
      | View _ _ _ => valid_originb (parameters d) (returns d) &&
          match sym_reserve3 d0 (map fst ls) true [] (parameters d) (map plain args) with
          | Some (L,gsym) => ready5 d0 (map fst ls) [] d gsym G &&
              args5 (fun G' e' K' => eval5 g d0 (map fst ls) [L] G' e' K') d0 (map fst ls) [L]
                (parameters d) args G (finV7 d0 rows ls d gsym q)
          | None => false
          end
      | Owned _ | Scoped _ _ => false
      end
  | None => false
  end.

(* Regions of any kind are opened, jobs are deferred or declared into the
   innermost region, and every way of leaving runs the jobs it passes. *)
Definition node7_ok g d0 (rows : list row7) give (r : row7) :=
  let '(pc,G,ls) := r in
  wflb d0 (map fst ls) &&
  match code g pc with
  | Some (Eval e k) =>
      match k with
      | BindView q => match e with Call fn args => view_call7 g d0 rows ls G fn args q | Atom _ => false end
      | _ => public_sink k && eval5 g d0 (map fst ls) [] G e (fun t G' => sink7 g d0 rows give ls k t G')
      end
  | Some (Open b q) => present7 rows q G ((LOpen b, []) :: ls)
  | Some (Borrow m a q) =>
      match sauth d0 (map fst ls) m a with
      | Some (s,ch) => src_ready d0 G s && present7 rows q G ((LChild m s ch [(m,s)], []) :: ls)
      | None => false
      end
  | Some (EndChild q) =>
      match ls with (LChild _ _ _ _, []) :: r => present7 rows q G ((LHidden, []) :: r) | _ => false end
  | Some (Declare slot q) =>
      match ls with (l,js) :: r => present7 rows q G ((l, declare slot js) :: r) | [] => false end
  | Some (Defer body q) =>
      forallb ordinary body &&
      match ls with (l,js) :: r => present7 rows q G ((l, body ++ js) :: r) | [] => false end
  | Some (Perform a q) =>
      ordinary a && jobs_ok d0 (map fst ls) false [a] G (fun G' => present7 rows q G' ls)
  | Some (FallTo q) => unw g d0 rows give ls G (WFall q)
  | Some Continue => unw g d0 rows give ls G WAgain
  | Some (CallGraph.ReturnView n fs) => view_ok d0 n fs && unw g d0 rows give ls G (WView n fs)
  | _ => false
  end.

From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphCall GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Soundness Exit Panics.
Import ListNotations Core1 Core2.
Import Effects Modular.

Lemma wfl_tail d0 l r : wfl d0 (l :: r) -> wfl d0 r.
Proof. destruct l; cbn; tauto. Qed.

Section Steps.
Variables (g : CallGraph.program) (d0 : definition) (P : facts) (c : scope) (gs0 : list (option grant)).
Variable (stack : list saved).
Abbreviation FR ls := (frame7 d0 P c gs0 ls []).

Lemma unwind_none why locks : (is_view (sym_why why) = false -> locks = []) ->
  decode g (State (FR []) stack (Unwind why locks)) = return_step (FR []) stack why.
Proof. intro Lk. destruct why; try reflexivity. now rewrite Lk. Qed.

Lemma unwind_job l a rest r why locks :
  decode g (State (FR ((l, a :: rest) :: r)) stack (Unwind why locks)) =
  Next (State (FR ((l, rest) :: r)) stack (Jobs [a] locks (Unwind why locks))).
Proof. destruct l; reflexivity. Qed.

Lemma unwind_pop l r why locks :
  decode g (State (FR ((l, []) :: r)) stack (Unwind why locks)) =
  match why, bnd l with
  | Fall q, _ => Next (State (FR r) stack (At q))
  | Again, Exit.Iter h _ => Next (State (FR r) stack (At h))
  | Break v, Exit.Iter _ dest =>
      match receive g dest with
      | Some (a,q) => Next (State (FR r) stack (Breaking a v q))
      | None => Bad
      end
  | _, _ => Next (State (FR r) stack (Unwind why locks))
  end.
Proof. destruct l as [[|h x]| |]; destruct why; reflexivity. Qed.

Lemma jobs_nil ls locks after :
  decode g (State (FR ls) stack (Jobs [] locks after)) = Next (State (FR ls) stack after).
Proof. reflexivity. Qed.

Lemma jobs_hook ls n rest locks after :
  decode g (State (FR ls) stack (Jobs (Hook n :: rest) locks after)) =
  Emit (Destruction.User n) (State (FR ls) stack (Jobs rest locks after)).
Proof. reflexivity. Qed.

Lemma jobs_assert ls b rest locks after :
  decode g (State (FR ls) stack (Jobs (Assert b :: rest) locks after)) =
  if b then Next (State (FR ls) stack (Jobs rest locks after)) else Panic Panics.Assertion.
Proof. reflexivity. Qed.

Lemma jobs_raise ls rest locks after :
  decode g (State (FR ls) stack (Jobs (Raise :: rest) locks after)) = Panic Panics.Explicit.
Proof. reflexivity. Qed.

Lemma jobs_inspect ls e rest after :
  decode g (State (FR ls) stack (Jobs (Inspect e :: rest) [] after)) =
  ReadAtom (I5 d0 P) (rscope (I5 d0 P) (C5 c gs0) (map fst ls)) e
    (fun _ => State (FR ls) stack (Jobs rest [] after)).
Proof.
  change (decode g (State (FR ls) stack (Jobs (Inspect e :: rest) [] after))) with
    (ReadAtom (I5 d0 P) (protect (effective (FR ls)) []) e
      (fun _ => State (FR ls) stack (Jobs rest [] after))).
  now rewrite protect_nil, eff7.
Qed.

Lemma jobs_assign ls a e rest after :
  decode g (State (FR ls) stack (Jobs (Assign a e :: rest) [] after)) =
  ReadAtom (I5 d0 P) (rscope (I5 d0 P) (C5 c gs0) (map fst ls)) e
    (fun v => State (FR ls) stack (Install a v [] (Jobs rest [] after))).
Proof.
  change (decode g (State (FR ls) stack (Jobs (Assign a e :: rest) [] after))) with
    (ReadAtom (I5 d0 P) (protect (effective (FR ls)) []) e
      (fun v => State (FR ls) stack (Install a v [] (Jobs rest [] after)))).
  now rewrite protect_nil, eff7.
Qed.

Lemma jobs_retire ls slot rest after :
  decode g (State (FR ls) stack (Jobs (RetireLocal slot :: rest) [] after)) =
  match authorize (I5 d0 P) (rscope (I5 d0 P) (C5 c gs0) (map fst ls)) Change (Owner (slot,[])) with
  | Some (p,_) => Retire p (State (FR ls) stack (Jobs rest [] after))
  | None => Bad
  end.
Proof.
  change (decode g (State (FR ls) stack (Jobs (RetireLocal slot :: rest) [] after))) with
    (match authorize (I5 d0 P) (protect (effective (FR ls)) []) Change (Owner (slot,[])) with
     | Some (p,_) => Retire p (State (FR ls) stack (Jobs rest [] after))
     | None => Bad
     end).
  now rewrite protect_nil, eff7.
Qed.

Lemma install_step ls a v after :
  decode g (State (FR ls) stack (Install a v [] after)) =
  Write (I5 d0 P) (rscope (I5 d0 P) (C5 c gs0) (map fst ls)) a v (State (FR ls) stack after).
Proof.
  change (decode g (State (FR ls) stack (Install a v [] after))) with
    (Write (I5 d0 P) (protect (effective (FR ls)) []) a v (State (FR ls) stack after)).
  now rewrite protect_nil, eff7.
Qed.

Lemma breaking_step r a v q :
  decode g (State (FR r) stack (Breaking a v q)) =
  Write (I5 d0 P) (rscope (I5 d0 P) (C5 c gs0) (map fst r)) a v (State (FR r) stack (At q)).
Proof.
  change (decode g (State (FR r) stack (Breaking a v q))) with
    (Write (I5 d0 P) (effective (FR r)) a v (State (FR r) stack (At q))).
  now rewrite eff7.
Qed.

Lemma declare7 l js r slot q :
  node_step (FR ((l,js) :: r)) stack (Declare slot q) = Next (State (FR ((l, declare slot js) :: r)) stack (At q)).
Proof. destruct l; reflexivity. Qed.

Lemma defer7 l js r body q : forallb ordinary body = true ->
  node_step (FR ((l,js) :: r)) stack (Defer body q) = Next (State (FR ((l, body ++ js) :: r)) stack (At q)).
Proof. intro O. cbn [node_step]. rewrite O. destruct l; reflexivity. Qed.

Lemma end_child7 m s ch fp r :
  end_child (FR ((LChild m s ch fp, []) :: r)) = Some (FR ((LHidden, []) :: r)).
Proof.
  unfold end_child, frame7, cur. cbn [regions current fold_right map fst snd attach rregions rscope
    Core2.extend granted Core1.extend names active boundary outside jobs].
  rewrite Nat.eqb_refl, length_app. cbn [length]. rewrite Nat.add_1_r, Nat.eqb_refl. reflexivity.
Qed.
End Steps.

Definition settled7 (k : sink) :=
  match k with Ignore _ | Store _ _ | Test _ _ | Give | Leave | Argument _ _ _ _ _ _ _ _ => True | _ => False end.

Section Frame7.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row7).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool).

Abbreviation FR ls Ss := (frame7 d0 P c gs0 ls Ss).
Abbreviation I := (I5 d0 P).
Abbreviation C := (C5 c gs0).
Abbreviation CU ls Ss := (cur (I5 d0 P) (C5 c gs0) (map fst ls) Ss).

Inductive ctx7 (ls : list lj) : list (list (mode * src)) -> sink -> (ty -> facts -> bool) -> Prop :=
| CTop7 k : ctx7 ls [] k (fun t G => sink7 g d0 rows give ls k t G)
| CArg7 Ss k K d entry tr L gsym done t ps args slots :
    ctx7 ls Ss k K -> In (d,entry) (CallGraph.functions g) -> returns d = Owned tr ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
    ctx7 ls (L :: Ss) (Argument d entry ps args slots (realG3 I C gsym) (CU ls Ss) k)
      (fun u G => shape_eqb u t &&
         args5 (fun G' e' K' => eval5 g d0 (map fst ls) (L :: Ss) G' e' K') d0 (map fst ls) (L :: Ss)
           ps args G (finK5 d0 (map fst ls) Ss d gsym tr K))
| CArgV7 d entry m tv o L gsym done t ps args slots q :
    In (d,entry) (CallGraph.functions g) -> returns d = View m tv o ->
    valid_originb (parameters d) (returns d) = true ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
    ctx7 ls [L] (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q))
      (fun u G => shape_eqb u t &&
         args5 (fun G' e' K' => eval5 g d0 (map fst ls) [L] G' e' K') d0 (map fst ls) [L] ps args G
           (finV7 d0 rows ls d gsym q)).

(* What runs after a batch of jobs: the rest of an unwinding, or the
   successor of a Perform. Memory jobs run only without origin locks. *)
Inductive aft (ls : list lj) : loans -> phase -> bool -> (facts -> bool) -> Prop :=
| AUn why locks : (is_view (sym_why why) = false -> locks = []) ->
    aft ls locks (Unwind why locks) (is_view (sym_why why)) (fun G => unw g d0 rows give ls G (sym_why why))
| AAt q : aft ls [] (At q) false (fun G => present7 rows q G ls).

Inductive inv7 : pred :=
| TAt pc G ls : In (pc,G,ls) rows -> inv7 (State (FR ls []) stack (CallGraph.At pc)) (P ++ G)
| TCompute ls Ss e k K G : wfl d0 (map fst ls) -> ctx7 ls Ss k K -> VS d0 Ss ->
    eval5 g d0 (map fst ls) Ss G e K = true ->
    inv7 (State (FR ls Ss) stack (CallGraph.Compute e k)) (P ++ G)
| TComputeV ls fn args q G : wfl d0 (map fst ls) -> view_call7 g d0 rows ls G fn args q = true ->
    inv7 (State (FR ls []) stack (CallGraph.Compute (Call fn args) (BindView q))) (P ++ G)
| TDeliver ls Ss v k K G : wfl d0 (map fst ls) -> ctx7 ls Ss k K -> VS d0 Ss -> K (shape v) G = true ->
    inv7 (State (FR ls Ss) stack (CallGraph.Deliver v k)) (P ++ G)
| TUnwind ls why locks G : wfl d0 (map fst ls) ->
    (is_view (sym_why why) = false -> locks = []) ->
    unw g d0 rows give ls G (sym_why why) = true ->
    inv7 (State (FR ls []) stack (CallGraph.Unwind why locks)) (P ++ G)
| TJobs ls js locks after free K G : wfl d0 (map fst ls) -> aft ls locks after free K ->
    jobs_ok d0 (map fst ls) free js G K = true ->
    inv7 (State (FR ls []) stack (Jobs js locks after)) (P ++ G)
| TInstall ls a v rest after K G : wfl d0 (map fst ls) -> aft ls [] after false K ->
    match sym_write3 d0 (map fst ls) G a (shape v) with
    | Some G2 => jobs_ok d0 (map fst ls) false rest G2 K | None => false end = true ->
    inv7 (State (FR ls []) stack (Install a v [] (Jobs rest [] after))) (P ++ G)
| TBreak r a v q G : wfl d0 (map fst r) ->
    match sym_write3 d0 (map fst r) G a (shape v) with
    | Some G' => present7 rows q G' r | None => false end = true ->
    inv7 (State (FR r []) stack (Breaking a v q)) (P ++ G)
| TGather ls Ss k K d entry tr L gsym done ps args slots G :
    wfl d0 (map fst ls) -> ctx7 ls Ss k K -> VS d0 Ss -> In (d,entry) (CallGraph.functions g) ->
    returns d = Owned tr -> done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
    args5 (fun G' e' K' => eval5 g d0 (map fst ls) (L :: Ss) G' e' K') d0 (map fst ls) (L :: Ss) ps args G
      (finK5 d0 (map fst ls) Ss d gsym tr K) = true ->
    inv7 (State (FR ls (L :: Ss)) stack
      (Gather d entry ps args slots (realG3 I C gsym) (CU ls Ss) k)) (P ++ G)
| TGatherV ls d entry m tv o L gsym done ps args slots q G :
    wfl d0 (map fst ls) -> In (d,entry) (CallGraph.functions g) -> returns d = View m tv o ->
    valid_originb (parameters d) (returns d) = true ->
    done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
    args5 (fun G' e' K' => eval5 g d0 (map fst ls) [L] G' e' K') d0 (map fst ls) [L] ps args G
      (finV7 d0 rows ls d gsym q) = true ->
    inv7 (State (FR ls [L]) stack
      (Gather d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q))) (P ++ G).
End Frame7.

Lemma aft_free g d0 rows give ls locks after free K :
  aft g d0 rows give ls locks after free K -> free = false -> locks = [].
Proof. intros A F. destruct A; [now apply H|reflexivity]. Qed.

Lemma ctx7_settled g d0 rows P c gs0 give ls Ss k K t G :
  ctx7 g d0 rows P c gs0 give ls Ss k K -> K t G = true -> settled7 k.
Proof.
  intros Ctx Kt. destruct Ctx; [|exact Logic.I|exact Logic.I].
  destruct k; cbn [sink7] in Kt; try discriminate; exact Logic.I.
Qed.

Section Stable7.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row7).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool) (post : spec) (exit : pred).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Hypothesis Nodes : forallb (node7_ok g d0 rows give) rows = true.
Hypothesis RetH : forall v G X, give (shape v) G = true ->
  checks post (route g disj exit X (return_step (frame7 d0 P c gs0 [] []) stack (Return v)) (P ++ G))
    (return_step (frame7 d0 P c gs0 [] []) stack (Return v)) (P ++ G).
Hypothesis ViewH : forall n fs (G : facts) X, view_ok d0 n fs = true ->
  checks post (route g disj exit X (return_step (frame7 d0 P c gs0 [] []) stack (ViewResult n fs)) (P ++ G))
    (return_step (frame7 d0 P c gs0 [] []) stack (ViewResult n fs)) (P ++ G).
Hypothesis LockH : forall ls n fs, view_ok d0 n fs = true -> exists L,
  node_step (frame7 d0 P c gs0 ls []) stack (CallGraph.ReturnView n fs) =
    Next (State (frame7 d0 P c gs0 ls []) stack (CallGraph.Unwind (ViewResult n fs) L)).

Abbreviation J := (inv7 g d0 rows P c gs0 stack give).
Abbreviation FR ls Ss := (frame7 d0 P c gs0 ls Ss).
Abbreviation I := (I5 d0 P).
Abbreviation C := (C5 c gs0).
Abbreviation CU ls Ss := (cur (I5 d0 P) (C5 c gs0) (map fst ls) Ss).
Abbreviation OB k F := (obligation g disj post exit J (decode g k) F).

Lemma ob_unwind ls why locks G : wfl d0 (map fst ls) ->
  (is_view (sym_why why) = false -> locks = []) -> unw g d0 rows give ls G (sym_why why) = true ->
  OB (State (FR ls []) stack (Unwind why locks)) (P ++ G).
Proof.
  intros W Lk Un. unfold obligation. destruct ls as [|[l js] r].
  - rewrite unwind_none by exact Lk. destruct why; cbn [unw sym_why] in Un; try discriminate.
    + exact (RetH v G J Un).
    + exact (ViewH n fs G J Un).
  - destruct js as [|a rest].
    + rewrite unwind_pop. cbn [unw jobs_ok map fst] in Un. cbn [map] in W.
      pose proof (wfl_tail _ _ _ W) as Wr.
      destruct why as [q| |v|v|n fs]; destruct l as [[|h x]|m s ch fp|]; cbn [sym_why bnd] in Un |- *;
        try (cbn [route checks]; apply TAt; now apply present7_in);
        try (cbn [route checks]; now apply TUnwind).
      destruct (receive g x) as [[a q]|]; [|discriminate]. cbn [route checks]. now apply TBreak.
    + rewrite unwind_job. cbn [route checks].
      apply (TJobs g d0 rows P c gs0 stack give ((l,rest) :: r) [a] locks (Unwind why locks)
        (is_view (sym_why why)) (fun G => unw g d0 rows give ((l,rest) :: r) G (sym_why why)) G W).
      * now apply AUn.
      * cbn [unw] in Un. rewrite jobs_ok_cons in Un. exact Un.
Qed.

Lemma ob_jobs ls js locks after free K G : wfl d0 (map fst ls) ->
  aft g d0 rows give ls locks after free K -> jobs_ok d0 (map fst ls) free js G K = true ->
  OB (State (FR ls []) stack (Jobs js locks after)) (P ++ G).
Proof.
  intros W Aft Ok. unfold obligation. destruct js as [|a rest].
  - rewrite jobs_nil. cbn [route checks]. cbn [jobs_ok] in Ok. destruct Aft as [why locks' Lk|q].
    + now apply TUnwind.
    + apply TAt. now apply present7_in.
  - destruct a; cbn [jobs_ok] in Ok; try discriminate.
    + destruct free; [discriminate|]. pose proof (aft_free _ _ _ _ _ _ _ _ _ Aft eq_refl) as Lk; subst locks.
      rewrite jobs_inspect. destruct (sym_atom3 d0 (map fst ls) G e) as [[t G']|] eqn:A; [|discriminate].
      cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (sym_atom3_sound P c d0 gs0 Inputs Disjoint (map fst ls) G e t G' W A)|].
      intros v _ _. exact (TJobs g d0 rows P c gs0 stack give ls rest [] after false K G' W Aft Ok).
    + destruct free; [discriminate|]. pose proof (aft_free _ _ _ _ _ _ _ _ _ Aft eq_refl) as Lk; subst locks.
      rewrite jobs_assign. destruct (sym_atom3 d0 (map fst ls) G e) as [[t G1]|] eqn:A; [|discriminate].
      cbn [route checks]. exists P, G, t, G1. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (sym_atom3_sound P c d0 gs0 Inputs Disjoint (map fst ls) G e t G1 W A)|].
      intros v Sv _. apply (TInstall g d0 rows P c gs0 stack give ls a v rest after K G1 W Aft).
      now rewrite Sv.
    + destruct free; [discriminate|]. pose proof (aft_free _ _ _ _ _ _ _ _ _ Aft eq_refl) as Lk; subst locks.
      destruct (sauth d0 (map fst ls) Exclusive (Owner (slot,[]))) as [[s ch]|] eqn:Au; [|discriminate].
      destruct (Effects.clear_facts G (slot,[])) as [G'|] eqn:Cl; [|discriminate].
      destruct (retire_sound P c d0 gs0 Inputs Disjoint (map fst ls) G slot s ch G' W Au Cl) as [via [Auth Clr]].
      rewrite jobs_retire. change (I5 d0 P) with (I5 d0 P). rewrite Auth. cbn [route checks].
      exists (P ++ G'). split; [exact Clr|].
      exact (TJobs g d0 rows P c gs0 stack give ls rest [] after false K G' W Aft Ok).
    + rewrite jobs_raise. exact Logic.I.
    + rewrite jobs_assert. destruct b; cbn [route checks]; [|exact Logic.I].
      exact (TJobs g d0 rows P c gs0 stack give ls rest locks after free K G W Aft Ok).
    + rewrite jobs_hook. cbn [route checks].
      exact (TJobs g d0 rows P c gs0 stack give ls rest locks after free K G W Aft Ok).
Qed.

Lemma ob_install ls a v rest after K G : wfl d0 (map fst ls) -> aft g d0 rows give ls [] after false K ->
  match sym_write3 d0 (map fst ls) G a (shape v) with
  | Some G2 => jobs_ok d0 (map fst ls) false rest G2 K | None => false end = true ->
  OB (State (FR ls []) stack (Install a v [] (Jobs rest [] after))) (P ++ G).
Proof.
  intros W Aft Ok. unfold obligation. rewrite install_step.
  destruct (sym_write3 d0 (map fst ls) G a (shape v)) as [G2|] eqn:Wr; [|discriminate].
  cbn [route checks]. exists P, G, G2. split; [reflexivity|]. split; [reflexivity|].
  split; [exact (sym_write3_sound P c d0 gs0 Inputs Disjoint (map fst ls) G a (shape v) G2 W Wr)|].
  exact (TJobs g d0 rows P c gs0 stack give ls rest [] after false K G2 W Aft Ok).
Qed.

Lemma ob_break r a v q G : wfl d0 (map fst r) ->
  match sym_write3 d0 (map fst r) G a (shape v) with
  | Some G' => present7 rows q G' r | None => false end = true ->
  OB (State (FR r []) stack (Breaking a v q)) (P ++ G).
Proof.
  intros W Ok. unfold obligation. rewrite breaking_step.
  destruct (sym_write3 d0 (map fst r) G a (shape v)) as [G'|] eqn:Wr; [|discriminate].
  cbn [route checks]. exists P, G, G'. split; [reflexivity|]. split; [reflexivity|].
  split; [exact (sym_write3_sound P c d0 gs0 Inputs Disjoint (map fst r) G a (shape v) G' W Wr)|].
  apply TAt. now apply present7_in.
Qed.

Lemma call_reserve7 ls Ss k fn args d entry L gsym :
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
  rewrite eff7, Fn. change (layout_of (FR ls Ss)) with I. now rewrite R.
Qed.

Lemma rescope7 ls Ss Y : rescope (FR ls Ss) Y = CallGraph.Frame I Y (regions (FR ls Ss)) Live.empty.
Proof. reflexivity. Qed.
Lemma rescope7_back ls Ss : rescope (FR ls (Ss)) (CU ls []) = FR ls [].
Proof. reflexivity. Qed.

Abbreviation TAt' := (TAt g d0 rows P c gs0 stack give).
Abbreviation CArg' := (CArg7 g d0 rows P c gs0 give).
Abbreviation CArgV' := (CArgV7 g d0 rows P c gs0 give).

Lemma ob_at pc G ls : In (pc,G,ls) rows -> OB (State (FR ls []) stack (CallGraph.At pc)) (P ++ G).
Proof.
  intro In. unfold obligation.
  pose proof (proj1 (forallb_forall _ _) Nodes _ In) as Node. cbn [node7_ok] in Node.
  apply andb_true_iff in Node as [Wb Node]. pose proof (wflb_spec _ _ Wb) as W.
  destruct (code g pc) as [op|] eqn:Code; [|discriminate].
  assert (Dec : decode g (State (FR ls []) stack (CallGraph.At pc)) = dispatch_node g (FR ls []) stack op).
  { unfold decode. cbn [here callers doing]. now rewrite Code. }
  rewrite Dec. destruct op; try discriminate.
  - destruct dst; try (apply andb_true_iff in Node as [Public Ev]; cbn [dispatch_node node_step];
      rewrite Public; cbn [route checks];
      exact (TCompute g d0 rows P c gs0 stack give ls [] e _ _ G W
        (CTop7 g d0 rows P c gs0 give ls _) (Forall_nil _) Ev)).
    destruct e as [a|fn args]; [discriminate|].
    cbn [dispatch_node node_step public_sink route checks].
    exact (TComputeV g d0 rows P c gs0 stack give ls fn args next G W Node).
  - cbn [dispatch_node node_step route checks].
    exact (TAt' next G ((LOpen b, []) :: ls) (present7_in _ _ _ _ Node)).
  - destruct (sauth d0 (map fst ls) m a) as [[s ch]|] eqn:Auth; [|discriminate].
    apply andb_true_iff in Node as [Rs Pr].
    destruct (sauth_sound P c d0 gs0 Inputs Disjoint (map fst ls) m a s ch W Auth) as [Real [V _]].
    change (authorize (layout_of (FR ls [])) (CU ls []) (borrow_intent m) a =
      Some (rplace I C s, rvia_chain C ch)) in Real.
    cbn [dispatch_node node_step]. rewrite eff7, Real. cbn [route checks].
    split; [exact (src_ready_sound P c d0 gs0 Inputs G m s V Rs)|].
    exact (TAt' next G ((LChild m s ch [(m,s)], []) :: ls) (present7_in _ _ _ _ Pr)).
  - destruct ls as [|[[b|m s ch fp|] [|j js]] r]; try discriminate.
    cbn [dispatch_node node_step]. rewrite end_child7. cbn [route checks].
    exact (TAt' next G ((LHidden, []) :: r) (present7_in _ _ _ _ Node)).
  - destruct ls as [|[l js] r]; [discriminate|].
    cbn [dispatch_node]. rewrite declare7. cbn [route checks].
    exact (TAt' next G ((l, declare slot js) :: r) (present7_in _ _ _ _ Node)).
  - apply andb_true_iff in Node as [Ord Node]. destruct ls as [|[l js] r]; [discriminate|].
    cbn [dispatch_node]. rewrite defer7 by exact Ord. cbn [route checks].
    exact (TAt' next G ((l, body ++ js) :: r) (present7_in _ _ _ _ Node)).
  - apply andb_true_iff in Node as [Ord Node].
    cbn [dispatch_node node_step]. rewrite Ord. cbn [route checks].
    exact (TJobs g d0 rows P c gs0 stack give ls [a] [] (At next) false _ G W (AAt _ _ _ _ _ next) Node).
  - cbn [dispatch_node node_step route checks].
    exact (TUnwind g d0 rows P c gs0 stack give ls (Fall next) [] G W (fun _ => eq_refl) Node).
  - cbn [dispatch_node node_step route checks].
    exact (TUnwind g d0 rows P c gs0 stack give ls Again [] G W (fun _ => eq_refl) Node).
  - apply andb_true_iff in Node as [Ok Un].
    cbn [dispatch_node]. destruct (LockH ls n fs Ok) as [L Step]. rewrite Step.
    cbn [route checks]. apply (TUnwind g d0 rows P c gs0 stack give ls (ViewResult n fs) L G W);
      [intro E; discriminate E|exact Un].
Qed.

Lemma ob_compute ls Ss e k K G : wfl d0 (map fst ls) -> ctx7 g d0 rows P c gs0 give ls Ss k K -> VS d0 Ss ->
  eval5 g d0 (map fst ls) Ss G e K = true ->
  OB (State (FR ls Ss) stack (CallGraph.Compute e k)) (P ++ G).
Proof.
  intros W Ctx Vs Ev. unfold obligation. destruct e as [a|fn args].
  - cbn [eval5] in Ev. unfold atomK5 in Ev.
    destruct (atom_in5 d0 (map fst ls) Ss G a) as [[t G']|] eqn:A; [|discriminate].
    change (decode g (State (FR ls Ss) stack (CallGraph.Compute (Atom a) k))) with
      (ReadAtom (layout_of (FR ls Ss)) (effective (FR ls Ss)) a
        (fun v => State (FR ls Ss) stack (CallGraph.Deliver v k))).
    rewrite eff7. cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
    split; [exact (nested_atom5 P c d0 gs0 Inputs Disjoint (map fst ls) Ss G a t G' W Vs A)|].
    intros v Sv _. apply (TDeliver g d0 rows P c gs0 stack give ls Ss v k K G' W Ctx Vs).
    now rewrite Sv.
  - cbn [eval5] in Ev.
    destruct (nth_error (CallGraph.functions g) fn) as [[d entry]|] eqn:Fn; [|discriminate].
    destruct (returns d) as [tr| |] eqn:Ret; [|discriminate|discriminate].
    destruct (sym_reserve3 d0 (map fst ls) true [] (parameters d) (map plain args)) as [[L gsym]|] eqn:Plan;
      [|discriminate].
    apply andb_true_iff in Ev as [Ready Args].
    destruct (nested_reserve5 P c d0 gs0 Inputs Disjoint (map fst ls) Ss d args L gsym G W Vs Plan Ready)
      as [R [Lv Ent]].
    pose proof (reserve_disjoint _ _ _ _ _ _ _ _ R) as Dis.
    rewrite (call_reserve7 ls Ss k fn args d entry L gsym Fn R). cbn [route checks].
    split; [exact (nested_inputs5 P c d0 gs0 Inputs Disjoint (map fst ls) Ss d gsym G W Vs Ent Ready Dis)|].
    exact (TGather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym [] (parameters d) args [] G
      W Ctx Vs (nth_error_In _ _ Fn) Ret eq_refl (Forall2_nil _) Lv Dis Ent Args).
Qed.

Lemma ob_computeV ls fn args q G : wfl d0 (map fst ls) -> view_call7 g d0 rows ls G fn args q = true ->
  OB (State (FR ls []) stack (CallGraph.Compute (Call fn args) (BindView q))) (P ++ G).
Proof.
  intros W V. unfold obligation. unfold view_call7 in V.
  destruct (nth_error (CallGraph.functions g) fn) as [[d entry]|] eqn:Fn; [|discriminate].
  destruct (returns d) as [tr|m tv o|] eqn:Ret; [discriminate| |discriminate].
  apply andb_true_iff in V as [Vo V].
  destruct (sym_reserve3 d0 (map fst ls) true [] (parameters d) (map plain args)) as [[L gsym]|] eqn:Plan;
    [|discriminate].
  apply andb_true_iff in V as [Ready Args]. rewrite <- Ret in Vo.
  destruct (nested_reserve5 P c d0 gs0 Inputs Disjoint (map fst ls) [] d args L gsym G W (Forall_nil _) Plan Ready)
    as [R [Lv Ent]].
  pose proof (reserve_disjoint _ _ _ _ _ _ _ _ R) as Dis.
  rewrite (call_reserve7 ls [] (BindView q) fn args d entry L gsym Fn R). cbn [route checks].
  split; [exact (nested_inputs5 P c d0 gs0 Inputs Disjoint (map fst ls) [] d gsym G W (Forall_nil _) Ent Ready Dis)|].
  exact (TGatherV g d0 rows P c gs0 stack give ls d entry m tv o L gsym [] (parameters d) args [] q G
    W (nth_error_In _ _ Fn) Ret Vo eq_refl (Forall2_nil _) Lv Dis Ent Args).
Qed.

Lemma ob_deliver ls Ss v k K G : wfl d0 (map fst ls) -> ctx7 g d0 rows P c gs0 give ls Ss k K -> VS d0 Ss ->
  K (shape v) G = true -> OB (State (FR ls Ss) stack (CallGraph.Deliver v k)) (P ++ G).
Proof.
  intros W Ctx Vs Kv. unfold obligation.
  destruct Ctx as [k0|Ss0 k0 K0 d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent
    |d entry m tv o L gsym done t ps args slots q InF Ret Vo Done Slots Lv Dis Ent].
  - change (decode g (State (FR ls []) stack (CallGraph.Deliver v k0))) with
      (deliver_step (FR ls []) stack v k0).
    destruct k0; cbn [sink7] in Kv; try discriminate; cbn [deliver_step].
    + cbn [route checks]. apply TAt'. now apply present7_in.
    + destruct (sym_write3 d0 (map fst ls) G a (shape v)) as [G'|] eqn:Wr; [|discriminate].
      rewrite eff7. cbn [route checks].
      exists P, G, G'. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (sym_write3_sound P c d0 gs0 Inputs Disjoint (map fst ls) G a (shape v) G' W Wr)|].
      apply TAt'. now apply present7_in.
    + apply andb_true_iff in Kv as [Kv No]. apply andb_true_iff in Kv as [Int Yes].
      destruct v as [z|u|l r]; try discriminate. cbn [route checks].
      destruct (Z.eqb z 0); apply TAt'; now apply present7_in.
    + cbn [route checks]. now apply (TUnwind g d0 rows P c gs0 stack give ls (Return v) [] G W).
    + cbn [route checks]. now apply (TUnwind g d0 rows P c gs0 stack give ls (Break v) [] G W).
  - change (decode g (State (FR ls (L :: Ss0)) stack (CallGraph.Deliver v
      (Argument d entry ps args slots (realG3 I C gsym) (CU ls Ss0) k0)))) with
      (deliver_step (FR ls (L :: Ss0)) stack v
        (Argument d entry ps args slots (realG3 I C gsym) (CU ls Ss0) k0)).
    cbn [deliver_step route checks].
    apply andb_true_iff in Kv as [U Args]. apply shape_eqb_spec in U.
    unfold VS in Vs. cbn [concat] in Vs. apply valid_app in Vs as [_ Vs0].
    apply (TGather g d0 rows P c gs0 stack give ls Ss0 k0 K0 d entry tr L gsym (done ++ [(ByTake,t)])
      ps args (slots ++ [occupied v]) G W Ctx Vs0 InF Ret); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      subst t. apply Soundness.filled_matches.
  - change (decode g (State (FR ls [L]) stack (CallGraph.Deliver v
      (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q))))) with
      (deliver_step (FR ls [L]) stack v
        (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q))).
    cbn [deliver_step route checks].
    apply andb_true_iff in Kv as [U Args]. apply shape_eqb_spec in U.
    apply (TGatherV g d0 rows P c gs0 stack give ls d entry m tv o L gsym (done ++ [(ByTake,t)])
      ps args (slots ++ [occupied v]) q G W InF Ret Vo); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      subst t. apply Soundness.filled_matches.
Qed.

Lemma ob_gather ls Ss k K d entry tr L gsym done ps args slots G :
  wfl d0 (map fst ls) -> ctx7 g d0 rows P c gs0 give ls Ss k K -> VS d0 Ss -> In (d,entry) (CallGraph.functions g) ->
  returns d = Owned tr -> done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
  Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
  (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
  args5 (fun G' e' K' => eval5 g d0 (map fst ls) (L :: Ss) G' e' K') d0 (map fst ls) (L :: Ss) ps args G
    (finK5 d0 (map fst ls) Ss d gsym tr K) = true ->
  OB (State (FR ls (L :: Ss)) stack (Gather d entry ps args slots (realG3 I C gsym) (CU ls Ss) k)) (P ++ G).
Proof.
  intros W Ctx Vs InF Ret Done Slots Lv Dis Ent Args. unfold obligation.
  change (decode g (State (FR ls (L :: Ss)) stack
    (Gather d entry ps args slots (realG3 I C gsym) (CU ls Ss) k))) with
    (gather_step (FR ls (L :: Ss)) stack d entry ps args slots (realG3 I C gsym) (CU ls Ss) k).
  assert (VL : VS d0 (L :: Ss)).
  { unfold VS in *. cbn [concat]. apply valid_app. split; assumption. }
  destruct ps as [|[[] t] ps], args as [|a args]; try (cbn [args5] in Args; discriminate).
  - cbn [args5] in Args. unfold finK5 in Args. apply andb_true_iff in Args as [Ready Kt].
    rewrite app_nil_r in Done.
    pose proof (nested_inputs5 P c d0 gs0 Inputs Disjoint (map fst ls) Ss d gsym G W Vs Ent Ready Dis) as Inp.
    assert (Back : sub (result_at (P ++ G)
        (Saved (rescope (FR ls (L :: Ss)) (CU ls Ss)) d (realG3 I C gsym) k) stack) J).
    { intros k' F' R. destruct R as [t' v R Sv|m t' o n fs q c' R|t3 o3 n3 ns3 u3 v3 x3 q3 c3 R]; cbn [signature] in R; [|congruence|congruence].
      rewrite Ret in R. injection R as <-.
      apply (TDeliver g d0 rows P c gs0 stack give ls Ss v k K G W Ctx Vs). now rewrite Sv. }
    pose proof (ctx7_settled _ _ _ _ _ _ _ _ _ _ _ tr G Ctx Kt) as Kind.
    destruct k; try contradiction; cbn [gather_step]; rewrite Ret, guarded7; cbn [route checks];
      (split; [exact Inp|]);
      (split; [unfold valid_origin; rewrite Ret; exact Logic.I|]);
      (split; [rewrite <- Done; exact Slots|]);
      eexists entry, (Saved _ d _ _), stack;
      (split; [exact InF|]); (split; [exact Dis|]);
      (split; [exact Inp|]);
      (split; [reflexivity|]); (split; [reflexivity|]); (split; [reflexivity|]);
      (split; [reflexivity|]); (split; [unfold compatible; cbn [signature]; now rewrite Ret|]);
      exact Back.
  - destruct a as [acc|q|v|e]; cbn [args5] in Args; try discriminate.
    cbn [gather_step route checks].
    apply (TGather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym (done ++ [(ByBorrow,t)])
      ps args (slots ++ [empty_cells t]) G W Ctx Vs InF Ret); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      apply Soundness.blank_matches.
  - destruct a as [acc|q|v|e]; cbn [args5] in Args; try discriminate.
    cbn [gather_step route checks].
    apply (TGather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym (done ++ [(ByMut,t)])
      ps args (slots ++ [empty_cells t]) G W Ctx Vs InF Ret); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      apply Soundness.blank_matches.
  - destruct a as [acc|q|v|e]; cbn [args5] in Args; try discriminate;
      cbn [gather_step owned_argument route checks].
    + exact (TCompute g d0 rows P c gs0 stack give ls (L :: Ss) (Atom (Move q)) _ _ G W
        (CArg' ls Ss k K d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent)
        VL Args).
    + exact (TCompute g d0 rows P c gs0 stack give ls (L :: Ss) (Atom (Lit v)) _ _ G W
        (CArg' ls Ss k K d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent)
        VL Args).
    + exact (TCompute g d0 rows P c gs0 stack give ls (L :: Ss) e _ _ G W
        (CArg' ls Ss k K d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent)
        VL Args).
Qed.

Lemma ob_gatherV ls d entry m tv o L gsym done ps args slots q G :
  wfl d0 (map fst ls) -> In (d,entry) (CallGraph.functions g) -> returns d = View m tv o ->
  valid_originb (parameters d) (returns d) = true ->
  done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
  Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
  (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
  args5 (fun G' e' K' => eval5 g d0 (map fst ls) [L] G' e' K') d0 (map fst ls) [L] ps args G
    (finV7 d0 rows ls d gsym q) = true ->
  OB (State (FR ls [L]) stack (Gather d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q))) (P ++ G).
Proof.
  intros W InF Ret Vo Done Slots Lv Dis Ent Args. unfold obligation.
  change (decode g (State (FR ls [L]) stack
    (Gather d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q)))) with
    (gather_step (FR ls [L]) stack d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q)).
  assert (VL : VS d0 [L]).
  { unfold VS. cbn [concat]. now rewrite app_nil_r. }
  destruct ps as [|[[] t] ps], args as [|a args]; try (cbn [args5] in Args; discriminate).
  - cbn [args5] in Args. unfold finV7 in Args. apply andb_true_iff in Args as [Ready Cont].
    rewrite app_nil_r in Done.
    pose proof (nested_inputs5 P c d0 gs0 Inputs Disjoint (map fst ls) [] d gsym G W (Forall_nil _) Ent Ready Dis)
      as Inp.
    assert (Back : sub (result_at (P ++ G)
        (Saved (rescope (FR ls [L]) (CU ls [])) d (realG3 I C gsym) (BindView q)) stack) J).
    { intros k' F' R. destruct R as [t' v R Sv|m' t' o' n fs q' c' R Dst Sel Scope|t3 o3 n3 ns3 u3 v3 x3 q3 c3 R];
        cbn [signature] in R; rewrite Ret in R; [discriminate| |discriminate].
      injection R as <- <- <-. cbn in Dst. injection Dst as <-. cbn in Scope.
      destruct (view_back7 P c d0 gs0 Inputs rows ls d gsym G q m tv o n fs c' Ret Cont Ent Sel Scope)
        as [sn [chn [fp [-> Row]]]].
      exact (TAt' q G ((LChild m (sext sn fs) chn fp, []) :: ls) Row). }
    cbn [gather_step]. rewrite Ret, guarded7. cbn [route checks].
    split; [exact Inp|].
    split; [rewrite Ret; apply valid_originb_spec; rewrite <- Ret; exact Vo|].
    split; [rewrite <- Done; exact Slots|].
    eexists entry, (Saved _ d _ _), stack.
    split; [exact InF|]. split; [exact Dis|]. split; [exact Inp|].
    split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
    split; [unfold compatible; cbn [signature]; rewrite Ret; split; [now exists q|exact Inp]|].
    exact Back.
  - destruct a as [acc|q'|v|e]; cbn [args5] in Args; try discriminate.
    cbn [gather_step route checks].
    apply (TGatherV g d0 rows P c gs0 stack give ls d entry m tv o L gsym (done ++ [(ByBorrow,t)])
      ps args (slots ++ [empty_cells t]) q G W InF Ret Vo); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      apply Soundness.blank_matches.
  - destruct a as [acc|q'|v|e]; cbn [args5] in Args; try discriminate.
    cbn [gather_step route checks].
    apply (TGatherV g d0 rows P c gs0 stack give ls d entry m tv o L gsym (done ++ [(ByMut,t)])
      ps args (slots ++ [empty_cells t]) q G W InF Ret Vo); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      apply Soundness.blank_matches.
  - destruct a as [acc|q'|v|e]; cbn [args5] in Args; try discriminate;
      cbn [gather_step owned_argument route checks].
    + exact (TCompute g d0 rows P c gs0 stack give ls [L] (Atom (Move q')) _ _ G W
        (CArgV' ls d entry m tv o L gsym done t ps args slots q InF Ret Vo Done Slots Lv Dis Ent)
        VL Args).
    + exact (TCompute g d0 rows P c gs0 stack give ls [L] (Atom (Lit v)) _ _ G W
        (CArgV' ls d entry m tv o L gsym done t ps args slots q InF Ret Vo Done Slots Lv Dis Ent)
        VL Args).
    + exact (TCompute g d0 rows P c gs0 stack give ls [L] e _ _ G W
        (CArgV' ls d entry m tv o L gsym done t ps args slots q InF Ret Vo Done Slots Lv Dis Ent)
        VL Args).
Qed.

Theorem frame7_stable : stable g disj post exit J.
Proof.
  intros k F Inv. destruct Inv.
  - now apply ob_at.
  - now apply (ob_compute ls Ss e k K G).
  - now apply ob_computeV.
  - now apply (ob_deliver ls Ss v k K G).
  - now apply ob_unwind.
  - now apply (ob_jobs ls js locks after free K G).
  - now apply (ob_install ls a v rest after K G).
  - now apply ob_break.
  - now apply (ob_gather ls Ss k K d entry tr L gsym done ps args slots G).
  - now apply (ob_gatherV ls d entry m tv o L gsym done ps args slots q G).
Qed.
End Stable7.

Definition validate7_fn g d entry (rows : list row7) :=
  present7 rows entry (Core2Typing.entry_facts d) [] && forallb (node7_ok g d rows (give3_fn d)) rows.

Theorem validated7_fn g d entry rows :
  validate7_fn g d entry rows = true -> function_ok g disj d entry.
Proof.
  intros V P c gs s tail Disj Inputs Sig Gr Compat. apply andb_true_iff in V as [Entry Nodes].
  exists (inv7 g d rows P c gs (s::tail) (give3_fn d)). split.
  - exact (TAt g d rows P c gs (s::tail) (give3_fn d) entry _ [] (present7_in _ _ _ _ Entry)).
  - apply frame7_stable; [exact Inputs|exact Disj|exact Nodes| | |].
    + intros v G X Give. unfold give3_fn in Give.
      destruct (returns d) as [u| |] eqn:Ret; [|discriminate|discriminate]. apply shape_eqb_spec in Give.
      cbn [return_step]. rewrite Sig, Ret, Give, shape_eqb_refl. cbn [route checks].
      split; [cbn; rewrite length_app; lia|].
      replace (firstn (bottom (layout_of (frame7 d P c gs [] []))) (P ++ G)) with P.
      * apply (Modular.ByValue P s tail u v); [now rewrite Sig|exact Give].
      * cbn. now rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r, firstn_all.
    + intros n fs G X Ok. unfold view_ok in Ok.
      destruct (returns d) as [u|m t o|] eqn:Ret; [discriminate| |discriminate].
      unfold compatible in Compat. rewrite Sig, Ret in Compat. destruct Compat as [[q Dst] InpC].
      rewrite Gr in InpC.
      destruct (callee_view P c d gs n fs m t o Inputs Ret) as [Sel [_ [_ Scope]]];
        [unfold view_ok; now rewrite Ret|].
      destruct (Scope (current (caller s))) as [D' Rs].
      cbn [return_step]. rewrite Dst, Sig, Ret. cbn [route checks]. rewrite Ret. cbn [handed].
      assert (Pre : firstn (bottom (layout_of (frame7 d P c gs [] []))) (P ++ G) = P).
      { cbn. now rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r, firstn_all. }
      rewrite Pre, Gr.
      split; [cbn; rewrite length_app; lia|]. split; [exact InpC|]. split; [exact Sel|].
      exists D'. split; [exact Rs|].
      apply (Modular.ByView P s tail m t o n fs q D'); [now rewrite Sig|exact Dst|now rewrite Sig|].
      now rewrite Sig, Gr.
    + intros ls n fs Ok. unfold view_ok in Ok.
      destruct (returns d) as [u|m t o|] eqn:Ret; [discriminate| |discriminate].
      destruct (callee_view P c d gs n fs m t o Inputs Ret) as [_ [_ [[L Locks] _]]];
        [unfold view_ok; now rewrite Ret|].
      exists L. cbn [node_step]. rewrite Sig, Ret, Gr, Locks. reflexivity.
Qed.

Definition validate7 (g : CallGraph.program) (evidence : list (list row7)) pc F0 main_rows t0 G0 :=
  Nat.eqb (length evidence) (length (CallGraph.functions g)) &&
  forallb (fun x => let '((d,entry),rows) := x in validate7_fn g d entry rows)
    (combine (CallGraph.functions g) evidence) &&
  present7 main_rows pc F0 [] &&
  forallb (node7_ok g (main_d t0) main_rows (give3_main t0 G0)) main_rows.

Theorem validated7_certified g evidence pc F0 main_rows t0 G0 :
  validate7 g evidence pc F0 main_rows t0 G0 = true ->
  certified g (spec_of t0 G0) pc F0.
Proof.
  unfold validate7. intro V. rewrite !andb_true_iff in V.
  destruct V as [[[Len Fns] Entry] Nodes]. apply Nat.eqb_eq in Len.
  apply Modular.link with (D:=disj).
  - intros d entry In.
    destruct (in_combine_left _ _ _ In (eq_sym Len)) as [rows Hr].
    pose proof (proj1 (forallb_forall _ _) Fns _ Hr) as V. cbn in V.
    exact (validated7_fn g d entry rows V).
  - exists (inv7 g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0)). split.
    + exact (TAt g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0) pc F0 []
        (present7_in _ _ _ _ Entry)).
    + apply frame7_stable; [apply main_inputs|intros [|i] ? ? ? _ E; discriminate|exact Nodes| | |].
      * intros v G X Give. apply andb_true_iff in Give as [St Fa].
        apply shape_eqb_spec in St. apply facts_eqb_spec in Fa.
        cbn [return_step route checks]. split; [exact St|exact Fa].
      * intros n fs G X Ok. discriminate.
      * intros ls n fs Ok. discriminate.
Qed.

Module Controls.
(* A loop: x = 1; loop { defer hook 42; if x != 0 { x = 0; continue }
   break 9 }, with the break value received into y; return y. *)
Definition x : place := (0,[]).
Definition y : place := (1,[]).
Definition loop_body := [
  CallGraph.Eval (Atom (Lit (int_val 1))) (Store (Owner x) 1);
  CallGraph.Open (Exit.Iter 1 8) 2;
  CallGraph.Defer [Hook 42] 3;
  CallGraph.Eval (Atom (CopyInt (Owner x))) (Test 4 6);
  CallGraph.Eval (Atom (Lit (int_val 0))) (Store (Owner x) 5);
  CallGraph.Continue;
  CallGraph.Eval (Atom (Lit (int_val 9))) Leave;
  CallGraph.Eval (Atom (CopyInt (Owner y))) Give].
Definition loop := CallGraph.Program [] (nth_error loop_body)
  (fun n => if Nat.eqb n 8 then Some (Owner y, 7) else None).
Definition it := LOpen (Exit.Iter 1 8).
Definition F0 : facts := [Int false; Int false].
Definition A : facts := [Int true; Int false].
Definition B : facts := [Int true; Int true].
Definition loop_rows (js : list job) : list row7 :=
  [(0,F0,[]);(1,A,[]);(2,A,[(it,[])]);(3,A,[(it,js)]);(4,A,[(it,js)]);(5,A,[(it,js)]);(6,A,[(it,js)]);(7,B,[])].

Example loop_accepted : validate7 loop [] 0 F0 (loop_rows [Hook 42]) int_ty B = true.
Proof. reflexivity. Qed.

Theorem loop_certified : certified loop (spec_of int_ty B) 0 F0.
Proof. exact (validated7_certified _ _ _ _ _ _ _ loop_accepted). Qed.

(* Two iterations; the deferred hook runs on the continue and on the break. *)
Example loop_runs : CallCases.run loop CallCases.never [Int None; Int None] =
  Some (Effects.Done (int_val 9) [Int (Some 0%Z); Int (Some 9%Z)] [Destruction.User 42; Destruction.User 42]).
Proof. reflexivity. Qed.

(* The table must record the deferred job, and the slice-3b validator
   accepts neither loop regions nor deferred jobs. *)
Example loop_needs_jobs :
  validate7 loop [] 0 F0 (loop_rows []) int_ty B = false /\
  validate6 loop [] 0 F0 (map (fun r => (fst (fst r), snd (fst r), map fst (snd r))) (loop_rows [Hook 42]))
    int_ty B = false.
Proof. split; reflexivity. Qed.

(* A local declared in a block is retired when the block is left. With
   identical tables, reading another local afterwards is accepted; reading
   the retired one is rejected. *)
Definition decl_body (rd : access) := [
  CallGraph.Eval (Atom (Lit (int_val 2))) (Store (Owner y) 1);
  CallGraph.Open Exit.Block 2;
  CallGraph.Declare 0 3;
  CallGraph.Eval (Atom (Lit (int_val 4))) (Store (Owner x) 4);
  CallGraph.FallTo 5;
  CallGraph.Eval (Atom (CopyInt rd)) Give].
Definition decl rd := CallGraph.Program [] (nth_error (decl_body rd)) (fun _ => None).
Definition C0 : facts := [Int false; Int true].
Definition blk := LOpen Exit.Block.
Definition decl_rows : list row7 :=
  [(0,F0,[]);(1,C0,[]);(2,C0,[(blk,[])]);(3,C0,[(blk,[RetireLocal 0])]);(4,B,[(blk,[RetireLocal 0])]);(5,C0,[])].

Example retire_boundary :
  validate7 (decl (Owner y)) [] 0 F0 decl_rows int_ty C0 = true /\
  validate7 (decl (Owner x)) [] 0 F0 decl_rows int_ty C0 = false.
Proof. split; reflexivity. Qed.

Example retire_runs : CallCases.run (decl (Owner y)) CallCases.never [Int None; Int None] =
  Some (Effects.Done (int_val 2) [Int None; Int (Some 2%Z)] []).
Proof. reflexivity. Qed.

(* Jobs obey the borrow rules. With identical tables, an assignment job
   performed while x is lent exclusively must go through the loan. *)
Definition kid := LChild Exclusive (Loc x) (Chain [] (Loc x)) [(Exclusive,Loc x)].
Definition perform_body (dst : access) := [
  CallGraph.Eval (Atom (Lit (int_val 1))) (Store (Owner x) 1);
  CallGraph.Borrow Exclusive (Owner x) 2;
  CallGraph.Perform (Assign dst (Lit (int_val 5))) 3;
  CallGraph.FallTo 4;
  CallGraph.Eval (Atom (CopyInt (Owner x))) Give].
Definition perform dst := CallGraph.Program [] (nth_error (perform_body dst)) (fun _ => None).
Definition perform_rows : list row7 := [(0,F0,[]);(1,A,[]);(2,A,[(kid,[])]);(3,A,[(kid,[])]);(4,A,[])].

Example job_boundary :
  validate7 (perform (Via 0 [])) [] 0 F0 perform_rows int_ty A = true /\
  validate7 (perform (Owner x)) [] 0 F0 perform_rows int_ty A = false.
Proof. split; reflexivity. Qed.

Example perform_runs : CallCases.run (perform (Via 0 [])) CallCases.never [Int None; Int None] =
  Some (Effects.Done (int_val 5) [Int (Some 5%Z); Int None] []).
Proof. reflexivity. Qed.
End Controls.

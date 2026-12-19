From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphCall GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Origins Soundness Exit Panics
  Destruction.
Import ListNotations Core1 Core2.
Import Effects Modular.

Definition frame8 d0 P c gs0 (ls : list lj) Ss (ns : Live.names) :=
  CallGraph.Frame (I5 d0 P) (cur (I5 d0 P) (C5 c gs0) (map fst ls) Ss)
    (attach (rregions (I5 d0 P) (C5 c gs0) (map fst ls)) (map snd ls)) ns.

Lemma wfl_tail8 d0 l r : wfl d0 (l :: r) -> wfl d0 r.
Proof. destruct l; cbn; tauto. Qed.

Lemma subplace_local I p fs : subplace (local I p) fs = local I (fst p, snd p ++ fs).
Proof. reflexivity. Qed.

(* Machine steps used below, for any frame. *)
Section Decode.
Variables (g : CallGraph.program) (f : activation) (stack : list saved).
Lemma dec_jobs_nil locks after : decode g (State f stack (Jobs [] locks after)) = Next (State f stack after).
Proof. reflexivity. Qed.
Lemma dec_job a rest locks after : decode g (State f stack (Jobs (a :: rest) locks after)) =
  let i := layout_of f in let c := effective f in let go := State f stack in
  let tail := Jobs rest locks after in
  match a with
  | WatchMut n p fs =>
      let ns := names_of f in
      match Live.extract n (Live.writers ns), authorize i (protect c locks) Change (Owner p) with
      | None, Some (anchor,_) =>
          let fresh := Live.replace ns (Live.Writer n p fs :: Live.writers ns) in
          Ready anchor (State (rename f fresh) stack (CheckPath (subplace anchor fs) tail))
      | _, _ => Bad end
  | SetMut n v =>
      match private_access f n with
      | Some (private,a) => Write i (protect private locks) a v (go tail)
      | None => Bad end
  | LastMut n =>
      match Live.extract n (Live.writers (names_of f)) with
      | Some (_,rest') => Next (State (rename f (Live.replace (names_of f) rest')) stack tail)
      | None => Bad end
  | Watch n p fs =>
      match authorize i (protect c locks) Read (Owner p) with
      | Some (anchor,_) =>
          Ready anchor (State (rename f (Live.bind (names_of f) n anchor fs)) stack
            (CheckPath (subplace anchor fs) tail))
      | None => Bad end
  | WatchAt n a fs =>
      match authorize i (protect c locks) Read a with
      | Some (anchor,_) =>
          Ready anchor (State (rename f (Live.bind (names_of f) n anchor fs)) stack
            (CheckPath (subplace anchor fs) tail))
      | None => Bad end
  | TouchAt n =>
      match Live.selected (names_of f) n with
      | Some p => Ready p (go tail)
      | None => Bad end
  | Alias dst src =>
      match Live.change (names_of f) (Origins.AssignView dst src) with
      | Some ns => Next (State (rename f ns) stack tail) | None => Bad end
  | Last n =>
      match Live.change (names_of f) (Origins.Last n) with
      | Some ns => Next (State (rename f ns) stack tail) | None => Bad end
  | Touch n =>
      match named f n with
      | Some e => ReadAtom i (protect c locks) e (fun _ => go tail)
      | None => Bad end
  | Inspect e => ReadAtom i (protect c locks) e (fun _ => go tail)
  | Assign dst e => ReadAtom i (protect c locks) e (fun v => go (Install dst v locks tail))
  | RetireLocal slot =>
      match authorize i (protect c locks) Change (Owner (slot,[])) with
      | Some (p,_) => Retire p (go tail) | None => Bad end
  | Raise => Panic Panics.Explicit
  | Assert b => if b then Next (go tail) else Panic Panics.Assertion
  | Hook n => Emit (Destruction.User n) (go tail)
  end.
Proof. destruct a; reflexivity. Qed.
End Decode.

Section Steps.
Variables (g : CallGraph.program) (d0 : definition) (P : facts) (c : scope) (gs0 : list (option grant)).
Variable (stack : list saved).
Abbreviation FR ls Ss ns := (frame8 d0 P c gs0 ls Ss ns).

Lemma unwind_none8 ns why locks : (is_view (sym_why why) = false -> locks = []) ->
  decode g (State (FR [] [] ns) stack (Unwind why locks)) = return_step (FR [] [] ns) stack why.
Proof. intro Lk. destruct why; try reflexivity. now rewrite Lk. Qed.

Lemma unwind_job8 l a rest r ns why locks :
  decode g (State (FR ((l, a :: rest) :: r) [] ns) stack (Unwind why locks)) =
  Next (State (FR ((l, rest) :: r) [] ns) stack (Jobs [a] locks (Unwind why locks))).
Proof. destruct l; reflexivity. Qed.

Lemma unwind_pop8 l r ns why locks :
  decode g (State (FR ((l, []) :: r) [] ns) stack (Unwind why locks)) =
  match why, bnd l with
  | Fall q, _ => Next (State (FR r [] ns) stack (At q))
  | Again, Exit.Iter h _ => Next (State (FR r [] ns) stack (At h))
  | Break v, Exit.Iter _ dest =>
      match receive g dest with
      | Some (a,q) => Next (State (FR r [] ns) stack (Breaking a v q))
      | None => Bad
      end
  | _, _ => Next (State (FR r [] ns) stack (Unwind why locks))
  end.
Proof. destruct l as [[|h x]| |]; destruct why; reflexivity. Qed.

Lemma end_child8 m s ch fp r ns :
  end_child (FR ((LChild m s ch fp, []) :: r) [] ns) = Some (FR ((LHidden, []) :: r) [] ns).
Proof.
  unfold end_child, frame8, cur. cbn [regions current fold_right map fst snd attach rregions rscope
    Core2.extend granted Core1.extend names active boundary outside jobs].
  rewrite Nat.eqb_refl, length_app. cbn [length]. rewrite Nat.add_1_r, Nat.eqb_refl. reflexivity.
Qed.

Lemma declare8 l js r ns slot q :
  node_step (FR ((l,js) :: r) [] ns) stack (Declare slot q) =
  Next (State (FR ((l, declare slot js) :: r) [] ns) stack (At q)).
Proof. destruct l; reflexivity. Qed.

Lemma defer8 l js r ns body q : forallb ordinary body = true ->
  node_step (FR ((l,js) :: r) [] ns) stack (Defer body q) =
  Next (State (FR ((l, body ++ js) :: r) [] ns) stack (At q)).
Proof. intro O. cbn [node_step]. rewrite O. destruct l; reflexivity. Qed.

Lemma call_reserve8 ls Ss ns k fn args d entry L gsym :
  nth_error (CallGraph.functions g) fn = Some (d,entry) ->
  reserve (I5 d0 P) (effective (FR ls Ss ns)) true [] (parameters d) args =
    Some (realL (I5 d0 P) (C5 c gs0) L, realG3 (I5 d0 P) (C5 c gs0) gsym) ->
  decode g (State (FR ls Ss ns) stack (CallGraph.Compute (Call fn args) k)) =
    Reserve (effective (FR ls Ss ns)) d (realG3 (I5 d0 P) (C5 c gs0) gsym)
      (State (FR ls (L :: Ss) ns) stack
        (Gather d entry (parameters d) args [] (realG3 (I5 d0 P) (C5 c gs0) gsym)
          (cur (I5 d0 P) (C5 c gs0) (map fst ls) Ss) k)).
Proof.
  intros Fn R.
  change (decode g (State (FR ls Ss ns) stack (CallGraph.Compute (Call fn args) k))) with
    (match nth_error (CallGraph.functions g) fn with
     | None => Bad
     | Some (d,entry) =>
         match reserve (layout_of (FR ls Ss ns)) (effective (FR ls Ss ns)) true [] (parameters d) args with
         | None => Bad
         | Some (L,gs) => Reserve (effective (FR ls Ss ns)) d gs
             (State (rescope (FR ls Ss ns) (protect (current (FR ls Ss ns)) L)) stack
               (Gather d entry (parameters d) args [] gs (current (FR ls Ss ns)) k))
         end
     end).
  rewrite Fn. change (layout_of (FR ls Ss ns)) with (I5 d0 P). now rewrite R.
Qed.
End Steps.

Definition idx8 d0 rows (ls : list lj) nm G (k : sink) z :=
  match k with
  | IndexInto n p q => idx_check d0 rows ls nm G false n p q z
  | IndexMut n p q => idx_check d0 rows ls nm G true n p q z
  | _ => false
  end.

Section Frame8.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row8).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool).

Abbreviation FR ls Ss ns := (frame8 d0 P c gs0 ls Ss ns).
Abbreviation I := (I5 d0 P).
Abbreviation C := (C5 c gs0).
Abbreviation CU ls Ss := (cur (I5 d0 P) (C5 c gs0) (map fst ls) Ss).

Inductive ctx8 (ls : list lj) (nm : snm) : list (list (mode * src)) -> sink -> (ty -> facts -> bool) -> Prop :=
| CTop8 k : ctx8 ls nm [] k (fun t G => sink8 g d0 rows give ls nm k t G)
| CArg8 Ss k K d entry tr L gsym done t ps args slots :
    ctx8 ls nm Ss k K -> In (d,entry) (CallGraph.functions g) -> returns d = Owned tr ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
    ctx8 ls nm (L :: Ss) (Argument d entry ps args slots (realG3 I C gsym) (CU ls Ss) k)
      (fun u G => shape_eqb u t &&
         args5 (fun G' e' K' => eval5 g d0 (map fst ls) (L :: Ss ++ [nl nm]) G' e' K') d0 (map fst ls)
           (L :: Ss ++ [nl nm]) ps args G (finK5 d0 (map fst ls) (Ss ++ [nl nm]) d gsym tr K))
| CArgV8 d entry m tv o L gsym done t ps args slots q :
    In (d,entry) (CallGraph.functions g) -> returns d = View m tv o ->
    valid_originb (parameters d) (returns d) = true ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
    ctx8 ls nm [L] (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q))
      (fun u G => shape_eqb u t &&
         args5 (fun G' e' K' => eval5 g d0 (map fst ls) [L; nl nm] G' e' K') d0 (map fst ls) [L; nl nm]
           ps args G (finV8 d0 rows ls nm d gsym q)).

Inductive aft8 (ls : list lj) : loans -> phase -> bool -> (snm -> facts -> bool) -> Prop :=
| AUn8 why locks : (is_view (sym_why why) = false -> locks = []) ->
    aft8 ls locks (Unwind why locks) (is_view (sym_why why))
      (fun nm G => unw8 g d0 rows give ls nm G (sym_why why))
| AAt8 q : aft8 ls [] (At q) false (fun nm G => present8 rows q G ls nm).

Inductive inv8 : pred :=
| SAt pc G ls nm ns : In (pc,G,ls,nm) rows -> nrel d0 I C nm ns ->
    inv8 (State (FR ls [] ns) stack (CallGraph.At pc)) (P ++ G)
| SCompute ls Ss e k K G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> ctx8 ls nm Ss k K -> VS d0 Ss ->
    eval8 g d0 (map fst ls) (nl nm) Ss G e K = true ->
    inv8 (State (FR ls Ss ns) stack (CallGraph.Compute e k)) (P ++ G)
| SComputeI ls z k G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> idx8 d0 rows ls nm G k z = true ->
    inv8 (State (FR ls [] ns) stack (CallGraph.Compute (Atom (Lit (Int z))) k)) (P ++ G)
| SComputeV ls fn args q G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
    view_call8 g d0 rows ls nm G fn args q = true ->
    inv8 (State (FR ls [] ns) stack (CallGraph.Compute (Call fn args) (BindView q))) (P ++ G)
| SDeliver ls Ss v k K G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> ctx8 ls nm Ss k K -> VS d0 Ss ->
    K (shape v) G = true -> inv8 (State (FR ls Ss ns) stack (CallGraph.Deliver v k)) (P ++ G)
| SDeliverI ls z k G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> idx8 d0 rows ls nm G k z = true ->
    inv8 (State (FR ls [] ns) stack (CallGraph.Deliver (Int z) k)) (P ++ G)
| SSelect ls (mutb : bool) n p zN q t G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
    sel_check d0 rows ls nm G mutb n p q zN t = true ->
    inv8 (State (FR ls [] ns) stack (if mutb then SelectingMut n p zN q t else Selecting n p zN q t)) (P ++ G)
| SUnwind ls why locks G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
    (is_view (sym_why why) = false -> locks = []) -> unw8 g d0 rows give ls nm G (sym_why why) = true ->
    inv8 (State (FR ls [] ns) stack (CallGraph.Unwind why locks)) (P ++ G)
| SJobs ls js locks after free K G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> aft8 ls locks after free K ->
    jobs8 d0 (map fst ls) free js nm G K = true ->
    inv8 (State (FR ls [] ns) stack (Jobs js locks after)) (P ++ G)
| SCheck ls pl rest after K G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> aft8 ls [] after false K ->
    place_ready (P ++ G) pl -> jobs8 d0 (map fst ls) false rest nm G K = true ->
    inv8 (State (FR ls [] ns) stack (CheckPath pl (Jobs rest [] after))) (P ++ G)
| SInstall ls a v rest after K G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> aft8 ls [] after false K ->
    match top_write d0 (map fst ls) (nl nm) G a (shape v) with
    | Some G2 => jobs8 d0 (map fst ls) false rest nm G2 K | None => false end = true ->
    inv8 (State (FR ls [] ns) stack (Install a v [] (Jobs rest [] after))) (P ++ G)
| SBreak r a v q G nm ns : wfl d0 (map fst r) -> nrel d0 I C nm ns ->
    match top_write d0 (map fst r) (nl nm) G a (shape v) with
    | Some G' => present8 rows q G' r nm | None => false end = true ->
    inv8 (State (FR r [] ns) stack (Breaking a v q)) (P ++ G)
| SGather ls Ss k K d entry tr L gsym done ps args slots G nm ns :
    wfl d0 (map fst ls) -> nrel d0 I C nm ns -> ctx8 ls nm Ss k K -> VS d0 Ss -> In (d,entry) (CallGraph.functions g) ->
    returns d = Owned tr -> done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
    args5 (fun G' e' K' => eval5 g d0 (map fst ls) (L :: Ss ++ [nl nm]) G' e' K') d0 (map fst ls)
      (L :: Ss ++ [nl nm]) ps args G (finK5 d0 (map fst ls) (Ss ++ [nl nm]) d gsym tr K) = true ->
    inv8 (State (FR ls (L :: Ss) ns) stack
      (Gather d entry ps args slots (realG3 I C gsym) (CU ls Ss) k)) (P ++ G)
| SGatherV ls d entry m tv o L gsym done ps args slots q G nm ns :
    wfl d0 (map fst ls) -> nrel d0 I C nm ns -> In (d,entry) (CallGraph.functions g) -> returns d = View m tv o ->
    valid_originb (parameters d) (returns d) = true ->
    done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
    args5 (fun G' e' K' => eval5 g d0 (map fst ls) [L; nl nm] G' e' K') d0 (map fst ls) [L; nl nm] ps args G
      (finV8 d0 rows ls nm d gsym q) = true ->
    inv8 (State (FR ls [L] ns) stack
      (Gather d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q))) (P ++ G).
End Frame8.

Lemma aft8_free g d0 rows give ls locks after free K :
  aft8 g d0 rows give ls locks after free K -> free = false -> locks = [].
Proof. intros A F. destruct A; [now apply H|reflexivity]. Qed.

Definition settled8 (k : sink) :=
  match k with Ignore _ | Store _ _ | Test _ _ | Give | Leave | Argument _ _ _ _ _ _ _ _ => True | _ => False end.

Lemma ctx8_settled g d0 rows P c gs0 give ls nm Ss k K t G :
  ctx8 g d0 rows P c gs0 give ls nm Ss k K -> K t G = true -> settled8 k.
Proof.
  intros Ctx Kt. destruct Ctx; [|exact Logic.I|exact Logic.I].
  destruct k; cbn [sink8] in Kt; try discriminate; exact Logic.I.
Qed.

Lemma VS_names d0 Ss N : VS d0 Ss -> Forall (fun y => valid d0 y = true) N -> VS d0 (Ss ++ [N]).
Proof. unfold VS. intros A B. rewrite concat_app. cbn [concat]. rewrite app_nil_r. now apply Forall_app. Qed.

Section Stable8.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row8).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool) (post : spec) (exit : pred).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Hypothesis Nodes : forallb (node8_ok g d0 rows give) rows = true.
Hypothesis RetH : forall v G X ns, give (shape v) G = true ->
  checks post (route g disj exit X (return_step (frame8 d0 P c gs0 [] [] ns) stack (Return v)) (P ++ G))
    (return_step (frame8 d0 P c gs0 [] [] ns) stack (Return v)) (P ++ G).
Hypothesis ViewH : forall n fs (G : facts) X ns, view_ok d0 n fs = true ->
  checks post (route g disj exit X (return_step (frame8 d0 P c gs0 [] [] ns) stack (ViewResult n fs)) (P ++ G))
    (return_step (frame8 d0 P c gs0 [] [] ns) stack (ViewResult n fs)) (P ++ G).
Hypothesis LockH : forall ls ns n fs, view_ok d0 n fs = true -> exists L,
  node_step (frame8 d0 P c gs0 ls [] ns) stack (CallGraph.ReturnView n fs) =
    Next (State (frame8 d0 P c gs0 ls [] ns) stack (CallGraph.Unwind (ViewResult n fs) L)).

Abbreviation J := (inv8 g d0 rows P c gs0 stack give).
Abbreviation FR ls Ss ns := (frame8 d0 P c gs0 ls Ss ns).
Abbreviation I := (I5 d0 P).
Abbreviation C := (C5 c gs0).
Abbreviation CU ls Ss := (cur (I5 d0 P) (C5 c gs0) (map fst ls) Ss).
Abbreviation OB k F := (obligation g disj post exit J (decode g k) F).

Lemma eff8 ls Ss nm ns : nrel d0 I C nm ns -> effective (FR ls Ss ns) = protect (CU ls Ss) (realL I C (nl nm)).
Proof. intro R. exact (effective_rel d0 I C _ _ nm ns R). Qed.
Lemma eff8t ls nm ns : nrel d0 I C nm ns -> effective (FR ls [] ns) = protect (rscope I C (map fst ls)) (realL I C (nl nm)).
Proof. intro R. exact (eff8 ls [] nm ns R). Qed.
Lemma named8 ls Ss nm ns n e : nrel d0 I C nm ns -> snamed nm n = Some e -> named (FR ls Ss ns) n = Some e.
Proof. intros R Sn. unfold frame8. exact (named_rel d0 I C _ _ nm ns n e R Sn). Qed.
Lemma guarded8 ls Ss nm ns Y : nrel d0 I C nm ns -> guarded (FR ls Ss ns) Y = protect Y (realL I C (nl nm)).
Proof. intro R. exact (guarded_rel d0 I C _ Y _ nm ns R). Qed.
Lemma private8 ls Ss nm ns n : nrel d0 I C nm ns ->
  private_access (FR ls Ss ns) n =
  match Live.extract n (sws nm) with
  | Some (w,others) => Some (protect (CU ls Ss) (realL I C (nlocks (sact nm) others)),
                             Owner (subplace (Live.root w) (Live.fields w)))
  | None => None
  end.
Proof.
  intro R. pose proof R as [_ [W _]]. unfold private_access, frame8. cbn [names_of]. rewrite W.
  destruct (Live.extract n (sws nm)) as [[w others]|]; [|reflexivity].
  now rewrite (guarding_rel d0 I C _ _ _ nm ns others R).
Qed.

Lemma VN nm ns : nrel d0 I C nm ns -> Forall (fun y => valid d0 y = true) (nl nm).
Proof. apply nrel_valid. Qed.

Lemma ob_unwind8 ls why locks G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  (is_view (sym_why why) = false -> locks = []) -> unw8 g d0 rows give ls nm G (sym_why why) = true ->
  OB (State (FR ls [] ns) stack (Unwind why locks)) (P ++ G).
Proof.
  intros W R Lk Un. unfold obligation. destruct ls as [|[l js] r].
  - rewrite unwind_none8 by exact Lk. destruct why; cbn [unw8 sym_why] in Un; try discriminate.
    + exact (RetH v G J ns Un).
    + exact (ViewH n fs G J ns Un).
  - destruct js as [|a rest].
    + rewrite unwind_pop8. cbn [unw8 jobs8 map fst] in Un. cbn [map] in W.
      pose proof (wfl_tail8 _ _ _ W) as Wr.
      destruct why as [q| |v|v|n fs]; destruct l as [[|h x]|m s ch fp|]; cbn [sym_why bnd] in Un |- *;
        try (cbn [route checks]; apply (SAt g d0 rows P c gs0 stack give _ _ _ nm ns); [now apply present8_in|exact R]);
        try (cbn [route checks]; now apply (SUnwind g d0 rows P c gs0 stack give _ _ _ _ nm ns)).
      destruct (receive g x) as [[a q]|]; [|discriminate]. cbn [route checks].
      now apply (SBreak g d0 rows P c gs0 stack give _ _ _ _ _ nm ns).
    + rewrite unwind_job8. cbn [route checks].
      apply (SJobs g d0 rows P c gs0 stack give ((l,rest) :: r) [a] locks (Unwind why locks)
        (is_view (sym_why why)) (fun nm G => unw8 g d0 rows give ((l,rest) :: r) nm G (sym_why why)) G nm ns W R).
      * now apply AUn8.
      * cbn [unw8] in Un. rewrite jobs8_cons in Un. exact Un.
Qed.

Lemma ob_after ls locks after free K G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  aft8 g d0 rows give ls locks after free K -> K nm G = true ->
  J (State (FR ls [] ns) stack after) (P ++ G).
Proof.
  intros W R Aft Ok. destruct Aft as [why locks' Lk|q].
  - now apply (SUnwind g d0 rows P c gs0 stack give _ _ _ _ nm ns).
  - apply (SAt g d0 rows P c gs0 stack give _ _ _ nm ns); [now apply present8_in|exact R].
Qed.

Lemma ob_jobs8 ls js locks after free K G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  aft8 g d0 rows give ls locks after free K -> jobs8 d0 (map fst ls) free js nm G K = true ->
  OB (State (FR ls [] ns) stack (Jobs js locks after)) (P ++ G).
Proof.
  intros W R Aft Ok. unfold obligation. destruct js as [|a rest].
  - rewrite dec_jobs_nil. cbn [route checks]. exact (ob_after ls locks after free K G nm ns W R Aft Ok).
  - pose proof R as [RA [RW RS]]. rewrite dec_job. cbv zeta.
    destruct a as [n p fs|n v|n|n p fs|n a fs|n|dst src|n|n|e|dst e|slot| |b|id]; cbn [jobs8] in Ok.
    + (* WatchMut *) destruct free; [discriminate|]. pose proof (aft8_free _ _ _ _ _ _ _ _ _ Aft eq_refl) as ->.
      cbn [names_of frame8]. rewrite RW. destruct (Live.extract n (sws nm)) as [[w o]|] eqn:Ex; [discriminate|].
      destruct (sauth d0 (map fst ls) Exclusive (Owner p)) as [[s ch]|] eqn:Au; [|discriminate].
      rewrite !andb_true_iff in Ok. destruct Ok as [[[Nc R1] R2] Ok].
      destruct (owner_sound P c d0 gs0 Inputs Disjoint (map fst ls) (nl nm) Exclusive p s ch W (VN nm ns R) Au Nc)
        as [via Auth]. rewrite protect_nil, (eff8t ls nm ns R). cbn [borrow_intent] in Auth.
      change (layout_of (FR ls [] ns)) with I. rewrite Auth. cbn [route checks].
      split; [exact (place_readyb_sound P c d0 gs0 Inputs G p R1)|].
      rewrite subplace_local.
      apply (SCheck g d0 rows P c gs0 stack give ls _ rest after K G (swriters nm (Live.Writer n p fs :: sws nm))
        _ W); [exact (nrel_writers d0 I C nm ns _ R)|exact Aft| |exact Ok].
      exact (place_readyb_sound P c d0 gs0 Inputs G _ R2).
    + (* SetMut *) destruct free; [discriminate|]. pose proof (aft8_free _ _ _ _ _ _ _ _ _ Aft eq_refl) as ->.
      rewrite (private8 ls [] nm ns n R). destruct (Live.extract n (sws nm)) as [[w others]|]; [|discriminate].
      destruct (top_write d0 (map fst ls) (nlocks (sact nm) others) G _ (shape v)) as [G'|] eqn:Wr; [|discriminate].
      rewrite protect_nil. cbn [route checks]. exists P, G, G'. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (top_write_sound P c d0 gs0 Inputs Disjoint (map fst ls) _ G _ _ G' W (nrel_others _ _ _ _ _ _ R) Wr)|].
      exact (SJobs g d0 rows P c gs0 stack give ls rest [] after false K G' nm ns W R Aft Ok).
    + (* LastMut *) cbn [names_of frame8]. rewrite RW.
      destruct (Live.extract n (sws nm)) as [[w others]|]; [|discriminate]. cbn [route checks].
      apply (SJobs g d0 rows P c gs0 stack give ls rest locks after free K G (swriters nm others) _ W);
        [exact (nrel_writers d0 I C nm ns _ R)|exact Aft|exact Ok].
    + (* Watch *) destruct free; [discriminate|]. pose proof (aft8_free _ _ _ _ _ _ _ _ _ Aft eq_refl) as ->.
      destruct (sauth d0 (map fst ls) Shared (Owner p)) as [[s ch]|] eqn:Au; [|discriminate].
      rewrite !andb_true_iff in Ok. destruct Ok as [[[Nc R1] R2] Ok].
      destruct (owner_sound P c d0 gs0 Inputs Disjoint (map fst ls) (nl nm) Shared p s ch W (VN nm ns R) Au Nc)
        as [via Auth]. rewrite protect_nil, (eff8t ls nm ns R). cbn [borrow_intent] in Auth.
      change (layout_of (FR ls [] ns)) with I. rewrite Auth. cbn [route checks].
      split; [exact (place_readyb_sound P c d0 gs0 Inputs G p R1)|].
      rewrite subplace_local.
      apply (SCheck g d0 rows P c gs0 stack give ls _ rest after K G (sbind nm n (Loc p) fs) _ W);
        [exact (nrel_bind d0 I C nm ns n (Loc p) fs eq_refl R)|exact Aft| |exact Ok].
      exact (place_readyb_sound P c d0 gs0 Inputs G _ R2).
    + (* WatchAt: the name's source is what the access reaches, a local or a
         parameter's part, read-authorized clear of the other names. *)
      destruct free; [discriminate|]. pose proof (aft8_free _ _ _ _ _ _ _ _ _ Aft eq_refl) as ->.
      destruct (sauth d0 (map fst ls) Shared a) as [[s ch]|] eqn:Au; [|discriminate].
      rewrite !andb_true_iff in Ok. destruct Ok as [[[Nc R1] R2] Ok].
      destruct (sauth_sound P c d0 gs0 Inputs Disjoint (map fst ls) Shared a s ch W Au) as [Real [Vs _]].
      pose proof (nclear_sound P c d0 gs0 Inputs Disjoint Shared s (nl nm) Vs (VN nm ns R) Nc) as Cl.
      cbn [borrow_intent] in Real, Cl.
      change (callee_layout (length P) d0) with (I5 d0 P) in Real.
      change (callee_scope c gs0) with (C5 c gs0) in Real.
      pose proof (authorize_protect _ _ _ _ _ _ _ Real Cl) as Auth.
      rewrite protect_nil, (eff8t ls nm ns R).
      change (layout_of (FR ls [] ns)) with I. rewrite Auth. cbn [route checks].
      split; [exact (src_ready_sound P c d0 gs0 Inputs G Shared s Vs R1)|].
      assert (Found : found C s) by (eapply found_valid; eassumption).
      rewrite <- (rplace_sext I C s fs Found).
      apply (SCheck g d0 rows P c gs0 stack give ls _ rest after K G (sbind nm n s fs) _ W);
        [exact (nrel_bind d0 I C nm ns n s fs Vs R)|exact Aft| |exact Ok].
      refine (src_ready_sound P c d0 gs0 Inputs G Shared _ _ R2). now rewrite valid_sext.
    + (* TouchAt: the place the name selects is still there. *)
      destruct free; [discriminate|]. pose proof (aft8_free _ _ _ _ _ _ _ _ _ Aft eq_refl) as ->.
      destruct (slookup n (sact nm)) as [[|s]|] eqn:L; try discriminate.
      apply andb_true_iff in Ok as [Rd Ok]. pose proof (nrel_source d0 I C nm ns n s R L) as Vs.
      cbn [names_of frame8]. rewrite (selected_rel d0 I C nm ns n s R L). cbn [route checks].
      assert (Found : found C s) by (eapply found_valid; eassumption).
      split.
      * rewrite <- (rplace_sext I C s _ Found).
        refine (src_ready_sound P c d0 gs0 Inputs G Shared _ _ Rd). now rewrite valid_sext.
      * exact (SJobs g d0 rows P c gs0 stack give ls rest [] after false K G nm ns W R Aft Ok).
    + (* Alias *) destruct (schange nm (Origins.AssignView dst src)) as [nm'|] eqn:Ch; [|discriminate].
      destruct (nrel_change d0 I C nm ns _ nm' R Ch) as [ns' [Lc R']]. cbn [names_of frame8]. rewrite Lc.
      cbn [route checks]. exact (SJobs g d0 rows P c gs0 stack give ls rest locks after free K G nm' ns' W R' Aft Ok).
    + (* Last *) destruct (schange nm (Origins.Last n)) as [nm'|] eqn:Ch; [|discriminate].
      destruct (nrel_change d0 I C nm ns _ nm' R Ch) as [ns' [Lc R']]. cbn [names_of frame8]. rewrite Lc.
      cbn [route checks]. exact (SJobs g d0 rows P c gs0 stack give ls rest locks after free K G nm' ns' W R' Aft Ok).
    + (* Touch *) destruct free; [discriminate|]. pose proof (aft8_free _ _ _ _ _ _ _ _ _ Aft eq_refl) as ->.
      destruct (snamed nm n) as [e|] eqn:Sn; [|discriminate]. rewrite (named8 ls [] nm ns n e R Sn).
      destruct (top_atom d0 (map fst ls) (nl nm) G e) as [[t G']|] eqn:A; [|discriminate].
      rewrite protect_nil, (eff8t ls nm ns R). cbn [route checks]. exists P, G, t, G'.
      split; [reflexivity|]. split; [reflexivity|].
      split; [exact (top_atom_sound P c d0 gs0 Inputs Disjoint (map fst ls) (nl nm) G e t G' W (VN nm ns R) A)|].
      intros v _ _. exact (SJobs g d0 rows P c gs0 stack give ls rest [] after false K G' nm ns W R Aft Ok).
    + (* Inspect *) destruct free; [discriminate|]. pose proof (aft8_free _ _ _ _ _ _ _ _ _ Aft eq_refl) as ->.
      destruct (top_atom d0 (map fst ls) (nl nm) G e) as [[t G']|] eqn:A; [|discriminate].
      rewrite protect_nil, (eff8t ls nm ns R). cbn [route checks]. exists P, G, t, G'.
      split; [reflexivity|]. split; [reflexivity|].
      split; [exact (top_atom_sound P c d0 gs0 Inputs Disjoint (map fst ls) (nl nm) G e t G' W (VN nm ns R) A)|].
      intros v _ _. exact (SJobs g d0 rows P c gs0 stack give ls rest [] after false K G' nm ns W R Aft Ok).
    + (* Assign *) destruct free; [discriminate|]. pose proof (aft8_free _ _ _ _ _ _ _ _ _ Aft eq_refl) as ->.
      destruct (top_atom d0 (map fst ls) (nl nm) G e) as [[t G1]|] eqn:A; [|discriminate].
      rewrite protect_nil, (eff8t ls nm ns R). cbn [route checks]. exists P, G, t, G1.
      split; [reflexivity|]. split; [reflexivity|].
      split; [exact (top_atom_sound P c d0 gs0 Inputs Disjoint (map fst ls) (nl nm) G e t G1 W (VN nm ns R) A)|].
      intros v Sv _. apply (SInstall g d0 rows P c gs0 stack give ls dst v rest after K G1 nm ns W R Aft).
      now rewrite Sv.
    + (* RetireLocal *) destruct free; [discriminate|]. pose proof (aft8_free _ _ _ _ _ _ _ _ _ Aft eq_refl) as ->.
      destruct (sauth d0 (map fst ls) Exclusive (Owner (slot,[]))) as [[s ch]|] eqn:Au; [|discriminate].
      destruct (Effects.clear_facts G (slot,[])) as [G'|] eqn:Cl; [|discriminate].
      apply andb_true_iff in Ok as [Nc Ok].
      destruct (owner_sound P c d0 gs0 Inputs Disjoint (map fst ls) (nl nm) Exclusive (slot,[]) s ch W (VN nm ns R) Au Nc)
        as [via Auth].
      destruct (retire_sound P c d0 gs0 Inputs Disjoint (map fst ls) G slot s ch G' W Au Cl) as [via' [_ Clr]].
      rewrite protect_nil, (eff8t ls nm ns R). cbn [borrow_intent] in Auth.
      change (layout_of (FR ls [] ns)) with I. rewrite Auth. cbn [route checks].
      exists (P ++ G'). split; [exact Clr|].
      exact (SJobs g d0 rows P c gs0 stack give ls rest [] after false K G' nm ns W R Aft Ok).
    + exact Logic.I.
    + destruct b; cbn [route checks]; [|exact Logic.I].
      exact (SJobs g d0 rows P c gs0 stack give ls rest locks after free K G nm ns W R Aft Ok).
    + cbn [route checks]. exact (SJobs g d0 rows P c gs0 stack give ls rest locks after free K G nm ns W R Aft Ok).
Qed.

Lemma ob_check ls pl rest after K G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  aft8 g d0 rows give ls [] after false K -> place_ready (P ++ G) pl ->
  jobs8 d0 (map fst ls) false rest nm G K = true ->
  OB (State (FR ls [] ns) stack (CheckPath pl (Jobs rest [] after))) (P ++ G).
Proof.
  intros W R Aft Rd Ok. unfold obligation. cbn [decode doing here callers route checks].
  split; [exact Rd|]. exact (SJobs g d0 rows P c gs0 stack give ls rest [] after false K G nm ns W R Aft Ok).
Qed.

Lemma ob_install8 ls a v rest after K G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  aft8 g d0 rows give ls [] after false K ->
  match top_write d0 (map fst ls) (nl nm) G a (shape v) with
  | Some G2 => jobs8 d0 (map fst ls) false rest nm G2 K | None => false end = true ->
  OB (State (FR ls [] ns) stack (Install a v [] (Jobs rest [] after))) (P ++ G).
Proof.
  intros W R Aft Ok. unfold obligation.
  change (decode g (State (FR ls [] ns) stack (Install a v [] (Jobs rest [] after)))) with
    (Write I (protect (effective (FR ls [] ns)) []) a v (State (FR ls [] ns) stack (Jobs rest [] after))).
  rewrite protect_nil, (eff8t ls nm ns R).
  destruct (top_write d0 (map fst ls) (nl nm) G a (shape v)) as [G2|] eqn:Wr; [|discriminate].
  cbn [route checks]. exists P, G, G2. split; [reflexivity|]. split; [reflexivity|].
  split; [exact (top_write_sound P c d0 gs0 Inputs Disjoint (map fst ls) (nl nm) G a (shape v) G2 W (VN nm ns R) Wr)|].
  exact (SJobs g d0 rows P c gs0 stack give ls rest [] after false K G2 nm ns W R Aft Ok).
Qed.

Lemma ob_break8 r a v q G nm ns : wfl d0 (map fst r) -> nrel d0 I C nm ns ->
  match top_write d0 (map fst r) (nl nm) G a (shape v) with
  | Some G' => present8 rows q G' r nm | None => false end = true ->
  OB (State (FR r [] ns) stack (Breaking a v q)) (P ++ G).
Proof.
  intros W R Ok. unfold obligation.
  change (decode g (State (FR r [] ns) stack (Breaking a v q))) with
    (Write I (effective (FR r [] ns)) a v (State (FR r [] ns) stack (At q))).
  rewrite (eff8t r nm ns R).
  destruct (top_write d0 (map fst r) (nl nm) G a (shape v)) as [G'|] eqn:Wr; [|discriminate].
  cbn [route checks]. exists P, G, G'. split; [reflexivity|]. split; [reflexivity|].
  split; [exact (top_write_sound P c d0 gs0 Inputs Disjoint (map fst r) (nl nm) G a (shape v) G' W (VN nm ns R) Wr)|].
  apply (SAt g d0 rows P c gs0 stack give _ _ _ nm ns); [now apply present8_in|exact R].
Qed.

Lemma ready5_nil ls Ss d gsym G : ready5 d0 ls Ss d gsym G = true -> ready5 d0 ls [] d gsym G = true.
Proof.
  unfold ready5. rewrite !andb_true_iff. intros [[[A _] _] B]. repeat split; try assumption; try reflexivity.
  unfold pend_ok. apply forallb_forall. intros x _. reflexivity.
Qed.

(* A frame's own atom and nested argument atoms, under its names. *)
Lemma atom8 ls Ss G a t G' nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> VS d0 Ss ->
  (match Ss with [] => top_atom d0 (map fst ls) (nl nm) G a
   | _ => atom_in5 d0 (map fst ls) (Ss ++ [nl nm]) G a end) = Some (t,G') ->
  atom_type I (effective (FR ls Ss ns)) P G a t G'.
Proof.
  intros W R Vs A. destruct Ss as [|L Ss].
  - rewrite (eff8t ls nm ns R). exact (top_atom_sound P c d0 gs0 Inputs Disjoint (map fst ls) (nl nm) G a t G' W (VN nm ns R) A).
  - rewrite (eff8 ls (L :: Ss) nm ns R). apply (atom_same _ _ _ _ _ _ _ _ (same_sym _ _ (eff_same I C (map fst ls) (L :: Ss) (nl nm)))).
    apply (nested_atom5 P c d0 gs0 Inputs Disjoint (map fst ls) ((L :: Ss) ++ [nl nm]) G a t G' W
      (VS_names d0 (L :: Ss) (nl nm) Vs (VN nm ns R))). exact A.
Qed.

Lemma call8 ls Ss k K fn args G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> ctx8 g d0 rows P c gs0 give ls nm Ss k K ->
  VS d0 Ss -> eval5 g d0 (map fst ls) (Ss ++ [nl nm]) G (Call fn args) K = true ->
  OB (State (FR ls Ss ns) stack (CallGraph.Compute (Call fn args) k)) (P ++ G).
Proof.
  intros W R Ctx Vs Ev. unfold obligation. cbn [eval5] in Ev.
  destruct (nth_error (CallGraph.functions g) fn) as [[d entry]|] eqn:Fn; [|discriminate].
  destruct (returns d) as [tr| |] eqn:Ret; [|discriminate|discriminate].
  destruct (sym_reserve3 d0 (map fst ls) true [] (parameters d) (map plain args)) as [[L gsym]|] eqn:Plan;
    [|discriminate].
  apply andb_true_iff in Ev as [Ready Args].
  pose proof (VS_names d0 Ss (nl nm) Vs (VN nm ns R)) as VN'.
  destruct (nested_reserve5 P c d0 gs0 Inputs Disjoint (map fst ls) (Ss ++ [nl nm]) d args L gsym G W VN' Plan Ready)
    as [Rs [Lv Ent]].
  assert (R' : reserve I (effective (FR ls Ss ns)) true [] (parameters d) args = Some (realL I C L, realG3 I C gsym)).
  { rewrite (eff8 ls Ss nm ns R), (reserve_same _ _ _ _ _ _ _ (eff_same I C (map fst ls) Ss (nl nm))). exact Rs. }
  pose proof (reserve_disjoint _ _ _ _ _ _ _ _ Rs) as Dis.
  rewrite (call_reserve8 g d0 P c gs0 stack ls Ss ns k fn args d entry L gsym Fn R'). cbn [route checks].
  split.
  - rewrite (eff8 ls Ss nm ns R).
    apply (inputs_same (P ++ G) (cur I C (map fst ls) (Ss ++ [nl nm])) _ d _
      (same_sym _ _ (eff_same I C (map fst ls) Ss (nl nm)))).
    exact (nested_inputs5 P c d0 gs0 Inputs Disjoint (map fst ls) (Ss ++ [nl nm]) d gsym G W VN' Ent Ready Dis).
  - exact (SGather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym [] (parameters d) args [] G nm ns
      W R Ctx Vs (nth_error_In _ _ Fn) Ret eq_refl (Forall2_nil _) Lv Dis Ent Args).
Qed.

Lemma view_back8 ls nm d gsym G q m t o n fs c' :
  returns d = View m t o -> view_cont8 rows ls nm d gsym G q = true ->
  (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
  Core1Typing.selector (parameters d) m t o n fs ->
  return_scope (rscope I C (map fst ls)) (realG3 I C gsym) (parameters d) m o n fs = Some c' ->
  exists sn chn fp, c' = rscope I C (LChild m (sext sn fs) chn fp :: map fst ls) /\
    In (q, G, (LChild m (sext sn fs) chn fp, []) :: ls, nm) rows.
Proof.
  intros Ret Cont Ent Sel Scope. pose proof Sel as Sel'.
  destruct Sel as [In [pm [input [source [N [Mode [U Path]]]]]]].
  unfold view_cont8 in Cont. rewrite Ret in Cont.
  destruct (vfp gsym m (origin_indices (parameters d) o)) as [fp|] eqn:Fp; [|discriminate].
  pose proof (proj1 (forallb_forall _ _) Cont n In) as Here. cbv beta in Here. rewrite N in Here.
  destruct (nth_error gsym n) as [[[[mn sn] chn]|]|] eqn:Gn; try discriminate.
  pose proof (proj1 (forallb_forall _ _) Here fs (paths_of_complete _ _ _ Path)) as Row.
  cbv beta in Row. rewrite (proj2 (selectorb_spec _ _ _ _ _ _) Sel') in Row. cbn [negb orb] in Row.
  exists sn, chn, fp. split; [|exact (present8_in _ _ _ _ _ Row)].
  destruct (Ent _ (nth_error_In _ _ Gn)) as [V _]. cbn [fst] in V.
  pose proof (found_valid P c d0 gs0 Inputs mn sn V) as Found.
  unfold return_scope, Core1.return_scope in Scope.
  unfold realG3 in Scope. rewrite nth_error_map, Gn in Scope. fold (realG3 I C gsym) in Scope.
  rewrite origin_locks_real, Fp in Scope. cbn [option_map] in Scope.
  destruct (_ && _) eqn:Guard in Scope; [|discriminate]. injection Scope as <-.
  cbn [rscope kid_grant]. unfold Core2.extend. f_equal. f_equal.
  cbn [rg3 lend_grant target ancestors fst snd]. unfold kid_grant. now rewrite (rplace_sext I C sn fs Found).
Qed.

Lemma ob_compute8 ls Ss e k K G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  ctx8 g d0 rows P c gs0 give ls nm Ss k K -> VS d0 Ss ->
  eval8 g d0 (map fst ls) (nl nm) Ss G e K = true ->
  OB (State (FR ls Ss ns) stack (CallGraph.Compute e k)) (P ++ G).
Proof.
  intros W R Ctx Vs Ev. destruct e as [a|fn args].
  - assert (A : exists t G', (match Ss with [] => top_atom d0 (map fst ls) (nl nm) G a
        | _ => atom_in5 d0 (map fst ls) (Ss ++ [nl nm]) G a end) = Some (t,G') /\ K t G' = true).
    { destruct Ss as [|L Ss]; cbn [eval8] in Ev.
      - destruct (top_atom d0 (map fst ls) (nl nm) G a) as [[t G']|]; [eauto|discriminate].
      - cbn [eval5] in Ev. unfold atomK5 in Ev.
        destruct (atom_in5 d0 (map fst ls) ((L :: Ss) ++ [nl nm]) G a) as [[t G']|]; [eauto|discriminate]. }
    destruct A as [t [G' [A Kt]]]. unfold obligation.
    change (decode g (State (FR ls Ss ns) stack (CallGraph.Compute (Atom a) k))) with
      (ReadAtom I (effective (FR ls Ss ns)) a (fun v => State (FR ls Ss ns) stack (CallGraph.Deliver v k))).
    cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
    split; [exact (atom8 ls Ss G a t G' nm ns W R Vs A)|].
    intros v Sv _. apply (SDeliver g d0 rows P c gs0 stack give ls Ss v k K G' nm ns W R Ctx Vs). now rewrite Sv.
  - apply (call8 ls Ss k K fn args G nm ns W R Ctx Vs). destruct Ss; exact Ev.
Qed.

Lemma ob_computeI ls z k G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> idx8 d0 rows ls nm G k z = true ->
  OB (State (FR ls [] ns) stack (CallGraph.Compute (Atom (Lit (Int z))) k)) (P ++ G).
Proof.
  intros W R Ix. unfold obligation.
  change (decode g (State (FR ls [] ns) stack (CallGraph.Compute (Atom (Lit (Int z))) k))) with
    (ReadAtom I (effective (FR ls [] ns)) (Lit (Int z)) (fun v => State (FR ls [] ns) stack (CallGraph.Deliver v k))).
  cbn [route checks]. exists P, G, int_ty, G. split; [reflexivity|]. split; [reflexivity|].
  split; [exact (atom8 ls [] G (Lit (Int z)) int_ty G nm ns W R (Forall_nil _) eq_refl)|].
  intros v _ ->. exact (SDeliverI g d0 rows P c gs0 stack give ls z k G nm ns W R Ix).
Qed.

Lemma ob_deliverI ls z k G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> idx8 d0 rows ls nm G k z = true ->
  OB (State (FR ls [] ns) stack (CallGraph.Deliver (Int z) k)) (P ++ G).
Proof.
  intros W R Ix. unfold obligation.
  change (decode g (State (FR ls [] ns) stack (CallGraph.Deliver (Int z) k))) with
    (deliver_step (FR ls [] ns) stack (Int z) k).
  destruct k; cbn [idx8] in Ix; try discriminate; unfold idx_check in Ix; cbn [deliver_step];
    rewrite (eff8t ls nm ns R); change (layout_of (FR ls [] ns)) with I;
    apply andb_true_iff in Ix as [Z0 Ix]; apply Z.leb_le in Z0.
  - destruct (sauth d0 (map fst ls) Exclusive (Owner root)) as [[s ch]|] eqn:Au; [|discriminate].
    apply andb_true_iff in Ix as [Nc Ix].
    destruct (owner_sound P c d0 gs0 Inputs Disjoint (map fst ls) (nl nm) Exclusive root s ch W (VN nm ns R) Au Nc)
      as [via Auth]. cbn [borrow_intent] in Auth. rewrite Auth.
    replace (Z.ltb z 0) with false by (symmetry; apply Z.ltb_ge; lia).
    destruct (get G root) as [x|] eqn:Get; [|discriminate]. cbn [route checks].
    exists x. split; [rewrite (Core1Soundness.get_local_base I P G root eq_refl); exact Get|].
    exact (SSelect g d0 rows P c gs0 stack give ls true name root (Z.to_N z) next (shape x) G nm ns W R Ix).
  - destruct (sauth d0 (map fst ls) Shared (Owner root)) as [[s ch]|] eqn:Au; [|discriminate].
    apply andb_true_iff in Ix as [Nc Ix].
    destruct (owner_sound P c d0 gs0 Inputs Disjoint (map fst ls) (nl nm) Shared root s ch W (VN nm ns R) Au Nc)
      as [via Auth]. cbn [borrow_intent] in Auth. rewrite Auth.
    replace (Z.ltb z 0) with false by (symmetry; apply Z.ltb_ge; lia).
    destruct (get G root) as [x|] eqn:Get; [|discriminate]. cbn [route checks].
    exists x. split; [rewrite (Core1Soundness.get_local_base I P G root eq_refl); exact Get|].
    exact (SSelect g d0 rows P c gs0 stack give ls false name root (Z.to_N z) next (shape x) G nm ns W R Ix).
Qed.

Lemma ob_select ls (mutb : bool) n p zN q t G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  sel_check d0 rows ls nm G mutb n p q zN t = true ->
  OB (State (FR ls [] ns) stack (if mutb then SelectingMut n p zN q t else Selecting n p zN q t)) (P ++ G).
Proof.
  intros W R Sel. unfold obligation.
  assert (Dec : decode g (State (FR ls [] ns) stack (if mutb then SelectingMut n p zN q t else Selecting n p zN q t)) =
    select_with (if mutb then WatchMut else Watch) n p zN q t (State (FR ls [] ns) stack)).
  { destruct mutb; reflexivity. }
  rewrite Dec. unfold sel_check in Sel. unfold select_with.
  destruct (N.ltb zN (N.of_nat (length (elements t)))) eqn:Lt.
  - destruct (nth_error (elements t) (N.to_nat zN)) as [fs|]; [|discriminate]. cbn [route checks].
    apply (SJobs g d0 rows P c gs0 stack give ls [(if mutb then WatchMut else Watch) n p fs] [] (At q) false
      (fun nm' G' => present8 rows q G' ls nm') G nm ns W R (AAt8 g d0 rows give ls q)).
    destruct mutb; exact Sel.
  - cbn [route checks Panics.defined]. apply N.ltb_ge. exact Lt.
Qed.

Lemma ob_deliver8 ls Ss v k K G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  ctx8 g d0 rows P c gs0 give ls nm Ss k K -> VS d0 Ss ->
  K (shape v) G = true -> OB (State (FR ls Ss ns) stack (CallGraph.Deliver v k)) (P ++ G).
Proof.
  intros W R Ctx Vs Kv. unfold obligation.
  destruct Ctx as [k0|Ss0 k0 K0 d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent
    |d entry m tv o L gsym done t ps args slots q InF Ret Vo Done Slots Lv Dis Ent].
  - change (decode g (State (FR ls [] ns) stack (CallGraph.Deliver v k0))) with
      (deliver_step (FR ls [] ns) stack v k0).
    destruct k0; cbn [sink8] in Kv; try discriminate; cbn [deliver_step].
    + cbn [route checks]. apply (SAt g d0 rows P c gs0 stack give _ _ _ nm ns); [now apply present8_in|exact R].
    + destruct (top_write d0 (map fst ls) (nl nm) G a (shape v)) as [G'|] eqn:Wr; [|discriminate].
      rewrite (eff8t ls nm ns R). cbn [route checks].
      exists P, G, G'. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (top_write_sound P c d0 gs0 Inputs Disjoint (map fst ls) (nl nm) G a (shape v) G' W (VN nm ns R) Wr)|].
      apply (SAt g d0 rows P c gs0 stack give _ _ _ nm ns); [now apply present8_in|exact R].
    + apply andb_true_iff in Kv as [Kv No]. apply andb_true_iff in Kv as [Int Yes].
      destruct v as [z|u|l r]; try discriminate. cbn [route checks].
      destruct (Z.eqb z 0); (apply (SAt g d0 rows P c gs0 stack give _ _ _ nm ns); [now apply present8_in|exact R]).
    + cbn [route checks]. now apply (SUnwind g d0 rows P c gs0 stack give ls (Return v) [] G nm ns W R).
    + cbn [route checks]. now apply (SUnwind g d0 rows P c gs0 stack give ls (Break v) [] G nm ns W R).
  - change (decode g (State (FR ls (L :: Ss0) ns) stack (CallGraph.Deliver v
      (Argument d entry ps args slots (realG3 I C gsym) (CU ls Ss0) k0)))) with
      (deliver_step (FR ls (L :: Ss0) ns) stack v
        (Argument d entry ps args slots (realG3 I C gsym) (CU ls Ss0) k0)).
    cbn [deliver_step route checks].
    apply andb_true_iff in Kv as [U Args]. apply shape_eqb_spec in U.
    unfold VS in Vs. cbn [concat] in Vs. apply valid_app in Vs as [_ Vs0].
    apply (SGather g d0 rows P c gs0 stack give ls Ss0 k0 K0 d entry tr L gsym (done ++ [(ByTake,t)])
      ps args (slots ++ [occupied v]) G nm ns W R Ctx Vs0 InF Ret); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      subst t. apply Soundness.filled_matches.
  - change (decode g (State (FR ls [L] ns) stack (CallGraph.Deliver v
      (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q))))) with
      (deliver_step (FR ls [L] ns) stack v
        (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q))).
    cbn [deliver_step route checks].
    apply andb_true_iff in Kv as [U Args]. apply shape_eqb_spec in U.
    apply (SGatherV g d0 rows P c gs0 stack give ls d entry m tv o L gsym (done ++ [(ByTake,t)])
      ps args (slots ++ [occupied v]) q G nm ns W R InF Ret Vo); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      subst t. apply Soundness.filled_matches.
Qed.

Lemma pushed_inputs (ls : list lj) Ss d gsym G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> VS d0 Ss ->
  (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
  ready5 d0 (map fst ls) (Ss ++ [nl nm]) d gsym G = true -> disjoint_grants (realG3 I C gsym) ->
  inputs_ok (P ++ G) (protect (CU ls Ss) (realL I C (nl nm))) d (realG3 I C gsym).
Proof.
  intros W R Vs Ent Ready Dis.
  apply (inputs_same (P ++ G) (cur I C (map fst ls) (Ss ++ [nl nm])) _ d _
    (same_sym _ _ (eff_same I C (map fst ls) Ss (nl nm)))).
  exact (nested_inputs5 P c d0 gs0 Inputs Disjoint (map fst ls) (Ss ++ [nl nm]) d gsym G W
    (VS_names d0 Ss (nl nm) Vs (VN nm ns R)) Ent Ready Dis).
Qed.

Lemma ob_gather8 ls Ss k K d entry tr L gsym done ps args slots G nm ns :
  wfl d0 (map fst ls) -> nrel d0 I C nm ns -> ctx8 g d0 rows P c gs0 give ls nm Ss k K -> VS d0 Ss ->
  In (d,entry) (CallGraph.functions g) -> returns d = Owned tr -> done ++ ps = parameters d ->
  matches (map Core1Typing.param_fact done) slots ->
  Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
  (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
  args5 (fun G' e' K' => eval5 g d0 (map fst ls) (L :: Ss ++ [nl nm]) G' e' K') d0 (map fst ls)
    (L :: Ss ++ [nl nm]) ps args G (finK5 d0 (map fst ls) (Ss ++ [nl nm]) d gsym tr K) = true ->
  OB (State (FR ls (L :: Ss) ns) stack (Gather d entry ps args slots (realG3 I C gsym) (CU ls Ss) k)) (P ++ G).
Proof.
  intros W R Ctx Vs InF Ret Done Slots Lv Dis Ent Args. unfold obligation.
  change (decode g (State (FR ls (L :: Ss) ns) stack
    (Gather d entry ps args slots (realG3 I C gsym) (CU ls Ss) k))) with
    (gather_step (FR ls (L :: Ss) ns) stack d entry ps args slots (realG3 I C gsym) (CU ls Ss) k).
  assert (VL : VS d0 (L :: Ss)).
  { unfold VS in *. cbn [concat]. apply valid_app. split; assumption. }
  destruct ps as [|[[] t] ps], args as [|a args]; try (cbn [args5] in Args; discriminate).
  - cbn [args5] in Args. unfold finK5 in Args. apply andb_true_iff in Args as [Ready Kt].
    rewrite app_nil_r in Done.
    pose proof (pushed_inputs ls Ss d gsym G nm ns W R Vs Ent Ready Dis) as Inp.
    assert (Back : sub (result_at (P ++ G)
        (Saved (rescope (FR ls (L :: Ss) ns) (CU ls Ss)) d (realG3 I C gsym) k) stack) J).
    { intros k' F' Res. destruct Res as [t' v Res Sv|m t' o n fs q c' Res|t3 o3 n3 ns3 u3 v3 x3 q3 c3 Res]; cbn [signature] in Res; [|congruence|congruence].
      rewrite Ret in Res. injection Res as <-.
      apply (SDeliver g d0 rows P c gs0 stack give ls Ss v k K G nm ns W R Ctx Vs). now rewrite Sv. }
    pose proof (ctx8_settled _ _ _ _ _ _ _ _ _ _ _ _ tr G Ctx Kt) as Kind.
    destruct k; try contradiction; cbn [gather_step]; rewrite Ret, (guarded8 ls (L :: Ss) nm ns (CU ls Ss) R);
      cbn [route checks];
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
    apply (SGather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym (done ++ [(ByBorrow,t)])
      ps args (slots ++ [empty_cells t]) G nm ns W R Ctx Vs InF Ret); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      apply Soundness.blank_matches.
  - destruct a as [acc|q|v|e]; cbn [args5] in Args; try discriminate.
    cbn [gather_step route checks].
    apply (SGather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym (done ++ [(ByMut,t)])
      ps args (slots ++ [empty_cells t]) G nm ns W R Ctx Vs InF Ret); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      apply Soundness.blank_matches.
  - destruct a as [acc|q|v|e]; cbn [args5] in Args; try discriminate;
      cbn [gather_step owned_argument route checks].
    + exact (SCompute g d0 rows P c gs0 stack give ls (L :: Ss) (Atom (Move q)) _ _ G nm ns W R
        (CArg8 g d0 rows P c gs0 give ls nm Ss k K d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent)
        VL Args).
    + exact (SCompute g d0 rows P c gs0 stack give ls (L :: Ss) (Atom (Lit v)) _ _ G nm ns W R
        (CArg8 g d0 rows P c gs0 give ls nm Ss k K d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent)
        VL Args).
    + exact (SCompute g d0 rows P c gs0 stack give ls (L :: Ss) e _ _ G nm ns W R
        (CArg8 g d0 rows P c gs0 give ls nm Ss k K d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent)
        VL Args).
Qed.

Lemma ob_gatherV8 ls d entry m tv o L gsym done ps args slots q G nm ns :
  wfl d0 (map fst ls) -> nrel d0 I C nm ns -> In (d,entry) (CallGraph.functions g) -> returns d = View m tv o ->
  valid_originb (parameters d) (returns d) = true ->
  done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
  Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
  (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
  args5 (fun G' e' K' => eval5 g d0 (map fst ls) [L; nl nm] G' e' K') d0 (map fst ls) [L; nl nm] ps args G
    (finV8 d0 rows ls nm d gsym q) = true ->
  OB (State (FR ls [L] ns) stack (Gather d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q))) (P ++ G).
Proof.
  intros W R InF Ret Vo Done Slots Lv Dis Ent Args. unfold obligation.
  change (decode g (State (FR ls [L] ns) stack
    (Gather d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q)))) with
    (gather_step (FR ls [L] ns) stack d entry ps args slots (realG3 I C gsym) (CU ls []) (BindView q)).
  assert (VL : VS d0 [L]).
  { unfold VS. cbn [concat]. now rewrite app_nil_r. }
  destruct ps as [|[[] t] ps], args as [|a args]; try (cbn [args5] in Args; discriminate).
  - cbn [args5] in Args. unfold finV8 in Args. apply andb_true_iff in Args as [Ready Cont].
    rewrite app_nil_r in Done.
    pose proof (pushed_inputs ls [] d gsym G nm ns W R (Forall_nil _) Ent Ready Dis) as Inp.
    pose proof (nested_inputs5 P c d0 gs0 Inputs Disjoint (map fst ls) [] d gsym G W (Forall_nil _) Ent
      (ready5_nil _ _ _ _ _ Ready) Dis) as InpC.
    assert (Back : sub (result_at (P ++ G)
        (Saved (rescope (FR ls [L] ns) (CU ls [])) d (realG3 I C gsym) (BindView q)) stack) J).
    { intros k' F' Res. destruct Res as [t' v Res Sv|m' t' o' n fs q' c' Res Dst Sel Scope|t3 o3 n3 ns3 u3 v3 x3 q3 c3 Res];
        cbn [signature] in Res; rewrite Ret in Res; [discriminate| |discriminate].
      injection Res as <- <- <-. cbn in Dst. injection Dst as <-. cbn in Scope.
      destruct (view_back8 ls nm d gsym G q m tv o n fs c' Ret Cont Ent Sel Scope)
        as [sn [chn [fp [-> Row]]]].
      exact (SAt g d0 rows P c gs0 stack give q G ((LChild m (sext sn fs) chn fp, []) :: ls) nm ns Row R). }
    cbn [gather_step]. rewrite Ret, (guarded8 ls [L] nm ns (CU ls []) R). cbn [route checks].
    split; [exact Inp|].
    split; [rewrite Ret; apply valid_originb_spec; rewrite <- Ret; exact Vo|].
    split; [rewrite <- Done; exact Slots|].
    eexists entry, (Saved _ d _ _), stack.
    split; [exact InF|]. split; [exact Dis|]. split; [exact Inp|].
    split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
    split; [unfold compatible; cbn [signature]; rewrite Ret; split; [now exists q|exact InpC]|].
    exact Back.
  - destruct a as [acc|q'|v|e]; cbn [args5] in Args; try discriminate.
    cbn [gather_step route checks].
    apply (SGatherV g d0 rows P c gs0 stack give ls d entry m tv o L gsym (done ++ [(ByBorrow,t)])
      ps args (slots ++ [empty_cells t]) q G nm ns W R InF Ret Vo); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      apply Soundness.blank_matches.
  - destruct a as [acc|q'|v|e]; cbn [args5] in Args; try discriminate.
    cbn [gather_step route checks].
    apply (SGatherV g d0 rows P c gs0 stack give ls d entry m tv o L gsym (done ++ [(ByMut,t)])
      ps args (slots ++ [empty_cells t]) q G nm ns W R InF Ret Vo); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      apply Soundness.blank_matches.
  - destruct a as [acc|q'|v|e]; cbn [args5] in Args; try discriminate;
      cbn [gather_step owned_argument route checks].
    + exact (SCompute g d0 rows P c gs0 stack give ls [L] (Atom (Move q')) _ _ G nm ns W R
        (CArgV8 g d0 rows P c gs0 give ls nm d entry m tv o L gsym done t ps args slots q InF Ret Vo Done Slots Lv Dis Ent)
        VL Args).
    + exact (SCompute g d0 rows P c gs0 stack give ls [L] (Atom (Lit v)) _ _ G nm ns W R
        (CArgV8 g d0 rows P c gs0 give ls nm d entry m tv o L gsym done t ps args slots q InF Ret Vo Done Slots Lv Dis Ent)
        VL Args).
    + exact (SCompute g d0 rows P c gs0 stack give ls [L] e _ _ G nm ns W R
        (CArgV8 g d0 rows P c gs0 give ls nm d entry m tv o L gsym done t ps args slots q InF Ret Vo Done Slots Lv Dis Ent)
        VL Args).
Qed.

Lemma ob_computeV8 ls fn args q G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  view_call8 g d0 rows ls nm G fn args q = true ->
  OB (State (FR ls [] ns) stack (CallGraph.Compute (Call fn args) (BindView q))) (P ++ G).
Proof.
  intros W R V. unfold obligation. unfold view_call8 in V.
  destruct (nth_error (CallGraph.functions g) fn) as [[d entry]|] eqn:Fn; [|discriminate].
  destruct (returns d) as [tr|m tv o|] eqn:Ret; [discriminate| |discriminate].
  apply andb_true_iff in V as [Vo V].
  destruct (sym_reserve3 d0 (map fst ls) true [] (parameters d) (map plain args)) as [[L gsym]|] eqn:Plan;
    [|discriminate].
  apply andb_true_iff in V as [Ready Args]. rewrite <- Ret in Vo.
  pose proof (VS_names d0 [] (nl nm) (Forall_nil _) (VN nm ns R)) as VN'.
  destruct (nested_reserve5 P c d0 gs0 Inputs Disjoint (map fst ls) [nl nm] d args L gsym G W VN' Plan Ready)
    as [Rs [Lv Ent]].
  assert (R' : reserve I (effective (FR ls [] ns)) true [] (parameters d) args = Some (realL I C L, realG3 I C gsym)).
  { rewrite (eff8t ls nm ns R). exact Rs. }
  pose proof (reserve_disjoint _ _ _ _ _ _ _ _ Rs) as Dis.
  rewrite (call_reserve8 g d0 P c gs0 stack ls [] ns (BindView q) fn args d entry L gsym Fn R'). cbn [route checks].
  split.
  - rewrite (eff8t ls nm ns R).
    exact (nested_inputs5 P c d0 gs0 Inputs Disjoint (map fst ls) [nl nm] d gsym G W VN' Ent Ready Dis).
  - exact (SGatherV g d0 rows P c gs0 stack give ls d entry m tv o L gsym [] (parameters d) args [] q G nm ns
      W R (nth_error_In _ _ Fn) Ret Vo eq_refl (Forall2_nil _) Lv Dis Ent Args).
Qed.

Abbreviation SAt' := (SAt g d0 rows P c gs0 stack give).

(* Only this row's own check is used, so later slices can reuse it for
   tables that also contain rows of other kinds. *)
Lemma ob_at8 pc G ls nm ns : node8_ok g d0 rows give (pc,G,ls,nm) = true -> nrel d0 I C nm ns ->
  OB (State (FR ls [] ns) stack (CallGraph.At pc)) (P ++ G).
Proof.
  intros Node R. unfold obligation. cbn [node8_ok] in Node.
  apply andb_true_iff in Node as [Wb Node]. pose proof (wflb_spec _ _ Wb) as W.
  destruct (code g pc) as [op|] eqn:Code; [|discriminate].
  assert (Dec : decode g (State (FR ls [] ns) stack (CallGraph.At pc)) = dispatch_node g (FR ls [] ns) stack op).
  { unfold decode. cbn [here callers doing]. now rewrite Code. }
  rewrite Dec. destruct op as [body recv fn caps args dst|args dst|caps b us q|n dst|n dst|e dst|b q|m a q|q|slot q
    |body q|a q|q| |n fs]; try discriminate.
  - (* ReadMut *) cbn [dispatch_node node_step]. rewrite (private8 ls [] nm ns n R).
    destruct (Live.extract n (sws nm)) as [[w others]|]; [|discriminate].
    apply andb_true_iff in Node as [Public Node]. rewrite Public.
    destruct (top_atom d0 (map fst ls) (nlocks (sact nm) others) G
      (CopyInt (Owner (subplace (Live.root w) (Live.fields w))))) as [[t G']|] eqn:A; [|discriminate].
    cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
    split; [exact (top_atom_sound P c d0 gs0 Inputs Disjoint (map fst ls) _ G _ t G' W (nrel_others _ _ _ _ _ _ R) A)|].
    intros v Sv _. apply (SDeliver g d0 rows P c gs0 stack give ls [] v dst _ G' nm ns W R
      (CTop8 g d0 rows P c gs0 give ls nm dst) (Forall_nil _)). now rewrite Sv.
  - (* ReadNamed *) cbn [dispatch_node node_step].
    destruct (snamed nm n) as [e|] eqn:Sn; [|discriminate]. rewrite (named8 ls [] nm ns n e R Sn). apply andb_true_iff in Node as [Public Ev].
    rewrite Public. cbn [route checks].
    exact (SCompute g d0 rows P c gs0 stack give ls [] (Atom e) dst _ G nm ns W R
      (CTop8 g d0 rows P c gs0 give ls nm dst) (Forall_nil _) Ev).
  - (* Eval *) destruct dst; try (apply andb_true_iff in Node as [Public Ev]; cbn [dispatch_node node_step];
      rewrite Public; cbn [route checks];
      exact (SCompute g d0 rows P c gs0 stack give ls [] e _ _ G nm ns W R
        (CTop8 g d0 rows P c gs0 give ls nm _) (Forall_nil _) Ev)).
    + destruct e as [[[z|u|l r]|a|q0|q0]|fn args]; try discriminate.
      cbn [dispatch_node node_step public_sink route checks].
      exact (SComputeI g d0 rows P c gs0 stack give ls z (IndexMut name root next) G nm ns W R Node).
    + destruct e as [[[z|u|l r]|a|q0|q0]|fn args]; try discriminate.
      cbn [dispatch_node node_step public_sink route checks].
      exact (SComputeI g d0 rows P c gs0 stack give ls z (IndexInto name root next) G nm ns W R Node).
    + destruct e as [a|fn args]; [discriminate|].
      cbn [dispatch_node node_step public_sink route checks].
      exact (SComputeV g d0 rows P c gs0 stack give ls fn args next G nm ns W R Node).
  - cbn [dispatch_node node_step route checks].
    exact (SAt' q G ((LOpen b, []) :: ls) nm ns (present8_in _ _ _ _ _ Node) R).
  - destruct (sauth d0 (map fst ls) m a) as [[s ch]|] eqn:Au; [|discriminate].
    rewrite !andb_true_iff in Node. destruct Node as [[Nc Rs] Pr].
    destruct (sauth_sound P c d0 gs0 Inputs Disjoint (map fst ls) m a s ch W Au) as [Real [V _]].
    pose proof (authorize_protect _ _ _ _ _ _ _ Real (nclear_sound P c d0 gs0 Inputs Disjoint m s (nl nm) V (VN nm ns R) Nc))
      as Real'.
    change (authorize (layout_of (FR ls [] ns)) (protect (rscope I C (map fst ls)) (realL I C (nl nm)))
      (borrow_intent m) a = Some (rplace I C s, rvia_chain C ch)) in Real'.
    cbn [dispatch_node node_step]. rewrite (eff8t ls nm ns R), Real'. cbn [route checks].
    split; [exact (src_ready_sound P c d0 gs0 Inputs G m s V Rs)|].
    exact (SAt' q G ((LChild m s ch [(m,s)], []) :: ls) nm ns (present8_in _ _ _ _ _ Pr) R).
  - destruct ls as [|[[b|m s ch fp|] [|j js]] r]; try discriminate.
    cbn [dispatch_node node_step]. rewrite end_child8. cbn [route checks].
    exact (SAt' q G ((LHidden, []) :: r) nm ns (present8_in _ _ _ _ _ Node) R).
  - destruct ls as [|[l js] r]; [discriminate|].
    cbn [dispatch_node]. rewrite declare8. cbn [route checks].
    exact (SAt' q G ((l, declare slot js) :: r) nm ns (present8_in _ _ _ _ _ Node) R).
  - apply andb_true_iff in Node as [Ord Node]. destruct ls as [|[l js] r]; [discriminate|].
    cbn [dispatch_node]. rewrite defer8 by exact Ord. cbn [route checks].
    exact (SAt' q G ((l, body ++ js) :: r) nm ns (present8_in _ _ _ _ _ Node) R).
  - apply andb_true_iff in Node as [Ord Node].
    cbn [dispatch_node node_step]. rewrite Ord. cbn [route checks].
    exact (SJobs g d0 rows P c gs0 stack give ls [a] [] (At q) false _ G nm ns W R (AAt8 _ _ _ _ _ q) Node).
  - cbn [dispatch_node node_step route checks].
    exact (SUnwind g d0 rows P c gs0 stack give ls (Fall q) [] G nm ns W R (fun _ => eq_refl) Node).
  - cbn [dispatch_node node_step route checks].
    exact (SUnwind g d0 rows P c gs0 stack give ls Again [] G nm ns W R (fun _ => eq_refl) Node).
  - apply andb_true_iff in Node as [Ok Un].
    cbn [dispatch_node]. destruct (LockH ls ns n fs Ok) as [L Step]. rewrite Step.
    cbn [route checks]. apply (SUnwind g d0 rows P c gs0 stack give ls (ViewResult n fs) L G nm ns W R);
      [intro E; discriminate E|exact Un].
Qed.

Theorem frame8_stable : stable g disj post exit J.
Proof.
  intros k F Inv. destruct Inv.
  - apply (ob_at8 pc G ls nm ns); [exact (proj1 (forallb_forall _ _) Nodes _ H)|exact H0].
  - now apply (ob_compute8 ls Ss e k K G nm ns).
  - now apply (ob_computeI ls z k G nm ns).
  - now apply (ob_computeV8 ls fn args q G nm ns).
  - now apply (ob_deliver8 ls Ss v k K G nm ns).
  - now apply (ob_deliverI ls z k G nm ns).
  - now apply (ob_select ls mutb n p zN q t G nm ns).
  - now apply (ob_unwind8 ls why locks G nm ns).
  - now apply (ob_jobs8 ls js locks after free K G nm ns).
  - now apply (ob_check ls pl rest after K G nm ns).
  - now apply (ob_install8 ls a v rest after K G nm ns).
  - now apply (ob_break8 r a v q G nm ns).
  - now apply (ob_gather8 ls Ss k K d entry tr L gsym done ps args slots G nm ns).
  - now apply (ob_gatherV8 ls d entry m tv o L gsym done ps args slots q G nm ns).
Qed.
End Stable8.

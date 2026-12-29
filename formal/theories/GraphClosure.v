From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphCall GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs
  GraphNames GraphIndex GraphPrivate.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Origins Soundness Exit Panics
  Destruction Captures.
Import ListNotations Core1 Core2.
Import Effects Modular.

(* A larger invariant keeps every obligation proved for a smaller one;
   this is Modular.grow, restated with the inclusion spelled out. *)
Lemma obligation_mono g D post exit (A B : pred) op F :
  (forall k G, A k G -> B k G) -> obligation g D post exit A op F -> obligation g D post exit B op F.
Proof. intros Sub. apply Modular.grow. exact Sub. Qed.

(* While a closure runs, its captures extend the scope but open no region. *)
Definition framec d0 P c gs0 (ls : list lj) (cs : list level) ns :=
  CallGraph.Frame (I5 d0 P) (rscope (I5 d0 P) (C5 c gs0) (cs ++ map fst ls))
    (attach (rregions (I5 d0 P) (C5 c gs0) (map fst ls)) (map snd ls)) ns.

Definition clo_parts (caps : loans) (b : option Captures.body) :=
  match b with
  | Some a => (boundb (length caps) a, accesses a, invoke a)
  | None => (true, [], [])
  end.

(* Each capture is a fresh child grant of the place it names. *)
Fixpoint caps9 d0 (cs ls : list level) N (G : facts) (xs : loans) (K : list level -> bool) : bool :=
  match xs with
  | [] => K cs
  | (m,p) :: rest =>
      match sauth d0 (cs ++ ls) m (Owner p) with
      | Some (s,ch) => nclear m s N && src_ready d0 G s &&
          caps9 d0 (LChild m s ch [(m,s)] :: cs) ls N G rest K
      | None => false
      end
  end.

(* The body's accesses are validated before it runs. *)
Fixpoint val9 d0 (lv : list level) N (G : facts) (ts : list (access * bool)) (K : facts -> bool) : bool :=
  match ts with
  | [] => K G
  | (a,mut) :: rest =>
      (if mut then match sauth d0 lv Exclusive a with
                   | Some (s,_) => nclear Exclusive s N | None => false end
       else true) &&
      match top_atom d0 lv N G (CopyInt a) with
      | Some (_,G') => val9 d0 lv N G' rest K
      | None => false
      end
  end.

(* Generated closure jobs only read and assign. *)
Fixpoint cj9 d0 (lv : list level) N (G : facts) (js : list job) (K : facts -> bool) : bool :=
  match js with
  | [] => K G
  | Inspect e :: rest =>
      match top_atom d0 lv N G e with Some (_,G') => cj9 d0 lv N G' rest K | None => false end
  | Assign a e :: rest =>
      match top_atom d0 lv N G e with
      | Some (t,G1) => match top_write d0 lv N G1 a t with
                       | Some G2 => cj9 d0 lv N G2 rest K | None => false end
      | None => false
      end
  | _ => false
  end.

Definition clo_ok d0 (rows : list row8) (ls : list lj) nm G caps b us q :=
  let '(ok,tests,body) := clo_parts caps b in
  ok && match uses_of body us with
        | Some js => caps9 d0 [] (map fst ls) (nl nm) G (rev caps) (fun cs =>
            val9 d0 (cs ++ map fst ls) (nl nm) G tests (fun G1 =>
              cj9 d0 (cs ++ map fst ls) (nl nm) G1 js (fun G2 => present8 rows q G2 ls nm)))
        | None => false
        end.

Definition node9_ok g d0 (rows : list row8) give (r : row8) :=
  node8_ok g d0 rows give r ||
  let '(pc,G,ls,nm) := r in
  wflb d0 (map fst ls) &&
  match code g pc with
  | Some (WithClosure caps b us q) => clo_ok d0 rows ls nm G caps b us q
  | _ => false
  end.

Section Frame9.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row8).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool).
Abbreviation I := (I5 d0 P).
Abbreviation C := (C5 c gs0).
Abbreviation FC ls cs ns := (framec d0 P c gs0 ls cs ns).
Abbreviation OUT ls := (rscope (I5 d0 P) (C5 c gs0) (map fst ls)).
Abbreviation N nm := (nl nm).
Abbreviation LV cs ls := (cs ++ map fst ls).
Abbreviation KJ ls nm q := (fun G2 => present8 rows q G2 ls nm).

Inductive inv9 : pred :=
| E8 k F : inv8 g d0 rows P c gs0 stack give k F -> inv9 k F
| ECap ls cs rest tests js q G nm ns : wfl d0 (LV cs ls) -> wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
    caps9 d0 cs (map fst ls) (N nm) G rest (fun cs' =>
      val9 d0 (LV cs' ls) (N nm) G tests (fun G1 => cj9 d0 (LV cs' ls) (N nm) G1 js (KJ ls nm q))) = true ->
    inv9 (State (FC ls cs ns) stack (Capture rest (Validate tests (Jobs js [] (Restore (OUT ls) q))))) (P ++ G)
| EVal ls cs tests js q G nm ns : wfl d0 (LV cs ls) -> wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
    val9 d0 (LV cs ls) (N nm) G tests (fun G1 => cj9 d0 (LV cs ls) (N nm) G1 js (KJ ls nm q)) = true ->
    inv9 (State (FC ls cs ns) stack (Validate tests (Jobs js [] (Restore (OUT ls) q)))) (P ++ G)
| EJobs ls cs js q G nm ns : wfl d0 (LV cs ls) -> wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
    cj9 d0 (LV cs ls) (N nm) G js (KJ ls nm q) = true ->
    inv9 (State (FC ls cs ns) stack (Jobs js [] (Restore (OUT ls) q))) (P ++ G)
| EInst ls cs a v js q G nm ns : wfl d0 (LV cs ls) -> wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
    match top_write d0 (LV cs ls) (N nm) G a (shape v) with
    | Some G2 => cj9 d0 (LV cs ls) (N nm) G2 js (KJ ls nm q) | None => false end = true ->
    inv9 (State (FC ls cs ns) stack (Install a v [] (Jobs js [] (Restore (OUT ls) q)))) (P ++ G)
| ERest ls cs q G nm ns : nrel d0 I C nm ns -> present8 rows q G ls nm = true ->
    inv9 (State (FC ls cs ns) stack (Restore (OUT ls) q)) (P ++ G).
End Frame9.

Lemma closure_parts f stack caps b us q : closure_step f stack caps b us q =
  let '(ok,tests,body) := clo_parts caps b in
  match ok, uses_of body us with
  | true, Some js => Next (State f stack (Capture (rev caps)
      (Validate tests (Jobs js [] (Restore (current f) q)))))
  | _, _ => Bad
  end.
Proof. destruct b; reflexivity. Qed.

Section Stable9.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row8).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool) (post : spec) (exit : pred).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Hypothesis Nodes : forallb (node9_ok g d0 rows give) rows = true.
Hypothesis RetH : forall v G X ns, give (shape v) G = true ->
  checks post (route g disj exit X (return_step (frame8 d0 P c gs0 [] [] ns) stack (Return v)) (P ++ G))
    (return_step (frame8 d0 P c gs0 [] [] ns) stack (Return v)) (P ++ G).
Hypothesis ViewH : forall n fs (G : facts) X ns, view_ok d0 n fs = true ->
  checks post (route g disj exit X (return_step (frame8 d0 P c gs0 [] [] ns) stack (ViewResult n fs)) (P ++ G))
    (return_step (frame8 d0 P c gs0 [] [] ns) stack (ViewResult n fs)) (P ++ G).
Hypothesis LockH : forall ls ns n fs, view_ok d0 n fs = true -> exists L,
  node_step (frame8 d0 P c gs0 ls [] ns) stack (CallGraph.ReturnView n fs) =
    Next (State (frame8 d0 P c gs0 ls [] ns) stack (CallGraph.Unwind (ViewResult n fs) L)).

Abbreviation J := (inv9 g d0 rows P c gs0 stack give).
Abbreviation J8 := (inv8 g d0 rows P c gs0 stack give).
Abbreviation I := (I5 d0 P).
Abbreviation C := (C5 c gs0).
Abbreviation FC ls cs ns := (framec d0 P c gs0 ls cs ns).
Abbreviation OUT ls := (rscope (I5 d0 P) (C5 c gs0) (map fst ls)).
Abbreviation OB k F := (obligation g disj post exit J (decode g k) F).

Lemma VN9 nm ns : nrel d0 I C nm ns -> Forall (fun y => valid d0 y = true) (nl nm).
Proof. apply nrel_valid. Qed.
Lemma effc ls cs nm ns : nrel d0 I C nm ns ->
  effective (FC ls cs ns) = protect (rscope I C (cs ++ map fst ls)) (realL I C (nl nm)).
Proof. intro R. exact (effective_rel d0 I C _ _ nm ns R). Qed.

Lemma ob_rest ls cs q G nm ns : nrel d0 I C nm ns -> present8 rows q G ls nm = true ->
  OB (State (FC ls cs ns) stack (Restore (OUT ls) q)) (P ++ G).
Proof.
  intros R Row. unfold obligation. cbn [decode doing here callers route checks].
  apply E8. exact (SAt g d0 rows P c gs0 stack give q G ls nm ns (present8_in _ _ _ _ _ Row) R).
Qed.

Lemma ob_jobsc ls cs js q G nm ns : wfl d0 (cs ++ map fst ls) -> wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  cj9 d0 (cs ++ map fst ls) (nl nm) G js (fun G2 => present8 rows q G2 ls nm) = true ->
  OB (State (FC ls cs ns) stack (Jobs js [] (Restore (OUT ls) q))) (P ++ G).
Proof.
  intros W W0 R Ok. unfold obligation. destruct js as [|a rest].
  - rewrite dec_jobs_nil. cbn [route checks]. cbn [cj9] in Ok. now apply (ERest g d0 rows P c gs0 stack give ls cs q G nm ns).
  - rewrite dec_job. cbv zeta. rewrite protect_nil, (effc ls cs nm ns R).
    destruct a; cbn [cj9] in Ok; try discriminate.
    + destruct (top_atom d0 (cs ++ map fst ls) (nl nm) G e) as [[t G']|] eqn:A; [|discriminate].
      cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (top_atom_sound P c d0 gs0 Inputs Disjoint _ (nl nm) G e t G' W (VN9 nm ns R) A)|].
      intros v _ _. now apply (EJobs g d0 rows P c gs0 stack give ls cs rest q G' nm ns).
    + destruct (top_atom d0 (cs ++ map fst ls) (nl nm) G e) as [[t G1]|] eqn:A; [|discriminate].
      cbn [route checks]. exists P, G, t, G1. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (top_atom_sound P c d0 gs0 Inputs Disjoint _ (nl nm) G e t G1 W (VN9 nm ns R) A)|].
      intros v Sv _. apply (EInst g d0 rows P c gs0 stack give ls cs a v rest q G1 nm ns); try assumption. now rewrite Sv.
Qed.

Lemma ob_inst ls cs a v js q G nm ns : wfl d0 (cs ++ map fst ls) -> wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  match top_write d0 (cs ++ map fst ls) (nl nm) G a (shape v) with
  | Some G2 => cj9 d0 (cs ++ map fst ls) (nl nm) G2 js (fun G2 => present8 rows q G2 ls nm) | None => false end = true ->
  OB (State (FC ls cs ns) stack (Install a v [] (Jobs js [] (Restore (OUT ls) q)))) (P ++ G).
Proof.
  intros W W0 R Ok. unfold obligation. cbn [decode doing here callers].
  rewrite protect_nil, (effc ls cs nm ns R).
  destruct (top_write d0 (cs ++ map fst ls) (nl nm) G a (shape v)) as [G2|] eqn:Wr; [|discriminate].
  cbn [route checks]. exists P, G, G2. split; [reflexivity|]. split; [reflexivity|].
  split; [exact (top_write_sound P c d0 gs0 Inputs Disjoint _ (nl nm) G a (shape v) G2 W (VN9 nm ns R) Wr)|].
  now apply (EJobs g d0 rows P c gs0 stack give ls cs js q G2 nm ns).
Qed.

Lemma ob_val ls cs tests js q G nm ns : wfl d0 (cs ++ map fst ls) -> wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  val9 d0 (cs ++ map fst ls) (nl nm) G tests
    (fun G1 => cj9 d0 (cs ++ map fst ls) (nl nm) G1 js (fun G2 => present8 rows q G2 ls nm)) = true ->
  OB (State (FC ls cs ns) stack (Validate tests (Jobs js [] (Restore (OUT ls) q)))) (P ++ G).
Proof.
  revert G. induction tests as [|[a mut] rest IH]; intros G W W0 R Ok; unfold obligation.
  - cbn [decode doing here callers route checks]. cbn [val9] in Ok. now apply (EJobs g d0 rows P c gs0 stack give ls cs js q G nm ns).
  - cbn [val9] in Ok. apply andb_true_iff in Ok as [Mut Ok].
    destruct (top_atom d0 (cs ++ map fst ls) (nl nm) G (CopyInt a)) as [[t G']|] eqn:A; [|discriminate].
    pose proof (top_atom_sound P c d0 gs0 Inputs Disjoint _ (nl nm) G _ t G' W (VN9 nm ns R) A) as Ty.
    rewrite <- (effc ls cs nm ns R) in Ty.
    assert (Auth : exists p via, authorize I (effective (FC ls cs ns)) (if mut then Change else Read) a = Some (p,via)).
    { destruct mut.
      - destruct (sauth d0 (cs ++ map fst ls) Exclusive a) as [[s ch]|] eqn:Au; [|discriminate].
        destruct (sauth_sound P c d0 gs0 Inputs Disjoint _ Exclusive a s ch W Au) as [Real [V _]].
        rewrite (effc ls cs nm ns R). do 2 eexists.
        exact (authorize_protect _ _ _ _ _ _ _ Real (nclear_sound P c d0 gs0 Inputs Disjoint Exclusive s (nl nm) V (VN9 nm ns R) Mut)).
      - destruct Ty as [Allowed _]. unfold atom_allowed, copy_allowed in Allowed.
        destruct (authorize _ _ Read a) as [[p via]|] eqn:Au; [|discriminate]. exists p, via. reflexivity. }
    destruct Auth as [p [via Auth]].
    change (decode g (State (FC ls cs ns) stack (Validate ((a,mut) :: rest) (Jobs js [] (Restore (OUT ls) q))))) with
      (match authorize I (effective (FC ls cs ns)) (if mut then Change else Read) a with
       | None => Bad
       | Some _ => ReadAtom I (effective (FC ls cs ns)) (CopyInt a)
           (fun _ => State (FC ls cs ns) stack (Validate rest (Jobs js [] (Restore (OUT ls) q))))
       end).
    rewrite Auth. cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
    split; [exact Ty|]. intros v _ _. now apply (EVal g d0 rows P c gs0 stack give ls cs rest js q G' nm ns).
Qed.

Lemma ob_cap ls cs rest tests js q G nm ns : wfl d0 (cs ++ map fst ls) -> wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  caps9 d0 cs (map fst ls) (nl nm) G rest (fun cs' =>
    val9 d0 (cs' ++ map fst ls) (nl nm) G tests
      (fun G1 => cj9 d0 (cs' ++ map fst ls) (nl nm) G1 js (fun G2 => present8 rows q G2 ls nm))) = true ->
  OB (State (FC ls cs ns) stack (Capture rest (Validate tests (Jobs js [] (Restore (OUT ls) q))))) (P ++ G).
Proof.
  intros W W0 R Ok. unfold obligation. destruct rest as [|[m p] rest].
  - cbn [decode doing here callers route checks]. cbn [caps9] in Ok.
    exact (EVal g d0 rows P c gs0 stack give ls cs tests js q G nm ns W W0 R Ok).
  - cbn [caps9] in Ok.
    destruct (sauth d0 (cs ++ map fst ls) m (Owner p)) as [[s ch]|] eqn:Au; [|discriminate].
    rewrite !andb_true_iff in Ok. destruct Ok as [[Nc Rs] Ok].
    pose proof (sauth_owner _ _ _ _ _ _ Au) as ->.
    destruct (sauth_sound P c d0 gs0 Inputs Disjoint _ m _ _ ch W Au) as [Real [V Same]].
    pose proof (authorize_protect _ _ _ _ _ _ _ Real
      (nclear_sound P c d0 gs0 Inputs Disjoint m (Loc p) (nl nm) V (VN9 nm ns R) Nc)) as Real'.
    change (decode g (State (FC ls cs ns) stack (Capture ((m,p) :: rest) (Validate tests (Jobs js [] (Restore (OUT ls) q))))))
      with (match authorize I (effective (FC ls cs ns)) (borrow_intent m) (Owner p) with
            | None => Bad
            | Some (root,via) => Ready root
                (State (rescope (FC ls cs ns) (Core2.extend (current (FC ls cs ns)) (lend_grant m root via)))
                  stack (Capture rest (Validate tests (Jobs js [] (Restore (OUT ls) q)))))
            end).
    replace (authorize I (effective (FC ls cs ns)) (borrow_intent m) (Owner p))
      with (Some (rplace I C (Loc p), rvia_chain C ch)) by (rewrite (effc ls cs nm ns R); symmetry; exact Real').
    cbn [route checks].
    split; [exact (src_ready_sound P c d0 gs0 Inputs G m (Loc p) V Rs)|].
    apply (ECap g d0 rows P c gs0 stack give ls (LChild m (Loc p) ch [(m,Loc p)] :: cs) rest tests js q G nm ns);
      [|exact W0|exact R|exact Ok].
    cbn [app wfl]. split; [exact V|]. split; [constructor; [exact V|constructor]|]. split; [exact Same|exact W].
Qed.

Lemma ob_clo pc G ls nm ns caps b us q : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  code g pc = Some (WithClosure caps b us q) -> clo_ok d0 rows ls nm G caps b us q = true ->
  OB (State (frame8 d0 P c gs0 ls [] ns) stack (CallGraph.At pc)) (P ++ G).
Proof.
  intros W R Code Ok. unfold obligation.
  assert (Dec : decode g (State (frame8 d0 P c gs0 ls [] ns) stack (CallGraph.At pc)) =
    closure_step (frame8 d0 P c gs0 ls [] ns) stack caps b us q).
  { unfold decode. cbn [here callers doing]. now rewrite Code. }
  rewrite Dec, closure_parts. unfold clo_ok in Ok.
  destruct (clo_parts caps b) as [[ok tests] body].
  apply andb_true_iff in Ok as [Okb Ok]. rewrite Okb.
  destruct (uses_of body us) as [js|]; [|discriminate]. cbn [route checks].
  exact (ECap g d0 rows P c gs0 stack give ls [] (rev caps) tests js q G nm ns W W R Ok).
Qed.

Theorem frame9_stable : stable g disj post exit J.
Proof.
  intros k F Inv.
  destruct Inv as [k F I8|ls cs rest tests js q G nm ns W W0 R Ok|ls cs tests js q G nm ns W W0 R Ok
    |ls cs js q G nm ns W W0 R Ok|ls cs a v js q G nm ns W W0 R Ok|ls cs q G nm ns R Row].
  - destruct I8 as [pc G ls nm ns InR R| | | | | | | | | | | | |].
    + pose proof (proj1 (forallb_forall _ _) Nodes _ InR) as Node. unfold node9_ok in Node.
      apply orb_true_iff in Node as [N8|Nc].
      * apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|].
        eapply ob_at8; eassumption.
      * apply andb_true_iff in Nc as [Wb Nc]. pose proof (wflb_spec _ _ Wb) as W.
        destruct (code g pc) as [op|] eqn:Code; [|discriminate]. destruct op; try discriminate.
        eapply ob_clo; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_compute8; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_computeI; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_computeV8; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_deliver8; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_deliverI; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_select; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_unwind8; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_jobs8; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_check; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_install8; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_break8; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_gather8; eassumption.
    + apply (obligation_mono _ _ _ _ J8); [intros ? ? Sub8; now apply E8|]. eapply ob_gatherV8; eassumption.
  - exact (ob_cap ls cs rest tests js q G nm ns W W0 R Ok).
  - exact (ob_val ls cs tests js q G nm ns W W0 R Ok).
  - exact (ob_jobsc ls cs js q G nm ns W W0 R Ok).
  - exact (ob_inst ls cs a v js q G nm ns W W0 R Ok).
  - exact (ob_rest ls cs q G nm ns R Row).
Qed.
End Stable9.

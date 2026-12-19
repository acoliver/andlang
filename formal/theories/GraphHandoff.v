From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphLoop
  GraphNames GraphIndex GraphPrivate GraphSelect GraphClosure GraphCapture GraphCallback GraphApply.
From Core0 Require Core1 Core1Typing Modular Live Effects CallCases Soundness Origins.
Import ListNotations Core1 Core2.
Import Effects Modular.
Import CallGraph.

(* Stage 2a of the scoped-value extension: a callee returns an owned tree
   whose shared loans on its declared origins pass to the caller's binding.
   The callee gives the value with Hand, which freezes every declared
   origin during its cleanup, exactly as ReturnView does. Hand is the only
   way out: Give from a scoped callee goes wrong in the semantics.
   hand_step projects one shared grant through the first origin and opens
   a Block for it whose queue retires the binding's local. The value is
   written into that local, which must be vacant, and then the grant's
   footprint also pins the local shared, so it cannot be written or moved
   while the loan is live. The caller ends the binding with EndChild,
   which ends the grant and then retires the local, so the value cannot be
   used after its loan ends. Leaving the block any other way goes wrong:
   its retirement still runs under the pin.

   Open premises, not proved here, both translation obligations of the
   MIR builder. Callee side: the handed value's views really come from
   its declared origins. Caller side: the view parts of a scoped value
   are read only through the binding's grant (Via) and never stored as
   leaves of the bound local, so a copy out of it carries no view. This
   model checks the origins' loans and their freeze, not where the
   value's views point.

   Two changes reach old constructs, both safe. EndChild now also ends a
   Borrow block whose queue holds only retirements of declared locals,
   ending the child first, where before it went Bad; retirement is still
   authorized. A Return carrying locks is Hand's alone: unwind_step sends
   it to hand_step, and only Hand makes the lock list non-empty
   (HandLock). Nothing else may produce a locked Return.

   Current limits, conservative: the binding's grant goes through the
   first origin only; a Defer inside a binding's block blocks EndChild,
   so the builder must open a nested Block for it; a scoped callee
   cannot Hand while a binding of its own is live. *)

(* The callee side. Cleanup under frozen origins admits only name and
   control jobs, as for a returned view. *)
Definition scopedb d0 :=
  match returns d0 with Scoped _ _ => valid_originb (parameters d0) (returns d0) | Owned _ | View _ _ _ => false end.
Definition scoped_ret11 d0 t :=
  match returns d0 with Scoped u _ => shape_eqb t u && valid_originb (parameters d0) (returns d0)
  | Owned _ | View _ _ _ => false end.

Fixpoint unwH d0 (ls : list lj) nm G t {struct ls} : bool :=
  match ls with
  | [] => scoped_ret11 d0 t
  | (_,js) :: r => jobs8 d0 (map fst ls) true js nm G (fun nm' G' => unwH d0 r nm' G' t)
  end.

Definition hand11 d0 (ls : list lj) nm G a :=
  scopedb d0 &&
  match top_atom d0 (map fst ls) (nl nm) G a with
  | Some (t,G') => unwH d0 ls nm G' t
  | None => false
  end.

(* A binding's local holds no value when the call returns. *)
Fixpoint idle (t : tree bit) : bool :=
  match t with Int b | Unit b => negb b | Record l r => idle l && idle r end.
Definition vacant (G : facts) x := match get G (x,[]) with Some t => idle t | None => false end.
Definition pin x : mode * src := (Shared, Loc (x,[])).

(* The caller side. The sink names a vacant whole local. The value is
   written under the new child, the shared grant on the whole first
   origin that locks every declared origin. The child then also pins the
   local, and the block retires it. *)
Definition scoped_cont11 (g : CallGraph.program) d0 rows (give : ty -> facts -> bool) (ls : list lj) nm
    (d : definition) (gsym : list (option plan)) G (k : sink) :=
  match returns d, k with
  | Scoped t o, Store (Owner (x,[])) q =>
      match origin_indices (parameters d) o with
      | n :: _ =>
          match vfp gsym Shared (origin_indices (parameters d) o), nth_error gsym n with
          | Some fp, Some (Some ((_,sn),chn)) =>
              vacant G x && wflb d0 (LChild Shared (sext sn []) chn fp :: map fst ls) &&
              match top_write d0 (LChild Shared (sext sn []) chn fp :: map fst ls) (nl nm) G (Owner (x,[])) t with
              | Some G' => present8 rows q G' ((LChild Shared (sext sn []) chn (pin x :: fp), [RetireLocal x]) :: ls) nm
              | None => false
              end
          | _, _ => false
          end
      | [] => false
      end
  | _, _ => false
  end.

Definition finS11 g d0 rows give ls nm d gsym k :=
  fun G' => ready5 d0 (map fst ls) [nl nm] d gsym G' && scoped_cont11 g d0 rows give ls nm d gsym G' k.

(* Owned arguments of a scoped call are atoms. *)
Definition atom_ev d0 ls Ss (G : facts) (e : expression) (K : ty -> facts -> bool) :=
  match e with Atom a => atomK5 d0 ls Ss G a K | Call _ _ => false end.

(* Mirrors view_call8. Arguments are reserved and evaluated in order. *)
Definition scoped_call11 g d0 rows give (ls : list lj) nm G fn args k :=
  match nth_error (CallGraph.functions g) fn with
  | Some (d,_) =>
      match returns d with
      | Scoped _ _ => valid_originb (parameters d) (returns d) &&
          match sym_reserve3 d0 (map fst ls) true [] (parameters d) (map plain args) with
          | Some (L,gsym) => ready5 d0 (map fst ls) [nl nm] d gsym G &&
              args5 (atom_ev d0 (map fst ls) [L; nl nm]) d0 (map fst ls) [L; nl nm]
                (parameters d) args G (finS11 g d0 rows give ls nm d gsym k)
          | None => false
          end
      | Owned _ | View _ _ _ => false
      end
  | None => false
  end.

(* EndChild of a block that still has retirements, such as a binding's:
   the child ends, then the retirements run under the parent. *)
Definition end11 d0 (rows : list row8) (ls : list lj) nm G q :=
  match ls with
  | (LChild _ _ _ _, (_ :: _) as js) :: r =>
      forallb (fun j => negb (ordinary j)) js &&
      jobs8 d0 (LHidden :: map fst r) false js nm G (fun nm' G' => present8 rows q G' ((LHidden,[]) :: r) nm')
  | _ => false
  end.

Definition node11_ok g d0 (rows : list row8) give (r : row8) :=
  node9_ok g d0 rows give r ||
  let '(pc,G,ls,nm) := r in
  wflb d0 (map fst ls) &&
  match code g pc with
  | Some (Eval (Call fn args) (BindScoped k)) =>
      public_sink (BindScoped k) && scoped_call11 g d0 rows give ls nm G fn args k
  | Some (Eval (Atom a) Hand) => hand11 d0 ls nm G a
  | Some (EndChild q) => end11 d0 rows ls nm G q
  | _ => false
  end.

Definition validate11_fn g d entry (rows : list row8) :=
  present8 rows entry (Core2Typing.entry_facts d) [] no_names &&
  forallb (node11_ok g d rows (give3_fn d)) rows.

Section Frame11.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row8).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool).
Abbreviation FR ls Ss ns := (frame8 d0 P c gs0 ls Ss ns).
Abbreviation I := (I5 d0 P).
Abbreviation C := (C5 c gs0).
Abbreviation CU ls Ss := (cur (I5 d0 P) (C5 c gs0) (map fst ls) Ss).

Inductive inv11 : pred :=
| E9 k F : inv9 g d0 rows P c gs0 stack give k F -> inv11 k F
| SComputeS ls fn args k G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
    scoped_call11 g d0 rows give ls nm G fn args k = true ->
    inv11 (State (FR ls [] ns) stack (CallGraph.Compute (Call fn args) (BindScoped k))) (P ++ G)
| SGatherS ls d entry tv o L gsym done ps args slots k G nm ns :
    wfl d0 (map fst ls) -> nrel d0 I C nm ns -> In (d,entry) (CallGraph.functions g) -> returns d = Scoped tv o ->
    valid_originb (parameters d) (returns d) = true ->
    done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
    args5 (atom_ev d0 (map fst ls) [L; nl nm]) d0 (map fst ls) [L; nl nm] ps args G
      (finS11 g d0 rows give ls nm d gsym k) = true ->
    inv11 (State (FR ls [L] ns) stack
      (Gather d entry ps args slots (realG3 I C gsym) (CU ls []) (BindScoped k))) (P ++ G)
| SArgS ls d entry tv o L gsym done t ps args slots k a G nm ns :
    wfl d0 (map fst ls) -> nrel d0 I C nm ns -> In (d,entry) (CallGraph.functions g) -> returns d = Scoped tv o ->
    valid_originb (parameters d) (returns d) = true ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
    atomK5 d0 (map fst ls) [L; nl nm] G a (fun u G' => shape_eqb u t &&
      args5 (atom_ev d0 (map fst ls) [L; nl nm]) d0 (map fst ls) [L; nl nm] ps args G'
        (finS11 g d0 rows give ls nm d gsym k)) = true ->
    inv11 (State (FR ls [L] ns) stack (CallGraph.Compute (Atom a)
      (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindScoped k)))) (P ++ G)
| SArgD ls d entry tv o L gsym done t ps args slots k v G nm ns :
    wfl d0 (map fst ls) -> nrel d0 I C nm ns -> In (d,entry) (CallGraph.functions g) -> returns d = Scoped tv o ->
    valid_originb (parameters d) (returns d) = true ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
    shape v = t ->
    args5 (atom_ev d0 (map fst ls) [L; nl nm]) d0 (map fst ls) [L; nl nm] ps args G
      (finS11 g d0 rows give ls nm d gsym k) = true ->
    inv11 (State (FR ls [L] ns) stack (CallGraph.Deliver v
      (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindScoped k)))) (P ++ G)
| SHandC ls a G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> hand11 d0 ls nm G a = true ->
    inv11 (State (FR ls [] ns) stack (CallGraph.Compute (Atom a) Hand)) (P ++ G)
| SHandD ls v G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> scopedb d0 = true ->
    unwH d0 ls nm G (shape v) = true ->
    inv11 (State (FR ls [] ns) stack (CallGraph.Deliver v Hand)) (P ++ G)
| SUnwH ls v L G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> L <> [] -> unwH d0 ls nm G (shape v) = true ->
    inv11 (State (FR ls [] ns) stack (CallGraph.Unwind (Return v) L)) (P ++ G)
| SJobsH ls js v L G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> L <> [] ->
    jobs8 d0 (map fst ls) true js nm G (fun nm' G' => unwH d0 ls nm' G' (shape v)) = true ->
    inv11 (State (FR ls [] ns) stack (Jobs js L (CallGraph.Unwind (Return v) L))) (P ++ G)
(* The caller writes the value into the binding's local, then pins it. *)
| SBind ls m s ch fp x v q G G' nm ns : wfl d0 (LChild m s ch fp :: map fst ls) -> nrel d0 I C nm ns ->
    top_write d0 (LChild m s ch fp :: map fst ls) (nl nm) G (Owner (x,[])) (shape v) = Some G' ->
    present8 rows q G' ((LChild m s ch (pin x :: fp), [RetireLocal x]) :: ls) nm = true ->
    inv11 (State (FR ((LChild m s ch fp, [RetireLocal x]) :: ls) [] ns) stack
      (Install (Owner (x,[])) v [] (Restore (seal (local I (x,[])) (rscope I C (LChild m s ch fp :: map fst ls))) q)))
      (P ++ G)
| SPin ls m s ch fp x q G nm ns : nrel d0 I C nm ns ->
    present8 rows q G ((LChild m s ch (pin x :: fp), [RetireLocal x]) :: ls) nm = true ->
    inv11 (State (FR ((LChild m s ch fp, [RetireLocal x]) :: ls) [] ns) stack
      (Restore (seal (local I (x,[])) (rscope I C (LChild m s ch fp :: map fst ls))) q)) (P ++ G).
End Frame11.

(* The callee's own grants on a scoped result's origins: the cleanup
   locks, and the selection return_step projects through. *)
Lemma callee_scoped P c d0 gs0 t o : inputs_ok P c d0 gs0 -> returns d0 = Scoped t o ->
  valid_originb (parameters d0) (returns d0) = true ->
  (exists L, origin_locks gs0 Shared (origin_indices (parameters d0) o) = Some L) /\
  exists n ns u, origin_indices (parameters d0) o = n :: ns /\
    handed (parameters d0) (returns d0) n = Some (Shared,u,o) /\
    Core1Typing.selector (parameters d0) Shared u o n [] /\
    forall c', exists D, return_scope c' gs0 (parameters d0) Shared o n [] = Some D.
Proof.
  intros Inputs Ret Vo. rewrite Ret in Vo |- *. cbn [valid_originb] in Vo.
  rewrite !andb_true_iff in Vo. destruct Vo as [[Ne _] Bs].
  assert (Each : forall i, In i (origin_indices (parameters d0) o) -> exists g, nth_error gs0 i = Some (Some g)).
  { intros i In. destruct (callee_grants P c d0 gs0 i Inputs (or_introl (proj1 (forallb_forall _ _) Bs i In)))
      as [g [Gi _]]. eauto. }
  destruct (origin_locks_some gs0 Shared _ Each) as [L Locks].
  split; [eauto|].
  destruct (origin_indices (parameters d0) o) as [|n ns] eqn:Oi; [discriminate|].
  pose proof (proj1 (forallb_forall _ _) Bs n (or_introl eq_refl)) as Bn.
  destruct (callee_grants P c d0 gs0 n Inputs (or_introl Bn)) as [g [Gn [pm [u [src [N [M Gm]]]]]]].
  exists n, ns, u. split; [reflexivity|].
  split; [cbn [handed]; now rewrite N|].
  unfold borrowed_with in Bn. rewrite N, M in Bn.
  split.
  - unfold Core1Typing.selector. rewrite Oi. split; [now left|].
    exists pm, u, src. split; [exact N|]. split; [exact M|]. split; [exact Bn|reflexivity].
  - intro c'. unfold return_scope, Core1.return_scope. rewrite Oi, Gn, Locks.
    cbn [existsb]. rewrite Nat.eqb_refl, Gm, Bn. cbn. eauto.
Qed.

Section Stable11.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row8).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool) (post : spec) (exit : pred).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Hypothesis Nodes : forallb (node11_ok g d0 rows give) rows = true.
Hypothesis RetH : forall v G X ns, give (shape v) G = true ->
  checks post (route g disj exit X (return_step (frame8 d0 P c gs0 [] [] ns) stack (Return v)) (P ++ G))
    (return_step (frame8 d0 P c gs0 [] [] ns) stack (Return v)) (P ++ G).
Hypothesis ViewH : forall n fs (G : facts) X ns, view_ok d0 n fs = true ->
  checks post (route g disj exit X (return_step (frame8 d0 P c gs0 [] [] ns) stack (ViewResult n fs)) (P ++ G))
    (return_step (frame8 d0 P c gs0 [] [] ns) stack (ViewResult n fs)) (P ++ G).
Hypothesis LockH : forall ls ns n fs, view_ok d0 n fs = true -> exists L,
  node_step (frame8 d0 P c gs0 ls [] ns) stack (CallGraph.ReturnView n fs) =
    Next (State (frame8 d0 P c gs0 ls [] ns) stack (CallGraph.Unwind (ViewResult n fs) L)).
Hypothesis HandLock : scopedb d0 = true -> exists L, L <> [] /\ forall f v,
  deliver_step f stack v Hand = Next (State f stack (CallGraph.Unwind (Return v) L)).
Hypothesis HandRet : forall v G X ns, scoped_ret11 d0 (shape v) = true ->
  checks post (route g disj exit X (hand_step (frame8 d0 P c gs0 [] [] ns) stack v) (P ++ G))
    (hand_step (frame8 d0 P c gs0 [] [] ns) stack v) (P ++ G).

Abbreviation J := (inv11 g d0 rows P c gs0 stack give).
Abbreviation J8 := (inv8 g d0 rows P c gs0 stack give).
Abbreviation J9 := (inv9 g d0 rows P c gs0 stack give).
Abbreviation FR ls Ss ns := (frame8 d0 P c gs0 ls Ss ns).
Abbreviation I := (I5 d0 P).
Abbreviation C := (C5 c gs0).
Abbreviation CU ls Ss := (cur (I5 d0 P) (C5 c gs0) (map fst ls) Ss).
Abbreviation OB k F := (obligation g disj post exit J (decode g k) F).

Lemma up8 : forall k F, J8 k F -> J k F.
Proof. intros k F H. now apply E9, E8. Qed.
Lemma up9 : forall k F, J9 k F -> J k F.
Proof. intros k F H. now apply E9. Qed.

Lemma VN11 nm ns : nrel d0 I C nm ns -> Forall (fun y => valid d0 y = true) (nl nm).
Proof. apply nrel_valid. Qed.
Lemma eff11 ls Ss nm ns : nrel d0 I C nm ns -> effective (FR ls Ss ns) = protect (CU ls Ss) (realL I C (nl nm)).
Proof. intro R. exact (effective_rel d0 I C _ _ nm ns R). Qed.

Lemma ob_unwH ls v L G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> L <> [] -> unwH d0 ls nm G (shape v) = true ->
  OB (State (FR ls [] ns) stack (CallGraph.Unwind (Return v) L)) (P ++ G).
Proof.
  intros W R Ne Un. unfold obligation. destruct ls as [|[l js] r].
  - destruct L as [|y L]; [contradiction|].
    change (decode g (State (FR [] [] ns) stack (CallGraph.Unwind (Return v) (y :: L)))) with
      (hand_step (FR [] [] ns) stack v).
    exact (HandRet v G J ns Un).
  - destruct js as [|a rest].
    + rewrite unwind_pop8. cbn [unwH jobs8] in Un. cbn [map] in W.
      pose proof (wfl_tail8 _ _ _ W) as Wr. cbn [route checks].
      exact (SUnwH g d0 rows P c gs0 stack give r v L G nm ns Wr R Ne Un).
    + rewrite unwind_job8. cbn [route checks].
      apply (SJobsH g d0 rows P c gs0 stack give ((l,rest) :: r) [a] v L G nm ns W R Ne).
      cbn [unwH] in Un |- *. rewrite jobs8_cons in Un. exact Un.
Qed.

Lemma ob_jobsH ls js v L G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> L <> [] ->
  jobs8 d0 (map fst ls) true js nm G (fun nm' G' => unwH d0 ls nm' G' (shape v)) = true ->
  OB (State (FR ls [] ns) stack (Jobs js L (CallGraph.Unwind (Return v) L))) (P ++ G).
Proof.
  intros W R Ne Ok. unfold obligation. destruct js as [|a rest].
  - rewrite dec_jobs_nil. cbn [route checks]. cbn [jobs8] in Ok.
    exact (SUnwH g d0 rows P c gs0 stack give ls v L G nm ns W R Ne Ok).
  - pose proof R as [RA [RW RS]]. rewrite dec_job. cbv zeta.
    destruct a as [n p fs|n v'|n|n p fs|n a fs|n|dst src|n|n|e|dst e|slot| |b|id]; cbn [jobs8] in Ok; try discriminate.
    + (* LastMut *) cbn [names_of frame8]. rewrite RW.
      destruct (Live.extract n (sws nm)) as [[w others]|]; [|discriminate]. cbn [route checks].
      exact (SJobsH g d0 rows P c gs0 stack give ls rest v L G (swriters nm others) _ W
        (nrel_writers d0 I C nm ns _ R) Ne Ok).
    + (* Alias *) destruct (schange nm (Origins.AssignView dst src)) as [nm'|] eqn:Ch; [|discriminate].
      destruct (nrel_change d0 I C nm ns _ nm' R Ch) as [ns' [Lc R']]. cbn [names_of frame8]. rewrite Lc.
      cbn [route checks]. exact (SJobsH g d0 rows P c gs0 stack give ls rest v L G nm' ns' W R' Ne Ok).
    + (* Last *) destruct (schange nm (Origins.Last n)) as [nm'|] eqn:Ch; [|discriminate].
      destruct (nrel_change d0 I C nm ns _ nm' R Ch) as [ns' [Lc R']]. cbn [names_of frame8]. rewrite Lc.
      cbn [route checks]. exact (SJobsH g d0 rows P c gs0 stack give ls rest v L G nm' ns' W R' Ne Ok).
    + exact Logic.I.
    + destruct b; cbn [route checks]; [|exact Logic.I].
      exact (SJobsH g d0 rows P c gs0 stack give ls rest v L G nm ns W R Ne Ok).
    + cbn [route checks]. exact (SJobsH g d0 rows P c gs0 stack give ls rest v L G nm ns W R Ne Ok).
Qed.

Lemma ob_handD ls v G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> scopedb d0 = true ->
  unwH d0 ls nm G (shape v) = true -> OB (State (FR ls [] ns) stack (CallGraph.Deliver v Hand)) (P ++ G).
Proof.
  intros W R Sc Un. unfold obligation. destruct (HandLock Sc) as [L [Ne Step]].
  change (decode g (State (FR ls [] ns) stack (CallGraph.Deliver v Hand))) with
    (deliver_step (FR ls [] ns) stack v Hand).
  rewrite Step. cbn [route checks]. exact (SUnwH g d0 rows P c gs0 stack give ls v L G nm ns W R Ne Un).
Qed.

Lemma ob_handC ls a G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns -> hand11 d0 ls nm G a = true ->
  OB (State (FR ls [] ns) stack (CallGraph.Compute (Atom a) Hand)) (P ++ G).
Proof.
  intros W R H. unfold hand11 in H. apply andb_true_iff in H as [Sc H].
  destruct (top_atom d0 (map fst ls) (nl nm) G a) as [[t G']|] eqn:A; [|discriminate].
  unfold obligation.
  change (decode g (State (FR ls [] ns) stack (CallGraph.Compute (Atom a) Hand))) with
    (ReadAtom I (effective (FR ls [] ns)) a (fun v => State (FR ls [] ns) stack (CallGraph.Deliver v Hand))).
  rewrite (eff11 ls [] nm ns R).
  cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
  split; [exact (top_atom_sound P c d0 gs0 Inputs Disjoint (map fst ls) (nl nm) G a t G' W (VN11 nm ns R) A)|].
  intros v Sv _. apply (SHandD g d0 rows P c gs0 stack give ls v G' nm ns W R Sc). now rewrite Sv.
Qed.

Lemma ob_computeS ls fn args k G nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  scoped_call11 g d0 rows give ls nm G fn args k = true ->
  OB (State (FR ls [] ns) stack (CallGraph.Compute (Call fn args) (BindScoped k))) (P ++ G).
Proof.
  intros W R V. unfold obligation. unfold scoped_call11 in V.
  destruct (nth_error (CallGraph.functions g) fn) as [[d entry]|] eqn:Fn; [|discriminate].
  destruct (returns d) as [tr|m tv o|tv o] eqn:Ret; [discriminate|discriminate|].
  apply andb_true_iff in V as [Vo V].
  destruct (sym_reserve3 d0 (map fst ls) true [] (parameters d) (map plain args)) as [[L gsym]|] eqn:Plan;
    [|discriminate].
  apply andb_true_iff in V as [Ready Args]. rewrite <- Ret in Vo.
  pose proof (VS_names d0 [] (nl nm) (Forall_nil _) (VN11 nm ns R)) as VN'.
  destruct (nested_reserve5 P c d0 gs0 Inputs Disjoint (map fst ls) [nl nm] d args L gsym G W VN' Plan Ready)
    as [Rs [Lv Ent]].
  assert (R' : reserve I (effective (FR ls [] ns)) true [] (parameters d) args = Some (realL I C L, realG3 I C gsym)).
  { rewrite (eff11 ls [] nm ns R). exact Rs. }
  pose proof (reserve_disjoint _ _ _ _ _ _ _ _ Rs) as Dis.
  rewrite (call_reserve8 g d0 P c gs0 stack ls [] ns (BindScoped k) fn args d entry L gsym Fn R').
  cbn [route checks]. split.
  - rewrite (eff11 ls [] nm ns R).
    exact (nested_inputs5 P c d0 gs0 Inputs Disjoint (map fst ls) [nl nm] d gsym G W VN' Ent Ready Dis).
  - exact (SGatherS g d0 rows P c gs0 stack give ls d entry tv o L gsym [] (parameters d) args [] k G nm ns
      W R (nth_error_In _ _ Fn) Ret Vo eq_refl (Forall2_nil _) Lv Dis Ent Args).
Qed.

(* The caller resumes in the binding's block, as for a returned view. *)
Lemma cont_store ls nm d gsym G k :
  scoped_cont11 g d0 rows give ls nm d gsym G k = true -> exists x q, k = Store (Owner (x,[])) q.
Proof.
  unfold scoped_cont11. destruct (returns d); [discriminate|discriminate|].
  destruct k as [| | | |a q| | | | | | |]; try discriminate.
  destruct a as [[x [|f fs]]|n fs]; try discriminate. intros _. eauto.
Qed.

Lemma scoped_back11 ls nm d gsym G x q t o n ns' c' :
  returns d = Scoped t o -> scoped_cont11 g d0 rows give ls nm d gsym G (Store (Owner (x,[])) q) = true ->
  (forall y, In (Some y) gsym -> entry_ok d0 (map fst ls) y) ->
  origin_indices (parameters d) o = n :: ns' ->
  return_scope (rscope I C (map fst ls)) (realG3 I C gsym) (parameters d) Shared o n [] = Some c' ->
  exists sn chn fp G', c' = rscope I C (LChild Shared (sext sn []) chn fp :: map fst ls) /\
    wfl d0 (LChild Shared (sext sn []) chn fp :: map fst ls) /\
    top_write d0 (LChild Shared (sext sn []) chn fp :: map fst ls) (nl nm) G (Owner (x,[])) t = Some G' /\
    present8 rows q G' ((LChild Shared (sext sn []) chn (pin x :: fp), [RetireLocal x]) :: ls) nm = true.
Proof.
  intros Ret Cont Ent Oi Scope.
  unfold scoped_cont11 in Cont. rewrite Ret, Oi in Cont.
  destruct (vfp gsym Shared (n :: ns')) as [fp|] eqn:Fp; [|discriminate].
  destruct (nth_error gsym n) as [[[[mn sn] chn]|]|] eqn:Gn; try discriminate.
  rewrite !andb_true_iff in Cont. destruct Cont as [[_ Wb] Wr].
  destruct (top_write _ _ _ _ _ _) as [G'|] eqn:Tw; [|discriminate].
  exists sn, chn, fp, G'. split; [|split; [exact (wflb_spec _ _ Wb)|split; [exact Tw|exact Wr]]].
  destruct (Ent _ (nth_error_In _ _ Gn)) as [V _]. cbn [fst] in V.
  pose proof (found_valid P c d0 gs0 Inputs mn sn V) as Found.
  unfold return_scope, Core1.return_scope in Scope. rewrite Oi in Scope.
  unfold realG3 in Scope. rewrite nth_error_map, Gn in Scope. fold (realG3 I C gsym) in Scope.
  rewrite origin_locks_real, Fp in Scope. cbn [option_map] in Scope.
  destruct (_ && _) eqn:Guard in Scope; [|discriminate]. injection Scope as <-.
  cbn [rscope kid_grant]. unfold Core2.extend. f_equal. f_equal.
  cbn [rg3 lend_grant target ancestors fst snd]. unfold kid_grant. now rewrite (rplace_sext I C sn [] Found).
Qed.

(* Pinning the newest grant extends the child's footprint. *)
Lemma seal_last_app q l y :
  seal_last q (l ++ [y]) = l ++ [Grant (grant_mode y) (target y) (ancestors y) ((Shared,q) :: footprint y)].
Proof. unfold seal_last. rewrite rev_app_distr. cbn [rev app]. now rewrite rev_involutive. Qed.

Lemma seal_kid m s ch fp x r :
  seal (local I (x,[])) (rscope I C (LChild m s ch fp :: r)) = rscope I C (LChild m s ch (pin x :: fp) :: r).
Proof.
  cbn [rscope]. unfold seal, Core2.extend, Core1.extend. cbn [granted pending active names].
  now rewrite seal_last_app.
Qed.

Lemma ob_pin ls m s ch fp x q G nm ns : nrel d0 I C nm ns ->
  present8 rows q G ((LChild m s ch (pin x :: fp), [RetireLocal x]) :: ls) nm = true ->
  OB (State (FR ((LChild m s ch fp, [RetireLocal x]) :: ls) [] ns) stack
    (Restore (seal (local I (x,[])) (rscope I C (LChild m s ch fp :: map fst ls))) q)) (P ++ G).
Proof.
  intros R Row. unfold obligation.
  change (decode g (State (FR ((LChild m s ch fp, [RetireLocal x]) :: ls) [] ns) stack
    (Restore (seal (local I (x,[])) (rscope I C (LChild m s ch fp :: map fst ls))) q))) with
    (Next (State (rescope (FR ((LChild m s ch fp, [RetireLocal x]) :: ls) [] ns)
      (seal (local I (x,[])) (rscope I C (LChild m s ch fp :: map fst ls)))) stack (CallGraph.At q))).
  rewrite seal_kid. cbn [route checks]. apply up8.
  exact (SAt g d0 rows P c gs0 stack give q G _ nm ns (present8_in _ _ _ _ _ Row) R).
Qed.

Lemma ob_bind ls m s ch fp x v q G G' nm ns : wfl d0 (LChild m s ch fp :: map fst ls) -> nrel d0 I C nm ns ->
  top_write d0 (LChild m s ch fp :: map fst ls) (nl nm) G (Owner (x,[])) (shape v) = Some G' ->
  present8 rows q G' ((LChild m s ch (pin x :: fp), [RetireLocal x]) :: ls) nm = true ->
  OB (State (FR ((LChild m s ch fp, [RetireLocal x]) :: ls) [] ns) stack
    (Install (Owner (x,[])) v [] (Restore (seal (local I (x,[])) (rscope I C (LChild m s ch fp :: map fst ls))) q)))
    (P ++ G).
Proof.
  intros W R Tw Row. unfold obligation.
  change (decode g (State (FR ((LChild m s ch fp, [RetireLocal x]) :: ls) [] ns) stack
    (Install (Owner (x,[])) v [] (Restore (seal (local I (x,[])) (rscope I C (LChild m s ch fp :: map fst ls))) q))))
    with (Write I (protect (effective (FR ((LChild m s ch fp, [RetireLocal x]) :: ls) [] ns)) [])
      (Owner (x,[])) v (State (FR ((LChild m s ch fp, [RetireLocal x]) :: ls) [] ns) stack
        (Restore (seal (local I (x,[])) (rscope I C (LChild m s ch fp :: map fst ls))) q))).
  rewrite protect_nil, (eff11 _ [] nm ns R). cbn [route checks].
  exists P, G, G'. split; [reflexivity|]. split; [reflexivity|].
  split; [exact (top_write_sound P c d0 gs0 Inputs Disjoint _ (nl nm) G (Owner (x,[])) (shape v) G' W (VN11 nm ns R) Tw)|].
  exact (SPin g d0 rows P c gs0 stack give ls m s ch fp x q G' nm ns R Row).
Qed.

(* EndChild ends the child, then its block's retirements run. *)
Lemma end_block11 m s ch fp js r ns : forallb (fun j => negb (ordinary j)) js = true ->
  end_block (FR ((LChild m s ch fp, js) :: r) [] ns) = Some (FR ((LHidden, []) :: r) [] ns, js).
Proof.
  intro O. unfold end_block, frame8, cur. cbn [regions current fold_right map fst snd attach rregions rscope
    Core2.extend granted Core1.extend names active boundary outside jobs].
  rewrite Nat.eqb_refl, length_app. cbn [length]. rewrite Nat.add_1_r, Nat.eqb_refl, O. reflexivity.
Qed.

Lemma ob_end pc q G ls nm ns : nrel d0 I C nm ns -> wfl d0 (map fst ls) -> code g pc = Some (EndChild q) ->
  end11 d0 rows ls nm G q = true -> OB (State (FR ls [] ns) stack (CallGraph.At pc)) (P ++ G).
Proof.
  intros R W Code E. unfold end11 in E.
  destruct ls as [|[[b|m s ch fp|] [|j js]] r]; try discriminate.
  apply andb_true_iff in E as [O Ok]. unfold obligation.
  assert (Dec : decode g (State (FR ((LChild m s ch fp, j :: js) :: r) [] ns) stack (CallGraph.At pc)) =
    Next (State (FR ((LHidden, []) :: r) [] ns) stack (Jobs (j :: js) [] (CallGraph.At q)))).
  { unfold decode. cbn [here callers doing]. rewrite Code. cbn [dispatch_node node_step].
    change (end_child (FR ((LChild m s ch fp, j :: js) :: r) [] ns)) with (@None activation).
    now rewrite (end_block11 m s ch fp (j :: js) r ns O). }
  rewrite Dec. cbn [route checks]. apply up8.
  cbn [map fst] in W. pose proof (wfl_tail8 _ _ _ W) as Wr.
  apply (SJobs g d0 rows P c gs0 stack give ((LHidden, []) :: r) (j :: js) [] (CallGraph.At q) false
    (fun nm' G' => present8 rows q G' ((LHidden, []) :: r) nm') G nm ns Wr R); [apply AAt8|exact Ok].
Qed.

Lemma VL11 L : Forall (fun y => valid d0 y = true) L -> VS d0 [L].
Proof. intro Lv. unfold VS. cbn [concat]. now rewrite app_nil_r. Qed.

Lemma ob_argD ls d entry tv o L gsym done t ps args slots k v G nm ns :
  wfl d0 (map fst ls) -> nrel d0 I C nm ns -> In (d,entry) (CallGraph.functions g) -> returns d = Scoped tv o ->
  valid_originb (parameters d) (returns d) = true ->
  done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
  Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
  (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
  shape v = t ->
  args5 (atom_ev d0 (map fst ls) [L; nl nm]) d0 (map fst ls) [L; nl nm] ps args G
    (finS11 g d0 rows give ls nm d gsym k) = true ->
  OB (State (FR ls [L] ns) stack (CallGraph.Deliver v
    (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindScoped k)))) (P ++ G).
Proof.
  intros W R InF Ret Vo Done Slots Lv Dis Ent U Args. unfold obligation.
  change (decode g (State (FR ls [L] ns) stack (CallGraph.Deliver v
    (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindScoped k))))) with
    (deliver_step (FR ls [L] ns) stack v
      (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindScoped k))).
  cbn [deliver_step route checks].
  apply (SGatherS g d0 rows P c gs0 stack give ls d entry tv o L gsym (done ++ [(ByTake,t)])
    ps args (slots ++ [occupied v]) k G nm ns W R InF Ret Vo); try assumption.
  - now rewrite <- app_assoc.
  - rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
    subst t. apply Soundness.filled_matches.
Qed.

Lemma ob_argS ls d entry tv o L gsym done t ps args slots k a G nm ns :
  wfl d0 (map fst ls) -> nrel d0 I C nm ns -> In (d,entry) (CallGraph.functions g) -> returns d = Scoped tv o ->
  valid_originb (parameters d) (returns d) = true ->
  done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
  Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
  (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
  atomK5 d0 (map fst ls) [L; nl nm] G a (fun u G' => shape_eqb u t &&
    args5 (atom_ev d0 (map fst ls) [L; nl nm]) d0 (map fst ls) [L; nl nm] ps args G'
      (finS11 g d0 rows give ls nm d gsym k)) = true ->
  OB (State (FR ls [L] ns) stack (CallGraph.Compute (Atom a)
    (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindScoped k)))) (P ++ G).
Proof.
  intros W R InF Ret Vo Done Slots Lv Dis Ent Ev. unfold atomK5 in Ev.
  destruct (atom_in5 d0 (map fst ls) [L; nl nm] G a) as [[u G']|] eqn:A; [|discriminate].
  apply andb_true_iff in Ev as [U Args]. apply shape_eqb_spec in U.
  unfold obligation.
  change (decode g (State (FR ls [L] ns) stack (CallGraph.Compute (Atom a)
    (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindScoped k))))) with
    (ReadAtom I (effective (FR ls [L] ns)) a (fun v => State (FR ls [L] ns) stack (CallGraph.Deliver v
      (Argument d entry ps args slots (realG3 I C gsym) (CU ls []) (BindScoped k))))).
  cbn [route checks]. exists P, G, u, G'. split; [reflexivity|]. split; [reflexivity|].
  split; [exact (atom8 d0 P c gs0 Inputs Disjoint ls [L] G a u G' nm ns W R (VL11 L Lv) A)|].
  intros v Sv _.
  exact (SArgD g d0 rows P c gs0 stack give ls d entry tv o L gsym done t ps args slots k v G' nm ns
    W R InF Ret Vo Done Slots Lv Dis Ent (eq_trans Sv U) Args).
Qed.

Lemma ob_gatherS ls d entry tv o L gsym done ps args slots k G nm ns :
  wfl d0 (map fst ls) -> nrel d0 I C nm ns -> In (d,entry) (CallGraph.functions g) -> returns d = Scoped tv o ->
  valid_originb (parameters d) (returns d) = true ->
  done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
  Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I C gsym) ->
  (forall x, In (Some x) gsym -> entry_ok d0 (map fst ls) x) ->
  args5 (atom_ev d0 (map fst ls) [L; nl nm]) d0 (map fst ls) [L; nl nm] ps args G
    (finS11 g d0 rows give ls nm d gsym k) = true ->
  OB (State (FR ls [L] ns) stack (Gather d entry ps args slots (realG3 I C gsym) (CU ls []) (BindScoped k))) (P ++ G).
Proof.
  intros W R InF Ret Vo Done Slots Lv Dis Ent Args. unfold obligation.
  change (decode g (State (FR ls [L] ns) stack
    (Gather d entry ps args slots (realG3 I C gsym) (CU ls []) (BindScoped k)))) with
    (gather_step (FR ls [L] ns) stack d entry ps args slots (realG3 I C gsym) (CU ls []) (BindScoped k)).
  destruct ps as [|[[] t] ps], args as [|a args]; try (cbn [args5] in Args; discriminate).
  - cbn [args5] in Args. unfold finS11 in Args. apply andb_true_iff in Args as [Ready Cont].
    rewrite app_nil_r in Done.
    pose proof (pushed_inputs d0 P c gs0 Inputs Disjoint ls [] d gsym G nm ns W R (Forall_nil _) Ent Ready Dis) as Inp.
    pose proof (nested_inputs5 P c d0 gs0 Inputs Disjoint (map fst ls) [] d gsym G W (Forall_nil _) Ent
      (ready5_nil d0 _ _ _ _ _ Ready) Dis) as InpC.
    destruct (cont_store ls nm d gsym G k Cont) as [x [q ->]].
    assert (Back : sub (result_at (P ++ G)
        (Saved (rescope (FR ls [L] ns) (CU ls [])) d (realG3 I C gsym) (BindScoped (Store (Owner (x,[])) q))) stack) J).
    { intros k' F' Res.
      destruct Res as [t' v Res Sv|m' t' o' n fs q' c' Res|t3 o3 n3 ns3 u3 v3 x3 q3 c3 Res Dst Sv Oi Sel Scope];
        cbn [signature] in Res; rewrite Ret in Res; [discriminate|discriminate|].
      injection Res as <- <-. cbn [destination] in Dst. injection Dst as <- <-. cbn [signature] in Oi. cbn in Scope.
      destruct (scoped_back11 ls nm d gsym G x q tv o n3 ns3 c3 Ret Cont Ent Oi Scope)
        as [sn [chn [fp [G' [-> [W' [Tw Row]]]]]]].
      rewrite <- Sv in Tw.
      exact (SBind g d0 rows P c gs0 stack give ls Shared (sext sn []) chn fp x v3 q G G' nm ns W' R Tw Row). }
    cbn [gather_step]. rewrite Ret, (guarded8 d0 P c gs0 ls [L] nm ns (CU ls []) R). cbn [route checks].
    split; [exact Inp|].
    split; [rewrite Ret; apply valid_originb_spec; rewrite <- Ret; exact Vo|].
    split; [rewrite <- Done; exact Slots|].
    eexists entry, (Saved _ d _ _), stack.
    split; [exact InF|]. split; [exact Dis|]. split; [exact Inp|].
    split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
    split; [unfold compatible; cbn [signature]; rewrite Ret; split; [now exists x, q|exact InpC]|].
    exact Back.
  - destruct a as [acc|q'|v|e]; cbn [args5] in Args; try discriminate.
    cbn [gather_step route checks].
    apply (SGatherS g d0 rows P c gs0 stack give ls d entry tv o L gsym (done ++ [(ByBorrow,t)])
      ps args (slots ++ [empty_cells t]) k G nm ns W R InF Ret Vo); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      apply Soundness.blank_matches.
  - destruct a as [acc|q'|v|e]; cbn [args5] in Args; try discriminate.
    cbn [gather_step route checks].
    apply (SGatherS g d0 rows P c gs0 stack give ls d entry tv o L gsym (done ++ [(ByMut,t)])
      ps args (slots ++ [empty_cells t]) k G nm ns W R InF Ret Vo); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      apply Soundness.blank_matches.
  - destruct a as [acc|q'|v|e]; cbn [args5] in Args; try discriminate;
      cbn [gather_step owned_argument route checks].
    + exact (SArgS g d0 rows P c gs0 stack give ls d entry tv o L gsym done t ps args slots k (Move q') G nm ns
        W R InF Ret Vo Done Slots Lv Dis Ent Args).
    + exact (SArgS g d0 rows P c gs0 stack give ls d entry tv o L gsym done t ps args slots k (Lit v) G nm ns
        W R InF Ret Vo Done Slots Lv Dis Ent Args).
    + destruct e as [a|fn args']; cbn [atom_ev] in Args; [|discriminate].
      exact (SArgS g d0 rows P c gs0 stack give ls d entry tv o L gsym done t ps args slots k a G nm ns
        W R InF Ret Vo Done Slots Lv Dis Ent Args).
Qed.

(* The new row kinds: a scoped call and a hand-off. *)
Lemma ob_atS pc G ls nm ns : wfl d0 (map fst ls) -> nrel d0 I C nm ns ->
  match code g pc with
  | Some (Eval (Call fn args) (BindScoped k)) =>
      public_sink (BindScoped k) && scoped_call11 g d0 rows give ls nm G fn args k
  | Some (Eval (Atom a) Hand) => hand11 d0 ls nm G a
  | Some (EndChild q) => end11 d0 rows ls nm G q
  | _ => false
  end = true ->
  OB (State (FR ls [] ns) stack (CallGraph.At pc)) (P ++ G).
Proof.
  intros W R Node.
  destruct (code g pc) as [op|] eqn:Code; [|discriminate].
  destruct op; try discriminate; [|eapply ob_end; eassumption].
  unfold obligation.
  assert (Dec : decode g (State (FR ls [] ns) stack (CallGraph.At pc)) = dispatch_node g (FR ls [] ns) stack (Eval e dst)).
  { unfold decode. cbn [here callers doing]. now rewrite Code. }
  rewrite Dec. destruct e as [a|fn args]; destruct dst; try discriminate.
  - cbn [dispatch_node node_step public_sink route checks].
    exact (SHandC g d0 rows P c gs0 stack give ls a G nm ns W R Node).
  - apply andb_true_iff in Node as [Pub Node].
    cbn [dispatch_node node_step]. rewrite Pub. cbn [route checks].
    exact (SComputeS g d0 rows P c gs0 stack give ls fn args _ G nm ns W R Node).
Qed.


Theorem frame11_stable : stable g disj post exit J.
Proof.
  intros k F Inv.
  destruct Inv as [k F I9|ls fn args k G nm ns W R V
    |ls d entry tv o L gsym done ps args slots k G nm ns W R InF Ret Vo Done Slots Lv Dis Ent Args
    |ls d entry tv o L gsym done t ps args slots k a G nm ns W R InF Ret Vo Done Slots Lv Dis Ent Args
    |ls d entry tv o L gsym done t ps args slots k v G nm ns W R InF Ret Vo Done Slots Lv Dis Ent U Args
    |ls a G nm ns W R H|ls v G nm ns W R Sc Un|ls v L G nm ns W R Ne Un|ls js v L G nm ns W R Ne Ok
    |ls m s ch fp x v q G G' nm ns W R Tw Row|ls m s ch fp x q G nm ns R Row].
  - destruct I9 as [k F I8|ls cs rest tests js q G nm ns W W0 R Ok|ls cs tests js q G nm ns W W0 R Ok
      |ls cs js q G nm ns W W0 R Ok|ls cs a v js q G nm ns W W0 R Ok|ls cs q G nm ns R Row].
    + destruct I8 as [pc G ls nm ns InR R| | | | | | | | | | | | |].
      * pose proof (proj1 (forallb_forall _ _) Nodes _ InR) as Node. unfold node11_ok in Node.
        apply orb_true_iff in Node as [N9|Ns].
        -- unfold node9_ok in N9. apply orb_true_iff in N9 as [N8|Nc].
           ++ apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_at8; eassumption.
           ++ apply andb_true_iff in Nc as [Wb Nc]. pose proof (wflb_spec _ _ Wb) as W.
              destruct (code g pc) as [op|] eqn:Code; [|discriminate]. destruct op; try discriminate.
              apply (obligation_mono _ _ _ _ J9); [exact up9|]. eapply ob_clo; eassumption.
        -- apply andb_true_iff in Ns as [Wb Ns]. exact (ob_atS pc G ls nm ns (wflb_spec _ _ Wb) R Ns).
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_compute8; eassumption.
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_computeI; eassumption.
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_computeV8; eassumption.
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_deliver8; eassumption.
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_deliverI; eassumption.
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_select; eassumption.
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_unwind8; eassumption.
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_jobs8; eassumption.
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_check; eassumption.
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_install8; eassumption.
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_break8; eassumption.
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_gather8; eassumption.
      * apply (obligation_mono _ _ _ _ J8); [exact up8|]. eapply ob_gatherV8; eassumption.
    + apply (obligation_mono _ _ _ _ J9); [exact up9|]. eapply ob_cap; eassumption.
    + apply (obligation_mono _ _ _ _ J9); [exact up9|]. eapply ob_val; eassumption.
    + apply (obligation_mono _ _ _ _ J9); [exact up9|]. eapply ob_jobsc; eassumption.
    + apply (obligation_mono _ _ _ _ J9); [exact up9|]. eapply ob_inst; eassumption.
    + apply (obligation_mono _ _ _ _ J9); [exact up9|]. eapply ob_rest; eassumption.
  - exact (ob_computeS ls fn args k G nm ns W R V).
  - exact (ob_gatherS ls d entry tv o L gsym done ps args slots k G nm ns W R InF Ret Vo Done Slots Lv Dis Ent Args).
  - exact (ob_argS ls d entry tv o L gsym done t ps args slots k a G nm ns W R InF Ret Vo Done Slots Lv Dis Ent Args).
  - exact (ob_argD ls d entry tv o L gsym done t ps args slots k v G nm ns W R InF Ret Vo Done Slots Lv Dis Ent U Args).
  - exact (ob_handC ls a G nm ns W R H).
  - exact (ob_handD ls v G nm ns W R Sc Un).
  - exact (ob_unwH ls v L G nm ns W R Ne Un).
  - exact (ob_jobsH ls js v L G nm ns W R Ne Ok).
  - exact (ob_bind ls m s ch fp x v q G G' nm ns W R Tw Row).
  - exact (ob_pin ls m s ch fp x q G nm ns R Row).
Qed.
End Stable11.

(* validated9_fn's discharges, plus the hand-off's lock and return. *)
Lemma frame11_fn g d entry rows P c gs s tail :
  validate11_fn g d entry rows = true -> disjoint_grants gs -> inputs_ok P c d gs ->
  signature s = d -> grants s = gs -> compatible P s ->
  stable g disj impossible (result_at P s tail) (inv11 g d rows P c gs (s::tail) (give3_fn d)).
Proof.
  intros V Disj Inputs Sig Gr Compat. apply andb_true_iff in V as [Entry Nodes].
  assert (Pre : forall G ns, firstn (bottom (layout_of (frame8 d P c gs [] [] ns))) (P ++ G) = P).
  { intros G ns. cbn. now rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r, firstn_all. }
  apply frame11_stable; [exact Inputs|exact Disj|exact Nodes| | | | |].
  - intros v G X ns Give. unfold give3_fn in Give.
    destruct (returns d) as [u| |] eqn:Ret; [|discriminate|discriminate]. apply shape_eqb_spec in Give.
    cbn [return_step]. rewrite Sig, Ret, Give, shape_eqb_refl. cbn [route checks].
    split; [cbn; rewrite length_app; lia|]. rewrite Pre.
    apply (Modular.ByValue P s tail u v); [now rewrite Sig|exact Give].
  - intros n fs G X ns Ok. unfold view_ok in Ok.
    destruct (returns d) as [u|m t o|] eqn:Ret; [discriminate| |discriminate].
    unfold compatible in Compat. rewrite Sig, Ret in Compat. destruct Compat as [[q Dst] InpC].
    rewrite Gr in InpC.
    destruct (callee_view P c d gs n fs m t o Inputs Ret) as [Sel [_ [_ Scope]]];
      [unfold view_ok; now rewrite Ret|].
    destruct (Scope (current (caller s))) as [D' Rs].
    cbn [return_step]. rewrite Dst, Sig, Ret. cbn [route checks]. rewrite Ret. cbn [handed].
    rewrite Pre, Gr.
    split; [cbn; rewrite length_app; lia|]. split; [exact InpC|]. split; [exact Sel|].
    exists D'. split; [exact Rs|].
    apply (Modular.ByView P s tail m t o n fs q D'); [now rewrite Sig|exact Dst|now rewrite Sig|].
    now rewrite Sig, Gr.
  - intros ls ns n fs Ok. unfold view_ok in Ok.
    destruct (returns d) as [u|m t o|] eqn:Ret; [discriminate| |discriminate].
    destruct (callee_view P c d gs n fs m t o Inputs Ret) as [_ [_ [[L Locks] _]]];
      [unfold view_ok; now rewrite Ret|].
    exists L. cbn [node_step]. rewrite Sig, Ret, Gr, Locks. reflexivity.
  - intro Sc. unfold scopedb in Sc. destruct (returns d) as [u|m t o|t o] eqn:Ret; try discriminate.
    destruct (callee_scoped P c d gs t o Inputs Ret) as [[L Locks] [n [ns' [_ [Oi _]]]]]; [now rewrite Ret|].
    exists L. split.
    + rewrite Oi in Locks. cbn [origin_locks] in Locks.
      destruct (nth_error gs n) as [[y|]|]; [|discriminate|discriminate].
      destruct (origin_locks gs Shared ns'); [|discriminate]. now injection Locks as <-.
    + intros f v. cbn [deliver_step]. rewrite Sig, Ret, Gr, Locks. reflexivity.
  - intros v G X ns Ok. unfold scoped_ret11 in Ok.
    destruct (returns d) as [u|m t o|t o] eqn:Ret; try discriminate.
    apply andb_true_iff in Ok as [St Vo]. apply shape_eqb_spec in St.
    unfold compatible in Compat. rewrite Sig, Ret in Compat. destruct Compat as [[x [q Dst]] InpC].
    rewrite Gr in InpC.
    destruct (callee_scoped P c d gs t o Inputs Ret) as [_ [n [ns' [u [Oi [Hd [Sel Scope]]]]]]];
      [now rewrite Ret|].
    destruct (Scope (current (caller s))) as [D' Rs].
    cbn [hand_step]. rewrite Sig, Ret, Dst, Oi, St, shape_eqb_refl. cbn [route checks]. rewrite Hd.
    rewrite Pre, Gr.
    split; [cbn; rewrite length_app; lia|]. split; [exact InpC|]. split; [exact Sel|].
    exists D'. split; [exact Rs|].
    apply (Modular.ByScoped P s tail t o n ns' u v x q D'); [now rewrite Sig|exact Dst|exact St|now rewrite Sig
      |now rewrite Sig|now rewrite Sig, Gr].
Qed.

(* Gate obligation (1): an accepted table proves its function. *)
Theorem validated11_fn g d entry rows :
  validate11_fn g d entry rows = true -> function_ok g disj d entry.
Proof.
  intros V P c gs s tail Disj Inputs Sig Gr Compat.
  exists (inv11 g d rows P c gs (s::tail) (give3_fn d)). split.
  - pose proof V as V'. apply andb_true_iff in V' as [Entry _].
    apply E9, E8. exact (SAt g d rows P c gs (s::tail) (give3_fn d) entry _ [] no_names Live.empty
      (present8_in _ _ _ _ _ Entry) (nrel_empty _ _ _)).
  - exact (frame11_fn g d entry rows P c gs s tail V Disj Inputs Sig Gr Compat).
Qed.

(* Every state of the frame keeps its stack, and every program point it
   stands at is a row of the table. *)
Lemma inv11_shape g d rows P c gs stack give k F :
  inv11 g d rows P c gs stack give k F ->
  callers k = stack /\ forall pc, doing k = At pc -> exists G ls nm, In (pc,G,ls,nm) rows.
Proof.
  intros H. destruct H as [k F H| | | | | | | | | |]; [exact (inv9_shape _ _ _ _ _ _ _ _ _ _ H)|..].
  all: split; [reflexivity|]; intros pc0 E; cbn [doing] in E; discriminate E.
Qed.

Section Link.
Variables (g : CallGraph.program) (ifc : iface) (own : nat -> option (nat * nat))
  (ph : list (definition * nat)).
Local Notation "'g''" := (inst g own ph).

Lemma lifted_stable11 d rows P c gs stack give post exit fif :
  fcb g ifc fif (incoming stack) -> rows_cb g ifc own ph fif rows = true ->
  stable g' disj post exit (inv11 g' d rows P c gs stack give) ->
  stable g (D10 g ifc) post exit (lifted g g' ifc (inv11 g' d rows P c gs stack give)).
Proof.
  intros Fc Rows St k F [k' [Rk Ik]].
  destruct (inv11_shape _ _ _ _ _ _ _ _ _ _ Ik) as [Cs Ats].
  apply (lift g g' ifc _ post exit k' _ (decode g' k') F); [|exact Ik|exact (St _ _ Ik)].
  apply (step_rel g ifc own ph fif); [exact Rk| |].
  - intros pc E. destruct (Ats pc E) as [G [ls [nm In]]]. exact (rows_cb_at g ifc own ph _ _ _ _ _ _ Rows In).
  - destruct Rk as [_ [Hs _]]. rewrite Hs, Cs. exact Fc.
Qed.

Theorem validated11_fn_cb d entry rows :
  validate11_fn g' d entry rows = true -> rows_cb g ifc own ph (ifc entry) rows = true ->
  function_ok g (D10 g ifc) d entry.
Proof.
  intros V Cb P c gs s tail [Disj Dom] Inputs Sig Gr Compat.
  exists (lifted g g' ifc (inv11 g' d rows P c gs (s::tail) (give3_fn d))). split.
  - exists (Modular.entry d entry P c gs s tail). split; [split; [reflexivity|]; split; [reflexivity|]; now apply PFree|].
    pose proof V as V'. apply andb_true_iff in V' as [Entry _].
    apply E9, E8. exact (SAt g' d rows P c gs (s::tail) (give3_fn d) entry _ [] no_names Live.empty
      (present8_in _ _ _ _ _ Entry) (nrel_empty _ _ _)).
  - apply (lifted_stable11 d rows P c gs (s::tail) (give3_fn d) impossible (result_at P s tail) (ifc entry));
      [|exact Cb|].
    + unfold cbdom in Dom. unfold fcb. exact Dom.
    + exact (frame11_fn g' d entry rows P c gs s tail V Disj Inputs Sig Gr Compat).
Qed.

Definition validate11 (evidence : list (list row8)) pc F0 main_rows t0 G0 :=
  Nat.eqb (length evidence) (length (CallGraph.functions g)) &&
  forallb (fun x => let '((d,entry),rows) := x in
             validate11_fn g' d entry rows && rows_cb g ifc own ph (ifc entry) rows)
    (combine (CallGraph.functions g) evidence) &&
  present8 main_rows pc F0 [] no_names &&
  forallb (node11_ok g' (main_d t0) main_rows (give3_main t0 G0)) main_rows &&
  rows_cb g ifc own ph None main_rows.

(* Gate obligation (2): an accepted table certifies the graph, including
   its callback nodes and scoped hand-offs. *)
Theorem validated11_certified evidence pc F0 main_rows t0 G0 :
  validate11 evidence pc F0 main_rows t0 G0 = true ->
  certified g (spec_of t0 G0) pc F0.
Proof.
  unfold validate11. intro V. rewrite !andb_true_iff in V.
  destruct V as [[[[Len Fns] Entry] Nodes] Cb]. apply Nat.eqb_eq in Len.
  apply Modular.link with (D:=D10 g ifc).
  - intros d entry In.
    destruct (in_combine_left _ _ _ In (eq_sym Len)) as [rows Hr].
    pose proof (proj1 (forallb_forall _ _) Fns _ Hr) as V. cbn in V.
    apply andb_true_iff in V as [V C]. exact (validated11_fn_cb d entry rows V C).
  - exists (lifted g g' ifc (inv11 g' (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0))). split.
    + exists (start pc). split; [split; [reflexivity|]; split; [reflexivity|]; now apply PFree|].
      apply E9, E8. exact (SAt g' (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0) pc F0 [] no_names
        Live.empty (present8_in _ _ _ _ _ Entry) (nrel_empty _ _ _)).
    + apply (lifted_stable11 (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0)
        (spec_of t0 G0) Modular.root None); [exact Logic.I|exact Cb|].
      apply frame11_stable; [apply main_inputs|intros [|i] ? ? ? _ E; discriminate|exact Nodes| | | | |].
      * intros v G X ns Give. apply andb_true_iff in Give as [St Fa].
        apply shape_eqb_spec in St. apply facts_eqb_spec in Fa.
        cbn [return_step route checks]. split; [exact St|exact Fa].
      * intros n fs G X ns Ok. discriminate.
      * intros ls ns n fs Ok. discriminate.
      * intro Sc. discriminate.
      * intros v G X ns Ok. discriminate.
Qed.

Lemma validate11_fn_conservative d entry rows :
  validate9_fn g' d entry rows = true -> validate11_fn g' d entry rows = true.
Proof.
  unfold validate9_fn, validate11_fn. rewrite !andb_true_iff. intros [E N]. split; [exact E|].
  apply forallb_forall. intros r In. unfold node11_ok. now rewrite (proj1 (forallb_forall _ _) N r In).
Qed.

(* Gate obligation (3): every table validate10 accepts, validate11 accepts. *)
Theorem validate11_conservative evidence pc F0 main_rows t0 G0 :
  validate10 g ifc own ph evidence pc F0 main_rows t0 G0 = true ->
  validate11 evidence pc F0 main_rows t0 G0 = true.
Proof.
  unfold validate10, validate11. rewrite !andb_true_iff. intros [[[[Len Fns] Entry] Nodes] Cb].
  split; [|exact Cb]. split; [|apply forallb_forall; intros r In; unfold node11_ok;
    now rewrite (proj1 (forallb_forall _ _) Nodes r In)].
  split; [|exact Entry]. split; [exact Len|].
  apply forallb_forall. intros [[d entry] rows] In.
  pose proof (proj1 (forallb_forall _ _) Fns _ In) as H. cbv beta iota in H |- *.
  apply andb_true_iff in H as [V C]. now rewrite (validate11_fn_conservative d entry rows V), C.
Qed.
End Link.

Module Controls.
(* copy returns its borrowed integer as a scoped value. main lends
   x = slot 0, binds the result in the vacant y = slot 1, copies y into
   z = slot 2 while the binding lives, ends it with EndChild and gives z.
   The binding's child is the shared grant on x that hand_step projects;
   it also pins y. The callees start at PC 4. *)
Definition copy := CallCases.descriptor [(ByBorrow,int_ty)] (Scoped int_ty (Default false)).
Definition x : access := Owner (0,[]).
Definition y : access := Owner (1,[]).
Definition z : access := Owner (2,[]).
Definition graphs (fs : list (definition * nat)) (main callees : list node) :=
  CallGraph.Program fs (fun pc => if pc <? 4 then nth_error main pc else nth_error callees (pc - 4))
    (fun _ => None).
Definition graph main := graphs [(copy,4)] main [CallGraph.Eval (Atom (CopyInt (Via 0 []))) Hand].
Definition bind_to (slot : nat) := CallGraph.Eval (Call 0 [Lend x]) (BindScoped (Store (Owner (slot,[])) 1)).
Definition call := bind_to 1.
Definition read (a : access) dst := CallGraph.Eval (Atom (CopyInt a)) dst.
Definition put (a : access) q := CallGraph.Eval (Atom (Lit (int_val 9))) (Store a q).
Definition good := graph [call; read y (Store z 2); EndChild 3; read z Give].

Definition F0 : facts := [Int true; Int false; Int true].
Definition F3 : facts := [Int true; Int true; Int true].
Definition store0 a : store := [occupied (int_val a); empty_cells int_ty; occupied (int_val 0)].
Definition final a : store := [occupied (int_val a); empty_cells int_ty; occupied (int_val a)].
Definition child_of d (args : list argument) slot : level := Eval vm_compute in
  match sym_reserve3 (main_d int_ty) [] true [] (parameters d) (map plain args) with
  | Some (_, Some ((_,sn),chn) :: rest) =>
      LChild Shared (sext sn []) chn
        (pin slot :: (Shared,sn) :: map (fun r => match r with Some ((_,s),_) => (Shared,s) | None => (Shared,sn) end) rest)
  | _ => LHidden
  end.
Definition bound : list lj := [(child_of copy [Lend x] 1,[RetireLocal 1])].
Definition ended : list lj := [(LHidden,[])].
Definition evidence : list (list row8) := [[(4,entry_facts copy,[],no_names)]].
Definition rows (rs : list (facts * list lj)) : list row8 :=
  map (fun '(n,(G,ls)) => (n,G,ls,no_names)) (combine (seq 0 (length rs)) rs).
Definition main_rows := rows [(F0,[]); (F3,bound); (F3,bound); (F0,ended)].
Definition v11r gr ev rs := validate11 gr (fun _ => None) (fun _ => None) [] ev 0 F0 rs int_ty F0.
Definition v11 gr rs := v11r gr evidence rs.

Example accepted : v11 good main_rows = true.
Proof. vm_compute. reflexivity. Qed.
Theorem certified_good : certified good (spec_of int_ty F0) 0 F0.
Proof. exact (validated11_certified good _ _ [] evidence 0 F0 main_rows int_ty F0 accepted). Qed.
Example runs a : CallCases.run good CallCases.never (store0 a) = Some (Done (int_val a) (final a) []).
Proof. reflexivity. Qed.

(* Each rejected program is checked against the rows the binding would
   need, and runs wrong where the semantics itself refuses it. *)
Definition wrong gr := forall a, CallCases.run gr CallCases.never (store0 a) = Some Wrong.

(* Using y after EndChild: the block retired it. *)
Definition late := graph [call; EndChild 2; put x 3; read y Give].
(* Leaving the block without EndChild: its retirement runs under the pin. *)
Definition leave := graph [call; FallTo 2; read x Give].
(* Reading through the binding's name after EndChild. *)
Definition via := graph [call; EndChild 2; read (Via 0 []) (Store z 3); read z Give].
Example after_end :
  v11 late (rows [(F0,[]); (F3,bound); (F0,ended); (F0,ended)]) = false /\ wrong late /\
  v11 leave (rows [(F0,[]); (F3,bound); (F0,[])]) = false /\ wrong leave /\
  v11 via (rows [(F0,[]); (F3,bound); (F0,ended); (F0,ended)]) = false /\ wrong via.
Proof. vm_compute. repeat split; reflexivity. Qed.

(* The value cannot escape: no Give, no occupied local, not the origin. *)
Definition esc := graph [CallGraph.Eval (Call 0 [Lend x]) (BindScoped Give); read z Give].
Definition stale := graph [bind_to 2; EndChild 2; put z 3; read x Give].
Definition onto := graph [bind_to 0; EndChild 2; put x 3; read x Give].
Example escape :
  v11 esc (rows [(F0,[]); (F0,[])]) = false /\ wrong esc /\
  v11 stale (rows [(F0,[]); (F0,[(child_of copy [Lend x] 2,[RetireLocal 2])]);
    ([Int true; Int false; Int false],ended); (F0,ended)]) = false /\
  v11 onto (rows [(F0,[]); (F0,[(child_of copy [Lend x] 0,[RetireLocal 0])]);
    ([Int false; Int false; Int true],ended); (F0,ended)]) = false /\ wrong onto.
Proof. vm_compute. repeat split; reflexivity. Qed.

(* While the binding lives, its origin can be neither lent mutably nor
   moved, and y can be neither written nor moved. *)
Definition inside n := graph [call; n; EndChild 3; read z Give].
Definition lend_origin := inside (Borrow Exclusive x 2).
Definition move_origin := inside (CallGraph.Eval (Atom (Move (0,[]))) (Store z 2)).
Definition write_bound := inside (put y 2).
Definition move_bound := inside (CallGraph.Eval (Atom (Move (1,[]))) (Store z 2)).
Definition inside_rows := rows [(F0,[]); (F3,bound); (F3,bound); (F0,ended)].
Example frozen_inside :
  v11 lend_origin inside_rows = false /\ wrong lend_origin /\
  v11 move_origin inside_rows = false /\ wrong move_origin /\
  v11 write_bound inside_rows = false /\ wrong write_bound /\
  v11 move_bound inside_rows = false /\ wrong move_bound.
Proof. vm_compute. repeat split; reflexivity. Qed.

(* A callee scoped by two origins locks both: z, the second, cannot be
   written while the binding lives, and can be after EndChild. *)
Definition pair := CallCases.descriptor [(ByBorrow,int_ty); (ByBorrow,int_ty)] (Scoped int_ty (Default false)).
Definition both main := graphs [(pair,4)] main [CallGraph.Eval (Atom (CopyInt (Via 0 []))) Hand].
Definition call2 := CallGraph.Eval (Call 0 [Lend x; Lend z]) (BindScoped (Store (Owner (1,[])) 1)).
Definition bound2 : list lj := [(child_of pair [Lend x; Lend z] 1,[RetireLocal 1])].
Definition evidence2 : list (list row8) := [[(4,entry_facts pair,[],no_names)]].
Definition both_good := both [call2; EndChild 2; put z 3; read z Give].
Definition both_bad := both [call2; put z 2; EndChild 3; read z Give].
Example two_origins :
  v11r both_good evidence2 (rows [(F0,[]); (F3,bound2); (F0,ended); (F0,ended)]) = true /\
  (forall a, CallCases.run both_good CallCases.never (store0 a) =
     Some (Done (int_val 9) [occupied (int_val a); empty_cells int_ty; occupied (int_val 9)] [])) /\
  v11r both_bad evidence2 (rows [(F0,[]); (F3,bound2); (F3,bound2); (F0,ended)]) = false /\ wrong both_bad.
Proof. vm_compute. repeat split; reflexivity. Qed.

(* A scoped callee that gives with Give, without freezing its origins,
   is rejected and goes wrong. validate10 knows no scoped call. *)
Definition plain_give := graphs [(copy,4)] [call; read y (Store z 2); EndChild 3; read z Give]
  [CallGraph.Eval (Atom (CopyInt (Via 0 []))) Give].
Example rejected :
  v11 plain_give main_rows = false /\ wrong plain_give /\
  validate10 good (fun _ => None) (fun _ => None) [] evidence 0 F0 main_rows int_ty F0 = false.
Proof. vm_compute. repeat split; reflexivity. Qed.

(* Hand freezes the origins during cleanup. A callee that lends x
   mutably and defers a write to it goes wrong when it hands its scoped
   result. Give goes wrong too. The hand-off check rejects the write. *)
Definition cleanup (k : sink) := [Open Exit.Block 5; Defer [Assign (Via 0 []) (Lit (int_val 5))] 6;
  CallGraph.Eval (Atom (CopyInt (Via 0 []))) k].
Definition mutcopy := CallCases.descriptor [(ByMut,int_ty)] (Scoped int_ty (Default false)).
Example frozen :
  wrong (graphs [(mutcopy,4)] [call; read y (Store z 2); EndChild 3; read z Give] (cleanup Hand)) /\
  wrong (graphs [(mutcopy,4)] [call; read y (Store z 2); EndChild 3; read z Give] (cleanup Give)) /\
  hand11 mutcopy [(LOpen Exit.Block, [Assign (Via 0 []) (Lit (int_val 5))])] no_names
    (entry_facts mutcopy) (CopyInt (Via 0 [])) = false.
Proof. split; [intro a; reflexivity|]. split; [intro a; reflexivity|]. vm_compute. reflexivity. Qed.
End Controls.

From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphCall GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphLoop
  GraphNames GraphIndex GraphPrivate GraphSelect GraphClosure GraphCapture GraphCallback.
From Core0 Require Core1 Core1Typing Effects Modular Live.
Import ListNotations Core1 Core2.
Import Effects Modular.
Import CallGraph.

(* Every state of a slice-4b frame keeps the frame's stack, and every
   program point it stands at is a row of the table. *)
Lemma inv9_shape g d rows P c gs stack give k F :
  inv9 g d rows P c gs stack give k F ->
  callers k = stack /\ forall pc, doing k = At pc -> exists G ls nm, In (pc,G,ls,nm) rows.
Proof.
  intros H. destruct H as [k F H| | | | |]; [destruct H| | | | |].
  all: split; [reflexivity|]; intros pc0 E; cbn [doing] in E; try discriminate E.
  all: try (match goal with mutb : bool |- _ => destruct mutb; discriminate E end).
  injection E as <-. eauto.
Qed.

Section Step.
Variables (g : CallGraph.program) (ifc : iface) (own : nat -> option (nat * nat))
  (ph : list (definition * nat)).

Lemma step_rel fif k k' : R g (inst g own ph) ifc k k' ->
  (forall pc, doing k' = At pc -> cbrow g ifc own ph fif pc = true) ->
  fcb g ifc fif (incoming (callers k)) ->
  eff_rel g (inst g own ph) ifc k' (decode g k) (decode (inst g own ph) k').
Proof.
  destruct k as [f st x], k' as [f' st' x']. intros [Hf [Hs Hx]] Rows Fc.
  cbn [here callers doing] in Hf, Hs, Hx, Rows, Fc. subst f' st'.
  destruct Hx as [e k e' k' H|v k k' H|d en ps args slots gs outer k d' en' k' Sg Ok Pl H|x Fr].
  - exact (compute_rel _ _ _ _ _ _ _ _ _ H).
  - exact (deliver_rel _ _ _ _ _ _ _ _ H).
  - apply gather_rel; [intros ? ? E; eapply inst_fun; exact E|exact Sg|exact Ok|exact Pl|exact H].
  - destruct x as [pc| | | | | | | | | | | | |];
      [apply (at_rel g ifc own ph f st pc fif); [apply Rows; reflexivity|exact Fc]|..].
    all: rewrite <- (free_same g (inst g own ph) eq_refl); [|exact Fr|intros ? ?; discriminate].
    all: apply eff_refl, free_conts; [exact Fr|intros ? ?; discriminate].
Qed.

Definition rows_cb fif (rows : list row8) :=
  forallb (fun r => let '(pc,_,_,_) := r in cbrow g ifc own ph fif pc) rows.

Lemma rows_cb_at fif rows pc G ls nm : rows_cb fif rows = true -> In (pc,G,ls,nm) rows ->
  cbrow g ifc own ph fif pc = true.
Proof. intros A In. exact (proj1 (forallb_forall _ _) A _ In). Qed.

(* The g-side frame invariant: states related to a slice-4b state of
   the instantiated graph, which stay in a frame with this interface. *)
Lemma lifted_stable d rows P c gs stack give post exit fif :
  fcb g ifc fif (incoming stack) -> rows_cb fif rows = true ->
  stable (inst g own ph) disj post exit (inv9 (inst g own ph) d rows P c gs stack give) ->
  stable g (D10 g ifc) post exit (lifted g (inst g own ph) ifc (inv9 (inst g own ph) d rows P c gs stack give)).
Proof.
  intros Fc Rows St k F [k' [Rk Ik]].
  destruct (inv9_shape _ _ _ _ _ _ _ _ _ _ Ik) as [Cs Ats].
  apply (lift g (inst g own ph) ifc _ post exit k' _ (decode (inst g own ph) k') F); [|exact Ik|exact (St _ _ Ik)].
  apply (step_rel fif); [exact Rk| |].
  - intros pc E. destruct (Ats pc E) as [G [ls [nm In]]]. exact (rows_cb_at _ _ _ _ _ _ Rows In).
  - destruct Rk as [_ [Hs _]]. rewrite Hs, Cs. exact Fc.
Qed.
End Step.

(* validated9_fn with its frame invariant exposed. *)
Lemma frame9_fn g d entry rows P c gs s tail :
  validate9_fn g d entry rows = true -> disjoint_grants gs -> inputs_ok P c d gs ->
  signature s = d -> grants s = gs -> compatible P s ->
  stable g disj impossible (result_at P s tail) (inv9 g d rows P c gs (s::tail) (give3_fn d)).
Proof.
  intros V Disj Inputs Sig Gr Compat. apply andb_true_iff in V as [Entry Nodes].
  - apply frame9_stable; [exact Inputs|exact Disj|exact Nodes| | |].
    + intros v G X ns Give. unfold give3_fn in Give.
      destruct (returns d) as [u| |] eqn:Ret; [|discriminate|discriminate]. apply shape_eqb_spec in Give.
      cbn [return_step]. rewrite Sig, Ret, Give, shape_eqb_refl. cbn [route checks].
      split; [cbn; rewrite length_app; lia|].
      replace (firstn (bottom (layout_of (frame8 d P c gs [] [] ns))) (P ++ G)) with P.
      * apply (Modular.ByValue P s tail u v); [now rewrite Sig|exact Give].
      * cbn. now rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r, firstn_all.
    + intros n fs G X ns Ok. unfold view_ok in Ok.
      destruct (returns d) as [u|m t o|] eqn:Ret; [discriminate| |discriminate].
      unfold compatible in Compat. rewrite Sig, Ret in Compat. destruct Compat as [[q Dst] InpC].
      rewrite Gr in InpC.
      destruct (callee_view P c d gs n fs m t o Inputs Ret) as [Sel [_ [_ Scope]]];
        [unfold view_ok; now rewrite Ret|].
      destruct (Scope (current (caller s))) as [D' Rs].
      cbn [return_step]. rewrite Dst, Sig, Ret. cbn [route checks]. rewrite Ret. cbn [handed].
      assert (Pre : firstn (bottom (layout_of (frame8 d P c gs [] [] ns))) (P ++ G) = P).
      { cbn. now rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r, firstn_all. }
      rewrite Pre, Gr.
      split; [cbn; rewrite length_app; lia|]. split; [exact InpC|]. split; [exact Sel|].
      exists D'. split; [exact Rs|].
      apply (Modular.ByView P s tail m t o n fs q D'); [now rewrite Sig|exact Dst|now rewrite Sig|].
      now rewrite Sig, Gr.
    + intros ls ns n fs Ok. unfold view_ok in Ok.
      destruct (returns d) as [u|m t o|] eqn:Ret; [discriminate| |discriminate].
      destruct (callee_view P c d gs n fs m t o Inputs Ret) as [_ [_ [[L Locks] _]]];
        [unfold view_ok; now rewrite Ret|].
      exists L. cbn [node_step]. rewrite Sig, Ret, Gr, Locks. reflexivity.
Qed.


Section Link.
Variables (g : CallGraph.program) (ifc : iface) (own : nat -> option (nat * nat))
  (ph : list (definition * nat)).
Local Notation "'g''" := (inst g own ph).

Theorem validated10_fn d entry rows :
  validate9_fn g' d entry rows = true -> rows_cb g ifc own ph (ifc entry) rows = true ->
  function_ok g (D10 g ifc) d entry.
Proof.
  intros V Cb P c gs s tail [Disj Dom] Inputs Sig Gr Compat.
  exists (lifted g g' ifc (inv9 g' d rows P c gs (s::tail) (give3_fn d))). split.
  - exists (Modular.entry d entry P c gs s tail). split; [split; [reflexivity|]; split; [reflexivity|]; now apply PFree|].
    apply andb_true_iff in V as [Entry _].
    apply E8. exact (SAt g' d rows P c gs (s::tail) (give3_fn d) entry _ [] no_names Live.empty
      (present8_in _ _ _ _ _ Entry) (nrel_empty _ _ _)).
  - apply (lifted_stable g ifc own ph d rows P c gs (s::tail) (give3_fn d) impossible
      (result_at P s tail) (ifc entry)); [|exact Cb|].
    + unfold cbdom in Dom. unfold fcb. exact Dom.
    + exact (frame9_fn g' d entry rows P c gs s tail V Disj Inputs Sig Gr Compat).
Qed.

Definition validate10 (evidence : list (list row8)) pc F0 main_rows t0 G0 :=
  Nat.eqb (length evidence) (length (CallGraph.functions g)) &&
  forallb (fun x => let '((d,entry),rows) := x in
             validate9_fn g' d entry rows && rows_cb g ifc own ph (ifc entry) rows)
    (combine (CallGraph.functions g) evidence) &&
  present8 main_rows pc F0 [] no_names &&
  forallb (node9_ok g' (main_d t0) main_rows (give3_main t0 G0)) main_rows &&
  rows_cb g ifc own ph None main_rows.

(* The gate theorem for this slice: an accepted table certifies the graph,
   including its callback nodes, for any choice of interfaces and stand-ins. *)
Theorem validated10_certified evidence pc F0 main_rows t0 G0 :
  validate10 evidence pc F0 main_rows t0 G0 = true ->
  certified g (spec_of t0 G0) pc F0.
Proof.
  unfold validate10. intro V. rewrite !andb_true_iff in V.
  destruct V as [[[[Len Fns] Entry] Nodes] Cb]. apply Nat.eqb_eq in Len.
  apply Modular.link with (D:=D10 g ifc).
  - intros d entry In.
    destruct (in_combine_left _ _ _ In (eq_sym Len)) as [rows Hr].
    pose proof (proj1 (forallb_forall _ _) Fns _ Hr) as V. cbn in V.
    apply andb_true_iff in V as [V C]. exact (validated10_fn d entry rows V C).
  - exists (lifted g g' ifc (inv9 g' (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0))). split.
    + exists (start pc). split; [split; [reflexivity|]; split; [reflexivity|]; now apply PFree|].
      apply E8. exact (SAt g' (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0) pc F0 [] no_names Live.empty
        (present8_in _ _ _ _ _ Entry) (nrel_empty _ _ _)).
    + apply (lifted_stable g ifc own ph (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0)
        (spec_of t0 G0) Modular.root None); [exact Logic.I|exact Cb|].
      apply frame9_stable; [apply main_inputs|intros [|i] ? ? ? _ E; discriminate|exact Nodes| | |].
      * intros v G X ns Give. apply andb_true_iff in Give as [St Fa].
        apply shape_eqb_spec in St. apply facts_eqb_spec in Fa.
        cbn [return_step route checks]. split; [exact St|exact Fa].
      * intros n fs G X ns Ok. discriminate.
      * intros ls ns n fs Ok. discriminate.
Qed.
End Link.

Module Controls.
(* x = 4. The receiver (function 0, PC 1) takes x exclusively as its
   capture and applies the callback with an owned 7. The target
   (function 1, PC 2) writes its owned argument through the capture and
   returns 9. The stand-in for the application is the target itself. *)
Definition x : place := (0,[]).
Definition F0 : facts := [Int true].
Definition store0 : store := [occupied (int_val 4)].
Definition def ps := Def ps (Owned int_ty) [] Skip1 (ReturnOwned (Atom (Lit unit_val))).
Definition recv := def [(ByMut,int_ty)].
Definition tgt := def [(ByMut,int_ty); (ByTake,int_ty)].
Definition graph n0 := CallGraph.Program [(recv,1); (tgt,2)] (nth_error [
  n0;
  ApplyCallback [TakeLiteral (int_val 7)] Give;
  Eval (Atom (CopyInt (Owner (1,[])))) (Store (Via 0 []) 3);
  Eval (Atom (Lit (int_val 9))) Give]) (fun _ => None).
Definition pass fn := PassCallback [1] 0 fn [Owner x] [] Give.
Definition ifc : iface := fun pc => if pc =? 1 then Some (1,parameters tgt,int_ty) else None.
Definition own (pc : nat) := if pc =? 1 then Some (1,1) else None.
Definition evidence : list (list row8) :=
  [[(1,entry_facts recv,[],no_names)];
   [(2,entry_facts tgt,[],no_names);(3,entry_facts tgt,[],no_names)]].
Definition main_rows : list row8 := [(0,F0,[],no_names)].
Definition v10 g := validate10 g ifc own [] evidence 0 F0 main_rows int_ty F0.

Example callback_accepted : v10 (graph (pass 1)) = true.
Proof. vm_compute. reflexivity. Qed.
Theorem callback_certified : certified (graph (pass 1)) (spec_of int_ty F0) 0 F0.
Proof.
  exact (validated10_certified (graph (pass 1)) ifc own [] evidence 0 F0 main_rows int_ty F0 callback_accepted).
Qed.
Example callback_runs : CallCases.run (graph (pass 1)) CallCases.never store0 =
  Some (Done (int_val 9) [occupied (int_val 7)] []).
Proof. vm_compute. reflexivity. Qed.

(* Same table. Passing the receiver as its own target, or entering the
   receiver by an ordinary call so that no callback is incoming, is
   rejected, and both graphs go wrong. *)
Example callback_boundaries :
  v10 (graph (pass 0)) = false /\
  CallCases.run (graph (pass 0)) CallCases.never store0 = Some Wrong /\
  v10 (graph (Eval (Call 0 [Lend (Owner x)]) Give)) = false /\
  CallCases.run (graph (Eval (Call 0 [Lend (Owner x)]) Give)) CallCases.never store0 = Some Wrong.
Proof. vm_compute. repeat split. Qed.

(* The slice-4b validator rejects callbacks. *)
Example callback_needs_slice4c : validate9 (graph (pass 1)) evidence 0 F0 main_rows int_ty F0 = false.
Proof. vm_compute. reflexivity. Qed.
End Controls.

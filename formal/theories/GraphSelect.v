From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphCall GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphLoop
  GraphNames GraphIndex GraphPrivate.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Origins Soundness Exit Panics
  Destruction CallCases.
Import ListNotations Core1 Core2.
Import Effects Modular.

Definition validate8_fn g d entry (rows : list row8) :=
  present8 rows entry (Core2Typing.entry_facts d) [] no_names && forallb (node8_ok g d rows (give3_fn d)) rows.

Theorem validated8_fn g d entry rows :
  validate8_fn g d entry rows = true -> function_ok g disj d entry.
Proof.
  intros V P c gs s tail Disj Inputs Sig Gr Compat. apply andb_true_iff in V as [Entry Nodes].
  exists (inv8 g d rows P c gs (s::tail) (give3_fn d)). split.
  - exact (SAt g d rows P c gs (s::tail) (give3_fn d) entry _ [] no_names Live.empty
      (present8_in _ _ _ _ _ Entry) (nrel_empty _ _ _)).
  - apply frame8_stable; [exact Inputs|exact Disj|exact Nodes| | |].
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

Definition validate8 (g : CallGraph.program) (evidence : list (list row8)) pc F0 main_rows t0 G0 :=
  Nat.eqb (length evidence) (length (CallGraph.functions g)) &&
  forallb (fun x => let '((d,entry),rows) := x in validate8_fn g d entry rows)
    (combine (CallGraph.functions g) evidence) &&
  present8 main_rows pc F0 [] no_names &&
  forallb (node8_ok g (main_d t0) main_rows (give3_main t0 G0)) main_rows.

(* The gate theorem for this slice: an accepted table certifies the graph. *)
Theorem validated8_certified g evidence pc F0 main_rows t0 G0 :
  validate8 g evidence pc F0 main_rows t0 G0 = true ->
  certified g (spec_of t0 G0) pc F0.
Proof.
  unfold validate8. intro V. rewrite !andb_true_iff in V.
  destruct V as [[[Len Fns] Entry] Nodes]. apply Nat.eqb_eq in Len.
  apply Modular.link with (D:=disj).
  - intros d entry In.
    destruct (in_combine_left _ _ _ In (eq_sym Len)) as [rows Hr].
    pose proof (proj1 (forallb_forall _ _) Fns _ Hr) as V. cbn in V.
    exact (validated8_fn g d entry rows V).
  - exists (inv8 g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0)). split.
    + exact (SAt g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0) pc F0 [] no_names Live.empty
        (present8_in _ _ _ _ _ Entry) (nrel_empty _ _ _)).
    + apply frame8_stable; [apply main_inputs|intros [|i] ? ? ? _ E; discriminate|exact Nodes| | |].
      * intros v G X ns Give. apply andb_true_iff in Give as [St Fa].
        apply shape_eqb_spec in St. apply facts_eqb_spec in Fa.
        cbn [return_step route checks]. split; [exact St|exact Fa].
      * intros n fs G X ns Ok. discriminate.
      * intros ls ns n fs Ok. discriminate.
Qed.

Module Controls.
(* One pair local x = (3,4). Facts stay fully initialized throughout. *)
Definition x : place := (0,[]).
Definition fld f : place := (0,[f]).
Definition pair := Record int_ty int_ty.
Definition F0 : facts := [mark true pair].
Definition store0 : store := [occupied (Record (int_val 3) (int_val 4))].
Definition lit z := Atom (Lit (int_val z)).
Definition graph nodes := CallGraph.Program [] (nth_error nodes) (fun _ => None).
Definition named0 : snm := sbind no_names 0 (Loc x) [Snd].

(* Bind element 1 of x to shared name 0, read it, release it, then write
   x.Fst and return x.Snd. With [late], the write comes before the release. *)
Definition shared (late : bool) := graph [
  CallGraph.Eval (lit 1) (IndexInto 0 x 1);
  CallGraph.Perform (Touch 0) 2;
  if late then CallGraph.Perform (Assign (Owner (fld Fst)) (Lit (int_val 9))) 3 else CallGraph.Perform (Last 0) 3;
  if late then CallGraph.Perform (Last 0) 4 else CallGraph.Perform (Assign (Owner (fld Fst)) (Lit (int_val 9))) 4;
  CallGraph.Eval (Atom (CopyInt (Owner (fld Snd)))) Give].
Definition shared_rows : list row8 :=
  [(0,F0,[],no_names);(1,F0,[],named0);(2,F0,[],named0);(3,F0,[],no_names);(4,F0,[],no_names)].

Example shared_accepted : validate8 (shared false) [] 0 F0 shared_rows int_ty F0 = true.
Proof. reflexivity. Qed.
Theorem shared_certified : certified (shared false) (spec_of int_ty F0) 0 F0.
Proof. exact (validated8_certified _ _ _ _ _ _ _ shared_accepted). Qed.
Example shared_runs : CallCases.run (shared false) CallCases.never store0 =
  Some (Done (int_val 4) [occupied (Record (int_val 9) (int_val 4))] []).
Proof. reflexivity. Qed.

(* Same table: writing x while the name is live is rejected, and the
   machine goes wrong, so no certificate exists for any postcondition. *)
Example shared_late_rejected : validate8 (shared true) [] 0 F0 shared_rows int_ty F0 = false.
Proof. reflexivity. Qed.
Example shared_late_runs : CallCases.run (shared true) CallCases.never store0 = Some Wrong.
Proof. reflexivity. Qed.
Theorem shared_late_uncertified post : ~ certified (shared true) post 0 F0.
Proof.
  intro C. assert (M : matches F0 store0) by (repeat constructor; intros _; eauto).
  exact (graph_safety _ _ _ _ C CallCases.never 80 store0 Wrong M shared_late_runs).
Qed.

(* The slice-3c validator does not accept indexing. *)
Example shared_needs_names :
  validate7 (shared false) [] 0 F0 (map (fun r => (fst (fst (fst r)), snd (fst (fst r)), snd (fst r))) shared_rows)
    int_ty F0 = false.
Proof. reflexivity. Qed.

(* Same table, one program point apart: while name 0 is live, reading it
   is accepted and writing x.Fst is rejected; the write goes wrong. *)
Definition shared_at (write : bool) := graph [
  CallGraph.Eval (lit 1) (IndexInto 0 x 1);
  if write then CallGraph.Perform (Assign (Owner (fld Fst)) (Lit (int_val 9))) 2 else CallGraph.Perform (Touch 0) 2;
  CallGraph.Perform (Last 0) 3;
  CallGraph.Eval (Atom (CopyInt (Owner (fld Snd)))) Give].
Definition shared_at_rows : list row8 :=
  [(0,F0,[],no_names);(1,F0,[],named0);(2,F0,[],named0);(3,F0,[],no_names)].
Example shared_protects :
  validate8 (shared_at false) [] 0 F0 shared_at_rows int_ty F0 = true /\
  validate8 (shared_at true) [] 0 F0 shared_at_rows int_ty F0 = false /\
  CallCases.run (shared_at true) CallCases.never store0 = Some Wrong.
Proof. repeat split. Qed.

(* Bind element 0 of x to private writer 0, write and read through it,
   release it, then return x.Fst. With [direct], node 2 reads x.Snd while
   the writer is live instead of reading through the writer. *)
Definition writer0 : snm := swriters no_names [Live.Writer 0 x [Fst]].
Definition private (direct : bool) := graph [
  CallGraph.Eval (lit 0) (IndexMut 0 x 1);
  CallGraph.Perform (SetMut 0 (int_val 5)) 2;
  if direct then CallGraph.Eval (Atom (CopyInt (Owner (fld Snd)))) (Ignore 3) else CallGraph.ReadMut 0 (Ignore 3);
  CallGraph.Perform (LastMut 0) 4;
  CallGraph.Eval (Atom (CopyInt (Owner (fld Fst)))) Give].
Definition private_rows : list row8 :=
  [(0,F0,[],no_names);(1,F0,[],writer0);(2,F0,[],writer0);(3,F0,[],writer0);(4,F0,[],no_names)].

Example private_accepted : validate8 (private false) [] 0 F0 private_rows int_ty F0 = true.
Proof. reflexivity. Qed.
Theorem private_certified : certified (private false) (spec_of int_ty F0) 0 F0.
Proof. exact (validated8_certified _ _ _ _ _ _ _ private_accepted). Qed.
Example private_runs : CallCases.run (private false) CallCases.never store0 =
  Some (Done (int_val 5) [occupied (Record (int_val 5) (int_val 4))] []).
Proof. reflexivity. Qed.
Example private_direct_rejected : validate8 (private true) [] 0 F0 private_rows int_ty F0 = false.
Proof. reflexivity. Qed.
Example private_direct_runs : CallCases.run (private true) CallCases.never store0 = Some Wrong.
Proof. reflexivity. Qed.

(* A literal index past the end is accepted: it panics, which is a
   defined outcome. A negative literal is rejected: the machine is stuck. *)
Definition at_index z := graph [CallGraph.Eval (lit z) (IndexInto 0 x 1); CallGraph.Eval (lit 7) Give].
Example index_bounds :
  validate8 (at_index 2) [] 0 F0 [(0,F0,[],no_names)] int_ty F0 = true /\
  CallCases.run (at_index 2) CallCases.never store0 = Some (Aborted (Panics.BadIndex 2 2) store0 []) /\
  validate8 (at_index (-1)) [] 0 F0 [(0,F0,[],no_names)] int_ty F0 = false /\
  CallCases.run (at_index (-1)) CallCases.never store0 = Some Wrong.
Proof. repeat split. Qed.

(* Indexing alone is outside the slice-3c validator. *)
Example index_needs_slice4 : validate7 (at_index 2) [] 0 F0 [(0,F0,[])] int_ty F0 = false.
Proof. reflexivity. Qed.
End Controls.

From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphCall GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphLoop
  GraphNames GraphIndex GraphPrivate GraphSelect GraphClosure.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Origins Soundness Exit Panics
  Destruction Captures CallCases.
Import ListNotations Core1 Core2.
Import Effects Modular.

Definition validate9_fn g d entry (rows : list row8) :=
  present8 rows entry (Core2Typing.entry_facts d) [] no_names && forallb (node9_ok g d rows (give3_fn d)) rows.

Theorem validated9_fn g d entry rows :
  validate9_fn g d entry rows = true -> function_ok g disj d entry.
Proof.
  intros V P c gs s tail Disj Inputs Sig Gr Compat. apply andb_true_iff in V as [Entry Nodes].
  exists (inv9 g d rows P c gs (s::tail) (give3_fn d)). split.
  - apply E8. exact (SAt g d rows P c gs (s::tail) (give3_fn d) entry _ [] no_names Live.empty
      (present8_in _ _ _ _ _ Entry) (nrel_empty _ _ _)).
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

Definition validate9 (g : CallGraph.program) (evidence : list (list row8)) pc F0 main_rows t0 G0 :=
  Nat.eqb (length evidence) (length (CallGraph.functions g)) &&
  forallb (fun x => let '((d,entry),rows) := x in validate9_fn g d entry rows)
    (combine (CallGraph.functions g) evidence) &&
  present8 main_rows pc F0 [] no_names &&
  forallb (node9_ok g (main_d t0) main_rows (give3_main t0 G0)) main_rows.

(* The gate theorem for this slice: an accepted table certifies the graph. *)
Theorem validated9_certified g evidence pc F0 main_rows t0 G0 :
  validate9 g evidence pc F0 main_rows t0 G0 = true ->
  certified g (spec_of t0 G0) pc F0.
Proof.
  unfold validate9. intro V. rewrite !andb_true_iff in V.
  destruct V as [[[Len Fns] Entry] Nodes]. apply Nat.eqb_eq in Len.
  apply Modular.link with (D:=disj).
  - intros d entry In.
    destruct (in_combine_left _ _ _ In (eq_sym Len)) as [rows Hr].
    pose proof (proj1 (forallb_forall _ _) Fns _ Hr) as V. cbn in V.
    exact (validated9_fn g d entry rows V).
  - exists (inv9 g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0)). split.
    + apply E8. exact (SAt g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0) pc F0 [] no_names Live.empty
        (present8_in _ _ _ _ _ Entry) (nrel_empty _ _ _)).
    + apply frame9_stable; [apply main_inputs|intros [|i] ? ? ? _ E; discriminate|exact Nodes| | |].
      * intros v G X ns Give. apply andb_true_iff in Give as [St Fa].
        apply shape_eqb_spec in St. apply facts_eqb_spec in Fa.
        cbn [return_step route checks]. split; [exact St|exact Fa].
      * intros n fs G X ns Ok. discriminate.
      * intros ls ns n fs Ok. discriminate.
Qed.

Module Controls.
(* Two integer locals x = 4 and y = 6. *)
Definition x : place := (0,[]).
Definition y : place := (1,[]).
Definition F0 : facts := [Int true; Int true].
Definition store0 : store := [occupied (int_val 4); occupied (int_val 6)].
Definition graph nodes := CallGraph.Program [] (nth_error nodes) (fun _ => None).
Definition rows : list row8 := [(0,F0,[],no_names);(1,F0,[],no_names)].

(* A closure capturing x with mode m sets it to 5 when called. The uses
   call it and then read [z] by its owner; finally x is returned. *)
Definition closure m z := graph [
  CallGraph.WithClosure [(m,x)] (Some (Captures.ChangeTo 0 [] 5)) [Captures.Call; Captures.ReadOwner z] 1;
  CallGraph.Eval (Atom (CopyInt (Owner x))) Give].

Example closure_accepted : validate9 (closure Exclusive y) [] 0 F0 rows int_ty F0 = true.
Proof. reflexivity. Qed.
Theorem closure_certified : certified (closure Exclusive y) (spec_of int_ty F0) 0 F0.
Proof. exact (validated9_certified _ _ _ _ _ _ _ closure_accepted). Qed.
Example closure_runs : CallCases.run (closure Exclusive y) CallCases.never store0 =
  Some (Done (int_val 5) [occupied (int_val 5); occupied (int_val 6)] []).
Proof. reflexivity. Qed.

(* Same table: reading x by its owner while it is captured exclusively,
   or capturing it shared for a body that writes it, is rejected, and
   both graphs go wrong. *)
Example closure_boundaries :
  validate9 (closure Exclusive x) [] 0 F0 rows int_ty F0 = false /\
  CallCases.run (closure Exclusive x) CallCases.never store0 = Some Wrong /\
  validate9 (closure Shared y) [] 0 F0 rows int_ty F0 = false /\
  CallCases.run (closure Shared y) CallCases.never store0 = Some Wrong.
Proof. repeat split. Qed.

(* Two captures: x exclusive is name 0 and y shared is name 1. Writing
   name 0 sets x; writing name 1 would need y exclusively. *)
Definition pair_closure n := graph [
  CallGraph.WithClosure [(Exclusive,x); (Shared,y)] (Some (Captures.ChangeTo n [] 5)) [Captures.Call] 1;
  CallGraph.Eval (Atom (CopyInt (Owner x))) Give].
Example capture_order :
  validate9 (pair_closure 0) [] 0 F0 rows int_ty F0 = true /\
  CallCases.run (pair_closure 0) CallCases.never store0 =
    Some (Done (int_val 5) [occupied (int_val 5); occupied (int_val 6)] []) /\
  validate9 (pair_closure 1) [] 0 F0 rows int_ty F0 = false /\
  CallCases.run (pair_closure 1) CallCases.never store0 = Some Wrong.
Proof. repeat split. Qed.

(* The slice-4a validator rejects closures. *)
Example closure_needs_slice4b : validate8 (closure Exclusive y) [] 0 F0 rows int_ty F0 = false.
Proof. reflexivity. Qed.
End Controls.

From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases LowerCore CoreBridge.
From Core0 Require Core1 Core1Typing Core2.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases LowerCore CoreBridge.

Definition test := Atom (CopyInt (Owner x)).
Definition set a z := Assign1 a (Atom (Lit (int_val z))).
Definition loop := While1 test (Borrow1 Exclusive (Owner x) (set via 0)).
Definition good := Seq1 loop (If1 test Skip1 (set (Owner x) 7)).
Definition bad := While1 test (Borrow1 Shared (Owner x) (set (Owner x) 0)).
Definition final_store : store := [occupied (int_val 7)].

(* An omitted rejection in an unselected arm must not look like a
   successful translation. A later extension can replace these tests. *)
Example unsupported_call : lower (If1 (Atom (Lit (int_val 1))) Skip1
  (Eval1 (Call 0 []))) = None.
Proof. reflexivity. Qed.
Example unsupported_view : lower (RefCall 0 [] Skip1) = None.
Proof. reflexivity. Qed.
Example empty_loop_back_edge : lower (While1 test Skip1) =
  Some (graph [halt;Eval test (Test 1 0)],1).
Proof. reflexivity. Qed.
Definition target := graph
  [halt;Eval test (Test 0 2);Eval (Atom (Lit (int_val 7))) (Store (Owner x) 0);
   Eval test (Test 6 1);FallTo 3;Eval (Atom (Lit (int_val 0))) (Store via 4);
   Borrow Exclusive (Owner x) 5].
Example emitted : lower good = Some (target,3).
Proof. reflexivity. Qed.

Lemma positive_run : exists cfg,
  Core2.reaches (CoreBridge.initial good CallCases.initial) cfg /\ advance cfg = Core2.Done final_store.
Proof.
  eexists. split.
  - repeat (eapply Core2.Step2; [reflexivity|]). apply Core2.Refl2.
  - reflexivity.
Qed.
Lemma negative_run : exists cfg,
  Core2.reaches (CoreBridge.initial bad CallCases.initial) cfg /\ advance cfg = Core2.Wrong.
Proof.
  eexists. split.
  - repeat (eapply Core2.Step2; [reflexivity|]). apply Core2.Refl2.
  - reflexivity.
Qed.
Example graph_result : eventually target (Done unit_val final_store []) (start 3) CallCases.initial.
Proof.
  destruct positive_run as [cfg [R D]]. eapply preserve_store; eassumption || exact emitted.
Qed.
Example no_bad_certificate : forall g pc Q, lower bad = Some (g,pc) ->
  ~ certified g Q pc full.
Proof.
  intros g pc Q L C. destruct negative_run as [cfg [R D]].
  pose proof (source_safety _ _ _ _ _ _ _ L C matches_initial R) as T.
  now rewrite D in T.
Qed.
Example bad_is_translated : exists g pc, lower bad = Some (g,pc).
Proof. eexists _,_. reflexivity. Qed.

(* One invariant at the generated loop header. Only the straight-line
   distance to that header or an exit is bounded. *)
Definition post v F := v = unit_val /\ F = full.
Fixpoint segment n k F :=
  match n with
  | 0 => False
  | S m => (k = start 3 /\ F = full) \/ checks post (segment m) (decode target k) F
  end.
Ltac walk :=
  repeat match goal with
  | |- segment (S ?m) ?k ?F =>
      first [solve [left; split; reflexivity] |
        right; let op := eval cbv in (decode target k) in
        change (checks post (segment m) op F); cbv beta iota zeta delta [checks]]
  end.
Ltac branch :=
  exists [],full,int_ty,full; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|];
  let z := fresh in let h := fresh in intros [z| |] h _; try discriminate; destruct z.
Ltac done := walk; literal (Unit tt : ty); walk; split; reflexivity.
Ltac iterate :=
  walk; ready_int; walk; literal int_ty; walk;
  exists [],full,full; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnRef_assign_mut; [reflexivity|exists (Int true); repeat split]]|]; walk.
Lemma header : checks post (segment 26) (decode target (start 3)) full.
Proof.
  let op := eval cbv in (decode target (start 3)) in
  change (checks post (segment 26) op full); cbv beta iota zeta delta [checks].
  walk. branch.
  - walk. branch.
    + walk. literal int_ty. walk. write_int. done.
    + done.
    + done.
  - iterate.
  - iterate.
Qed.
Example certified_target : certified target post 3 full.
Proof.
  exists (fun k F => exists n, segment n k F). split.
  - exists 1. left. auto.
  - intros k F [[|n] H]; [contradiction|]. destruct H as [[-> ->]|H].
    + eapply widen; [|exact header]. intros j G T. now exists 26.
    + eapply widen; [|exact H]. intros j G T. now exists n.
Qed.
Theorem safe_original : forall M cfg, matches full M ->
  Core2.reaches (CoreBridge.initial good M) cfg -> advance cfg <> Core2.Wrong.
Proof.
  intros M cfg H R E.
  pose proof (source_safety _ _ _ _ _ _ _ emitted certified_target H R) as T.
  now rewrite E in T.
Qed.

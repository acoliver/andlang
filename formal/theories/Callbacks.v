From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases.
From Core0 Require Core1 Core1Typing Core2 Core2Typing.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

Lemma listed_spec : forall body pc, listed body pc = true <-> In pc body.
Proof.
  intros. unfold listed. rewrite existsb_exists. split.
  - intros [n [H E]]. apply Nat.eqb_eq in E. now subst.
  - intro H. exists pc. now rewrite Nat.eqb_refl.
Qed.
Definition successor dst q :=
  match dst with Ignore p => q = p | Test y n => q = y \/ q = n | _ => False end.
Theorem receiver_closed : forall g count body entry,
  receiver_ok g count body entry = true ->
  In entry body /\ forall p, In p body ->
    (exists v, code g p = Some (Eval (Atom (Lit v)) Give)) \/
    exists args dst, code g p = Some (ApplyCallback args dst) /\
      Forall (fun a => callback_arg count a = true) args /\
      (forall q, successor dst q -> In q body).
Proof.
  intros g count body entry H. apply andb_true_iff in H as [A B].
  split; [now apply listed_spec|]. intros p P. rewrite forallb_forall in B.
  specialize (B p P). unfold receiver_node in B.
  destruct (code g p) as [op|]; [|discriminate].
  destruct op; try discriminate.
  - right. eexists _,_. split; [reflexivity|].
    apply andb_true_iff in B as [args_ok next]. split.
    + rewrite Forall_forall. now rewrite forallb_forall in args_ok.
    + intros q J. destruct dst; simpl in J,next; try contradiction.
      * subst. now apply listed_spec.
      * apply andb_true_iff in next. destruct J as [-> | ->]; apply listed_spec; tauto.
  - left. destruct e; try discriminate. destruct e; try discriminate.
    destruct dst; try discriminate. eexists. reflexivity.
Qed.
Lemma forwarded : forall n i, i < n -> nth_error (forward n) i = Some (Lend (Via i [])).
Proof.
  intros n i H. unfold forward. rewrite nth_error_map.
  rewrite (nth_error_nth' (seq 0 n) 0); [|now rewrite length_seq].
  rewrite seq_nth by assumption. reflexivity.
Qed.

(* The receiver calls its argument twice. Each invocation can use
   the capture. The updated caller store survives both frame pops. *)
Definition mut := descriptor [(ByMut,int_ty)] (Owned int_ty).
Definition shared := descriptor [(ByBorrow,int_ty)] (Owned int_ty).
Definition send fn := PassCallback [1;2] 0 fn [Owner x] [] Give.
Definition twice fn := Program [(mut,1);(mut,3);(mut,5)]
  (nth_error [send fn;ApplyCallback [] (Ignore 2);ApplyCallback [] Give;
    Perform (Assign via (Lit (int_val 9))) 4;Eval (Atom (CopyInt via)) Give;
    Eval (Atom (CopyInt via)) Give]) (fun _ => None).
Example writes_capture : run (twice 1) never initial =
  Some (Done (int_val 9) [occupied (int_val 9)] []).
Proof. reflexivity. Qed.
Example different_target : run (twice 2) never initial =
  Some (Done (int_val 4) initial []).
Proof. reflexivity. Qed.

Definition bad body op := Program [(mut,1);(mut,3)]
  (nth_error [PassCallback body 0 1 [Owner x] [] Give;op;
    Eval (Atom (CopyInt via)) Give;ret]) (fun _ => None).
Example hidden_capture : forall post, ~ certified
  (bad [1] (Eval (Atom (CopyInt via)) Give)) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example hidden_argument : forall post, ~ certified
  (bad [1] (ApplyCallback [Lend via] Give)) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example missing_successor : forall post, ~ certified
  (bad [1] (ApplyCallback [] (Ignore 2))) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example invented_continuation : forall post, ~ certified
  (graph [Eval (Atom (Lit (int_val 0))) (Carry 0 0 Give)]) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example no_ambient_callback : forall post, ~ certified
  (graph [ApplyCallback [] Give]) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Definition hole : facts := [Int false].
Ltac inputs :=
  split; [repeat constructor; simpl; auto|]; split; [constructor|];
  intros [|[|n]] pm t m H J; try discriminate; inversion H; subst;
  inversion J; subst; eexists; eexists;
  split; [reflexivity|]; split; [reflexivity|]; split; [reflexivity|];
  exists (Int true); repeat split.
Ltac enter :=
  split; [inputs|]; steps; split; [inputs|]; split; [exact Logic.I|];
  split; [constructor; [apply RelInt; discriminate|constructor]|]; steps.
Ltac finish_call :=
  exists (full++hole),hole,int_ty,hole; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|constructor]|]; intros ? _ ->; steps;
  exists (full++hole),hole,hole; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnRef_assign_mut; [reflexivity|exists (Int true); repeat split]]|]; steps;
  exists (full++hole),hole,int_ty,hole; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|];
  intros [z|u|a b] H _; try discriminate; steps; split; [repeat constructor|].
Example captured_checks : certified (twice 1) int_result 0 full.
Proof.
  apply finite_entry with (n:=64). steps. enter. enter. finish_call.
  clear H. rename z into old. steps. enter. finish_call. steps. split; [repeat constructor|]. steps. split; reflexivity.
Qed.

Definition mismatch := Program [(shared,1);(mut,2)]
  (nth_error [send 1;ApplyCallback [] Give;ret]) (fun _ => None).
Example cannot_upgrade_capture : forall post, ~ certified mismatch post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Definition live_conflict := Program [(mut,1);(mut,2)] (nth_error
  [Perform watch 3;ApplyCallback [] Give;ret;
   PassCallback [1] 0 1 [Owner x] [] (Ignore 4);Perform (Touch 0) 5;ret])
  (fun _ => None).
Example cannot_capture_live_owner : forall post, ~ certified live_conflict post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Definition aborting := Program [(mut,1);(mut,2)] (nth_error
  [Open Exit.Block 3;ApplyCallback [] Give;Perform Raise 5;
   Defer [Hook 9] 4;PassCallback [1] 0 1 [Owner x] [] Give;ret])
  (fun _ => None).
Example callback_abort : run aborting never initial =
  Some (Aborted Panics.Explicit (initial ++ [Int None;Int None]) []).
Proof. reflexivity. Qed.

Theorem no_private_operand : forall count args,
  forallb (callback_arg count) args = true ->
  forall i fs, In (Lend (Via i fs)) args -> count <= i.
Proof.
  intros count args H i fs A. rewrite forallb_forall in H.
  specialize (H _ A). simpl in H. now apply Nat.leb_le.
Qed.
Theorem callback_edge : forall g f s tail fn count dst args k,
  destination s = Carry fn count dst ->
  dispatch_node g f (s::tail) (ApplyCallback args k) =
  Next (State f (s::tail) (Compute (Call fn (forward count ++ args)) k)).
Proof. intros. unfold dispatch_node, incoming. rewrite H. reflexivity. Qed.

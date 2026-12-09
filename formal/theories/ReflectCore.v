From Stdlib Require Import List Arith Lia ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph LowerCore CoreBridge.
From Core0 Require Core1 Core2 Exit Live Semantics.
Import ListNotations Core1 Core2 Effects CallGraph.

(* Only sequence decomposition and resuming Next are silent. Charge
   both against syntax, so a loop cannot silently consume infinite steps. *)
Fixpoint weight s :=
  match s with Seq1 a b => 2 + weight a + weight b | _ => 1 end.
Fixpoint pending k :=
  match k with Core2.Next b t => 1 + weight b + pending t | _ => 0 end.
Definition rank c :=
  match c with Running _ _ _ _ (Run s k) _ => weight s + pending k | _ => 0 end.

Definition terminal r (out : outcome control) :=
  match r with
  | Core2.More _ => False
  | Core2.Wrong => Wrong = out
  | Core2.Done N => Done unit_val N [] = out
  end.
Definition finishes c out :=
  exists d, Core2.reaches c d /\ terminal (advance d) out.

Lemma prepend : forall c out,
  (match advance c with
   | Core2.More d => finishes d out
   | r => terminal r out
   end) -> finishes c out.
Proof.
  intros c out H. destruct (advance c) eqn:E.
  - destruct H as [d [R T]]. exists d. split; [eapply Step2; eassumption|exact T].
  - exists c. split; [constructor|now rewrite E].
  - exists c. split; [constructor|now rewrite E].
Qed.

Section Reflection.
Variable g : program.
Variable out : outcome control.
Definition seen n k M := observe (fun _ => false) (decode g) n k M [] = Some out.
Lemma peel : forall n k M, seen (S n) k M ->
  match execute (fun _ => false) (decode g k) M [] with
  | More N log j => observe (fun _ => false) (decode g) n j N log = Some out
  | r => r = out
  end.
Proof.
  intros n k M H. unfold seen in H. simpl in H.
  destruct (execute _ _ _ _); congruence.
Qed.

Ltac read_step n T :=
  destruct n as [|n]; [discriminate|]; apply peel in T;
  unfold decode at 1 in T; simpl in T;
  try match goal with E : code g ?p = Some _ |- _ => rewrite E in T; simpl in T end.
Ltac progress_to IH T :=
  eapply IH; [| |exact T]; [lia|].
Ltac resume_skip IH T :=
  progress_to IH T; eapply AtStmt; [constructor|eassumption].

Lemma reflect_run : forall n c k M, aligned g c k M -> seen n k M -> finishes c out.
Proof.
  induction n as [n IH] using lt_wf_ind.
  intros c. remember (rank c) as r. revert c Heqr.
  induction r as [r Silent] using lt_wf_ind.
  intros c E k M A T. apply prepend.
  destruct A as
    [M [gr locks] rs s k p q P K|M [gr locks] rs e u d U|M [gr locks] rs v u d U].
  - destruct P; simpl.
    + destruct K; simpl.
      * do 4 read_step n T. exact T.
      * eapply Silent; [|reflexivity| |exact T]; [simpl in *; lia|eapply AtStmt; eassumption].
      * do 2 read_step n T. resume_skip IH T.
    + read_step n T. progress_to IH T. apply AtExpr,Drop; assumption.
    + read_step n T. progress_to IH T. apply AtExpr,Put; assumption.
    + eapply Silent; [|reflexivity| |exact T].
      * simpl in *. lia.
      * eapply AtStmt; [eassumption|eapply Then; eassumption].
    + read_step n T. progress_to IH T. apply AtExpr. eapply Decide; eassumption.
    + read_step n T. progress_to IH T. apply AtExpr. eapply AgainAt; eassumption.
    + read_step n T.
      destruct (authorize _ _ _ _) as [[root via]|]; simpl in *; try exact T.
      destruct (Semantics.load M root); simpl in *; try exact T.
      progress_to IH T. eapply AtStmt; [eassumption|eapply LeaveScope; eassumption].
  - simpl. read_step n T. destruct (atom_eval _ _ _ _) as [[v N]|]; simpl in *; try exact T.
    progress_to IH T. now apply AtValue.
  - destruct U; simpl.
    + read_step n T. resume_skip IH T.
    + read_step n T. destruct (assign_value _ _ _ _ _); simpl in *; try exact T.
      resume_skip IH T.
    + destruct v; read_step n T; try exact T. destruct (Z.eqb _ _); simpl in *;
        progress_to IH T; eapply AtStmt; eassumption.
    + destruct v; read_step n T; try exact T. destruct (Z.eqb _ _); simpl in *.
      * resume_skip IH T.
      * progress_to IH T. eapply AtStmt; [eassumption|]. eapply Then; [eapply Loop; eassumption|assumption].
Qed.
End Reflection.

Theorem exact_outcomes : forall s g pc M out, lower s = Some (g,pc) ->
  (eventually g out (start pc) M <-> finishes (CoreBridge.initial s M) out).
Proof.
  intros s g pc M out L. split.
  - intros [n T]. destruct (layout_ok _ _ _ L) as [stop body].
    eapply reflect_run; [|exact T]. eapply AtStmt; [exact body|now constructor].
  - intros [d [R T]]. eapply simulate; [exact L|exact R|].
    destruct (advance d); [contradiction|exact T|exact T].
Qed.

(* A single None says only that fuel ran out. All budgets are needed. *)
Corollary no_terminal : forall s g pc M, lower s = Some (g,pc) ->
  ((forall n, observe (fun _ => false) (decode g) n (start pc) M [] = None) <->
   (forall out, ~ finishes (CoreBridge.initial s M) out)).
Proof.
  intros s g pc M L. split.
  - intros H out F. apply (exact_outcomes _ _ _ _ _ L) in F.
    destruct F as [n T]. rewrite H in T. discriminate.
  - intros H n. destruct (observe _ _ _ _ _ _) as [out|] eqn:T; [|reflexivity].
    exfalso. apply (H out), (exact_outcomes _ _ _ _ _ L). now exists n.
Qed.

(* An empty loop body becomes a direct back edge. The source repeatedly
   resumes Next, but each test still takes three graph steps. *)
Definition spin := While1 (Atom (Lit (int_val 1))) (Seq1 Skip1 Skip1).
Definition spinning :=
  Program [] (nth_error [halt; Eval (Atom (Lit (int_val 1))) (Test 1 0)]) (fun _ => None).
Example spin_lower : lower spin = Some (spinning,1).
Proof. reflexivity. Qed.
Example spin_forever : forall M out, ~ finishes (CoreBridge.initial spin M) out.
Proof.
  intro M. apply (no_terminal _ _ _ _ spin_lower).
  induction n as [n IH] using lt_wf_ind.
  destruct n as [|[|[|n]]]; try reflexivity.
  apply (IH n). lia.
Qed.

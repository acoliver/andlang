From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph LowerCore.
From Core0 Require Core1 Core2 Exit Live Semantics.
Import ListNotations Core1 Core2 Effects CallGraph.

Section Simulation.
Variable g : program.
Inductive resume : kont -> list region -> nat -> Prop :=
| End : forall p, code g p = Some halt -> resume Stop [] p
| Then : forall b k rs p q, placed g b p q -> resume k rs q ->
    resume (Core2.Next b k) rs p
| LeaveScope : forall outer k rs p q,
    code g p = Some (FallTo q) -> resume k rs q ->
    resume (EndScope outer k) (Region Exit.Block outer []::rs) p.
Inductive consumes : list region -> consumer -> sink -> Prop :=
| Drop : forall rs k q, resume k rs q -> consumes rs (Discard k) (Ignore q)
| Put : forall rs k q a, resume k rs q -> consumes rs (ToPlace a k) (Store a q)
| Decide : forall rs k a b y n q, placed g a y q -> placed g b n q ->
    resume k rs q -> consumes rs (Choose a b k) (Test y n)
| AgainAt : forall rs k e b p y q, code g p = Some (Eval (Atom e) (Test y q)) ->
    placed g b y p -> resume k rs q ->
    consumes rs (Repeat (Atom e) b k) (Test y q).

Definition state C rs ph := State (Frame main_layout C rs Live.empty) [] ph.
Definition src M C c := Running [] M main_layout C c [].
Inductive aligned : config -> control -> store -> Prop :=
| AtStmt : forall M C rs s k p q, placed g s p q -> resume k rs q ->
    aligned (src M C (Run s k)) (state C rs (At p)) M
| AtExpr : forall M C rs e u d, consumes rs u d ->
    aligned (src M C (Core2.Compute (Atom e) u)) (state C rs (Compute (Atom e) d)) M
| AtValue : forall M C rs v u d, consumes rs u d ->
    aligned (src M C (Core2.Deliver v u)) (state C rs (Deliver v d)) M.

Variable out : outcome control.
Definition eventually k M :=
  exists fuel, observe (fun _ => false) (decode g) fuel k M [] = Some out.
Definition follows cfg := forall k M, aligned cfg k M -> eventually k M.
Definition after r :=
  match r with
  | Core2.More cfg => follows cfg
  | Core2.Wrong => Wrong = out
  | Core2.Done M => Done unit_val M [] = out
  end.
Lemma one : forall k M,
  (match execute (fun _ => false) (decode g k) M [] with
   | More N log j => log = [] /\ eventually j N
   | terminal => terminal = out
   end) ->
  eventually k M.
Proof.
  intros k M H. unfold eventually in *.
  destruct (execute _ _ _ _) eqn:E.
  - exists 1. simpl. now rewrite E,H.
  - destruct H as [-> [n T]].
    exists (S n). simpl. now rewrite E.
  - exists 1. simpl. now rewrite E,H.
  - exists 1. simpl. now rewrite E,H.
Qed.

Ltac tick :=
  apply one; try unfold state; unfold decode; simpl;
  try match goal with E : code g ?p = Some _ |- context [code g ?p] => rewrite E; simpl end;
  try (split; [reflexivity|]).
Ltac skip_to H := eapply H; eapply AtStmt; [constructor|eassumption].
Lemma backward : forall cfg, after (advance cfg) -> follows cfg.
Proof.
  intros cfg H k M A. destruct A as
    [M [gr locks] rs s k p q P K|M [gr locks] rs e u d U|M [gr locks] rs v u d U].
  - destruct P; simpl in H.
    + destruct K; simpl in H.
      * tick. tick. tick. tick. exact H.
      * eapply H. eapply AtStmt; eassumption.
      * tick. tick. skip_to H.
    + tick. eapply H. apply AtExpr,Drop; assumption.
    + tick. eapply H. apply AtExpr,Put; assumption.
    + eapply H. eapply AtStmt; [eassumption|eapply Then; eassumption].
    + tick. eapply H. apply AtExpr. eapply Decide; eassumption.
    + tick. eapply H. apply AtExpr. eapply AgainAt; eassumption.
    + tick.
      destruct (authorize _ _ _ _) as [[root via]|] eqn:B; simpl in *; try exact H.
      destruct (Semantics.load M root); simpl in *; try exact H.
            split; [reflexivity|]. eapply H. eapply AtStmt; [eassumption|eapply LeaveScope; eassumption].
  - simpl in H. tick. destruct (atom_eval _ _ _ _) as [[v N]|]; simpl in *; try exact H.
    split; [reflexivity|]. eapply H. now apply AtValue.
  - destruct U; simpl in H.
    + tick. skip_to H.
    + tick. destruct (assign_value _ _ _ _ _); simpl in *; try exact H.
      split; [reflexivity|]. skip_to H.
    + destruct v; tick; try exact H. destruct (Z.eqb _ _) eqn:E; simpl in *;
        eapply H; eapply AtStmt; eassumption.
    + destruct v; tick; try exact H. destruct (Z.eqb _ _) eqn:E; simpl in *.
      * skip_to H.
      * eapply H. eapply AtStmt; [eassumption|]. eapply Then; [eapply Loop; eassumption|assumption].
Qed.
End Simulation.

(* No bound on source steps. Sequence and Skip may cost zero graph
   steps. Graph scope exit and the final unit result take extra steps. *)
Definition initial s M := Core2.start (Core2.Program [] s) M.
Theorem simulate : forall s g pc M cfg out,
  lower s = Some (g,pc) -> Core2.reaches (initial s M) cfg ->
  after g out (advance cfg) -> eventually g out (start pc) M.
Proof.
  intros s g pc M cfg out L R A.
  assert (B : forall c d, Core2.reaches c d -> after g out (advance d) -> follows g out c).
  { intros c d H. induction H as [c|c u d E _ IH]; intro T.
    - now apply backward.
    - apply backward. unfold Core2.step in E. rewrite E. exact (IH T). }
  destruct (layout_ok _ _ _ L) as [stop body].
  eapply (B _ _ R A). eapply AtStmt; [exact body|now constructor].
Qed.
Corollary preserve_failure : forall s g pc M cfg,
  lower s = Some (g,pc) -> Core2.reaches (initial s M) cfg -> advance cfg = Core2.Wrong ->
  eventually g Wrong (start pc) M.
Proof. intros. eapply simulate; [eassumption|eassumption|]. rewrite H1. reflexivity. Qed.
Corollary preserve_store : forall s g pc M cfg N,
  lower s = Some (g,pc) -> Core2.reaches (initial s M) cfg -> advance cfg = Core2.Done N ->
  eventually g (Done unit_val N []) (start pc) M.
Proof. intros. eapply simulate; [eassumption|eassumption|]. rewrite H1. reflexivity. Qed.

(* A graph certificate now has a consequence about the original Core2
   transition system, including on runs that never terminate. *)
Theorem source_safety : forall s g pc post F M cfg,
  lower s = Some (g,pc) -> certified g post pc F -> matches F M ->
  Core2.reaches (initial s M) cfg ->
  match advance cfg with
  | Core2.Wrong => False
  | Core2.Done N => exists G, matches G N /\ post unit_val G
  | Core2.More _ => True
  end.
Proof.
  intros s g pc post F M cfg L C H R. destruct (advance cfg) eqn:E.
  - exact Logic.I.
  - destruct (preserve_store _ _ _ _ _ _ L R E) as [n T].
    exact (graph_safety _ _ _ _ C _ n _ _ H T).
  - destruct (preserve_failure _ _ _ _ _ L R E) as [n T].
    exact (graph_safety _ _ _ _ C _ n _ _ H T).
Qed.

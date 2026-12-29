(* OgRejected checks the tables printed by the compiler. Here the three
   graphs alone force rejection by validate10. Both successors of a Test
   are required even when a stand-in for an operator returns a constant.
   A required path need not be a concrete execution. These proofs do not
   establish source lowering or equivalence with the Andlang port. *)
From Stdlib Require Import List Bool Arith.
From Core0 Require Import CallGraph GraphCheck GraphIndex GraphCallback GraphCapture GraphApply.
From Core0 Require OgMoved OgBranchMoved OgLoopMoved.
Import ListNotations.

(* Every original function must have a checked table, regardless of the
   top-level request or any stand-ins appended by callback evidence. *)
Definition rejected g :=
  forall ifc own ph evidence pc start main_rows result after,
    validate10 g ifc own ph evidence pc start main_rows result after = false.

Lemma bad_frame g fn :
  (forall own ph rows,
    match nth_error (CallGraph.functions g) fn with
    | Some (d,entry) => validate9_fn (inst g own ph) d entry rows = false
    | None => False
    end) -> rejected g.
Proof.
  intros Bad ifc own ph evidence pc start main_rows result after.
  apply not_true_is_false. unfold validate10. rewrite !andb_true_iff.
  intros [[[[Len Fns] _] _] _]. apply Nat.eqb_eq in Len.
  destruct (nth_error (CallGraph.functions g) fn) as [[d entry]|] eqn:E.
  - destruct (in_combine_left _ _ _ (nth_error_In _ _ E) (eq_sym Len)) as [rows Hr].
    pose proof (proj1 (forallb_forall _ _) Fns _ Hr) as V.
    apply andb_true_iff in V as [V _].
    rewrite (Bad own ph rows) in V. discriminate.
  - exact (Bad own ph nil).
Qed.

(* Follow the required successor of a straight-line row. At a Test,
   take the first of the two mandatory successors. *)
Lemma first_needed (a b : bool) : (if a then b else false) = true -> a = true.
Proof. destruct a; auto. Qed.

Local Ltac follow Nodes H :=
  apply present8_in in H;
  apply Nodes in H;
  cbv -[present8] in H;
  repeat lazymatch type of H with
  | (if ?a then ?b else false) = true => apply (first_needed a b) in H
  end.

(* In each generated graph function 1 is the source main. Begin at its
   required entry row, never consulting the compiler's proposed table. *)
Local Ltac reject_path pcs :=
  let V := fresh "V" in let H := fresh "H" in let Nodes := fresh "Nodes" in
  apply (bad_frame _ 1); intros own ph rows;
  apply not_true_is_false; intro V; apply andb_true_iff in V as [H Nodes];
  rewrite forallb_forall in Nodes;
  cbv -[present8] in H;
  let rec walk path :=
    lazymatch path with
    | [] => change (false = true) in H; discriminate H
    | ?pc :: ?rest =>
      lazymatch type of H with
      | present8 _ pc _ _ _ = true => follow Nodes H; walk rest
      end
    end in walk pcs.

(* The second move follows the first unconditionally. *)
Theorem moved : rejected OgMoved.g.
Proof. reject_path [3;4;5;6;7;8;9]. Qed.

(* Take the arm that consumes p at 10 before the join at 12. *)
Theorem branch_moved : rejected OgBranchMoved.g.
Proof. reject_path [3;4;5;6;7;8;9;10;11;12]. Qed.

(* Follow the back edge to 8 and reach 11 again, this time without p. *)
Theorem loop_moved : rejected OgLoopMoved.g.
Proof. reject_path [3;4;5;6;7;8;9;10;11;12;13;8;9;10;11]. Qed.

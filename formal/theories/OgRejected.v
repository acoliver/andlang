(* Where each generated negative oracle is rejected. OgMoved.v,
   OgBranchMoved.v and OgLoopMoved.v assert that validate10 rejects the
   candidate's tables. Here, in the rejected frame, every row passes the
   validator's node check (its successors present) except at the program
   point of the offending move, where some row fails it. So the rejection
   is located at that node, not at a table left incomplete elsewhere. *)
From Stdlib Require Import List Arith Bool.
From Core0 Require Import CallGraph GraphIndex GraphForward GraphClosure GraphCallback.
From Core0 Require OgMoved OgBranchMoved OgLoopMoved.
Import ListNotations.

Definition at_pc pc (r : row8) := Nat.eqb (fst (fst (fst r))) pc.
Definition only_at g own ph (evidence : list (list row8)) fn pc :=
  match nth_error (CallGraph.functions g) fn, nth_error evidence fn with
  | Some (d,_), Some rows =>
      let ok := node9_ok (inst g own ph) d rows (give3_fn d) in
      forallb (fun r => at_pc pc r || ok r) rows && existsb (fun r => at_pc pc r && negb (ok r)) rows
  | _, _ => false
  end.

(* `eat(take p)` a second time, at PC 9 of main. *)
Example moved : only_at OgMoved.g OgMoved.own OgMoved.ph OgMoved.evidence 1 9 = true.
Proof. vm_compute. reflexivity. Qed.
(* `eat(take p)` after the branch that may have moved p, at PC 12. *)
Example branch_moved :
  only_at OgBranchMoved.g OgBranchMoved.own OgBranchMoved.ph OgBranchMoved.evidence 1 12 = true.
Proof. vm_compute. reflexivity. Qed.
(* `eat(take p)` in the loop body, at PC 11, once p is moved. *)
Example loop_moved :
  only_at OgLoopMoved.g OgLoopMoved.own OgLoopMoved.ph OgLoopMoved.evidence 1 11 = true.
Proof. vm_compute. reflexivity. Qed.

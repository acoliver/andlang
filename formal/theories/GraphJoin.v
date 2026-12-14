From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory Typing CallGraph GraphCheck GraphForward
  GraphScope GraphNames GraphIndex GraphClosure GraphCallback GraphApply.
From Core0 Require Core1 Core2 Exit CallCases Effects Destruction.
Import ListNotations Core1 Core2 CallGraph.

(* Gate 3 worklist control. Both arms reach PC 4 with the same slot
   facts, region and names. Only the job to run on exit distinguishes
   them. After cleanup they share a single row at PC 5. *)
Definition graph a b := CallGraph.Program [] (nth_error [
  Open Exit.Block 1;
  Eval (Atom (CopyInt (Owner (0,[])))) (Test 2 3);
  Defer [Hook a] 4;
  Defer [Hook b] 4;
  FallTo 5;
  Eval (Atom (Lit (int_val 9))) Give]) (fun _ => None).

Definition F : facts := [Int true].
Definition outside pc : row8 := (pc,F,[],no_names).
Definition inside pc js : row8 := (pc,F,[(LOpen Exit.Block,js)],no_names).
Definition pending n := inside 4 [Hook n].

(* Neither order nor extra rows can compensate for a missing alternative.
   Leave even the callback evidence arbitrary. *)
Theorem both_required a b ifc own ph evidence rows :
  validate10 (graph a b) ifc own ph evidence 0 F rows int_ty F = true ->
  In (pending a) rows /\ In (pending b) rows.
Proof.
  unfold validate10. rewrite !andb_true_iff. intros [[[_ Entry] Nodes] _].
  rewrite forallb_forall in Nodes.
  pose proof (Nodes (outside 0) (present8_in _ _ _ _ _ Entry)) as Start.
  change (present8 rows 1 F [(LOpen Exit.Block,[])] no_names || false = true) in Start.
  rewrite orb_false_r in Start.
  pose proof (Nodes (inside 1 []) (present8_in _ _ _ _ _ Start)) as TestRow.
  change (present8 rows 2 F [(LOpen Exit.Block,[])] no_names &&
          present8 rows 3 F [(LOpen Exit.Block,[])] no_names || false = true) in TestRow.
  rewrite orb_false_r, andb_true_iff in TestRow. destruct TestRow as [Yes No].
  pose proof (Nodes (inside 2 []) (present8_in _ _ _ _ _ Yes)) as Left.
  pose proof (Nodes (inside 3 []) (present8_in _ _ _ _ _ No)) as Right.
  change (present8 rows 4 F [(LOpen Exit.Block,[Hook a])] no_names || false = true) in Left.
  change (present8 rows 4 F [(LOpen Exit.Block,[Hook b])] no_names || false = true) in Right.
  rewrite orb_false_r in Left, Right.
  split; [exact (present8_in _ _ _ _ _ Left)|exact (present8_in _ _ _ _ _ Right)].
Qed.

Definition table joins :=
  [outside 0; inside 1 []; inside 2 []; inside 3 []] ++ joins ++ [outside 5].
Definition check a b joins := validate10 (graph a b) (fun _ => None) (fun _ => None)
  [] [] 0 F (table joins) int_ty F.

Example distinct_jobs :
  check 1 2 [pending 1; pending 2] = true /\
  check 1 2 [pending 2; pending 1] = true /\
  check 1 2 [pending 1] = false /\
  check 1 2 [pending 2] = false /\
  check 1 2 [pending 1; pending 1] = false /\
  check 1 2 [inside 4 [Hook 1; Hook 2]] = false.
Proof. repeat split. Qed.

Example identical_jobs : check 1 1 [pending 1] = true.
Proof. reflexivity. Qed.

Example branch_traces :
  CallCases.run (graph 1 2) CallCases.never [Int (Some 1%Z)] =
    Some (Effects.Done (int_val 9) [Int (Some 1%Z)] [Destruction.User 1]) /\
  CallCases.run (graph 1 2) CallCases.never [Int (Some 0%Z)] =
    Some (Effects.Done (int_val 9) [Int (Some 0%Z)] [Destruction.User 2]).
Proof. split; reflexivity. Qed.

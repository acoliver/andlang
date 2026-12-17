From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases Modular Modules.
From Core0 Require Core1 Core1Typing Core2 Core2Typing.
Import ListNotations Core1 Core2 Effects CallGraph CallCases Modular Modules.

(* A comparator over truth values (zero is false). The receiver calls
   it twice with different arguments. Its proof uses only the callback
   signature and the incoming target, never the comparator body. *)
Definition binary := descriptor [(ByTake,int_ty);(ByTake,int_ty)] (Owned int_ty).
Definition args a b := [TakeLiteral (int_val a);TakeLiteral (int_val b)].
Definition test i y n := CallGraph.Eval (Atom (CopyInt (Owner (i,[])))) (Test y n).
Definition answer z := CallGraph.Eval (Atom (Lit (int_val z))) Give.
Definition compare_graph a b := Program [(plain,1);(binary,3)] (nth_error
  [PassCallback [1;2] 0 1 [] [] Give;
   ApplyCallback (args 1 1) (Ignore 2);ApplyCallback (args a b) Give;
   test 0 4 5;test 1 6 7;test 1 8 6;answer 0;answer 1;answer (-1)])
  (fun _ => None).
Definition admits_call : domain := fun _ pc P c gs cb =>
  P = [] /\ c = empty_scope /\
  if Nat.eqb pc 1 then gs = [] /\ cb = Some (1,0) else gs = [None;None].
Definition both : facts := [Int true;Int true].
Ltac read_arg :=
  exists [],both,int_ty,both; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|];
  let v := fresh in let h := fresh in let z := fresh in
  intros v h _; destruct (int_form v h) as [z ->]; destruct z.
Ltac return_int :=
  parts; lit (@nil (tree bit)) both; parts;
  split; [apply Nat.le_0_l|eapply ByValue; reflexivity].
Lemma comparator : forall a b, function_ok (compare_graph a b) admits_call binary 3.
Proof.
  intros a b P c gs [f d G dst] tail [-> [-> E]] _ S T _.
  simpl in E,S,T. subst. straight 18. parts.
  read_arg; parts; read_arg; return_int.
Qed.
Lemma binary_inputs : Core2Typing.inputs_ok [] empty_scope binary [None;None].
Proof.
  split; [constructor|]. split; [constructor|].
  intros [|[|[|n]]] pm t m H J; try discriminate; inversion H; subst; discriminate.
Qed.
Ltac empty_literal := lit (@nil (tree bit)) (@nil (tree bit)).
Ltac send_two :=
  parts; split; [exact binary_inputs|]; parts; empty_literal; parts; empty_literal; parts;
  split; [exact binary_inputs|]; split; [exact Logic.I|];
  split; [constructor; [apply RelInt; intros _; eauto|
    constructor; [apply RelInt; intros _; eauto|constructor]]|];
  exists 3; eexists; eexists;
  split; [right; now left|]; split; [repeat split; reflexivity|];
  split; [exact binary_inputs|]; split; [shelve|]; split; [shelve|];
  split; [reflexivity|]; split; [reflexivity|]; split; [exact Logic.I|];
  unfold sub; resume.
Lemma receiver : forall a b, function_ok (compare_graph a b) admits_call plain 1.
Proof.
  intros a b P c gs [f d G dst] tail [-> [-> [-> E]]] _ S T _.
  simpl in S,T. subst. destruct dst; try discriminate. inversion E; subst.
  straight 40. send_two. send_two. parts.
  split; [constructor|eapply ByValue; reflexivity].
Unshelve. all: reflexivity.
Qed.
Theorem linked_comparator : forall a b, certified (compare_graph a b) output 0 [].
Proof.
  intros. apply link with (D:=admits_call).
  - intros d pc [E|[E|[]]]; inversion E; subst; [apply receiver|apply comparator].
  - straight 16. parts. split; [exact no_inputs|]. parts.
    split; [exact no_inputs|]. split; [exact Logic.I|]. split; [constructor|].
    exists 1,(Saved (here (start 0)) plain [] (Carry 1 0 Give)),[].
    split; [now left|]. split; [repeat split|]. split; [exact no_inputs|].
    split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
    split; [reflexivity|]. split; [exact Logic.I|]. intros k F R. destruct R as [t v H T|m t o n fs q c H B U V|t3 o3 n3 ns3 u3 v3 x3 q3 c3 H]; try discriminate. inversion H; subst.
    parts. split; congruence.
Qed.
Example compare_less : run (compare_graph 0 1) never [] = Some (Done (int_val (-1)) [] []).
Proof. reflexivity. Qed.
Example compare_equal : run (compare_graph 1 1) never [] = Some (Done (int_val 0) [] []).
Proof. reflexivity. Qed.
Example compare_greater : run (compare_graph 1 0) never [] = Some (Done (int_val 1) [] []).
Proof. reflexivity. Qed.

Theorem comparison_result : forall a b,
  run (compare_graph a b) never [] =
    Some (Done (int_val (if Z.eqb a 0 then (if Z.eqb b 0 then 0 else -1)
                         else (if Z.eqb b 0 then 1 else 0))) [] []).
Proof. intros [|a|a] [|b|b]; reflexivity. Qed.

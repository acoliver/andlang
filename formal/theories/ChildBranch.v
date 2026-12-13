From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases ChildLast.
From Core0 Require Core1 Core1Typing Core2.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases ChildLast.

(* The receiver is Via 0 before the lexical borrow and Via 1 inside it.
   Only a release edge leaves the child name vacant at the join. *)
Definition receiver yes no final_value :=
  Def [(ByMut,int_ty)] (Owned int_ty) []
    (Seq1 (Borrow1 Exclusive via
             (If1 (read via) (assign via yes) (assign via no)))
          (assign via final_value))
    (ReturnOwned (read via)).
Definition lexical yes no b :=
  Core2.Program [receiver yes no b] (Eval1 (Call 0 [lend])).

Definition edge (release : bool) :=
  if release then EndChild 7 else Perform (Assert true) 7.
Definition branch yes no b nonzero zero :=
  Program [(receiver yes no b,1)] (nth_error
    [Eval (Call 0 [lend]) Give;
     Borrow Exclusive via 2;
     Eval (read via) (Test 3 5);
     Perform (put_int via yes) 4;
     edge nonzero;
     Perform (put_int via no) 6;
     edge zero;
     Perform (put_int parent b) 8;
     Eval (read parent) Give])
    (fun _ => None).

(* Both successors must type-check. The child uses grant chain [1;0];
   the joined write and return each need the original receiver [0]. *)
Local Ltac read_via path :=
  exists full,[Int false],int_ty,[Int false];
  split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read with (p:=x) (via:=path);
    reflexivity]|].
Local Ltac arm a b :=
  steps; number a; steps; write_via [1;0]; steps;
  number b; steps; write_via [0]; steps; read_via [0];
  intros [w|u|l r] Shape _; try discriminate;
  steps; split; [simpl; auto|]; steps; split; auto.

Theorem branch_certified yes no b :
  certified (branch yes no b true true) int_result 0 full.
Proof.
  apply finite_entry with (n:=64). steps.
  split; [exact view_inputs|]. steps.
  split; [exact view_inputs|]. split; [exact Logic.I|].
  split; [repeat constructor; discriminate|]. steps. ready_int. steps.
  read_via [1;0]. intros [z|u|l r] T _; try discriminate.
  destruct z; [arm no b|arm yes b|arm yes b].
Qed.

Theorem outcomes yes no b nonzero zero z fails :
  let M := [occupied (int_val z)] in
  let N := [occupied (int_val b)] in
  drive 80 (Core2.start (lexical yes no b) M) = Some (Core2.Done N) /\
  run (branch yes no b nonzero zero) fails M =
    Some (if (if Z.eqb z 0 then zero else nonzero)
          then Done (int_val b) N [] else Wrong).
Proof. destruct z, nonzero, zero; split; reflexivity. Qed.

Lemma integer_matches z : matches full [occupied (int_val z)].
Proof. constructor; [constructor; intros _; eauto|constructor]. Qed.

Theorem releases_required yes no b nonzero zero post :
  certified (branch yes no b nonzero zero) post 0 full ->
  nonzero = true /\ zero = true.
Proof.
  intro C.
  assert (Safe : forall z, run (branch yes no b nonzero zero) never
    [occupied (int_val z)] <> Some Wrong).
  { intros z E. exact (graph_safety _ _ _ _ C never 80 _ Wrong (integer_matches z) E). }
  split.
  - destruct nonzero; [reflexivity|]. exfalso. apply (Safe 1%Z).
    exact (proj2 (outcomes yes no b false zero 1 never)).
  - destruct zero; [reflexivity|]. exfalso. apply (Safe 0%Z).
    exact (proj2 (outcomes yes no b nonzero false 0 never)).
Qed.

Theorem certificate_iff_both yes no b nonzero zero :
  (exists post, certified (branch yes no b nonzero zero) post 0 full) <->
  nonzero = true /\ zero = true.
Proof.
  split.
  - intros [post C]. eapply releases_required; exact C.
  - intros [-> ->]. exists int_result. apply branch_certified.
Qed.

(* A prefix ends at a live control, never at a terminal result. *)
Local Fixpoint prefix fuel g fails k M log :=
  match fuel with
  | 0 => Some (k,M,log)
  | S n => match execute fails (decode g k) M log with
           | More N t j => prefix n g fails j N t
           | _ => None
           end
  end.

Local Lemma prefix_reached fuel g fails k M log j N t :
  prefix fuel g fails k M log = Some (j,N,t) ->
  reaches (decode g) fails k M log j N t.
Proof.
  revert k M log. induction fuel as [|n IH]; intros k M log H.
  - inversion H; subst. apply Here.
  - cbn [prefix] in H. destruct (execute fails (decode g k) M log) eqn:E;
      try discriminate. eapply Effects.Step; [exact E|]. now apply IH.
Qed.

(* Observe the selected child write before the parent overwrites it.
   The no-op in place of a missing release takes two extra job steps. *)
Theorem join_write yes no b nonzero zero z fails :
  let g := branch yes no b nonzero zero in
  let released := if Z.eqb z 0 then zero else nonzero in
  let written := if Z.eqb z 0 then no else yes in
  exists k i c next,
    reaches (decode g) fails (start 0) [occupied (int_val z)] [] k
      [occupied (int_val written); empty_cells int_ty] [] /\
    decode g k = Write i c parent (int_val b) next /\
    authorize i c Change parent = (if released then Some (x,[0]) else None).
Proof.
  intros g released written.
  remember (if released then 15 else 17) as fuel.
  assert (AtWrite : match prefix fuel g fails (start 0) [occupied (int_val z)] [] with
    | Some (k,M,log) =>
      M = [occupied (int_val written);empty_cells int_ty] /\ log = [] /\
      match decode g k with
      | Write i c dst v _ => dst = parent /\ v = int_val b /\
          authorize i c Change parent = (if released then Some (x,[0]) else None)
      | _ => False end
    | None => False end).
  { subst fuel. unfold g, released, written. destruct z, nonzero, zero; vm_compute; repeat split. }
  destruct (prefix fuel g fails (start 0) [occupied (int_val z)] [])
    as [[[k M] log]|] eqn:E; [|contradiction].
  destruct AtWrite as [-> [-> H]]. destruct (decode g k) eqn:Op; try contradiction.
  destruct H as [-> [-> A]]. exists k. do 3 eexists. split.
  - eapply prefix_reached. exact E.
  - split; [exact Op|exact A].
Qed.

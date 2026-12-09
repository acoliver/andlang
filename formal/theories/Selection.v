From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases.
From Core0 Require Core1 Core2 Panics Exit.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

Lemma element_int : forall t fs, In fs (elements t) -> get_fields t fs = Some int_ty.
Proof.
  induction t as [[]|[]|a A b B]; intros fs H; simpl in H.
  - destruct H as [<-|[]]. reflexivity.
  - contradiction.
  - apply in_app_or in H. destruct H as [H|H]; apply in_map_iff in H;
      destruct H as [p [<- E]]; simpl; auto.
Qed.
Theorem selection_exact : forall n p z q t go,
  match select n p z q t go with
  | Panic r => Panics.defined r /\ ((z < 0)%Z \/ length (elements t) <= Z.to_nat z)
  | Next k => (0 <= z)%Z /\ Z.to_nat z < length (elements t) /\
      exists fs, nth_error (elements t) (Z.to_nat z) = Some fs /\
        get_fields t fs = Some int_ty /\ k = go (Jobs [Watch n p fs] [] (At q))
  | _ => False
  end.
Proof.
  intros. unfold select. destruct (Z.ltb_spec z 0); [split; [assumption|auto]|].
  destruct (nth_error (elements t) (Z.to_nat z)) eqn:E.
  - split; [assumption|]. split.
    + apply nth_error_Some. rewrite E. discriminate.
    + eexists. split; [reflexivity|]. split; [apply element_int; eapply nth_error_In; exact E|reflexivity].
  - apply nth_error_None in E. split; [exact E|auto].
Qed.

Definition first := graph
  [Open Exit.Block 1; Eval (Atom (Lit (int_val 0))) (IndexInto 0 x 2);
   Defer [clear] 3; Perform (Touch 0) 4; Perform (Last 0) 5; ret].
Example first_checks : certified first restored 0 full.
Proof.
  apply finite_entry with (n:=40). steps. literal int_ty. steps.
  eexists. split; [reflexivity|]. steps. ready_int. steps. ready_int. steps.
  read_int. steps. literal int_ty. steps. literal int_ty. steps. write_int. steps. split; reflexivity.
Qed.
Definition conflict := graph
  [Eval (Atom (Lit (int_val 0))) (IndexInto 0 x 1);Perform change_other 2;Perform (Touch 0) 3;ret].
Example indexed_bad : forall post, ~ certified conflict post 0 pair_facts.
Proof.
  intros post C. assert (M : matches pair_facts pair_store) by (repeat constructor; intros _; eauto).
  apply (graph_safety _ _ _ _ C never 80 pair_store Wrong M). reflexivity.
Qed.
Definition dynamic := graph
  [Open Exit.Block 1;Defer [Hook 9] 2;
   Eval (Atom (Move (1,[]))) (IndexInto 0 x 3);ReadNamed 0 Give].
Definition input z := pair_store ++ [occupied (int_val z)].
Definition moved : store := pair_store ++ [Int None].
Example selects_second : run dynamic never (input 1) =
  Some (Done (int_val 4) moved [Destruction.User 9]).
Proof. reflexivity. Qed.
Example at_length : run dynamic never (input 2) =
  Some (Aborted (Panics.BadIndex 2 2) moved []).
Proof. reflexivity. Qed.
Example below_zero : run dynamic never (input (-1)) =
  Some (Aborted (Panics.NegativeIndex (-1)) moved []).
Proof. reflexivity. Qed.

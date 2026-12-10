From Stdlib Require Import List ZArith Lia.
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
Theorem selection_for : forall bind n p i q t go,
  match select_with bind n p i q t go with
  | Panic r => Panics.defined r /\ r = Panics.BadIndex i (length (elements t))
  | Next k => N.to_nat i < length (elements t) /\
      exists fs, nth_error (elements t) (N.to_nat i) = Some fs /\
        get_fields t fs = Some int_ty /\ k = go (Jobs [bind n p fs] [] (At q))
  | _ => False
  end.
Proof.
  intros. unfold select_with. destruct (N.ltb_spec i (N.of_nat (length (elements t)))).
  - destruct (nth_error (elements t) (N.to_nat i)) eqn:E.
    + split; [lia|]. eexists. split; [reflexivity|]. split;
        [apply element_int; eapply nth_error_In; exact E|reflexivity].
    + apply nth_error_None in E. lia.
  - split; [assumption|reflexivity].
Qed.
Theorem selection_exact : forall n p i q t go,
  match select n p i q t go with
  | Panic r => Panics.defined r /\ r = Panics.BadIndex i (length (elements t))
  | Next k => N.to_nat i < length (elements t) /\
      exists fs, nth_error (elements t) (N.to_nat i) = Some fs /\
        get_fields t fs = Some int_ty /\ k = go (Jobs [Watch n p fs] [] (At q))
  | _ => False
  end.
Proof. exact (selection_for Watch). Qed.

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
(* A raw signed negative cannot represent a lowered usize. Conversion
   belongs upstream. The converted 64-bit value uses ordinary bounds. *)
Example malformed_signed : run dynamic never (input (-1)) = Some Wrong.
Proof. reflexivity. Qed.
Example converted_max : run dynamic never (input 18446744073709551615) =
  Some (Aborted (Panics.BadIndex 18446744073709551615 2) moved []).
Proof. reflexivity. Qed.

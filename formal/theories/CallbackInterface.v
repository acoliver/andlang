From Stdlib Require Import List ZArith Lia.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases Modular Modules Callbacks.
From Core0 Require Core1 Core1Typing Core2 Core2Typing.
Import ListNotations Core1 Core2 Effects CallGraph CallCases Modular Modules.

Definition callback_grants : list (option grant) := [Some (lend_grant Shared x [])].
Lemma callback_inputs : Core2Typing.inputs_ok full empty_scope shared callback_grants.
Proof.
  unfold callback_grants.
  split; [repeat constructor|]. split; [constructor|].
  intros [|[|n]] pm t m H J; try discriminate. inversion H; subst.
  inversion J; subst. exists (lend_grant Shared x []), [0].
  split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
  exists (Int true). repeat split.
Qed.
Definition callback_nested_scope : scope :=
  Scope (Core1.Scope [lend_grant Shared x []] [Some 0]) [].
Definition callback_nested_grants : list (option grant) :=
  [Some (lend_grant Shared x [0])].
Lemma callback_nested_inputs : Core2Typing.inputs_ok
  (full ++ Core2Typing.entry_facts shared) callback_nested_scope shared callback_nested_grants.
Proof.
  unfold callback_nested_scope, callback_nested_grants.
  split; [repeat constructor; simpl; lia|]. split; [constructor|].
  intros [|[|n]] pm t m H J; try discriminate. inversion H; subst.
  inversion J; subst. exists (lend_grant Shared x [0]), [1; 0].
  split; [reflexivity|]. split; [reflexivity|]. split; [vm_compute; reflexivity|].
  exists (Int true). repeat split.
Qed.

(* Entry 1 is the receiver. Its target must have a separate entry and
   the shared capture signature. No target code is consulted here. *)
Definition accepts (g : program) : domain := fun _ pc P c gs cb =>
  if Nat.eqb pc 1 then
    P = full /\ c = empty_scope /\ gs = callback_grants /\
    exists fn q, cb = Some (fn,1) /\ q <> 1 /\
      nth_error (functions g) fn = Some (shared,q)
  else
    P = full ++ hole /\ c = callback_nested_scope /\ gs = callback_nested_grants /\ cb = None.

Theorem callback_receiver g : code g 1 = Some (ApplyCallback [] Give) ->
  function_ok g (accepts g) shared 1.
Proof.
  intros node1 P c gs0 [f d G dst] tail [-> [-> [-> [fn [q [E [other lookup]]]]]]] _ S T _.
  simpl in S,T. subst d G. destruct dst; try discriminate.
  inversion E; subst. straight 12.
  part. unfold code in node1. rewrite node1.
  cbv beta iota zeta delta [checks route dispatch_node incoming destination forward seq map app].
  part. cbv in lookup. rewrite lookup.
  cbv beta iota zeta. split; [exact callback_nested_inputs|]. parts.
  split; [exact callback_nested_inputs|]. split; [exact Logic.I|].
  split; [constructor; [apply RelInt; discriminate|constructor]|].
  exists q; eexists; eexists.
  split; [eapply nth_error_In; exact lookup|].
  split; [shelve|]. split; [exact callback_nested_inputs|].
  split; [shelve|]. split; [shelve|]. split; [reflexivity|].
  split; [reflexivity|]. split; [exact Logic.I|].
  unfold sub. resume. parts. split; [simpl;auto|eapply ByValue; reflexivity].
Unshelve.
  all: try reflexivity.
  unfold accepts. rewrite (proj2 (Nat.eqb_neq _ _) other). repeat split.
Qed.

(* Two root sites choose different lifted functions in the same table.
   Only the first body reads the incoming grant. *)
Definition pass fn := PassCallback [1] 0 fn [Owner x] [] Give.
Definition choices : program := Program [(shared,1);(shared,2);(shared,3)]
  (nth_error [pass 1; ApplyCallback [] Give; Eval (Atom (CopyInt via)) Give;
              Eval (Atom (Lit (int_val 9))) Give; pass 2]) (fun _ => None).

Lemma read_target : function_ok choices (accepts choices) shared 2.
Proof.
  intros P c gs0 [f d G dst] tail [-> [-> [-> _]]] _ S T _.
  simpl in S,T. subst d G. straight 8. parts.
  exists (full ++ hole),hole,int_ty,hole. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|].
  intros v H _. destruct (int_form v H) as [z ->]. parts.
  split; [simpl;auto|eapply ByValue; reflexivity].
Qed.

Lemma literal_target : function_ok choices (accepts choices) shared 3.
Proof.
  intros P c gs0 [f d G dst] tail [-> [-> [-> _]]] _ S T _.
  simpl in S,T. subst d G. straight 8. parts. lit (full ++ hole) hole. parts.
  split; [simpl;auto|eapply ByValue; reflexivity].
Qed.

Lemma target_library : library choices (accepts choices).
Proof.
  intros d pc [E|[E|[E|[]]]]; inversion E; subst.
  - apply callback_receiver. reflexivity.
  - exact read_target.
  - exact literal_target.
Qed.

Ltac send_target fn pc :=
  apply link with (D:=accepts choices); [exact target_library|];
  straight 16; parts; split; [exact callback_inputs|]; parts;
  split; [exact callback_inputs|]; split; [exact Logic.I|];
  split; [constructor; [apply RelInt; discriminate|constructor]|];
  exists 1,(Saved (here (start 0)) shared callback_grants (Carry fn 1 Give)),[];
  split; [now left|]; split;
  [split; [reflexivity|]; split; [reflexivity|]; split; [reflexivity|];
   exists fn,pc; repeat split; discriminate|];
  split; [exact callback_inputs|]; split; [reflexivity|]; split; [reflexivity|];
  split; [reflexivity|]; split; [reflexivity|]; split; [exact Logic.I|];
  intros j F R; destruct R as [t v H T|m t o n fs q c H B U V|t3 o3 n3 ns3 u3 v3 x3 q3 c3 H]; try discriminate;
  inversion H; subst; parts; split; congruence.

Theorem both_sites : certified choices int_result 0 full /\ certified choices int_result 4 full.
Proof. split; [send_target 1 2|send_target 2 3]. Qed.

Definition from_site pc z :=
  observe never (decode choices) 80 (start pc) [occupied (int_val z)] [].
Theorem results z :
  from_site 0 z = Some (Done (int_val z) [occupied (int_val z)] []) /\
  from_site 4 z = Some (Done (int_val 9) [occupied (int_val z)] []).
Proof. split; reflexivity. Qed.

(* Change only the requested capture permission, not the code. *)
Definition upgrade := Program [(shared,1);(mut,2);(shared,3)] (code choices) (fun _ => None).
Theorem upgrade_rejected post F : ~ certified upgrade post 0 F.
Proof.
  intros [inv [at_root closed]]. specialize (closed _ _ at_root). exact closed.
Qed.

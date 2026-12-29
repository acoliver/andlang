From Stdlib Require Import List ZArith Lia.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases Modular Modules Callbacks CallbackCopy.
From Core0 Require Core1 Core1Typing Core2 Core2Typing.
Import ListNotations Core1 Core2 Effects CallGraph CallCases Modular Modules.

Definition callback_mut_grants : list (option grant) := CallCases.gs ++ [None].
Definition callback_mut_receiver_scope : scope :=
  Core2.callee_scope Core2.empty_scope callback_mut_grants.
Definition callback_mut_forwarded : list (option grant) :=
  [Some (lend_grant Exclusive x [0]); None].

Definition callback_mut_accepts (g : program) : domain := fun d pc P c gs cb =>
  if Nat.eqb pc 1 then
    P = full /\ c = Core2.empty_scope /\ gs = callback_mut_grants /\
    exists fn q, cb = Some (fn,1) /\ q <> 1 /\
      nth_error (functions g) fn = Some (receiver,q)
  else
    d = receiver /\ P = full ++ CallbackCopy.moved /\
    c = callback_mut_receiver_scope /\ gs = callback_mut_forwarded /\
    cb = None.

Lemma callback_mut_receiver_inputs :
  Core2Typing.inputs_ok full Core2.empty_scope receiver callback_mut_grants.
Proof. exact CallCases.receiver_inputs. Qed.

(* Moving the explicit argument changes only its initialization bit.
   The same capture remains available at reservation and activation. *)
Lemma target_inputs live :
  Core2Typing.inputs_ok (full ++ [Int false;Int live]) callback_mut_receiver_scope
    receiver callback_mut_forwarded.
Proof.
  split; [repeat constructor; simpl; lia|]. split; [constructor|].
  intros [|[|[|n]]] pm t m H J; try discriminate; inversion H; subst; try discriminate.
  inversion J; subst. exists (lend_grant Exclusive x [0]), [1;0].
  split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
  exists (Int true). repeat split.
Qed.

Lemma argument_slots z :
  matches (map Core1Typing.param_fact (parameters receiver))
    [empty_cells int_ty;occupied (int_val z)].
Proof. repeat constructor; try discriminate; intros _; eauto. Qed.

Theorem callback_mut_receiver g :
  code g 1 = Some (ApplyCallback [TakeMove CallbackCopy.slot] Give) ->
  function_ok g (callback_mut_accepts g) receiver 1.
Proof.
  intros node1 P c gs0 [f d G dst] tail
    [-> [-> [-> [fn [q [E [other lookup]]]]]]] _ S T _.
  simpl in S,T. subst d G. destruct dst; try discriminate.
  inversion E; subst. straight 12.
  part. unfold code in node1. rewrite node1.
  cbv beta iota zeta delta [checks route dispatch_node incoming destination forward seq map app].
  part. cbv in lookup. rewrite lookup. cbv beta iota zeta.
  split; [exact (target_inputs true)|]. parts.
  exists full, CallbackCopy.filled, int_ty, CallbackCopy.moved.
  split; [reflexivity|]. split; [reflexivity|].
  split.
  { split; [reflexivity|].
    eapply Core1Typing.OwnMove_owner with (old:=Int true); reflexivity. }
  intros v V _. destruct (Modules.int_form v V) as [z ->]. parts.
  split; [exact (target_inputs false)|].
  split; [exact Logic.I|].
  split; [apply argument_slots|].
  exists q; eexists; eexists.
  split; [eapply nth_error_In; exact lookup|].
  split; [shelve|]. split; [exact (target_inputs false)|].
  split; [shelve|]. split; [shelve|]. split; [reflexivity|].
  split; [reflexivity|]. split; [exact Logic.I|].
  unfold sub. resume. parts. split; [simpl; auto|eapply ByValue; reflexivity].
Unshelve.
  all: try reflexivity.
  unfold callback_mut_accepts. rewrite (proj2 (Nat.eqb_neq _ _) other). repeat split.
Qed.

(* The same receiver dispatches to either target. Both replace the
   captured integer. One returns the explicit argument, the other reads
   the newly written capture. *)
Definition send fn := PassCallback [1] 0 fn [Owner x] [snapshot] Give.
Definition choices replacement := Program [(receiver,1);(receiver,2);(receiver,4)]
  (nth_error [send 1; ApplyCallback [TakeMove slot] Give;
              Perform (Assign via (Lit (int_val replacement))) 3;
              Eval (Atom (CopyInt (Owner slot))) Give;
              Perform (Assign via (Lit (int_val replacement))) 5;
              Eval (Atom (CopyInt via)) Give; send 2]) (fun _ => None).

Local Ltac replace_capture :=
  intros P c gs0 [f d G dst] tail [_ [-> [-> [-> _]]]] _ S T _;
  simpl in S,T; subst d G; straight 14; parts;
  lit (full ++ moved) filled; parts;
  exists (full ++ moved),filled,filled;
  split; [reflexivity|]; split; [reflexivity|];
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnRef_assign_mut with (p:=x) (via:=[1;0]);
      [reflexivity|exists (Int true); repeat split]]|]; parts.

Local Ltac return_read :=
  exists (full ++ moved),filled,int_ty,filled;
  split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|];
  intros v H _; destruct (int_form v H) as [z ->]; parts;
  split; [simpl;auto|eapply ByValue; reflexivity].

Lemma snapshot_target r :
  function_ok (choices r) (callback_mut_accepts (choices r)) receiver 2.
Proof. replace_capture. return_read. Qed.

Lemma capture_target r :
  function_ok (choices r) (callback_mut_accepts (choices r)) receiver 4.
Proof. replace_capture. return_read. Qed.

Lemma target_library r : library (choices r) (callback_mut_accepts (choices r)).
Proof.
  intros d pc [E|[E|[E|[]]]]; inversion E; subst.
  - apply callback_mut_receiver. reflexivity.
  - apply snapshot_target.
  - apply capture_target.
Qed.

(* At either root the copy is made while the exclusive capture is only
   reserved. The receiver proof must accept any returned integer. *)
Local Ltac send_target r fn pc :=
  apply link with (D:=callback_mut_accepts (choices r)); [apply target_library|];
  straight 24; parts; split; [exact callback_mut_receiver_inputs|]; parts;
  exists [],full,int_ty,full; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|];
  intros v V _; destruct (int_form v V) as [z ->]; parts;
  split; [exact callback_mut_receiver_inputs|]; split; [exact Logic.I|];
  split; [apply argument_slots|];
  exists 1,(Saved (here (start 0)) receiver callback_mut_grants (Carry fn 1 Give)),[];
  split; [now left|]; split;
  [split; [reflexivity|]; split; [reflexivity|]; split; [reflexivity|];
   exists fn,pc; repeat split; discriminate|];
  split; [exact callback_mut_receiver_inputs|]; split; [reflexivity|]; split; [reflexivity|];
  split; [reflexivity|]; split; [reflexivity|]; split; [exact Logic.I|];
  intros j F R; destruct R as [t w H T|m t o n fs q c H B U A|t3 o3 n3 ns3 u3 v3 x3 q3 c3 H]; try discriminate;
  inversion H; subst; parts; split; [congruence|reflexivity].

Theorem both_sites r :
  certified (choices r) int_result 0 full /\ certified (choices r) int_result 6 full.
Proof. split; [send_target r 1 2|send_target r 2 4]. Qed.

Theorem results old r fails :
  let from_site pc := observe fails (decode (choices r)) 80 (start pc) [occupied (int_val old)] [] in
  from_site 0 = Some (Done (int_val old) [occupied (int_val r)] []) /\
  from_site 6 = Some (Done (int_val r) [occupied (int_val r)] []).
Proof. split; reflexivity. Qed.

(* Keep the code and explicit argument fixed. Granting the receiver
   only shared access cannot satisfy the target's exclusive prefix. *)
Definition shared_receiver := descriptor [(ByBorrow,int_ty);(ByTake,int_ty)] (Owned int_ty).
Definition mismatch r := Program [(shared_receiver,1);(receiver,2);(receiver,4)]
  (code (choices r)) (fun _ => None).
Theorem upgrade_rejected r post F : ~ certified (mismatch r) post 0 F.
Proof. intros [inv [at_root closed]]. specialize (closed _ _ at_root). exact closed. Qed.

(* The explicit argument may move from slot 1, never from the hidden
   capture prefix. Keep both target descriptors and bodies unchanged. *)
Definition private_slot r := Program (functions (choices r))
  (fun pc => if Nat.eqb pc 1 then Some (ApplyCallback [TakeMove x] Give)
             else code (choices r) pc) (fun _ => None).
Theorem private_slot_rejected r post F : ~ certified (private_slot r) post 0 F.
Proof. intros [inv [at_root closed]]. specialize (closed _ _ at_root). exact closed. Qed.

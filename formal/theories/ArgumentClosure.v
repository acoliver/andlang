From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases.
From Core0 Require Core1 Core1Typing Core2 DropCases CaptureOrder.
Import ListNotations Core1 Core2 Effects CallGraph CallCases CaptureOrder.

(* Physical places matter even if the two access paths use different
   grant names. The pending receiver mask does not weaken the exclusive
   mode used to check compatibility within this argument list. *)
Theorem capture_compatibility I C cap arg p q u v t s :
  authorize I C Change cap = Some (p,u) ->
  authorize I C Read arg = Some (q,v) ->
  ((exists plan, reserve I C true [] [(ByMut,t);(ByBorrow,s)]
      [Lend cap;Lend arg] = Some plan) <-> overlaps q p = false).
Proof.
  intros Write Readable.
  cbn [reserve loan_mode borrow_intent]. rewrite Write.
  cbn [clear_of forallb]. rewrite Readable.
  cbn [clear_of forallb]. destruct (overlaps q p).
  - split; [intros [? H]|]; discriminate.
  - split; [reflexivity|intros _; eexists; reflexivity].
Qed.

(* The receiver forwards its hidden grant 0 and supplies its public
   argument 1. Only the source of the public borrow varies. *)
Definition signature2 := descriptor [(ByMut,int_ty);(ByBorrow,int_ty)] (Owned int_ty).
Definition invoke arg := Program [(signature2,1);(signature2,2)] (nth_error
  [PassCallback [1] 0 1 [left_owner] [Lend arg] Give;
   ApplyCallback [Lend (Via 1 [])] Give;
   Perform (Assign (Via 0 []) (Lit (int_val 6))) 3;
   Eval (Atom (CopyInt (Via 1 []))) Give]) (fun _ => None).

Theorem alias_at_reservation :
  reserve main_layout empty_scope true [] (parameters signature2)
    [Lend left_owner;Lend left_owner] = None.
Proof.
  destruct (reserve _ _ _ _ _ _) as [plan|] eqn:E; [|reflexivity].
  pose proof (proj1 (capture_compatibility main_layout empty_scope left_owner left_owner
    x x [] [] int_ty int_ty eq_refl eq_refl) (ex_intro _ plan E)). discriminate.
Qed.

(* The receiver passes the visibility and signature checks. The next
   obligation fails before either function can enter its body. *)
Definition call_state arg := State (here (start 0)) []
  (Compute (Call 0 [Lend left_owner;Lend arg]) (Carry 1 1 Give)).

Theorem dispatch arg : decode (invoke arg) (start 0) = Next (call_state arg).
Proof. reflexivity. Qed.

Theorem alias_rejected post F : ~ certified (invoke left_owner) post 0 F.
Proof.
  intros [inv [entry closed_inv]].
  pose proof (closed_inv _ _ entry) as next.
  rewrite dispatch in next. change (inv (call_state left_owner) F) in next.
  pose proof (closed_inv _ _ next) as blocked.
  assert (stop : decode (invoke left_owner) (call_state left_owner) = Bad).
  { cbn [start layout_of decode call_state doing here callers compute_step invoke functions nth_error].
    change (effective (Frame main_layout empty_scope [] Live.empty)) with empty_scope.
    rewrite alias_at_reservation. reflexivity. }
  rewrite stop in blocked. exact blocked.
Qed.

Theorem separate_result a b fails :
  run (invoke right_owner) fails (cells a b) = Some (Done (int_val b) (cells 6 b) []).
Proof. reflexivity. Qed.

Theorem separate_certified : certified (invoke right_owner) result0 0 DropCases.two.
Proof.
  apply finite_entry with (n:=40). steps. start_receiver. start_receiver.
  exists prefix_facts,vacant,int_ty,vacant.
  split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|constructor]|]. intros ? _ ->. steps.
  exists prefix_facts,vacant,vacant.
  split; [reflexivity|]. split; [reflexivity|].
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnRef_assign_mut; [reflexivity|exists (Int true); repeat split]]|].
  steps. exists prefix_facts,vacant,int_ty,vacant.
  split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|].
  intros [z| |] H _; try discriminate.
  steps. split; [repeat constructor|]. steps. split; [repeat constructor|].
  steps. split; reflexivity.
Qed.

From Stdlib Require Import List.
From Core0 Require Import Syntax Memory Core2 Core2Typing CallGraph OperandFrame.
From Core0 Require Core1 Core1Typing CallCases CallbackCopy CallbackMutable CaptureReady.
Import ListNotations Core1 Core2 Core2Typing CallGraph.

(* Compare the same two receiver facts as CaptureReady, this time
   requiring an operand derivation under the actual reservation mask. *)
Module Controls.
Import CallCases CallbackCopy CallbackMutable CaptureReady.Controls.
Definition frame := callee_layout 1 receiver.
Definition move_args := forward 1 ++ [TakeMove slot].
Definition lend_args := forward 1 ++ [Lend (Owner slot)].
Definition move_mask := [(Shared,x)].
Definition lend_mask := [(Shared,x);(Shared,(2,[]))].

Example owned_typed :
  expr_type2 [receiver] frame callback_mut_receiver_scope full filled
    (Call 0 move_args) int_ty moved.
Proof.
  eapply typed_owned_call with (d:=receiver) (L:=move_mask) (gs:=callback_mut_forwarded);
    try reflexivity.
  - constructor; [reflexivity|exact (target_inputs true)].
  - eapply OwnParam_lend; [reflexivity|].
    eapply OwnParam_take_expr; [reflexivity| |constructor].
    constructor. split; [reflexivity|].
    eapply Core1Typing.OwnMove_owner with (old:=Int true); reflexivity.
Qed.

Lemma shared_plan :
  call_plan frame callback_mut_receiver_scope full filled borrowed lend_args lend_mask both.
Proof. constructor; [reflexivity|exact before_borrow]. Qed.

Example shared_typed :
  expr_type2 [borrowed] frame callback_mut_receiver_scope full filled
    (Call 0 lend_args) int_ty filled.
Proof.
  eapply typed_owned_call; [reflexivity|reflexivity|reflexivity|exact shared_plan|].
  eapply OwnParam_lend; [reflexivity|]. eapply OwnParam_lend; [reflexivity|constructor].
Qed.

Example shared_cannot_clear T :
  ~ arguments_type T frame (protect callback_mut_receiver_scope lend_mask) full
    filled (parameters borrowed) lend_args moved.
Proof.
  intro Typed.
  pose proof (activation_inputs T frame _ full _ _ _ _ _ _ eq_refl shared_plan Typed) as After.
  exact (Bool.diff_false_true (proj1 (borrowed_slot_iff false) After)).
Qed.
End Controls.

Module Siblings.
Import CallCases.
(* A nested owned call moves one field while the enclosing call has
   reserved the other. Even a shared pending guard must bar overlap. *)
Definition left : place := (0,[Fst]).
Definition right : place := (0,[Snd]).
Definition start_facts : facts := [Record (Int true) (Int true)].
Definition after_move : facts := [Record (Int true) (Int false)].
Definition consume := descriptor [(ByTake,int_ty)] (Owned int_ty).
Definition table0 := [receiver; consume].
Definition operands src := [Lend (Owner left); TakeExpr (Call 1 [TakeMove src])].
Definition grants0 := [Some (lend_grant Exclusive left []); None].
Definition mask := [(Shared,left)].

Lemma outer_plan src :
  call_plan main_layout empty_scope [] start_facts receiver (operands src) mask grants0.
Proof.
  constructor; [reflexivity|]. split; [repeat constructor|]. split; [constructor|].
  intros [|[|[|n]]] pm t m H J; try discriminate; inversion H; subst; try discriminate.
  inversion J; subst. exists (lend_grant Exclusive left []),[0].
  split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
  exists (Int true). repeat split.
Qed.

Example nested_sibling :
  expr_type2 table0 main_layout empty_scope [] start_facts
    (Call 0 (operands right)) int_ty after_move.
Proof.
  eapply typed_owned_call; [reflexivity|reflexivity|reflexivity|apply outer_plan|].
  eapply OwnParam_lend; [reflexivity|].
  eapply OwnParam_take_expr; [reflexivity| |constructor].
  eapply typed_owned_call with (d:=consume) (L:=[]) (gs:=[None]); try reflexivity.
  - constructor; [reflexivity|]. split; [constructor|]. split; [repeat constructor|].
    intros [|[|n]] pm t m H J; try discriminate. inversion H; subst. discriminate.
  - eapply OwnParam_take_expr; [reflexivity| |constructor].
    constructor. split; [reflexivity|].
    eapply Core1Typing.OwnMove_owner with (old:=Int true); reflexivity.
Qed.

(* Reservation alone succeeds in both cases. The nested move fails
   under the outer mask, independently of the final input recheck. *)
Example nested_overlap_rejected G :
  ~ arguments_type table0 main_layout (protect empty_scope mask) [] start_facts
    (parameters receiver) (operands left) G.
Proof.
  unfold operands. intro Typed.
  repeat match goal with
  | H : arguments_type _ _ _ _ _ _ (_::_) _ |- _ => inversion H; subst; clear H
  | H : owned_argument _ = Some _ |- _ => inversion H; subst; clear H
  | H : expr_type2 _ _ _ _ _ _ _ _ |- _ => inversion H; subst; clear H
  | H : nth_error table0 _ = Some _ |- _ => inversion H; subst; clear H
  | H : atom_type _ _ _ _ (Move _) _ _ |- _ => destruct H as [Allowed _]
  end.
  match type of Allowed with
  | atom_allowed _ (protect _ ?locks) _ = true =>
      assert (Guard : In (Shared,left) (locks ++ mask)) by (apply in_or_app; right; now left);
      pose proof (Core2Soundness.pending_change_disjoint Change (local main_layout left)
        (locks ++ mask) Shared left (or_introl eq_refl) Allowed Guard) as Apart;
      discriminate Apart
  end.
Qed.
End Siblings.

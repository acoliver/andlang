From Stdlib Require Import List Arith Lia.
From ContractPilot Require Import Fragment SameBytesBoundary SameBytesSpec SameBytesCore
  SameBytesProof SameBytesFullProof.

Ltac reject_or_timeout :=
  execute_full;
  first [left; split; [reflexivity | lia] | right; reflexivity].

Lemma same_bytes_reject_steps s i p k :
  entry_wf s i p k -> ~ requires s i p k -> forall fuel,
    (full_run fuel true same_bytes s i p k = Stopped Timeout /\ fuel < 7) \/
    full_run fuel true same_bytes s i p k = Stopped FailedRequires.
Proof.
  intros [[Hs _] _] Hbad fuel.
  (* The subtraction is reached only after both short-circuit guards pass. *)
  destruct (k <=? length p) eqn:Hk; destruct (i <=? length s) eqn:Hi.
  1: {
    assert (Hsub : checked_sub (length s) i = Some (length s - i)).
    { apply sub_fits; [now apply Nat.leb_le | exact Hs]. }
    assert (Hp : (length p <=? length s - i) = false).
    { apply Nat.leb_gt. apply Nat.leb_le in Hk, Hi. unfold requires in Hbad. lia. }
    do 7 (destruct fuel as [|fuel]; [reject_or_timeout |]); reject_or_timeout.
  }
  all: do 7 (destruct fuel as [|fuel]; [reject_or_timeout |]); reject_or_timeout.
Qed.

Theorem same_bytes_rejects_requires : u0_lexer_same_bytes_requires_0_rejects.
Proof.
  intros s i p k Hwf Hbad. split.
  - intros fuel. destruct (same_bytes_reject_steps s i p k Hwf Hbad fuel) as [[H _] | H]; auto.
  - intros fuel Hfuel. destruct (same_bytes_reject_steps s i p k Hwf Hbad fuel) as [[_ H] | H].
    + cbn [same_bytes blocks length] in Hfuel. lia.
    + exact H.
Qed.

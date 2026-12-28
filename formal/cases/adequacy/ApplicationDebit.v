From Stdlib Require Import Arith NArith Lia.

(* Hand-written mathematical model of the checked-i64 fragment below.
   The bound is signed i64 max; admitted subtraction never underflows. *)
Module ApplicationDebit.
Definition max_i64 : nat := N.to_nat 9223372036854775807%N.
Definition admitted (b w f : nat) :=
  b <= max_i64 /\ w <= max_i64 /\ f <= max_i64 /\
  0 < w /\ w <= b /\ f <= b - w.

Definition strong_contract (b w f result : nat) :=
  0 <= result /\ result = b - w - f.
Definition weak_contract (b result : nat) :=
  0 <= result /\ result < b.
Definition correct (b w f : nat) := b - w - f.
Definition waived_fee (b w f : nat) := b - w.

Theorem correct_meets_strong : forall b w f,
  admitted b w f -> strong_contract b w f (correct b w f).
Proof.
  intros b w f _. unfold strong_contract, correct. split; [apply Nat.le_0_l|reflexivity].
Qed.

Theorem wrong_meets_weak : forall b w f,
  admitted b w f -> weak_contract b (waived_fee b w f).
Proof.
  intros b w f [_ [_ [_ [W [WB _]]]]]. unfold weak_contract, waived_fee.
  split; [lia|lia].
Qed.

Theorem wrong_counterexample_not_strong :
  admitted 100 30 2 /\ weak_contract 100 (waived_fee 100 30 2) /\
  ~ strong_contract 100 30 2 (waived_fee 100 30 2).
Proof.
  unfold admitted, weak_contract, strong_contract, waived_fee.
  repeat split; try lia.
  all: unfold max_i64; lia.
Qed.

Theorem correct_example :
  correct 100 30 2 = 68 /\ strong_contract 100 30 2 68.
Proof. unfold correct, strong_contract. repeat split; lia. Qed.

Fail Definition wrong_as_strong : forall b w f,
  admitted b w f -> strong_contract b w f (waived_fee b w f)
  := wrong_meets_weak.

End ApplicationDebit.

From Stdlib Require Import List Arith NArith.
From ContractPilot Require Import Fragment SameBytesBoundary.
Import ListNotations.

Definition usize_max : N := 18446744073709551615.
Definition bytes_at_wf (s : list nat) i (p : list nat) : Prop :=
  bytes64 s /\ usize64 i /\ bytes64 p.
Definition bytes_at_requires (i : nat) (p : list nat) : Prop :=
  i <= N.to_nat usize_max - length p.

Definition window (s : list nat) i (p : list nat) :=
  firstn (length p) (skipn i s).
Definition window_bit s i p : bool :=
  (i + length p <=? length s) &&
  (if list_eq_dec Nat.eq_dec (window s i p) p then true else false).

Definition bytes_at_run fuel checks body callee s i p :=
  run_linked fuel checks callee body [VLexer s; VInt i; VText p].
Definition bytes_at_fuel (p : list nat) := 24 + 4 * length p + 15 * S (length p).

Definition bytes_at_correct (body callee : code) : Prop :=
  forall checks s i p, bytes_at_wf s i p -> bytes_at_requires i p ->
    (forall fuel, bytes_at_run fuel checks body callee s i p = Stopped Timeout \/
                  bytes_at_run fuel checks body callee s i p = Returned (window_bit s i p)) /\
    (forall fuel, bytes_at_fuel p <= fuel ->
                  bytes_at_run fuel checks body callee s i p = Returned (window_bit s i p)) /\
    (forall fuel b, bytes_at_run fuel checks body callee s i p = Returned b ->
                    (b = true <-> i + length p <= length s /\ window s i p = p)).

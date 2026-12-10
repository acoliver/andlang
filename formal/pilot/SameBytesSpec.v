From Stdlib Require Import List Arith.
From ContractPilot Require Import Fragment SameBytesBoundary.
Import ListNotations.

Definition full_run fuel checks body s i p k :=
  run_recursive fuel checks body [VText s; VInt i; VText p; VInt k].

(* Compare only the part of the source window still under consideration. *)
Definition source_suffix (s : list nat) (i : nat) (p : list nat) (k : nat) :=
  firstn (length p - k) (skipn (i + k) s).
Definition suffix_bit s i p k : bool :=
  if list_eq_dec Nat.eq_dec (source_suffix s i p k) (skipn k p) then true else false.

Definition full_correct (body : code) : Prop :=
  forall checks s i p k, entry_wf s i p k -> requires s i p k ->
    (forall fuel, full_run fuel checks body s i p k = Stopped Timeout \/
                  full_run fuel checks body s i p k = Returned (suffix_bit s i p k)) /\
    (forall fuel, length (blocks body) * S (length p - k) <= fuel ->
                  full_run fuel checks body s i p k = Returned (suffix_bit s i p k)) /\
    (forall fuel b, full_run fuel checks body s i p k = Returned b ->
                    (b = true <-> source_suffix s i p k = skipn k p)).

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

Definition bytes_at_run fuel checks body helper callee s i p :=
  start (run_block fuel checks [(helper, false); (callee, true)] false body)
    body [VLexer s; VInt i; VText p].
Definition bytes_at_predicate_run fuel checks helper callee s i p result :=
  run_linked fuel checks callee helper [VBool result; VInt i; VText p; VText s].
Definition bytes_at_predicate_fuel (p : list nat) := 2 + 15 * S (length p).
Definition bytes_at_fuel (p : list nat) := 24 + 4 * length p + 15 * S (length p).

Definition bytes_at_correct (body helper callee : code) : Prop :=
  forall checks s i p, bytes_at_wf s i p -> bytes_at_requires i p ->
    (forall fuel, bytes_at_run fuel checks body helper callee s i p = Stopped Timeout \/
                  bytes_at_run fuel checks body helper callee s i p = Returned (window_bit s i p)) /\
    (forall fuel, bytes_at_fuel p <= fuel ->
                  bytes_at_run fuel checks body helper callee s i p = Returned (window_bit s i p)) /\
    (forall fuel b, bytes_at_run fuel checks body helper callee s i p = Returned b ->
                    (b = true <-> i + length p <= length s /\ window s i p = p)).

Definition bytes_at_predicate_exact (helper callee : code) : Prop :=
  forall checks s i p r, bytes_at_wf s i p -> bytes_at_requires i p ->
    (forall fuel, bytes_at_predicate_run fuel checks helper callee s i p r = Stopped Timeout \/
                  bytes_at_predicate_run fuel checks helper callee s i p r =
                    Returned (Bool.eqb r (window_bit s i p))) /\
    (forall fuel, bytes_at_predicate_fuel p <= fuel ->
                  bytes_at_predicate_run fuel checks helper callee s i p r =
                    Returned (Bool.eqb r (window_bit s i p))).

Definition bytes_at_ensures_on_return (body helper callee : code) : Prop :=
  forall checks s i p fuel r, bytes_at_wf s i p -> bytes_at_requires i p ->
    bytes_at_run fuel checks body helper callee s i p = Returned r ->
    bytes_at_predicate_run (bytes_at_predicate_fuel p) checks helper callee s i p r = Returned true.

Definition bytes_at_determined (helper callee : code) : Prop :=
  forall s i p r1 r2 checks1 checks2 fuel1 fuel2, bytes_at_wf s i p -> bytes_at_requires i p ->
    bytes_at_predicate_run fuel1 checks1 helper callee s i p r1 = Returned true ->
    bytes_at_predicate_run fuel2 checks2 helper callee s i p r2 = Returned true -> r1 = r2.

Definition bytes_at_requires_rejects (body helper callee : code) : Prop :=
  forall s i p fuel, bytes_at_wf s i p -> ~ bytes_at_requires i p ->
    bytes_at_run fuel true body helper callee s i p =
      Stopped (if fuel <? 3 then Timeout else FailedRequires).

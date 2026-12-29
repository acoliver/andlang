From Stdlib Require Import List Arith.
From ContractPilot Require Import Fragment.
Import ListNotations.

Definition bytes64 (s : list nat) : Prop :=
  usize64 (length s) /\ Forall (fun b => b < 256) s.
Definition entry_wf (s : list nat) (i : nat) (p : list nat) (k : nat) : Prop :=
  bytes64 s /\ usize64 i /\ bytes64 p /\ usize64 k.
Definition requires (s : list nat) (i : nat) (p : list nat) (k : nat) : Prop :=
  k <= length p /\ i <= length s /\ length p <= length s - i.

Definition boundary_run fuel checks body s i p k :=
  run fuel checks None body [VText s; VInt i; VText p; VInt k].

(* A lookup relation specifying observable cases, not a source evaluator. *)
Inductive boundary_case (s : list nat) (i : nat) (p : list nat) (k : nat)
    : outcome -> Prop :=
| Base : k = length p -> boundary_case s i p k (Returned true)
| Mismatch : forall x y, k < length p ->
    nth_error s (i + k) = Some x -> nth_error p k = Some y -> x <> y ->
    boundary_case s i p k (Returned false)
| EqualByte : forall x, k < length p ->
    nth_error s (i + k) = Some x -> nth_error p k = Some x ->
    boundary_case s i p k (AtSelfCall s i p (S k)).

Definition boundary_correct (body : code) : Prop :=
  forall checks s i p k, entry_wf s i p k -> requires s i p k ->
    (forall fuel, boundary_run fuel checks body s i p k = Stopped Timeout \/
       boundary_case s i p k (boundary_run fuel checks body s i p k)) /\
    (forall fuel, length (blocks body) <= fuel ->
       boundary_case s i p k (boundary_run fuel checks body s i p k)) /\
    (forall fuel s' i' p' k', boundary_run fuel checks body s i p k = AtSelfCall s' i' p' k' ->
       s' = s /\ i' = i /\ p' = p /\ k' = S k /\
       entry_wf s' i' p' k' /\ requires s' i' p' k' /\ length p' - k' < length p - k).

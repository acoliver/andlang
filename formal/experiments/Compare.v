From Stdlib Require Import List Bool Arith Btauto.
From Core0 Require Import Syntax Memory Core1 GraphRegion GraphCallback GraphJobs.
Import ListNotations.

(* Do these schemes and existing combinators suffice for callback signatures? *)
Module Trial.
Scheme Equality for passing.

Definition pair_eq (x y : passing * ty) :=
  passing_beq (fst x) (fst y) && shape_eqb (snd x) (snd y).
Definition signatures := list_eqb pair_eq.

Theorem identical (xs ys : formals) : signatures xs ys = formals_eqb xs ys.
Proof.
  unfold signatures, formals_eqb.
  revert ys. induction xs as [|[p t] xs IH]; intros [|[q u] ys]; try reflexivity.
  cbn [list_eqb pair_eq fst snd combine length forallb].
  rewrite IH. destruct p, q; cbn; btauto.
Qed.

(* Rejected expressions cannot be compared with generic equality. *)
Example partial : expr_eqb (ViewAsValue (0, [])) (ViewAsValue (0, [])) = false.
Proof. reflexivity. Qed.
End Trial.
Print Assumptions Trial.identical.
Print Assumptions Trial.partial.

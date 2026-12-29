(* Concrete checks complement OgRejected's symbolic row checks. The
   machine here runs the emitted graph with its stand-ins. This does
   not model String contents or prove that lowering preserves execution. *)
From Stdlib Require Import List ZArith.
From Core0 Require Syntax Core2 Typing Effects CallGraph CallCases GraphApply
  OgPairDeferOrder OgPairDeferOrderBad OgClosureLoopBad.
Import ListNotations.

Definition run g :=
  Effects.observe CallCases.never (CallGraph.decode g) 400 (CallGraph.start 0) [] [].

Lemma wrong_excludes_certificate g : run g = Some Effects.Wrong ->
  forall post, ~ CallGraph.certified g post 0 [].
Proof.
  intros W post C.
  assert (M : Typing.matches [] []) by constructor.
  exact (CallGraph.graph_safety _ _ _ _ C CallCases.never 400 [] Effects.Wrong M W).
Qed.

(* The last registered job runs first. Reading and releasing the view
   before the write succeeds. Writing while the view is live goes wrong. *)
Example read_first : run OgPairDeferOrder.g = Some (Effects.Done Syntax.unit_val [] []).
Proof. vm_compute. reflexivity. Qed.
Example write_first : run OgPairDeferOrderBad.g = Some Effects.Wrong.
Proof. vm_compute. reflexivity. Qed.
Theorem write_first_uncertified : forall post, ~ CallGraph.certified OgPairDeferOrderBad.g post 0 [].
Proof. exact (wrong_excludes_certificate _ write_first). Qed.

Module Loop.
Import OgClosureLoopBad.

(* The comparison at PC 6 calls function 3. Its entry moves when the
   compiler inserts cleanup before the stand-ins. Follow the descriptor
   and check that the entry itself returns zero in the printed graph. *)
Definition literal z := CallGraph.Eval (Core2.Atom (Syntax.Lit (Syntax.int_val z))) CallGraph.Give.
Definition comparison_entry := option_map snd (nth_error (CallGraph.functions g) 3).
Definition with_result z :=
  match comparison_entry with
  | Some entry => CallGraph.Program (CallGraph.functions g)
      (fun pc => if Nat.eqb pc entry then Some (literal z) else CallGraph.code g pc)
      (CallGraph.receive g)
  | None => g
  end.

Example printed :
  (exists entry, comparison_entry = Some entry /\ CallGraph.code g entry = Some (literal 0)) /\
  run g = Some (Effects.Done Syntax.unit_val [] []).
Proof. split; [eexists; split | ]; reflexivity. Qed.

(* Any nonzero result enters the body. The closure still holds a shared
   view when the write requires exclusive access. *)
Theorem entered z : z <> 0%Z -> run (with_result z) = Some Effects.Wrong.
Proof. destruct z; [contradiction|reflexivity|reflexivity]. Qed.

Theorem entered_uncertified z : z <> 0%Z ->
  forall post, ~ CallGraph.certified (with_result z) post 0 [].
Proof. intro H. exact (wrong_excludes_certificate _ (entered z H)). Qed.

(* Test requires both successors regardless of which one executes. *)
Theorem rejected z :
  GraphApply.validate10 (with_result z) ifc own ph evidence 0 start main_rows result after = false.
Proof. reflexivity. Qed.
End Loop.

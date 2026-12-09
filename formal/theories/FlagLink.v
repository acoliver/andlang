From Stdlib Require Import List.
From Core0 Require Import Syntax Memory Typing Effects CallGraph.
From Core0 Require Core1 Core1Typing Core2 Core2Typing Live Exit.
Import ListNotations Core1 Core2 Effects CallGraph.

From Core0 Require Import Modular.
From Core0 Require Flags Lifetime.
Section Link.
Variable layout : Lifetime.layout.
Variable R : Flags.refinement.
(* Each local certificate checks permission and preservation against the
   same store predicate. Push and pop must preserve it too. *)
Definition stable g D post exit (L : pred) :=
  forall k F, L k F -> Flags.valid layout g R k /\ obligation g D post exit L (decode g k) F.
Definition proves g D post exit k F :=
  exists L : pred, L k F /\ stable g D post exit L.
Definition function_ok g D d pc :=
  forall P c gs s tail, D d pc P c gs (incoming [s]) -> Core2Typing.inputs_ok P c d gs ->
    signature s = d -> grants s = gs -> compatible P s ->
    proves g D impossible (result_at P s tail)
      (entry d pc P c gs s tail) (P ++ Core2Typing.entry_facts d).
Definition library g D := forall d pc, In (d,pc) (functions g) -> function_ok g D d pc.

(* Each constructor attaches one local invariant to already justified
   continuations. A finite runtime stack suffices even for recursion. *)
Inductive linked (g : program) (D : domain) (post : spec) : pred :=
| Attach : forall (Q : spec) (E L : pred) k F,
    (forall v G, Q v G -> post v G) ->
    stable g D Q E L -> (forall j G, E j G -> linked g D post j G) ->
    L k F -> linked g D post k F.

Theorem link_closed : forall g D post, library g D ->
  Flags.closed layout g post (linked g D post) R.
Proof.
  intros g D post lib. split.
  2: { intros k F [Q E L j G incl body back here]. exact (proj1 (body j G here)). }
  intros k F H. destruct H as [Q E L k F incl body back here].
  pose proof (body k F here) as [_ step].
  eapply Modular.change_post; [exact incl|]. unfold obligation in step.
  eapply widen; [|exact step].
  assert (inside : sub L (linked g D post)).
  { intros j G T. eapply Attach; eassumption. }
  destruct (decode g k); try exact inside; try exact back.
  intros j G [pc [s [tail [member [dom [inputs [sig [gr [-> [-> [compat resume]]]]]]]]]]].
  destruct (lib _ _ member _ _ _ s tail dom inputs sig gr compat) as [B [start ok]].
  eapply Attach; [|exact ok| |exact start].
  - intros ? ? H. contradiction.
  - intros u A ret. apply inside, resume, ret.
Qed.
Theorem link : forall g D post pc F, library g D ->
  proves g D post root (start pc) F -> exists inv : pred, inv (start pc) F /\ Flags.closed layout g post inv R.
Proof.
  intros g D post pc F lib [L [H S]]. exists (linked g D post).
  split; [|now apply link_closed].
  eapply Attach; [|exact S| |exact H]; firstorder.
Qed.


Fixpoint path g D post E n k F :=
  match n with
  | 0 => False
  | S m => Flags.valid layout g R k /\
      obligation g D post E (path g D post E m) (decode g k) F
  end.
Lemma straight g D post E k F :
  (exists n, path g D post E n k F) -> proves g D post E k F.
Proof.
  intros H. exists (fun j G => exists n, path g D post E n j G).
  split; [exact H|]. intros j G [[|n] T]; [contradiction|].
  destruct T as [V O]. split; [exact V|]. eapply grow; [|exact O].
  intros u A B. now exists n.
Qed.
End Link.

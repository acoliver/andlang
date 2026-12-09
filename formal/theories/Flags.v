From Stdlib Require Import List.
From Core0 Require Import Syntax Memory Typing Effects CallGraph Lifetime.
Import ListNotations Effects CallGraph Lifetime.

(* A refinement describes permissible occupancy patterns at a PC.
   It is checked on all ordinary successors, including both sides of
   joins. No permission is inferred from an unknown initialization bit. *)
Definition refinement := control -> store -> Prop.
Definition valid L g (R : refinement) k :=
  forall M, R k M ->
    permitted L M (request_of (decode g k)) /\
    forall fails log N t j, execute fails (decode g k) M log = More N t j -> R j N.
Definition closed L g post inv R :=
  Effects.closed post inv (decode g) /\
  forall k F, inv k F -> valid L g R k.
Definition admitted_state inv (R : refinement) k M := typed inv k M /\ R k M.
Theorem step : forall L g post inv R, closed L g post inv R ->
  forall fails k M log, admitted_state inv R k M ->
  safe post inv (advance L fails g k M log) /\
  match advance L fails g k M log with More N _ j => R j N | _ => True end.
Proof.
  intros L g post inv R [graph guard] fails k M log [[F [H T]] V].
  destruct (guard k F T M V) as [legal carry].
  assert (A : typed inv k M) by (exists F; auto).
  unfold advance. rewrite (plan_exact _ _ _ legal).
  pose proof (Effects.progress_preservation fails post inv (decode g) graph k M log A) as S.
  destruct (execute fails (decode g k) M log) eqn:E; try contradiction;
    destruct (drain_exact fails M log (expected L M (request_of (decode g k)))
      (execute fails (decode g k) M)) as [D|[pre [id [tail [_ [_ [_ D]]]]]]];
    rewrite D; try solve [split; exact Logic.I];
    pose proof (Effects.progress_preservation fails post inv (decode g) graph k M
      (log ++ expected L M (request_of (decode g k))) A) as B;
    (split; [exact B|]);
    destruct (execute fails (decode g k) M (log ++ expected L M (request_of (decode g k)))) eqn:J; try exact Logic.I; eapply carry; eassumption.
Qed.
Theorem prefixes : forall L g post inv R, closed L g post inv R ->
  forall fails fuel k M log out, admitted_state inv R k M ->
  observe fuel L fails g k M log = Some out -> safe post inv out.
Proof.
  intros L g post inv R C fails fuel. induction fuel; intros k M log out H E; [discriminate|].
  destruct (step _ _ _ _ _ C fails k M log H) as [S T].
  cbn [observe] in E. destruct (advance L fails g k M log);
    [|eapply IHfuel; [split; eassumption|eassumption]| |]; inversion E; subst; exact S.
Qed.
Fixpoint pre L g post R n k F :=
  match n with
  | 0 => False
  | S m => valid L g R k /\ checks post (pre L g post R m) (decode g k) F
  end.
Definition finite L g post R k F := exists n, pre L g post R n k F.
Theorem finite_closed : forall L g post R, closed L g post (finite L g post R) R.
Proof.
  intros. split.
  - intros k F [[|n] H]; [contradiction|]. destruct H as [_ T].
    eapply widen; [|exact T]. intros j G U. now exists n.
  - intros k F [[|n] H]; [contradiction|exact (proj1 H)].
Qed.

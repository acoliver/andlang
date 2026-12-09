From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing Core2Soundness Effects CallGraph.
From Core0 Require Core1 Core1Typing Core1Soundness Live.
Import ListNotations Core1 Core2 Core2Typing Effects CallGraph.

(* Compare the actual transitions after cleanup, with arbitrary older
   stacks and destinations. Their correspondence is a separate obligation. *)
Section Boundary.
Variable T : table.
Variables I J : layout.
Variables C D : scope.
Variable u : consumer.
Variable src : list Core2.frame.
Variable dst : list saved.
Variable d : definition.
Variable gs : list (option grant).
Variable k : sink.
Variable rs : list region.
Variable ns : Live.names.
Variable g : program.
Definition parent := Frame J D rs ns.
Definition source v M := Running T M I C (Core2.Deliver v ToCaller)
  (Core2.Frame J D (ValueDest u)::src).
Definition target v := State (Frame I C [] Live.empty)
  (Saved parent d gs k::dst) (Unwind (Return v) []).
Definition agree v M :=
  advance (source v M) =
    Core2.More (Running T (firstn (bottom I) M) J D (Core2.Deliver v u) src) /\
  execute (fun _ => false) (decode g (target v)) M [] =
    More (firstn (bottom I) M) [] (State parent dst (Deliver v k)).

Lemma pop_exact : forall t v M, returns d = Owned t ->
  (agree v M <-> shape_eqb (shape v) t = true).
Proof.
  intros t v M R. unfold agree, target, decode. simpl. unfold unwind_step, return_step. simpl. rewrite R.
  destruct (shape_eqb _ _).
  - split; [reflexivity|intros; split; reflexivity].
  - split; [intros [_ H]; discriminate|discriminate].
Qed.

(* This also covers results computed by nested calls once the typed
   delivery point is reached with the same saved signature. *)
Theorem typed_delivery : forall P F M v,
  Core1Typing.base_ok I P -> matches (P++F) M ->
  control_type T I C P F (Core2.Deliver v ToCaller) (Some d) ->
  matches P (firstn (bottom I) M) /\ agree v M.
Proof.
  intros P F M v B A H. split.
  - unfold Core1Typing.base_ok in B. rewrite B.
    eapply Core1Soundness.matches_pop. exact A.
  - inversion H; subst.
    match goal with E : consumer_type _ _ _ _ _ _ _ _ |- _ => inversion E; subst end.
    apply (pop_exact (shape v) v M); [assumption|apply shape_eqb_refl].
Qed.

(* Derive the side condition from the existing tail judgment, including
   any changes the atom makes to the store before the frame is popped. *)
Theorem typed_tail_pop : forall P F e M t,
  returns d = Owned t ->
  tail_type T I C P F d (ReturnOwned (Atom e)) ->
  Core1Typing.base_ok I P -> matches (P++F) M ->
  exists v N, atom_eval I C M e = Some (v,N) /\ shape v = t /\
    matches P (firstn (bottom I) N) /\ agree v N.
Proof.
  intros P F e M t R H B A. inversion H; subst.
  match goal with E : returns d = Owned _ |- _ => rewrite R in E; inversion E; subst end.
  match goal with E : expr_type2 _ _ _ _ _ _ _ _ |- _ => inversion E; subst end.
  match goal with E : Core2Typing.atom_type _ _ _ _ _ _ _ |- _ => destruct (guarded_atom_sound _ _ _ _ _ _ _ _ B A E)
    as [v [N [Ev [S Post]]]] end.
  exists v,N. split; [exact Ev|]. split; [exact S|].
  eapply typed_delivery; [exact B|exact Post|].
  apply CDeliver, UReturn. now rewrite S.
Qed.
End Boundary.

(* Reach the mismatch from both entry points. The caller discards the
   result, so even a value that is never inspected can break equivalence. *)
Definition callee t := Def [] (Owned t) [] Skip1 (ReturnOwned (Atom (Lit unit_val))).
Definition caller_stmt := Eval1 (Call 0 []).
Definition example_graph t := Program [(callee t,2)]
  (fun p => match p with
   | 0 => Some (Eval (Call 0 []) (Ignore 1))
   | 1 | 2 => Some (Eval (Atom (Lit unit_val)) Give)
   | _ => None end) (fun _ => None).
Example source_accepts : forall t, exists c,
  Core2.reaches (Core2.start (Core2.Program [callee t] caller_stmt) []) c /\
  advance c = Core2.Done [].
Proof.
  intro t. eexists. split.
  - do 8 (eapply Step2; [reflexivity|]). constructor.
  - reflexivity.
Qed.
Example graph_refuses : observe (fun _ => false) (decode (example_graph int_ty))
  24 (start 0) [] [] = Some Wrong.
Proof. reflexivity. Qed.
Example graph_accepts : observe (fun _ => false) (decode (example_graph (shape unit_val)))
  24 (start 0) [] [] = Some (Done unit_val [] []).
Proof. reflexivity. Qed.

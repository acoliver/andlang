From Stdlib Require Import List.
From Core0 Require Import Origins.
Import ListNotations.

(* The graph and exit obligation belong to the specification. Only I is
   supplied by the prover. None means missing code, Some [] means exit.
   Multiple environments at a join preserve path alternatives. *)
Definition graph := nat -> option (list (op * nat)).
Definition invariant := nat -> env -> Prop.
Record certificate (g : graph) (entry : nat) (post : env -> Prop)
    (I : invariant) : Prop := {
  starts : I entry [];
  closed : forall p E, I p E ->
    exists es, g p = Some es /\ (es = [] -> post E) /\
      forall a q, In (a,q) es ->
        exists F, transfer E a = Some F /\ I q F
}.

Inductive walk (g : graph) : nat -> list op -> nat -> Prop :=
| Here : forall p, walk g p [] p
| Follow : forall p es a q xs r, g p = Some es -> In (a,q) es ->
    walk g q xs r -> walk g p (a::xs) r.

Lemma prefix : forall g entry post I, certificate g entry post I ->
    forall p xs r, walk g p xs r -> forall E, I p E ->
      exists F, derives E xs F /\ I r F.
Proof.
  intros g entry post I [_ step] p xs r path.
  induction path as [p|p es a q xs r at_p member tail IH]; intros E ok.
  - exists E. split; [constructor|assumption].
  - destruct (step p E ok) as [edges [H [_ all]]].
    rewrite at_p in H. inversion H; subst edges.
    destruct (all a q member) as [F [T J]].
    destruct (IH F J) as [G [D K]].
    exists G. split; [eapply Edge; eassumption|assumption].
Qed.

(* Every finite prefix, including arbitrarily many trips around a loop.
   This is safety. A program need never reach an exit. *)
Theorem witness_safety : forall g entry post I, certificate g entry post I ->
  forall xs r, walk g entry xs r -> forall C V,
    exists F D W es, g r = Some es /\ I r F /\ (es = [] -> post F) /\
      run C V xs = Some (D,W) /\ agrees F D W.
Proof.
  intros g entry post I cert xs r path C V.
  destruct (prefix g entry post I cert entry xs r path [] (starts _ _ _ _ cert))
    as [F [T H]].
  destruct (closed _ _ _ _ cert r F H) as [es [node [exit_rule _]]].
  assert (A : agrees [] C V) by (intros n o K; discriminate).
  destruct (origin_safety _ _ _ T C V A) as [D [W [R B]]].
  exists F,D,W,es. auto 8.
Qed.

Module Tests.
Definition borrow := Bind 0 (Loan Examples.root).
Definition write := Write Examples.root.
Definition released (E : env) := E = [].
Definition loop : graph := fun p =>
  match p with
  | 0 => Some [(borrow,1)]
  | 1 => Some [(Pass,1);(Use 0,2)]
  | 2 => Some [(Last 0,3)]
  | 3 => Some [(write,4)]
  | 4 => Some []
  | _ => None
  end.
Definition live : invariant := fun p E =>
  match p with
  | 0 | 3 | 4 => E = []
  | 1 | 2 => E = [(0,Loan Examples.root)]
  | _ => False
  end.
Example accepts_loop : certificate loop 0 released live.
Proof.
  split; [reflexivity|].
  intros [|[|[|[|[|p]]]]] E H; simpl in H; try contradiction; subst E;
    eexists; split; try reflexivity.
  all: split; [unfold released; congruence|].
  all: intros a q member; simpl in member;
    repeat match type of member with _ \/ _ => destruct member as [member|member] end; try contradiction;
    inversion member; subst; eexists; split; reflexivity.
Qed.

(* A checker considering only the scalar predecessor would allow the
   write. No choice of invariant can make the borrowed predecessor safe. *)
Definition join : graph := fun p =>
  match p with
  | 0 => Some [(Bind 0 Scalar,1);(borrow,1)]
  | 1 => Some [(write,2)]
  | 2 => Some [(Use 0,3)]
  | 3 => Some []
  | _ => None
  end.
Example rejects_join : forall I post, ~ certificate join 0 post I.
Proof.
  intros I post cert.
  assert (path : walk join 0 [borrow;write] 2).
  { eapply Follow with (q:=1); [reflexivity|right; left; reflexivity|].
    eapply Follow with (q:=2); [reflexivity|left; reflexivity|constructor]. }
  destruct (prefix _ _ _ _ cert _ _ _ path [] (starts _ _ _ _ cert))
    as [F [D _]].
  apply exact_check in D. discriminate.
Qed.
Example rejects_missing_exit : forall I post,
    ~ certificate (fun _ => None) 0 post I.
Proof.
  intros I post [start step]. destruct (step 0 [] start) as [es [H _]].
  discriminate.
Qed.
Definition join_ok : graph := fun p =>
  match p with
  | 0 => Some [(Bind 0 Scalar,1);(borrow,1)]
  | 1 => Some [(Use 0,2)]
  | 2 => Some [(Last 0,3)]
  | 3 => Some [(write,4)]
  | 4 => Some []
  | _ => None
  end.
Definition either : invariant := fun p E =>
  match p with
  | 0 | 3 | 4 => E = []
  | 1 | 2 => E = [(0,Scalar)] \/ E = [(0,Loan Examples.root)]
  | _ => False
  end.
Example accepts_join : certificate join_ok 0 released either.
Proof.
  split; [reflexivity|].
  intros [|[|[|[|[|p]]]]] E H; simpl in H; try contradiction;
    try (destruct H as [H|H]); subst E;
    eexists; (split; [reflexivity|]);
    (split; [unfold released; congruence|]);
    intros a q member; simpl in member;
    repeat match type of member with _ \/ _ => destruct member as [member|member] end;
    try contradiction; inversion member; subst;
    eexists; (split; [reflexivity|]); simpl;
    first [reflexivity | left; reflexivity | right; reflexivity].
Qed.
End Tests.

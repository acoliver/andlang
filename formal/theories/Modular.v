From Stdlib Require Import List.
From Core0 Require Import Syntax Memory Typing Effects CallGraph.
From Core0 Require Core1 Core1Typing Core2 Core2Typing Live Exit.
Import ListNotations Core1 Core2 Effects CallGraph.

Definition pred := control -> facts -> Prop.
Definition spec := value -> facts -> Prop.
Definition domain := definition -> nat -> facts -> scope -> list (option grant) -> option (nat * nat) -> Prop.
Definition any : domain := fun _ _ _ _ _ _ => True.
Definition entry d pc (P : facts) c gs s tail :=
  State (Frame (callee_layout (length P) d) (callee_scope c gs) [] Live.empty)
        (s::tail) (At pc).

(* Exactly the continuations a caller must support. Preserve its prefix.
   A returned grant must come from the declared selector and scope rule. *)
Inductive result_at (P : facts) (s : saved) (tail : list saved) : pred :=
| ByValue : forall t v, returns (signature s) = Owned t -> shape v = t ->
    result_at P s tail (State (caller s) tail (Deliver v (destination s))) P
| ByView : forall m t o n fs q c,
    returns (signature s) = View m t o -> destination s = BindView q ->
    Core1Typing.selector (parameters (signature s)) m t o n fs ->
    return_scope (current (caller s)) (grants s) (parameters (signature s)) m o n fs = Some c ->
    result_at P s tail (State (open_region (caller s) Exit.Block c) tail (At q)) P
| ByScoped : forall t o n ns u v x q c,
    returns (signature s) = Scoped t o -> destination s = BindScoped (Store (Owner (x,[])) q) ->
    shape v = t -> origin_indices (parameters (signature s)) o = n :: ns ->
    Core1Typing.selector (parameters (signature s)) Shared u o n [] ->
    return_scope (current (caller s)) (grants s) (parameters (signature s)) Shared o n [] = Some c ->
    result_at P s tail (State (bind_block (caller s) c x) tail
      (Install (Owner (x,[])) v [] (Restore (seal (local (layout_of (caller s)) (x,[])) c) q))) P.
Definition sub (A B : pred) := forall k F, A k F -> B k F.
Definition root : pred := fun _ _ => False.

(* The caller supplies a continuation proof for every signature result.
   No premise inspects the body or recursively requests its proof. *)
Definition compatible (P : facts) (s : saved) :=
  match returns (signature s) with
  | Owned _ => True
  | Scoped _ _ => (exists x q, destination s = BindScoped (Store (Owner (x,[])) q)) /\
      Core2Typing.inputs_ok P (current (caller s)) (signature s) (grants s)
  | View _ _ _ => (exists q, destination s = BindView q) /\
      Core2Typing.inputs_ok P (current (caller s)) (signature s) (grants s)
  end.
Definition route (g : program) (D : domain) (exit local : pred)
  (op : effect control) (F : facts) : pred :=
  match op with
  | Push c d gs _ _ => fun k G =>
      exists pc s tail, In (d,pc) (functions g) /\ D d pc F c gs (incoming [s]) /\
        Core2Typing.inputs_ok F c d gs /\ signature s = d /\ grants s = gs /\
        k = entry d pc F c gs s tail /\ G = F ++ Core2Typing.entry_facts d /\
        compatible F s /\ sub (result_at F s tail) local
  | Pop _ _ | Project _ _ _ _ _ _ _ => exit
  | _ => local
  end.
Definition obligation g D (post : spec) exit local op F :=
  checks post (route g D exit local op F) op F.
Definition stable g D post exit (L : pred) :=
  forall k F, L k F -> obligation g D post exit L (decode g k) F.
Definition proves g D post exit k F :=
  exists L : pred, L k F /\ stable g D post exit L.
Definition impossible : spec := fun _ _ => False.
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

Lemma change_post : forall (A B : spec) (L : pred) op F,
  (forall v G, A v G -> B v G) -> checks A L op F -> checks B L op F.
Proof. intros. destruct op; simpl in *; auto. Qed.
Theorem link_closed : forall g D post, library g D ->
  closed post (linked g D post) (decode g).
Proof.
  intros g D post lib k F H. destruct H as [Q E L k F incl body back here].
  specialize (body k F here) as step.
  eapply change_post; [exact incl|]. unfold obligation in step.
  eapply widen; [|exact step].
  assert (inside : sub L (linked g D post)).
  { intros j G T. eapply Attach; eassumption. }
  destruct (decode g k); try exact inside; try exact back.
  intros j G [pc [s [tail [member [dom [inputs [sig [gr [-> [-> [compat resume]]]]]]]]]]].
  destruct (lib _ _ member _ _ _ s tail dom inputs sig gr compat) as [B [start ok]].
  eapply Attach; [|exact ok| |exact start].
  - intros ? ? H. contradiction.
  - intros u A R. apply inside, resume, R.
Qed.
Theorem link : forall g D post pc F, library g D ->
  proves g D post root (start pc) F -> certified g post pc F.
Proof.
  intros g D post pc F lib [L [H S]]. exists (linked g D post).
  split; [|now apply link_closed].
  eapply Attach; [|exact S| |exact H]; firstorder.
Qed.

Lemma grow : forall g D post E A B op F, sub A B ->
  obligation g D post E A op F -> obligation g D post E B op F.
Proof.
  intros g D post E A B op F inc H. unfold obligation in *.
  eapply widen; [|exact H]. destruct op; simpl; try exact inc; try solve [auto].
  intros j G [pc [s [tail [M [U [I [S [T [K [J [C R]]]]]]]]]]].
  exists pc,s,tail. split; [exact M|]. split; [exact U|]. split; [exact I|]. split; [exact S|]. split; [exact T|]. split; [exact K|]. split; [exact J|]. split; [exact C|]. unfold sub in *. eauto.
Qed.

(* Finite straight-line segments may stop at a cut invariant. Calls
   stop at signatures. Neither loops nor recursion consume proof fuel. *)
Fixpoint segment g D post E (cut : pred) n k F :=
  match n with
  | 0 => cut k F
  | S m => obligation g D post E (segment g D post E cut m) (decode g k) F
  end.
Theorem segments : forall g D post E (cut : pred) k F,
  (forall j G, cut j G -> exists n, segment g D post E cut (S n) j G) ->
  (exists n, segment g D post E cut n k F) -> proves g D post E k F.
Proof.
  intros g D post E cut k F cycle start.
  exists (fun j G => exists n, segment g D post E cut n j G). split; [exact start|].
  intros j G [[|n] H].
  - destruct (cycle _ _ H) as [m T]. simpl in T. eapply grow; [|exact T].
    intros u A B. now exists m.
  - simpl in H. eapply grow; [|exact H]. intros u A B. now exists n.
Qed.

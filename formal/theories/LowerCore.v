From Stdlib Require Import List Arith Lia ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph.
From Core0 Require Core1 Core2 Exit Live.
Import ListNotations Core1 Core2 Effects CallGraph.

(* The fragment is recognized by construction. A failed translation is
   explicit even if unsupported syntax occurs on an unreachable arm. *)
Definition halt := CallGraph.Eval (Atom (Lit unit_val)) Give.
Fixpoint build (s : statement) (base out : nat) : option (nat * list node) :=
  match s with
  | Skip1 => Some (out,[])
  | Eval1 (Atom e) => Some (base,[Eval (Atom e) (Ignore out)])
  | Assign1 a (Atom e) => Some (base,[Eval (Atom e) (Store a out)])
  | Seq1 l r =>
      match build r base out with
      | Some (mid,b) =>
          match build l (base + length b) mid with
          | Some (pc,a) => Some (pc,b++a)
          | None => None end
      | None => None end
  | If1 (Atom e) l r =>
      match build l (S base) out with
      | Some (y,a) =>
          match build r (S base + length a) out with
          | Some (n,b) => Some (base,Eval (Atom e) (Test y n)::(a++b))
          | None => None end
      | None => None end
  | While1 (Atom e) b =>
      match build b (S base) base with
      | Some (pc,a) => Some (base,Eval (Atom e) (Test pc out)::a)
      | None => None end
  | Borrow1 m src b =>
      match build b (S base) base with
      | Some (pc,a) => Some (S base + length a,FallTo out::(a++[Borrow m src pc]))
      | None => None end
  | _ => None
  end.
Definition lower s :=
  match build s 1 0 with
  | Some (pc,nodes) => Some (Program [] (nth_error (halt::nodes)) (fun _ => None),pc)
  | None => None end.

Section Layout.
Variable g : program.
Inductive placed : statement -> nat -> nat -> Prop :=
| Empty : forall q, placed Skip1 q q
| Discarded : forall e p q, code g p = Some (Eval (Atom e) (Ignore q)) ->
    placed (Eval1 (Atom e)) p q
| Stored : forall a e p q, code g p = Some (Eval (Atom e) (Store a q)) ->
    placed (Assign1 a (Atom e)) p q
| Sequence : forall a b p m q, placed a p m -> placed b m q -> placed (Seq1 a b) p q
| Branch : forall e a b p y n q, code g p = Some (Eval (Atom e) (Test y n)) ->
    placed a y q -> placed b n q -> placed (If1 (Atom e) a b) p q
| Loop : forall e b p y q, code g p = Some (Eval (Atom e) (Test y q)) ->
    placed b y p -> placed (While1 (Atom e) b) p q
| Scoped : forall m a b p y z q, code g p = Some (Borrow m a y) ->
    placed b y z -> code g z = Some (FallTo q) -> placed (Borrow1 m a b) p q.

Definition contains base (xs : list node) :=
  forall i x, nth_error xs i = Some x -> code g (base+i) = Some x.
Lemma head : forall b x xs, contains b (x::xs) -> code g b = Some x.
Proof. intros. replace b with (b+0) by lia. apply H. reflexivity. Qed.
Lemma tail : forall b x xs, contains b (x::xs) -> contains (S b) xs.
Proof. intros b x xs H i v E. replace (S b+i) with (b+S i) by lia. apply H. exact E. Qed.
Lemma split_code : forall b a c, contains b (a++c) ->
  contains b a /\ contains (b+length a) c.
Proof.
  intros b a c H. split; intros i v E.
  - apply H. rewrite nth_error_app1; auto. apply nth_error_Some. congruence.
  - rewrite <- Nat.add_assoc. apply H. rewrite nth_error_app2 by lia.
    replace (length a+i-length a) with i by lia. assumption.
Qed.
Theorem built : forall s base q p xs, build s base q = Some (p,xs) ->
  contains base xs -> placed s p q.
Proof.
  induction s as [|[e|]|a [e|]|a A b B|[e|] a A b B|[e|] b B|m a b B|];
    intros base q p xs E H; simpl in E; try discriminate.
  - inversion E; constructor.
  - inversion E; subst. constructor. eapply head; eauto.
  - inversion E; subst. constructor. eapply head; eauto.
  - destruct (build b base q) as [[mid ys]|] eqn:R; try discriminate.
    destruct (build a _ mid) as [[pc zs]|] eqn:L; inversion E; subst.
    apply split_code in H as [Y Z]. eapply Sequence; [eapply A|eapply B]; eassumption.
  - destruct (build a (S base) q) as [[y ys]|] eqn:L; try discriminate.
    destruct (build b _ q) as [[n zs]|] eqn:R; inversion E; subst.
    destruct (split_code _ _ _ (tail _ _ _ H)) as [Y Z].
    eapply Branch; [eapply head; exact H|eapply A|eapply B]; eassumption.
  - destruct (build b (S base) base) as [[y ys]|] eqn:R; inversion E; subst.
    eapply Loop; [eapply head; exact H|eapply B; [exact R|eapply tail; exact H]].
  - destruct (build b (S base) base) as [[y ys]|] eqn:R; inversion E; subst.
    destruct (split_code _ _ _ (tail _ _ _ H)) as [Y Z].
    eapply Scoped; [eapply head; exact Z|eapply B; eassumption|eapply head; exact H].
Qed.
End Layout.
Theorem layout_ok : forall s g p, lower s = Some (g,p) ->
  code g 0 = Some halt /\ placed g s p 0.
Proof.
  intros s g p H. unfold lower in H. destruct (build s 1 0) as [[q xs]|] eqn:E;
    inversion H; subst. split; [reflexivity|]. eapply built; [exact E|].
  intros i x B. exact B.
Qed.

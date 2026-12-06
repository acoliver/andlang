From Stdlib Require Import List Bool.
From Core0 Require Import Syntax.
Import ListNotations.

Fixpoint tree_map {F G} (f : forall A : Type, F A -> G A) (t : tree F) : tree G :=
  match t with
  | Int x => Int (f _ x)
  | Unit x => Unit (f _ x)
  | Record l r => Record (tree_map f l) (tree_map f r)
  end.

Definition shape {F} : tree F -> ty := tree_map (fun _ _ => tt).
Definition mark (b : bool) : ty -> tree bit := tree_map (fun _ _ => b).
Definition empty_cells : ty -> tree option := tree_map (fun A _ => @None A).
Definition occupied : value -> tree option := tree_map (fun _ x => Some x).

Fixpoint shape_eqb (a b : ty) : bool :=
  match a, b with
  | Int _, Int _ | Unit _, Unit _ => true
  | Record l r, Record l' r' => shape_eqb l l' && shape_eqb r r'
  | _, _ => false
  end.

Fixpoint get_fields {F} (t : tree F) (p : path) {struct p} : option (tree F) :=
  match p, t with
  | [], _ => Some t
  | Fst :: p', Record l _ => get_fields l p'
  | Snd :: p', Record _ r => get_fields r p'
  | _, _ => None
  end.

Fixpoint set_fields {F} (p : path) (t new : tree F) : option (tree F) :=
  match p, t with
  | [], _ => Some new
  | Fst :: p', Record l r => option_map (fun l' => Record l' r) (set_fields p' l new)
  | Snd :: p', Record l r => option_map (Record l) (set_fields p' r new)
  | _, _ => None
  end.

Fixpoint replace_local {A} (n : nat) (xs : list A) (new : A) : option (list A) :=
  match n, xs with
  | _, [] => None
  | O, _ :: rest => Some (new :: rest)
  | S n', x :: rest => option_map (cons x) (replace_local n' rest new)
  end.

Definition get {F} (mem : list (tree F)) (p : place) : option (tree F) :=
  match nth_error mem (fst p) with
  | Some t => get_fields t (snd p)
  | None => None
  end.

Definition put {F} (mem : list (tree F)) (p : place) (new : tree F)
    : option (list (tree F)) :=
  match nth_error mem (fst p) with
  | Some t =>
      match set_fields (snd p) t new with
      | Some t' => replace_local (fst p) mem t'
      | None => None
      end
  | None => None
  end.

(* Relation liftings shared by the store simulation and the branch join. *)
Inductive tree_rel {F G} (R : forall A : Type, F A -> G A -> Prop)
    : tree F -> tree G -> Prop :=
| RelInt : forall a b, R _ a b -> tree_rel R (Int a) (Int b)
| RelUnit : forall a b, R _ a b -> tree_rel R (Unit a) (Unit b)
| RelRecord : forall l l' r r',
    tree_rel R l l' -> tree_rel R r r' -> tree_rel R (Record l r) (Record l' r').

Definition mem_rel {F G} (R : forall A : Type, F A -> G A -> Prop) :=
  Forall2 (tree_rel R).

Lemma shape_eqb_refl : forall t, shape_eqb t t = true.
Proof. induction t; cbn [shape_eqb]; auto. now rewrite IHt1, IHt2. Qed.

Lemma related_shape : forall F G R (t : tree F) (u : tree G),
    tree_rel R t u -> shape t = shape u.
Proof. intros F G R t u H; induction H; cbn [shape tree_map]; now rewrite ?IHtree_rel1, ?IHtree_rel2. Qed.

Lemma related_nth : forall A B (R : A -> B -> Prop) xs ys n x,
    Forall2 R xs ys -> nth_error xs n = Some x ->
    exists y, nth_error ys n = Some y /\ R x y.
Proof.
  intros A B R xs ys n x H. revert n x.
  induction H; intros [|n] a E; simpl in *; try discriminate.
  - inversion E; subst. eauto.
  - eauto.
Qed.

Lemma related_get_fields : forall F G R p (t : tree F) (u : tree G) a,
    tree_rel R t u -> get_fields t p = Some a ->
    exists b, get_fields u p = Some b /\ tree_rel R a b.
Proof.
  intros F G R p. induction p as [|f p IH]; intros t u a H E.
  - simpl in *. inversion E; subst. eauto.
  - destruct H; try (destruct f; discriminate).
    destruct f; simpl in *; eauto.
Qed.

Lemma related_get : forall F G R (M : list (tree F)) (N : list (tree G)) p a,
    mem_rel R M N -> get M p = Some a ->
    exists b, get N p = Some b /\ tree_rel R a b.
Proof.
  intros F G R M N p a H. unfold get.
  destruct (nth_error M (fst p)) as [t|] eqn:E; try discriminate.
  destruct (related_nth _ _ _ _ _ _ _ H E) as [u [Eu Hu]].
  rewrite Eu. eauto using related_get_fields.
Qed.

Lemma related_set_fields : forall F G R p (t : tree F) (u : tree G) a b t',
    tree_rel R t u -> tree_rel R a b -> set_fields p t a = Some t' ->
    exists u', set_fields p u b = Some u' /\ tree_rel R t' u'.
Proof.
  intros F G R p. induction p as [|f p IH]; intros t u a b t' H Hab E.
  - simpl in *. inversion E; subst. eauto.
  - destruct H as [x y H|x y H|l l' r r' Hl Hr]; try (destruct f; discriminate).
    destruct f; simpl in *.
    + destruct (set_fields p l a) as [x|] eqn:Ex; try discriminate.
      destruct (IH _ _ _ _ _ Hl Hab Ex) as [y [Ey Hy]].
      rewrite Ey. inversion E; subst. eexists; split; [reflexivity|constructor; assumption].
    + destruct (set_fields p r a) as [x|] eqn:Ex; try discriminate.
      destruct (IH _ _ _ _ _ Hr Hab Ex) as [y [Ey Hy]].
      rewrite Ey. inversion E; subst. eexists; split; [reflexivity|constructor; assumption].
Qed.

Lemma related_replace_local : forall A B (R : A -> B -> Prop) xs ys n a b xs',
    Forall2 R xs ys -> R a b -> replace_local n xs a = Some xs' ->
    exists ys', replace_local n ys b = Some ys' /\ Forall2 R xs' ys'.
Proof.
  intros A B R xs ys n a b xs' H Hab. revert n xs'.
  induction H; intros [|n] xs' E; simpl in *; try discriminate.
  - inversion E; subst. eauto using Forall2.
  - destruct (replace_local n l a) as [us|] eqn:Eu; try discriminate.
    destruct (IHForall2 n us Eu) as [vs [Ev Hv]].
    rewrite Ev. inversion E; subst. eexists; split; [reflexivity|constructor; assumption].
Qed.

Lemma related_put : forall F G R (M : list (tree F)) (N : list (tree G)) p a b M',
    mem_rel R M N -> tree_rel R a b -> put M p a = Some M' ->
    exists N', put N p b = Some N' /\ mem_rel R M' N'.
Proof.
  intros F G R M N p a b M' H Hab. unfold put.
  destruct (nth_error M (fst p)) as [t|] eqn:E; try discriminate.
  destruct (related_nth _ _ _ _ _ _ _ H E) as [u [Eu Hu]]. rewrite Eu.
  destruct (set_fields (snd p) t a) as [t'|] eqn:Et; try discriminate.
  destruct (related_set_fields _ _ _ _ _ _ _ _ _ Hu Hab Et) as [u' [E' Hu']].
  rewrite E'. eauto using related_replace_local.
Qed.

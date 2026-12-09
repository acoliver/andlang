From Stdlib Require Import List Bool Arith Sorting.Permutation.
From Core0 Require Import Syntax.
Import ListNotations.

(* Edges after pattern and control elaboration. A name may denote a
   local, a projected view slot or the saved result. A successful
   variant match borrows the discriminated place. An indexed binding
   borrows the collection prefix, as in Index. A copied scalar carries
   no protection. A failing match takes a different edge. *)
Inductive origin := Scalar | Loan (p : place).
Inductive op :=
| Bind (dst : nat) (source : origin)
| AssignView (dst src : nat)
| Last (name : nat)
| Use (name : nat)
| Write (p : place)
| Pass
| Unknown.
Definition env := list (nat * origin).
Fixpoint lookup (n : nat) (E : env) :=
  match E with
  | [] => None
  | (k,o)::rest => if Nat.eqb n k then Some o else lookup n rest
  end.
Definition forget (n : nat) (E : env) :=
  filter (fun b => negb (Nat.eqb n (fst b))) E.
(* Reachable environments are kept in ascending name order. Remove
   any previous binding before insertion. The validator still compares
   exact rows. No origin information is discarded at joins. *)
Fixpoint insert n o (E : env) : env :=
  match E with
  | [] => [(n,o)]
  | (k,v)::rest =>
      if n <? k then (n,o)::E else (k,v)::insert n o rest
  end.
Definition bind n o E := insert n o (forget n E).

Lemma inserted : forall n o E, Permutation (insert n o E) ((n,o)::E).
Proof.
  intros n o E. induction E as [|[k v] E IH]; simpl; [reflexivity|].
  destruct (n <? k); [reflexivity|].
  eapply perm_trans; [apply perm_skip; exact IH|apply perm_swap].
Qed.
Lemma lookup_insert : forall n o E k,
  ~ In n (map fst E) ->
  lookup k (insert n o E) = lookup k ((n,o)::E).
Proof.
  intros n o E. induction E as [|[j v] E IH]; intros k fresh; [reflexivity|].
  simpl in fresh. cbn [insert]. destruct (n <? j); [reflexivity|].
  simpl. rewrite IH by tauto. simpl.
  destruct (k =? j) eqn:A, (k =? n) eqn:B; try reflexivity.
  apply Nat.eqb_eq in A. apply Nat.eqb_eq in B. subst. tauto.
Qed.
Lemma absent : forall n E, ~ In n (map fst (forget n E)).
Proof.
  intros n E H. apply in_map_iff in H as [[k v] [eq K]].
  apply filter_In in K as [_ B]. simpl in *. subst. now rewrite Nat.eqb_refl in B.
Qed.
Definition excludes p o :=
  match o with Scalar => true | Loan q => negb (overlaps p q) end.

(* A last-use hint can shorten a loan only if all later uses still type.
   Unknown operations fail closed. Pass preserves every live origin. *)
Definition transfer E op :=
  match op with
  | Bind n o => Some (bind n o E)
  | AssignView n k => option_map (fun o => bind n o E) (lookup k E)
  | Last n => Some (forget n E)
  | Use n => match lookup n E with Some _ => Some E | None => None end
  | Write p => if forallb (fun b => excludes p (snd b)) E then Some E else None
  | Pass => Some E
  | Unknown => None
  end.
Inductive derives : env -> list op -> env -> Prop :=
| Nil : forall E, derives E [] E
| Edge : forall E a F xs G, transfer E a = Some F ->
    derives F xs G -> derives E (a::xs) G.

Fixpoint check E xs :=
  match xs with
  | [] => Some E
  | a::rest => match transfer E a with Some F => check F rest | None => None end
  end.
Lemma exact_check : forall E xs G, check E xs = Some G <-> derives E xs G.
Proof.
  intros E xs G. split.
  - revert E. induction xs as [|a xs IH]; intros E H; simpl in H.
    + inversion H. constructor.
    + destruct (transfer E a) eqn:T; [|discriminate].
      eapply Edge; [exact T|now apply IH].
  - intro H. induction H; [reflexivity|]. simpl. now rewrite H.
Qed.

(* An independent invalidation semantics. Each overlapping write
   advances a generation even if it writes identical bytes. A binding
   remembers the generation at acquisition. Copying a view preserves
   its old stamp. Last is erased and cannot repair a stale read. *)
Definition clock := place -> nat.
Definition values := nat -> option (origin * nat).
Definition stamp (C : clock) o := match o with Scalar => 0 | Loan p => C p end.
Definition bump (C : clock) p : clock :=
  fun q => if overlaps p q then S (C q) else C q.
Definition set (V : values) n v : values :=
  fun k => if Nat.eqb k n then Some v else V k.
Definition run_edge (C : clock) (V : values) a :=
  match a with
  | Bind n o => Some (C,set V n (o,stamp C o))
  | AssignView n k => option_map (fun v => (C,set V n v)) (V k)
  | Last _ | Pass => Some (C,V)
  | Use n =>
      match V n with
      | Some (o,t) => if Nat.eqb t (stamp C o) then Some (C,V) else None
      | None => None
      end
  | Write p => Some (bump C p,V)
  | Unknown => None
  end.
Fixpoint run C V xs :=
  match xs with
  | [] => Some (C,V)
  | a::rest =>
      match run_edge C V a with Some (D,W) => run D W rest | None => None end
  end.
Definition agrees E C (V : values) :=
  forall n o, lookup n E = Some o -> V n = Some (o,stamp C o).

Lemma lookup_forget : forall E k n o, lookup k (forget n E) = Some o ->
    k <> n /\ lookup k E = Some o.
Proof.
  induction E as [|[j v] E IH]; intros k n o H; [discriminate|].
  unfold forget in H. simpl in H. simpl.
  destruct (Nat.eqb n j) eqn:N; simpl in H.
  - apply Nat.eqb_eq in N. subst j.
    destruct (IH _ _ _ H) as [A B]. rewrite (proj2 (Nat.eqb_neq _ _) A). auto.
  - destruct (Nat.eqb k j) eqn:K.
    + apply Nat.eqb_eq in K. apply Nat.eqb_neq in N. subst k. split; congruence.
    + now apply IH in H.
Qed.

Lemma bind_agrees : forall E C V n o, agrees E C V ->
    agrees (bind n o E) C (set V n (o,stamp C o)).
Proof.
  intros E C V n o H k v K. unfold set. unfold bind in K.
  rewrite lookup_insert in K by apply absent. simpl in K.
  destruct (Nat.eqb k n); [now inversion K|].
  apply lookup_forget in K as [_ K]. now apply H.
Qed.

Lemma lookup_member : forall E k o, lookup k E = Some o -> In (k,o) E.
Proof.
  induction E as [|[j v] E IH]; intros k o H; [discriminate|].
  simpl in *. destruct (Nat.eqb k j) eqn:K.
  - apply Nat.eqb_eq in K. inversion H; subst. auto.
  - right. now apply IH.
Qed.

Lemma edge_sound : forall E a F C V, transfer E a = Some F -> agrees E C V ->
    exists D W, run_edge C V a = Some (D,W) /\ agrees F D W.
Proof.
  intros E [n o|n k|n|n|p| |] F C V T H; simpl in *.
  - inversion T; subst. eexists; eexists; split; [reflexivity|now apply bind_agrees].
  - destruct (lookup k E) as [o|] eqn:K; inversion T; subst.
    rewrite (H _ _ K). eexists; eexists; split; [reflexivity|now apply bind_agrees].
  - inversion T; subst. exists C,V. split; [reflexivity|].
    intros k o K. apply lookup_forget in K as [_ K]. now apply H.
  - destruct (lookup n E) as [o|] eqn:K; inversion T; subst.
    rewrite (H _ _ K), Nat.eqb_refl. eauto.
  - destruct (forallb _ E) eqn:clear; inversion T; subst.
    exists (bump C p),V. split; [reflexivity|].
    intros k o K. rewrite (H _ _ K). destruct o as [|q]; [reflexivity|].
    apply lookup_member in K. rewrite forallb_forall in clear.
    specialize (clear _ K). simpl in clear. apply negb_true_iff in clear.
    simpl. unfold bump. now rewrite clear.
  - inversion T; subst. eauto.
  - discriminate.
Qed.

Theorem origin_safety : forall E xs G, derives E xs G ->
    forall C V, agrees E C V -> exists D W, run C V xs = Some (D,W) /\ agrees G D W.
Proof.
  intros E xs G T. induction T as [E|E a F xs G step tail IH]; intros C V H.
  - exists C,V. auto.
  - destruct (edge_sound _ _ _ _ _ step H) as [D [W [A B]]].
    simpl. rewrite A. now apply IH.
Qed.

Module Examples.
Definition root : place := (0,[]).
Definition field : place := (0,[Fst]).
Definition sibling : place := (0,[Snd]).
Definition bad xs := forall G, ~ derives [] xs G.
Definition good xs := exists G, derives [] xs G.
Lemma rejects : forall xs, check [] xs = None -> bad xs.
Proof. intros xs E G H. apply exact_check in H. congruence. Qed.
Lemma accepts : forall xs G, check [] xs = Some G -> good xs.
Proof. intros xs G E. exists G. now apply exact_check. Qed.

(* #35. The matched payload is a borrow. Replacement by None, Some
   or mem.replace all write the scrutinee. A copied field is independent. *)
Example pattern_bad : bad [Bind 0 (Loan root);Write root;Use 0].
Proof. apply rejects. reflexivity. Qed.
Example pattern_stale : run (fun _ => 0) (fun _ => None)
    [Bind 0 (Loan root);Write root;Use 0] = None.
Proof. reflexivity. Qed.
Example before_write : good [Bind 0 (Loan root);Use 0;Last 0;Write root].
Proof. eapply accepts. reflexivity. Qed.
Example copied : good [Bind 0 Scalar;Write root;Use 0].
Proof. eapply accepts. reflexivity. Qed.
Example struct_bad : bad [Bind 0 Scalar;Bind 1 (Loan field);Write root;Use 0;Use 1].
Proof. apply rejects. reflexivity. Qed.
Example sibling_ok : good [Bind 1 (Loan field);Write sibling;Use 1].
Proof. eapply accepts. reflexivity. Qed.
Example fake_last : bad [Bind 0 (Loan root);Last 0;Write root;Use 0].
Proof. apply rejects. reflexivity. Qed.

(* #15. Any number of transparent intervening edges, including zero.
   A closure declaration or branch cannot erase an unrelated loan. *)
Example intervening_bad : forall n,
    bad ([Bind 0 (Loan root);Write root] ++ repeat Pass n ++ [Use 0]).
Proof. intro n. apply rejects. reflexivity. Qed.
Example intervening_good : good [Bind 0 (Loan root);Use 0;Last 0;Write root;Pass].
Proof. eapply accepts. reflexivity. Qed.

(* #16. Copy a view into a reassigned slot or aggregate element.
   Rebinding the source does not end the destination's loan. *)
Example reassign_bad : bad [Bind 0 Scalar;Bind 1 (Loan root);AssignView 0 1;
                            Bind 1 Scalar;Write root;Use 0].
Proof. apply rejects. reflexivity. Qed.
Example reassign_ok : good [Bind 0 (Loan root);Bind 0 Scalar;Write root;Use 0].
Proof. eapply accepts. reflexivity. Qed.
Example stale_copy : run (fun _ => 0) (fun _ => None)
    [Bind 1 (Loan root);Write root;AssignView 0 1;Use 0] = None.
Proof. reflexivity. Qed.
Example deferred_bad : bad [Bind 0 (Loan root);AssignView 1 0;Last 0;Write root;Use 1].
Proof. apply rejects. reflexivity. Qed.
Example deferred_ok : good [Write root;Bind 0 (Loan root);AssignView 1 0;Last 0;Use 1].
Proof. eapply accepts. reflexivity. Qed.
Example unknown_closed : bad [Bind 0 (Loan root);Unknown;Use 0].
Proof. apply rejects. reflexivity. Qed.
End Examples.

(* Derive protection from the matched type and projection. A variant
   guard or an index depends on its enclosing place. A failed test
   introduces no name. Paths of ordinary fields retain disjointness. *)
Inductive payload := Number | OwnedText | Product (l r : payload).
Fixpoint copies t :=
  match t with
  | Number => true
  | OwnedText => false
  | Product l r => copies l && copies r
  end.
Inductive projection := Field (f : field) | Variant | Element.
Fixpoint anchor (base : place) (path : list projection) :=
  match path with
  | Field f :: rest => anchor (fst base,snd base ++ [f]) rest
  | _ => base
  end.
Definition matched (success : bool) name base path t :=
  if success then
    Bind name (if copies t then Scalar else Loan (anchor base path))
  else Pass.

Module Patterns.
Import Examples.
Definition pair := Product Number OwnedText.
Definition some_pair := matched true 0 root [Variant] pair.
Example issue35_no_derivation : bad [some_pair;Write root;Use 0].
Proof. exact pattern_bad. Qed.
Example issue35_after_use : good [some_pair;Use 0;Last 0;Write root].
Proof. exact before_write. Qed.
Example copy_pair : good [matched true 0 root [Variant] (Product Number Number);
                          Write root;Use 0].
Proof. exact copied. Qed.
Example no_binding_on_miss : bad [matched false 0 root [Variant] pair;Use 0].
Proof. apply rejects. reflexivity. Qed.
Example projected_fields : good [matched true 0 root [Field Fst] OwnedText;
                                  Write sibling;Use 0].
Proof. eapply accepts. reflexivity. Qed.
Example index_protects_collection :
  bad [matched true 0 root [Element;Field Snd] OwnedText;Write root;Use 0].
Proof. exact pattern_bad. Qed.
Example index_after_use :
  good [matched true 0 root [Element] OwnedText;Use 0;Last 0;Write root].
Proof. exact before_write. Qed.
(* The dynamic side is the trusted one: pin what a write invalidates. *)
Example parent_write_stales_field_view : run (fun _ => 0) (fun _ => None)
    [Bind 0 (Loan field);Write root;Use 0] = None.
Proof. reflexivity. Qed.
Example field_write_stales_whole_view : run (fun _ => 0) (fun _ => None)
    [Bind 0 (Loan root);Write field;Use 0] = None.
Proof. reflexivity. Qed.
Example sibling_write_keeps_view : exists r, run (fun _ => 0) (fun _ => None)
    [Bind 0 (Loan field);Write sibling;Use 0] = Some r.
Proof. eexists. reflexivity. Qed.

(* An index, or a variant test, protects the whole place: a write to a
   field the binding did not reach is still rejected. *)
Example index_blocks_other_field :
  bad [matched true 0 root [Element;Field Snd] OwnedText;Write field;Use 0].
Proof. apply rejects. reflexivity. Qed.
Example variant_blocks_other_field :
  bad [matched true 0 root [Variant;Field Snd] OwnedText;Write field;Use 0].
Proof. apply rejects. reflexivity. Qed.

(* #15: an edge that touches nothing keeps every loan. *)
Example pass_keeps_the_loan : good [Bind 0 (Loan root);Pass;Use 0].
Proof. eapply accepts. reflexivity. Qed.
End Patterns.

Theorem invalidation_exact : forall C p q,
  (overlaps p q = true -> bump C p q = S (C q)) /\
  (overlaps p q = false -> bump C p q = C q) /\
  (bump C p q = S (C q) -> overlaps p q = true).
Proof.
  intros. unfold bump. destruct (overlaps p q); intuition try discriminate.
  exfalso. apply (Nat.neq_succ_diag_r (C q)). congruence.
Qed.

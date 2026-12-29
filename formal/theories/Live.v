From Stdlib Require Import List Bool Arith.
From Core0 Require Import Syntax Origins.
Import ListNotations.

(* Named shared local views use stable slots independent of lexical
   grant indices. The slot is an elaborated identity, not a source name.
   A projected binding protects its anchor but reads its selected path. *)
(* Exclusive identities form a separate namespace. A private operation
   borrows the selected token only for its own permission check. *)
Record writer := Writer { key : nat; root : place; fields : path }.
Fixpoint extract n (ws : list writer) : option (writer * list writer) :=
  match ws with
  | [] => None
  | w::rest =>
      if Nat.eqb n (key w) then Some (w,rest) else
      match extract n rest with
      | None => None
      | Some (v,others) => Some (v,w::others)
      end
  end.
Record names := Names { active : env; suffix : nat -> path; writers : list writer }.
Definition replace s ws := Names (active s) (suffix s) ws.
Definition empty := Names [] (fun _ => []) [].
Definition change (s : names) a :=
  match transfer (active s) a with
  | None => None
  | Some E =>
      let old := suffix s in
      Some (Names E
        (match a with
         | AssignView dst src => fun n => if n =? dst then old src else old n
         | _ => old
         end) (writers s))
  end.
Definition bind s n p fs :=
  Names (Origins.bind n (Loan p) (active s))
    (fun k => if k =? n then fs else suffix s k) (writers s).
Definition selected s n :=
  match lookup n (active s) with
  | Some (Loan (x,path)) => Some (x,path ++ suffix s n)
  | _ => None
  end.
Fixpoint locks (E : env) : loans :=
  match E with
  | [] => []
  | (_,Scalar)::rest => locks rest
  | (_,Loan p)::rest => (Shared,p)::locks rest
  end.
Theorem mask_exact : forall E p,
  clear_of Change p (locks E) = true <-> transfer E (Write p) = Some E.
Proof.
  intros E p.
  assert (H : clear_of Change p (locks E) =
    forallb (fun b => excludes p (snd b)) E).
  { induction E as [|[n [|q]] E IH]; simpl; congruence. }
  rewrite H. simpl. destruct (forallb _ E); intuition discriminate.
Qed.

(* The independent clock semantics erases Last. Any accepted local
   history still reads only the generation acquired, even for aliases. *)
Inductive history : names -> list op -> names -> Prop :=
| Empty : forall s, history s [] s
| Acquire : forall s n p fs xs t, history (bind s n p fs) xs t ->
    history s (Bind n (Loan p)::xs) t
| Edge : forall s a u xs t, change s a = Some u -> history u xs t ->
    history s (a::xs) t.
Lemma projection : forall s xs t, history s xs t -> derives (active s) xs (active t).
Proof.
  intros s xs t H. induction H.
  - constructor.
  - eapply Origins.Edge; [reflexivity|exact IHhistory].
  - unfold change in H. destruct (transfer _ _) eqn:E; inversion H; subst.
    eapply Origins.Edge; [exact E|exact IHhistory].
Qed.
Theorem erased_last : forall s xs t, history s xs t ->
  forall C V, agrees (active s) C V ->
  exists D W, run C V xs = Some (D,W) /\ agrees (active t) D W.
Proof. intros s xs t H. exact (origin_safety _ _ _ (projection _ _ _ H)). Qed.

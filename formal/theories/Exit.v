From Stdlib Require Import List Arith ZArith.
From Core0 Require Import Syntax.
Import ListNotations.

(* A loop frame represents one iteration. Its header opens the next
   iteration. The outgoing value has already been computed. *)
Inductive jump := Fall (next : nat) | Break (v : value) | Continue | Return (v : value).
Inductive target := Go (pc : nat) | LeaveLoop (pc : nat) (v : value) | LeaveFn (v : value).
Inductive boundary := Block | Iter (header after : nat).

Section Route.
Context {A : Type}.
Record region := Region {
  kind : boundary;
  held : loans;
  actions : list A
}.
Definition stack := list region.
Fixpoint live (s : stack) : loans :=
  match s with [] => [] | r::rs => held r ++ live rs end.

(* None means that this edge also leaves the next enclosing region. *)
Definition catches (r : region) (j : jump) :=
  match j, kind r with
  | Fall pc, _ => Some (Go pc)
  | Break v, Iter _ pc => Some (LeaveLoop pc v)
  | Continue, Iter pc _ => Some (Go pc)
  | _, _ => None
  end.

(* Split the actual stack. There is no caller-supplied depth to trust. *)
Fixpoint split_exit (j : jump) (s : stack) : option (stack * stack * target) :=
  match s with
  | [] => match j with Return v => Some ([],[],LeaveFn v) | _ => None end
  | r::rs =>
      match catches r j with
      | Some t => Some ([r],rs,t)
      | None =>
          match split_exit j rs with
          | Some (out,keep,t) => Some (r::out,keep,t)
          | None => None
          end
      end
  end.

(* Independent nearest-handler judgment. No rule takes a stray loop
   jump past the function boundary. *)
Inductive exits (j : jump) : stack -> stack -> stack -> target -> Prop :=
| AtFunction : forall v, j = Return v -> exits j [] [] [] (LeaveFn v)
| AtHandler : forall r rs t, catches r j = Some t -> exits j (r::rs) [r] rs t
| Past : forall r rs out keep t, catches r j = None ->
    exits j rs out keep t -> exits j (r::rs) (r::out) keep t.

Lemma split_exact : forall j s out keep t,
    split_exit j s = Some (out,keep,t) <-> exits j s out keep t.
Proof.
  intros j s out keep t. split.
  - revert out keep t. induction s as [|r rs IH]; intros out keep t E; simpl in E.
    + destruct j; inversion E; subst. now constructor.
    + destruct (catches r j) eqn:C.
      * inversion E; subst. now apply AtHandler.
      * destruct (split_exit j rs) as [[[o k] u]|] eqn:R; inversion E; subst.
        apply Past; [exact C|]. apply IH. reflexivity.
  - intro H. induction H; subst; simpl; try reflexivity.
    + now rewrite H.
    + now rewrite H, IHexits.
Qed.

(* Each action carries the loans still live at that point. Saved
   result loans stay live throughout, even across an empty region. *)
Definition jobs := list (loans * A).
Fixpoint drain (saved : loans) (out keep : stack) : jobs :=
  match out with
  | [] => []
  | r::rs =>
      map (fun a => (live ((r::rs) ++ keep) ++ saved,a)) (actions r)
      ++ drain saved rs keep
  end.
Definition route j s saved :=
  match split_exit j s with
  | None => None
  | Some (out,keep,t) => Some (drain saved out keep, live keep ++ saved, t)
  end.

Lemma partition : forall j s out keep t,
    exits j s out keep t -> s = out ++ keep.
Proof. intros * H. induction H; simpl; congruence. Qed.

Lemma drained_once : forall saved out keep,
    map snd (drain saved out keep) = flat_map actions out.
Proof.
  intros saved out keep. induction out as [|r rs IH]; [reflexivity|]. cbn [drain flat_map].
  rewrite map_app, map_map. f_equal; [apply map_id|exact IH].
Qed.

Lemma live_append : forall a b, live (a ++ b) = live a ++ live b.
Proof. induction a; intros; simpl; auto. now rewrite IHa, app_assoc. Qed.

Lemma retains : forall saved out keep L a,
    In (L,a) (drain saved out keep) ->
    exists prefix, L = prefix ++ (live keep ++ saved).
Proof.
  intros saved out keep L a. induction out as [|r rs IH]; [contradiction|].
  cbn [drain].
  rewrite in_app_iff. intros [here|later]; [|now apply IH].
  apply in_map_iff in here as [x [E _]]. inversion E; subst.
  exists (held r ++ live rs). rewrite live_append. now repeat rewrite app_assoc.
Qed.

Theorem exit_safety : forall j s saved out keep t,
    split_exit j s = Some (out,keep,t) ->
    exits j s out keep t /\ s = out ++ keep /\
    map snd (drain saved out keep) = flat_map actions out /\
    (forall L a, In (L,a) (drain saved out keep) ->
       exists prefix, L = prefix ++ (live keep ++ saved)).
Proof.
  intros * E. apply split_exact in E.
  exact (conj E (conj (partition _ _ _ _ _ E)
    (conj (drained_once _ _ _) (retains _ _ _)))).
Qed.
(* Independent specification. Only a block can precede the selected
   iteration. Absence of an iteration makes both loop jumps invalid. *)
Fixpoint nearest (s : stack) : option (stack * stack * nat * nat) :=
  match s with
  | [] => None
  | r::rs =>
    match kind r with
    | Iter h k => Some ([r],rs,h,k)
    | Block => match nearest rs with
               | Some (o,b,h,k) => Some (r::o,b,h,k)
               | None => None
               end
    end
  end.
Lemma no_iteration : forall s, nearest s = None <->
    Forall (fun r => kind r = Block) s.
Proof.
  induction s as [|[b L a] s IH]; simpl.
  - split; auto.
  - destruct b.
    + rewrite Forall_cons_iff. simpl. rewrite <- IH.
      destruct (nearest s) as [[[[o k] h] t]|]; intuition discriminate.
    + rewrite Forall_cons_iff. simpl. intuition discriminate.
Qed.
Definition destination j (s : stack) :=
  match j with
  | Return v => Some (s,[],LeaveFn v)
  | Fall pc => match s with [] => None | r::rs => Some ([r],rs,Go pc) end
  | _ => match nearest s with
         | None => None
         | Some (o,k,h,t) =>
           Some (o,k,match j with Break v => LeaveLoop t v | _ => Go h end)
         end
  end.
Lemma routing : forall j s, split_exit j s = destination j s.
Proof.
  intros j s. induction s as [|[b L a] s IH]; [destruct j; reflexivity|].
  destruct j, b; cbn [split_exit catches kind]; try reflexivity;
    rewrite IH; unfold destination; simpl;
    try destruct (nearest s) as [[[[o k] h] t]|]; reflexivity.
Qed.
Theorem exits_exact : forall j s out keep t,
    exits j s out keep t <-> destination j s = Some (out,keep,t).
Proof. intros. rewrite <- routing. symmetry. apply split_exact. Qed.

(* Fold from the outside in. Acquire this frame's loans before
   annotating any of its jobs. The final edge keeps only outer and
   saved loans. *)
Definition annotate (r : region) (tail : loans * jobs) :=
  let L := held r ++ fst tail in
  (L,map (fun a => (L,a)) (actions r) ++ snd tail).
Lemma annotated : forall saved keep out,
  fold_right annotate (live keep ++ saved,[]) out =
  (live (out ++ keep) ++ saved,drain saved out keep).
Proof.
  intros saved keep out. induction out; [reflexivity|].
  cbn [fold_right]. rewrite IHout. unfold annotate. simpl.
  now rewrite app_assoc.
Qed.
Theorem route_exact : forall j s saved,
  route j s saved =
  match destination j s with
  | None => None
  | Some (o,k,t) =>
      Some (snd (fold_right annotate (live k ++ saved,[]) o),live k ++ saved,t)
  end.
Proof.
  intros. unfold route. rewrite routing.
  destruct (destination j s) as [[[o k] t]|]; [now rewrite annotated|reflexivity].
Qed.
End Route.

Module Examples.
Definition loan : loans := [(Shared,(0,[]))].
Definition frames := [Region Block loan [1]; Region (Iter 4 5) [] [2];
                      Region (Iter 8 9) loan [3]].
Example returned : route (Return unit_val) frames [] =
    Some ([(loan++loan,1);(loan,2);(loan,3)],[],LeaveFn unit_val).
Proof. reflexivity. Qed.
Example broken : route (Break (int_val 6)) frames [] =
    Some ([(loan++loan,1);(loan,2)],loan,LeaveLoop 5 (int_val 6)).
Proof. reflexivity. Qed.
Example continued : route Continue frames [] =
    Some ([(loan++loan,1);(loan,2)],loan,Go 4).
Proof. reflexivity. Qed.
Example normal : route (Fall 7) frames loan =
    Some ([(loan++loan++loan,1)],loan++loan,Go 7).
Proof. reflexivity. Qed.
Example stray : route Continue [Region Block loan [1]] [] = None.
Proof. reflexivity. Qed.
End Examples.

Example fall_iteration :
  @split_exit nat (Fall 9) [Region (Iter 1 2) [] []] =
  Some ([Region (Iter 1 2) [] []],[],Go 9).
Proof. reflexivity. Qed.

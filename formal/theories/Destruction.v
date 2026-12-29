From Stdlib Require Import List Arith.
From Core0 Require Import Syntax Exit.
From Core0 Require Deferred.
Import ListNotations.

(* The shell remains after a field moves. Only plain shells may be
   partially initialized. A tagged shell emits a user destructor call. *)
Inductive cell :=
| Absent
| Leaf (id : nat)
| Pair (hook : option nat) (left right : cell).
Fixpoint full x :=
  match x with Absent => false | Leaf _ => true
  | Pair _ l r => andb (full l) (full r) end.
Fixpoint legal x :=
  match x with
  | Pair None l r => andb (legal l) (legal r)
  | Pair (Some _) l r => andb (full l) (full r)
  | _ => true
  end.
Inductive event :=
| User (id : nat)
| Destroy (id : nat)
| Retire (slot : nat)
| Evaluated
| Install.
Definition hook_events (h : option nat) :=
  match h with Some n => [User n] | None => [] end.
Fixpoint order x :=
  match x with
  | Absent => []
  | Leaf n => [Destroy n]
  | Pair h l r => hook_events h ++ order l ++ order r
  end.
Definition binding := (nat * cell)%type.
Definition binding_order (b : binding) := order (snd b) ++ [Retire (fst b)].
Definition expected (bs : list binding) := flat_map binding_order (rev bs).

(* A pending visit consumes the tree before its children enter the
   queue. No surviving task visits the parent a second time. *)
Inductive task := Visit (x : cell) | Emit (e : event).
Definition meaning t :=
  match t with Visit x => order x | Emit e => [e] end.
Definition push_binding (k : list task) (b : binding) :=
  Visit (snd b) :: Emit (Retire (fst b)) :: k.
Definition schedule (bs : list binding) := fold_left push_binding bs [].
Definition tick (todo : list task) : option (list event * list task) :=
  match todo with
  | [] => None
  | Emit e :: k => Some ([e],k)
  | Visit Absent :: k => Some ([],k)
  | Visit (Leaf n) :: k => Some ([Destroy n],k)
  | Visit (Pair h l r) :: k => Some (hook_events h,Visit l::Visit r::k)
  end.

Fixpoint nodes x :=
  match x with Pair _ l r => S (nodes l + nodes r) | _ => 1 end.
Fixpoint cost todo :=
  match todo with
  | [] => 0
  | Emit _::k => S (cost k)
  | Visit x::k => nodes x + cost k
  end.
Fixpoint execute fuel todo : option (list event) :=
  match todo with
  | [] => Some []
  | _::_ =>
      match fuel with
      | 0 => None
      | S n =>
          match tick todo with
          | Some (out,k) => option_map (app out) (execute n k)
          | None => None
          end
      end
  end.

Lemma tick_exact : forall t k,
    exists out rest, tick (t::k) = Some (out,rest) /\
      cost (t::k) = S (cost rest) /\
      flat_map meaning (t::k) = out ++ flat_map meaning rest.
Proof.
  intros [x|e] k; [destruct x as [|n|h l r]|].
  all: simpl; eexists; eexists; split; [reflexivity|].
  all: split; simpl; try reflexivity.
  - now rewrite Nat.add_assoc.
  - now repeat rewrite app_assoc.
Qed.

Lemma run_exact : forall fuel todo, cost todo = fuel ->
    execute fuel todo = Some (flat_map meaning todo).
Proof.
  induction fuel as [|n IH]; intros [|t k] E; try reflexivity.
  - destruct (tick_exact t k) as [out [rest [_ [C _]]]]. congruence.
  - destruct (tick_exact t k) as [out [rest [step [C trace]]]].
    cbn [execute]. rewrite step, trace, IH; [reflexivity|congruence].
Qed.

Lemma build_order : forall bs k,
    flat_map meaning (fold_left push_binding bs k) =
    expected bs ++ flat_map meaning k.
Proof.
  induction bs as [|[n x] bs IH]; intros k; [reflexivity|].
  cbn [fold_left]. rewrite IH. unfold expected.
  cbn [rev]. rewrite flat_map_app. simpl. rewrite app_nil_r. repeat rewrite <- app_assoc. unfold binding_order. simpl. now rewrite <- app_assoc.
Qed.

Theorem scope_order : forall bs,
    execute (cost (schedule bs)) (schedule bs) = Some (expected bs).
Proof.
  intro bs. rewrite run_exact by reflexivity. unfold schedule.
  rewrite build_order. simpl. now rewrite app_nil_r.
Qed.

(* Use the post-RHS destination. The RHS may have moved the whole
   destination or one field. A failed evaluation has no normal edge. *)
Definition assign (rhs : option (cell * cell)) :=
  match rhs with
  | None => None
  | Some (old,new) =>
      if andb (legal old) (full new) then
        option_map (fun events => (Evaluated :: events ++ [Install],new))
                   (execute (nodes old) [Visit old])
      else None
  end.

Lemma assign_order : forall old new,
    legal old = true -> full new = true ->
    assign (Some (old,new)) = Some (Evaluated :: order old ++ [Install],new).
Proof.
  intros old new valid ready. unfold assign. rewrite valid, ready.
  rewrite (run_exact (nodes old) [Visit old]); simpl.
  - now rewrite app_nil_r.
  - now rewrite Nat.add_0_r.
Qed.

(* Read slot flags after the deferred writes, not at registration.
   The layout projection is an input. An absent slot still retires. *)
Definition close_region (slots : store -> list binding) M work :=
  match Deferred.execute M work with
  | None => None
  | Some N =>
      let bs := slots N in
      if forallb (fun b => legal (snd b)) bs then
        execute (cost (schedule bs)) (schedule bs)
      else None
  end.

Lemma after_defers : forall slots M work N,
    Deferred.execute M work = Some N ->
    forallb (fun b => legal (snd b)) (slots N) = true ->
    close_region slots M work = Some (expected (slots N)).
Proof.
  intros * E H. unfold close_region. rewrite E, H. apply scope_order.
Qed.

Theorem destruction_order :
  (forall slots M work N, Deferred.execute M work = Some N ->
     forallb (fun b => legal (snd b)) (slots N) = true ->
     close_region slots M work = Some (expected (slots N))) /\
  (forall bs, execute (cost (schedule bs)) (schedule bs) = Some (expected bs)) /\
  (forall old new, legal old = true -> full new = true ->
     assign (Some (old,new)) = Some (Evaluated :: order old ++ [Install],new)).
Proof. exact (conj after_defers (conj scope_order assign_order)). Qed.

Module Examples.
Definition slots := [(0,Pair None Absent (Leaf 3)); (1,Pair (Some 4) (Leaf 5) (Leaf 6))].
Example reverse_bindings_forward_fields :
  execute (cost (schedule slots)) (schedule slots) =
  Some [User 4; Destroy 5; Destroy 6; Retire 1; Destroy 3; Retire 0].
Proof. reflexivity. Qed.
Example moved_by_rhs : assign (Some (Absent,Leaf 1)) = Some ([Evaluated;Install],Leaf 1).
Proof. reflexivity. Qed.
Example overwrite : assign (Some (Leaf 2,Leaf 1)) =
    Some ([Evaluated;Destroy 2;Install],Leaf 1).
Proof. reflexivity. Qed.
Example incomplete_receiver : assign (Some (Pair (Some 3) Absent (Leaf 4),Leaf 5)) = None.
Proof. reflexivity. Qed.
Example failed_rhs : assign None = None.
Proof. reflexivity. Qed.
Definition observe (M : store) :=
  [(0,match M with Int (Some _) :: _ => Leaf 9 | _ => Absent end)].
Example deferred_move :
  close_region observe [Int (Some (BinNums.Z0))] [([],Deferred.TakeAt (0,[]))] =
    Some [Retire 0].
Proof. reflexivity. Qed.
Example no_deferred_move :
  close_region observe [Int (Some (BinNums.Z0))] [] = Some [Destroy 9;Retire 0].
Proof. reflexivity. Qed.
End Examples.

(* Independently describe every event by its source subtree. Below a
   hook the flag stays true through plain pairs. There is no rule for
   an absent required child. Each leaf contributes its own Destroy,
   even if another leaf has the same numeric id. *)
Inductive justified : bool -> cell -> list event -> Prop :=
| Hole : justified false Absent []
| Owned : forall b n, justified b (Leaf n) [Destroy n]
| Plain : forall b l r xs ys, justified b l xs -> justified b r ys ->
    justified b (Pair None l r) (xs ++ ys)
| Hook : forall n l r xs ys, justified true l xs -> justified true r ys ->
    justified false (Pair (Some n) l r) (User n :: (xs ++ ys))
| NestedHook : forall n l r xs ys, justified true l xs -> justified true r ys ->
    justified true (Pair (Some n) l r) (User n :: (xs ++ ys)).

Lemma full_trace : forall x, full x = true -> justified true x (order x).
Proof.
  induction x as [|n|[id|] l IH r J]; simpl; intro H;
    try discriminate; try constructor; auto;
    apply Bool.andb_true_iff in H; intuition.
Qed.
Theorem legal_trace : forall x, legal x = true -> justified false x (order x).
Proof.
  induction x as [|n|[id|] l IH r J]; simpl; intro H; constructor;
    apply Bool.andb_true_iff in H; intuition auto using full_trace.
Qed.

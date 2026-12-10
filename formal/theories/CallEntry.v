From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph.
From Core0 Require Core1 Core2 Live.
Import ListNotations Core1 Core2 Effects CallGraph.

(* Only the result channel matters until control reaches the body.
   Relating the code at the entry and the eventual continuations is
   deliberately left to the body and return simulations. *)
Definition channel r k : Prop :=
  match r,k with
  | WantView _ _, BindView _ => True
  | WantValue _, Ignore _ | WantValue _, Store _ _ | WantValue _, Test _ _
  | WantValue _, Give | WantValue _, Argument _ _ _ _ _ _ _ _ => True
  | _,_ => False
  end.
Definition invoke r n args :=
  match r with
  | WantValue u => Core2.Compute (Call n args) u
  | WantView s k => Run (RefCall n args s) k
  end.

Section Entry.
Variable g : program.
Let T := map fst (functions g).
Variable I : layout.
Variable regions0 : list region.
Variable src : list Core2.frame.
Variable dst : list saved.
Variable fails : nat -> bool.
Variable log : trace.
Definition caller C := Frame I C regions0 Live.empty.
Definition left M C c := advance (Running T M I C c src).
Definition right M C p := execute fails (decode g (State (caller C) dst p)) M log.

(* Retain the actual table pair through suspension. No equality of
   unrelated PCs, stacks or bodies is inferred from channel agreement. *)
Inductive paired (n : nat) (M : store) (r : request) (k : sink) :
    Core2.outcome -> Effects.outcome control -> Prop :=
| rejected : paired n M r k Core2.Wrong Wrong
| collecting C d pc ps args slots gs outer :
    nth_error (functions g) n = Some (d,pc) ->
    paired n M r k
      (Core2.More (Running T M I C (Arguments d ps args slots gs outer r) src))
      (More M log (State (caller C) dst (Gather d pc ps args slots gs outer k)))
| suspended C d pc ps args slots gs outer e :
    nth_error (functions g) n = Some (d,pc) ->
    paired n M r k
      (Core2.More (Running T M I C
        (Core2.Compute e (ToArgument d ps args slots gs outer r)) src))
      (More M log (State (caller C) dst
        (Compute e (Argument d pc ps args slots gs outer k))))
| entered d pc gs outer dest0 slots :
    nth_error (functions g) n = Some (d,pc) ->
    call_destination d gs r = Some dest0 ->
    paired n M r k
      (Core2.More (Running T (M ++ slots ++ map empty_cells (locals d))
        (callee_layout (length M) d) (callee_scope outer gs)
        (Run (body d) (EndBody (final d))) (Core2.Frame I outer dest0 :: src)))
      (More (M ++ slots ++ map empty_cells (locals d)) log
        (State (Frame (callee_layout (length M) d) (callee_scope outer gs) [] Live.empty)
          (Saved (caller outer) d gs k :: dst) (At pc))).

Theorem reserve_pair M C n args r k :
  paired n M r k (left M C (invoke r n args)) (right M C (Compute (Call n args) k)).
Proof.
  destruct C as [D L].
  assert (E : left M (Scope D L) (invoke r n args) =
    begin_call T M I (Scope D L) n args r src) by (destruct r; reflexivity).
  rewrite E. unfold begin_call, right, T. rewrite nth_error_map.
  cbn [decode here callers doing compute_step].
  destruct (nth_error (functions g) n) as [[d pc]|] eqn:H; [|constructor].
  change (effective (caller (Scope D L))) with (Scope D L).
  change (layout_of (caller (Scope D L))) with I.
  cbn [option_map fst].
  destruct (reserve I (Scope D L) true [] (parameters d) args) as [[locks gs]|];
    [|constructor].
  cbn [execute]. destruct (live_inputs M gs (parameters d) 0); [|constructor].
  apply collecting. exact H.
Qed.

Theorem resume_pair n M C d pc ps args slots gs outer r k v :
  nth_error (functions g) n = Some (d,pc) ->
  paired n M r k
    (left M C (Core2.Deliver v (ToArgument d ps args slots gs outer r)))
    (right M C (Deliver v (Argument d pc ps args slots gs outer k))).
Proof. intros H. apply collecting. exact H. Qed.

Lemma activate_pair n M C d pc slots gs outer r k :
  nth_error (functions g) n = Some (d,pc) -> channel r k ->
  paired n M r k
    (left M C (Arguments d [] [] slots gs outer r))
    (right M C (Gather d pc [] [] slots gs outer k)).
Proof.
  intros H K. destruct outer as [D L].
  unfold left, right. cbn [advance decode here callers doing gather_step].
  unfold activate, call_destination.
  destruct r, k; try contradiction;
    destruct (returns d) eqn:R; cbn [execute];
    destruct (live_inputs M gs (parameters d) 0); try apply rejected;
    eapply entered; try exact H.
  all: unfold call_destination; rewrite R; reflexivity.
Qed.

Theorem gather_pair n M C d pc ps args slots gs outer r k :
  nth_error (functions g) n = Some (d,pc) -> channel r k ->
  paired n M r k
    (left M C (Arguments d ps args slots gs outer r))
    (right M C (Gather d pc ps args slots gs outer k)).
Proof.
  intros H K. destruct ps as [|[m t] ps], args as [|a args].
  - now apply activate_pair.
  - apply rejected.
  - destruct m; apply rejected.
  - destruct m, a; first [apply rejected | now apply collecting | now apply suspended].
Qed.
Corollary failure_iff n M r k a b :
  paired n M r k a b -> (a = Core2.Wrong <-> b = Wrong).
Proof. intros H. destruct H; split; congruence. Qed.
End Entry.

Module Cases.
(* Two identical descriptors at distinct PCs. Reserve the second one. *)
Definition d := Def [(ByMut,int_ty)] (Owned int_ty) [int_ty] Skip1
  (ReturnOwned (Atom (Lit (int_val 7)))).
Definition g := Program [(d,3);(d,9)] (fun _ => None) (fun _ => None).
Definition M := [occupied (int_val 4)].
Definition gs := [Some (lend_grant Exclusive (0,[]) [])].
Definition C := protect empty_scope [(Shared,(0,[]))].
Definition r := WantValue (Discard Stop).
Definition k := Ignore 2.
Definition args := [Lend (Owner (0,[]))].
Definition source := left g main_layout [].
Definition target := right g main_layout [] [] (fun _ => false) [].
Example exact_index :
  source M empty_scope (invoke r 1 args) =
    Core2.More (Running [d;d] M main_layout C
      (Arguments d (parameters d) args [] gs empty_scope r) []) /\
  target M empty_scope (Compute (Call 1 args) k) =
    More M [] (State (caller main_layout [] C) []
      (Gather d 9 (parameters d) args [] gs empty_scope k)).
Proof. split; reflexivity. Qed.

Definition slots := [empty_cells int_ty].
Definition enter_s N := source N C (Arguments d [] [] slots gs empty_scope r).
Definition enter_g N := target N C (Gather d 9 [] [] slots gs empty_scope k).
Example intact :
  (exists c, enter_s M = Core2.More c) /\
  (exists f stack, enter_g M = More (M ++ slots ++ slots) [] (State f stack (At 9))).
Proof. split; repeat eexists. Qed.

(* Inject an empty cell at activation. This tests revalidation without
   claiming a well-typed argument can invalidate a protected grant. *)
Example stale :
  enter_s slots = Core2.Wrong /\ enter_g slots = Wrong.
Proof. split; reflexivity. Qed.
Example wrong_channel :
  source M C (Arguments d [] [] slots gs empty_scope (WantView Skip1 Stop)) = Core2.Wrong /\
  target M C (Gather d 9 [] [] slots gs empty_scope (BindView 2)) = Wrong.
Proof. split; reflexivity. Qed.
End Cases.

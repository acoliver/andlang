From Stdlib Require Import List Bool Arith.
From Core0 Require Import Syntax Origins Witness.
Import ListNotations.

(* Only the table is a witness. Graph, entry and executable exit test
   come from the obligation. The caller maps stable IDs to dense slots.
   An explicit empty adjacency list is a terminal. A missing slot fails. *)
Definition code := list (list (op * nat)).
Definition graph_of (g : code) : graph := nth_error g.
Definition row := (nat * env)%type.
Definition table := list row.
Definition table_invariant (t : table) : invariant := fun p E => In (p,E) t.

Definition row_eq (x y : row) : {x=y}+{x<>y}.
Proof.
  unfold row, env in *. repeat decide equality.
Defined.
Definition present (t : table) (p : nat) E :=
  if in_dec row_eq (p,E) t then true else false.
Definition edge_ok t E (e : op * nat) :=
  match transfer E (fst e) with
  | None => false
  | Some F => present t (snd e) F
  end.
Definition row_ok g (post : env -> bool) t (r : row) :=
  match graph_of g (fst r) with
  | None => false
  | Some [] => post (snd r)
  | Some es => forallb (edge_ok t (snd r)) es
  end.
Definition validate g entry post t :=
  present t entry [] && forallb (row_ok g post t) t.

Lemma present_exact : forall t p E, present t p E = true <-> In (p,E) t.
Proof. intros. unfold present. destruct (in_dec _ _ _); intuition congruence. Qed.
Lemma edge_exact : forall t E a q, edge_ok t E (a,q) = true <->
  exists F, transfer E a = Some F /\ In (q,F) t.
Proof.
  intros. unfold edge_ok. simpl. destruct (transfer E a) as [F|].
  - rewrite present_exact. split; [eauto|].
    intros [G [H B]]. now inversion H; subst.
  - split; [discriminate|intros [? [H _]]; discriminate].
Qed.

(* Exact for this finite table. No claim that table search terminates. *)
Theorem validate_exact : forall g entry post t,
  validate g entry post t = true <->
  certificate (graph_of g) entry (fun E => post E = true) (table_invariant t).
Proof.
  intros. unfold validate. rewrite andb_true_iff, present_exact, forallb_forall.
  split.
  - intros [first all]. split; [exact first|].
    intros p E H. specialize (all (p,E) H).
    unfold row_ok in all. cbn [fst snd] in all.
    destruct (graph_of g p) as [es|] eqn:G; [|discriminate].
    exists es. split; [reflexivity|]. destruct es as [|e es].
    + split; [auto|contradiction].
    + split; [discriminate|]. intros a q member. apply edge_exact.
      rewrite forallb_forall in all. now apply all.
  - intros [first all]. split; [exact first|].
    intros [p E] H. destruct (all p E H) as [es [G [exit edges]]].
    unfold row_ok. cbn [fst snd]. rewrite G. destruct es as [|e es].
    + now apply exit.
    + apply forallb_forall. intros [a q] member. apply edge_exact. now apply edges.
Qed.

Theorem validated_safety : forall g entry post t,
  validate g entry post t = true ->
  forall xs r, walk (graph_of g) entry xs r -> forall C V,
  exists F D W es, graph_of g r = Some es /\ In (r,F) t /\
    (es = [] -> post F = true) /\ run C V xs = Some (D,W) /\ agrees F D W.
Proof.
  intros g entry post t ok. apply validate_exact in ok.
  exact (witness_safety _ _ _ _ ok).
Qed.

Module Cases.
Definition p : place := (0,[]).
Definition loan := Loan p.
Definition clean (E : env) := match E with [] => true | _ => false end.
Definition choices : code :=
  [[(Bind 0 Scalar,1);(Bind 0 loan,1)];
   [(Use 0,1);(Last 0,2)];[(Write p,3)];[]].
Definition rows : table := [(0,[]);(1,[(0,Scalar)]);(1,[(0,loan)]);(2,[]);(3,[])].
Example loop_join : validate choices 0 clean rows = true.
Proof. reflexivity. Qed.
Example omitted_predecessor :
  validate choices 0 clean [(0,[]);(1,[(0,Scalar)]);(2,[]);(3,[])] = false.
Proof. reflexivity. Qed.
Example missing_back_state :
  validate [[(Bind 0 loan,0)]] 0 clean [(0,[])] = false.
Proof. reflexivity. Qed.
Example wrong_exit :
  validate [[(Bind 0 loan,1)];[]] 0 clean [(0,[]);(1,[(0,loan)])] = false.
Proof. reflexivity. Qed.
Example dangling :
  validate [[(Pass,1)]] 0 clean [(0,[]);(1,[])] = false.
Proof. reflexivity. Qed.
Example unknown : validate [[(Unknown,0)]] 0 clean [(0,[])] = false.
Proof. reflexivity. Qed.
Example empty_forgery : validate [[]] 0 clean [] = false.
Proof. reflexivity. Qed.
End Cases.

From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases Lifetime DropCases Flags.
From Core0 Require Core1 Core1Typing Core2 Destruction.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases Lifetime DropCases Flags.

Definition live a b : store := [Record (Int (Some a)) (Int (Some b))].
Definition vacant : store := [Record (Int None) (Int None)].
(* One correlated drop flag. Unknown at a join means either whole or
   vacant. It never means two independently unknown field flags. *)
Inductive whole : refinement :=
| SetFlag : forall k a b, whole k (live a b)
| ClearFlag : forall k, whole k vacant.
Definition take := CallGraph.Eval (Atom (Move x)) Give.
Definition always := graph [take].
Definition conditional := graph
  [Eval (Atom (CopyInt (Owner (field Fst)))) (Test 1 2);
   take;Eval (Atom (Lit pair_value)) Give].
Definition post (v : value) (_ : facts) := shape v = LastCases.pair.

Ltac flag_ok :=
  let h := fresh in intros ? h; inversion h; subst; split;
  [repeat constructor|intros ? ? ? ? ? E; cbv in E; inversion E; subst; constructor
  |repeat constructor|intros ? ? ? ? ? E; cbv in E; inversion E; subst; constructor].
Ltac ftick := match goal with
| |- Flags.pre ?L ?g ?Q ?R (S ?n) ?k ?F =>
    let op := eval cbv in (decode g k) in
    change (valid L g R k /\ checks Q (Flags.pre L g Q R n) op F);
    split; [solve [flag_ok]|cbv beta iota zeta delta [checks]]
end.
Ltac forward := repeat ftick.
Ltac moved :=
  exists [],pair_facts,LastCases.pair,[mark false LastCases.pair];
  split; [reflexivity|]; split; [reflexivity|]; split;
  [split; [reflexivity|apply Core1Typing.OwnMove_owner with (old:=mark true LastCases.pair);
    repeat split; reflexivity]|]; intros v T _; forward; exact T.
Example whole_move : Flags.finite hooked always post whole (start 0) pair_facts.
Proof. exists 12. forward. moved. Qed.
Example conditional_move : Flags.finite hooked conditional post whole (start 0) pair_facts.
Proof.
  exists 18. forward.
  exists [],pair_facts,int_ty,pair_facts. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|].
  intros [z|u|a b] H _; try discriminate. destruct z.
  - forward. exists [],pair_facts,LastCases.pair,pair_facts.
    split; [reflexivity|]. split; [reflexivity|]. split; [split; [reflexivity|constructor]|].
    intros ? _ ->. forward. reflexivity.
  - forward. moved.
  - forward. moved.
Qed.
Theorem hooked_closed : forall g, g = always \/ g = conditional ->
  exists inv, Flags.closed hooked g post inv whole /\ inv (start 0) pair_facts.
Proof.
  intros g H. exists (Flags.finite hooked g post whole).
  split; [apply Flags.finite_closed|]. destruct H as [-> | ->]; [apply whole_move|apply conditional_move].
Qed.
Theorem checked_runs : forall g, g = always \/ g = conditional ->
  forall a b fails fuel out, Lifetime.observe fuel hooked fails g (start 0) (live a b) [] = Some out ->
    out <> Wrong.
Proof.
  intros g H a b fails fuel out E K. subst.
  destruct (hooked_closed g H) as [inv [C T]].
  assert (A : Flags.admitted_state inv whole (start 0) (live a b)).
  { split; [exists pair_facts; split; [repeat constructor; intros _; eauto|exact T]|constructor]. }
  exact (Flags.prefixes _ _ _ _ _ C _ _ _ _ _ _ A E).
Qed.
Example moved_skips_hook : DropCases.run hooked never conditional pair_store =
  Some (Done pair_value vacant []).
Proof. reflexivity. Qed.
Example retained_runs_hook : DropCases.run hooked never conditional (live 0 4) =
  Some (Done pair_value (live 0 4)
    [Destruction.User 8;Destruction.Destroy 10;Destruction.Destroy 11;Destruction.Retire 0]).
Proof. reflexivity. Qed.
Example retained_can_abort : DropCases.run hooked (Nat.eqb 8) conditional (live 0 4) =
  Some (Aborted (Panics.HookPanic 8) (live 0 4) [Destruction.User 8]).
Proof. reflexivity. Qed.
Example half_rejected : forall k, ~ whole k [Record (Int (Some 3%Z)) (Int None)].
Proof. intros k H. inversion H. Qed.

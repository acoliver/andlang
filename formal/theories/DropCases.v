From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases Lifetime.
From Core0 Require Core1 Core2 Destruction Panics Exit.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases Lifetime Destruction.
Definition ids (p : place) :=
  match snd p with Fst::_ => 10 | Snd::_ => 11 | [] => fst p end.
Definition ordinary_layout := Lifetime.plain ids.
Definition hooked := Lifetime.Layout ids
  (fun p => match snd p with [] => Some 8 | _ => None end).
Definition run L fails g M := Lifetime.observe 100 L fails g (start 0) M [].

(* Two declarations straddle a defer. The defer moves the first slot.
   Only the second has a live value when the region retires them. *)
Definition block := graph
  [Open Exit.Block 1; Declare 0 2; Defer [Inspect (Move x)] 3;
   Declare 1 4; ret].
Example block_order :
  run ordinary_layout never block [occupied (int_val 1);occupied (int_val 2)] =
  Some (Done (int_val 7) [Int None;Int None] [Destroy 1;Retire 1;Retire 0]).
Proof. reflexivity. Qed.
Definition two : facts := [Int true;Int true].
Definition empty_pair v (F : facts) := v = int_val 7 /\ F = [Int false;Int false].
Example block_checks : certified block empty_pair 0 two.
Proof.
  apply finite_entry with (n:=40). steps.
  exists [],two,int_ty,two. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|constructor]|]. intros ? _ ->. steps.
  exists [],two,int_ty,[Int false;Int true]. split; [reflexivity|]. split; [reflexivity|].
  split.
  - split; [reflexivity|]. apply Core1Typing.OwnMove_owner with (old:=Int true); reflexivity.
  - intros ? _ _. steps. eexists. split; [reflexivity|]. steps.
    eexists. split; [reflexivity|]. steps. split; reflexivity.
Qed.
Theorem block_safe : forall fails fuel M out, matches two M ->
  Lifetime.observe fuel ordinary_layout fails block (start 0) M [] = Some out ->
  out <> Wrong.
Proof.
  intros fails fuel M out H E. destruct block_checks as [inv [entry graph_ok]].
  assert (T : typed inv (start 0) M) by (exists two; auto).
  pose proof (Lifetime.all_prefixes _ fails _ _ _ (plain_lift ids _ _ _ graph_ok)
    _ _ _ _ _ T E) as S. intro K. subst. exact S.
Qed.

Definition self_move := graph [Eval (Atom (Move x)) (Store (Owner x) 1);ret].
Example after_rhs :
  run ordinary_layout never self_move initial =
    Some (Done (int_val 7) initial [Evaluated;Install;Destroy 0;Retire 0]).
Proof. reflexivity. Qed.
Definition replacement := graph [Eval (Atom (Lit pair_value)) (Store (Owner x) 1);ret].
Example replacement_order :
  run hooked never replacement pair_store =
    Some (Done (int_val 7) pair_store
      [Evaluated;User 8;Destroy 10;Destroy 11;Install;User 8;Destroy 10;Destroy 11;Retire 0]).
Proof. reflexivity. Qed.
Example failed_hook_no_install :
  run hooked (Nat.eqb 8) replacement pair_store =
    Some (Aborted (Panics.HookPanic 8) pair_store [Evaluated;User 8]).
Proof. reflexivity. Qed.
Definition partial := graph [Eval (Atom (Move (field Fst))) (Ignore 1);ret].
Example skip_moved :
  run ordinary_layout never partial pair_store =
    Some (Done (int_val 7) [Record (Int None) (Int (Some 4%Z))] [Destroy 11;Retire 0]).
Proof. reflexivity. Qed.
Example hooked_partial_forbidden : run hooked never partial pair_store = Some Wrong.
Proof. reflexivity. Qed.
Definition local_call := CallGraph.Program
  [(Def [] (Core1.Owned int_ty) [int_ty] Skip1 (ReturnOwned (Atom unit)),1)]
  (fun pc => match pc with
   | 0 => Some (Eval (Call 0 []) Give)
   | 1 => Some (Open Exit.Block 2)
   | 2 => Some (Defer [CallGraph.Hook 5] 3)
   | 3 => Some (Eval (Atom (Lit (int_val 2))) (Store (Owner x) 4))
   | 4 => Some ret
   | _ => None end) (fun _ => None).
Example pop_after_defer :
  run ordinary_layout never local_call initial =
    Some (Done (int_val 7) initial
      [Evaluated;Install;User 5;Destroy 1;Retire 1;Destroy 0;Retire 0]).
Proof. reflexivity. Qed.
Example callee_abort_skips_both :
  run ordinary_layout (Nat.eqb 5) local_call initial =
    Some (Aborted (Panics.HookPanic 5) (initial ++ [occupied (int_val 2)])
      [Evaluated;Install;User 5]).
Proof. reflexivity. Qed.

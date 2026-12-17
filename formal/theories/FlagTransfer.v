From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases DropCases FlagCases Modular FlagLink.
From Core0 Require Live Core1 Core1Typing Core2 Core2Typing Lifetime Flags Destruction Panics.
Import ListNotations Core1 Core2 Effects CallGraph.

Definition d := descriptor [(ByTake,LastCases.pair)] (Owned int_ty).
Definition g := Program [(d,1)] (nth_error
  [Eval (Call 0 [TakeMove x]) Give; Eval (Atom (Lit (int_val 7))) Give]) (fun _ => None).
Definition cleared : facts := [mark false LastCases.pair].
Definition domain0 : domain := fun _ _ P c gs _ =>
  P = cleared /\ c = empty_scope /\ gs = [None].
Definition post0 (v : value) F := shape v = int_ty /\ F = cleared.

(* The caller loses its flag at delivery of the moved argument. Only
   the callee owns a live record while the caller is suspended. *)
Definition flags (k : control) (M : store) : Prop :=
  match callers k with
  | [] => match doing k with
          | Deliver _ (Argument _ _ _ _ _ _ _ _) | Gather _ _ [] _ _ _ _ _ =>
              M = vacant
          | _ => whole k M
          end
  | [_] => exists a b, M = vacant ++ live a b
  | _ => False
  end.
Ltac carry :=
  intros M0 V; unfold flags in V; cbn [entry start callers doing] in V;
  repeat match goal with
  | H : False |- _ => contradiction
  | H : whole _ _ |- _ => inversion H; subst; clear H
  | H : ex _ |- _ => destruct H
  | H : M0 = _ |- _ => subst M0
  end;
  (split; [repeat constructor|intros ? ? ? ? ? E; cbv in E; inversion E; subst;
    unfold flags; cbn [callers doing];
    try match goal with
    | |- context [match ?dst with Argument _ _ _ _ _ _ _ _ => _ | _ => _ end] => destruct dst
    end;
    first [reflexivity|constructor|repeat eexists]]).
Ltac tick := match goal with
| |- FlagLink.path ?l ?r ?p ?D ?Q ?E (S ?n) ?k ?F =>
  let op := eval cbv in (decode p k) in
  change (Flags.valid l p r k /\ checks Q
    (route p D E (FlagLink.path l r p D Q E n) op F) op F);
  split; [solve [carry]|cbv beta iota zeta delta [checks route]]
end.
Ltac walk := repeat tick.
Lemma inputs P : Core2Typing.inputs_ok P empty_scope d [None].
Proof.
  split; [constructor|]. split; [constructor|].
  intros [|[|n]] pm t m H J; try discriminate. inversion H; subst. discriminate.
Qed.
Lemma callee : FlagLink.function_ok hooked flags g domain0 d 1.
Proof.
  intros P c gs0 [f sig grants0 dst] tail [-> [-> ->]] _ S G _.
  simpl in S,G. subst. apply straight. exists 10.
  destruct tail; walk.
  all: exists cleared,pair_facts,int_ty,pair_facts; split; [reflexivity|];
    split; [reflexivity|]; split; [split; [reflexivity|exact (Core1Typing.OwnRefWhere_literal _ _ _ _ (int_val 7))]|];
    intros ? _ ->; walk; split; [simpl;auto|]; eapply ByValue; reflexivity.
Qed.

Lemma caller_proof : FlagLink.proves hooked flags g domain0 post0 root (start 0) pair_facts.
Proof.
  apply straight. exists 18. walk. split; [apply inputs|]. walk.
  exists [],pair_facts,LastCases.pair,cleared.
  split; [reflexivity|]. split; [reflexivity|]. split.
  - split; [reflexivity|]. apply Core1Typing.OwnMove_owner with
      (old:=mark true LastCases.pair); repeat split; reflexivity.
  - intros [z|u|[a|a|a a'] [b|b|b b']] H _; try discriminate. walk.
    split; [apply inputs|]. split; [exact Logic.I|]. split.
    + repeat constructor; intros _; eauto.
    + exists 1,(Saved (here (start 0)) d [None] Give),[].
      split; [now left|]. split; [repeat split; reflexivity|]. split; [apply inputs|].
      split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
      split; [reflexivity|]. split; [exact Logic.I|].
      intros j F R. destruct R as [t v A B|m t o n fs q c A|t3 o3 n3 ns3 u3 v3 x3 q3 c3 A]; try discriminate.
      inversion A; subst. cbn [destination caller app]. walk. split; auto.
Qed.

Theorem linked_flags : exists inv : pred, inv (start 0) pair_facts /\
  Flags.closed hooked g post0 inv flags.
Proof.
  apply FlagLink.link with (D:=domain0); [|exact caller_proof].
  intros fn pc [H|[]]. inversion H; subst. exact callee.
Qed.

Theorem safe_prefix a b fails fuel out :
  Lifetime.observe fuel hooked fails g (start 0) (live a b) [] = Some out ->
  out <> Wrong.
Proof.
  intros E ->. destruct linked_flags as [inv [T C]].
  assert (A : Flags.admitted_state inv flags (start 0) (live a b)).
  { split; [exists pair_facts; split; [repeat constructor; intros _; eauto|exact T]|constructor]. }
  exact (Flags.prefixes _ _ _ _ _ C _ _ _ _ _ _ A E).
Qed.

Example once : DropCases.run hooked never g pair_store =
  Some (Done (int_val 7) vacant
    [Destruction.User 8; Destruction.Destroy 10; Destruction.Destroy 11; Destruction.Retire 1]).
Proof. reflexivity. Qed.
Example abort : DropCases.run hooked (Nat.eqb 8) g pair_store =
  Some (Aborted (Panics.HookPanic 8) (vacant ++ pair_store) [Destruction.User 8]).
Proof. reflexivity. Qed.

(* A weaker callee invariant allowing a half-live record fails permission
   at pop even when the ordinary control and returned value are unchanged. *)
Definition pop := State (Frame (callee_layout 1 d) (callee_scope empty_scope [None]) [] Live.empty)
  [Saved (here (start 0)) d [None] Give] (Unwind (Return (int_val 7)) []).
Definition half := vacant ++ [Record (Int (Some 3%Z)) (Int None)].
Example cannot_weaken (R : Flags.refinement) :
  R pop half -> ~ Flags.valid hooked g R pop.
Proof.
  intros H V. destruct (V half H) as [P _]. cbv in P.
  inversion P; discriminate.
Qed.

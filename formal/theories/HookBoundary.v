From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases DropCases FlagCases Modular Modules.
From Core0 Require Live Core1 Core1Typing Core2 Core2Typing Lifetime Flags.
Import ListNotations Core1 Core2 Effects CallGraph.

(* Two separately checked entries share the same signature. Only the
   second move differs. Ordinary pop forgets all callee slots. A hook
   needs the record intact or wholly vacant before the frame can go. *)
Definition d := descriptor [(ByTake,LastCases.pair)] (Owned int_ty).
Definition select_body (partial : bool) := Program [(d,1);(d,3)] (nth_error
  [Eval (Call (if partial then 1 else 0) [TakeMove x]) Give;
   Eval (Atom (Move x)) (Ignore 2); ret;
   Eval (Atom (Move (field Snd))) (Ignore 4); ret]) (fun _ => None).
Definition gone : facts := [mark false LastCases.pair].
Definition split_slot : facts := [Record (Int true) (Int false)].
Definition admitted_entry : domain := fun _ _ P c gs _ =>
  P = gone /\ c = empty_scope /\ gs = [None].
Definition result0 (v : value) F := shape v = int_ty /\ F = gone.

Ltac finish_body F :=
  intros ? _ _; parts;
  exists gone,F,int_ty,F; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|exact (Core1Typing.OwnRefWhere_literal _ _ _ _ (int_val 7))]|];
  intros ? _ ->; parts; split; [simpl; auto|]; eapply ByValue; reflexivity.

Lemma both b : library (select_body b) admitted_entry.
Proof.
  intros fn pc [H|[H|[]]]; inversion H; subst; clear H;
    intros P c gs0 [f sig grants0 dst] tail [-> [-> ->]] _ S G _;
    simpl in S,G; subst; straight 16; parts.
  - exists gone,pair_facts,LastCases.pair,gone.
    split; [reflexivity|]. split; [reflexivity|]. split.
    + split; [reflexivity|]. apply Core1Typing.OwnMove_owner with
        (old:=mark true LastCases.pair); repeat split; reflexivity.
    + finish_body gone.
  - exists gone,pair_facts,int_ty,split_slot.
    split; [reflexivity|]. split; [reflexivity|]. split.
    + split; [reflexivity|]. apply Core1Typing.OwnMove_owner with
        (old:=Int true); repeat split; reflexivity.
    + finish_body split_slot.
Qed.

Lemma inputs0 P : Core2Typing.inputs_ok P empty_scope d [None].
Proof.
  split; [constructor|]. split; [constructor|].
  intros [|[|n]] pm t m H J; try discriminate. inversion H; subst. discriminate.
Qed.
Ltac route_to pc :=
  split; [apply inputs0|]; split; [exact Logic.I|]; split;
  [repeat constructor; intros _; eauto|];
  exists pc,(Saved (here (start 0)) d [None] Give),[];
  split; [simpl; auto|]; split; [repeat split; reflexivity|]; split; [apply inputs0|];
  split; [reflexivity|]; split; [reflexivity|]; split; [reflexivity|];
  split; [reflexivity|]; split; [exact Logic.I|];
  intros j F R; destruct R as [t v A B|m t o n fs q c A|t3 o3 n3 ns3 u3 v3 x3 q3 c3 A]; try discriminate;
  inversion A; subst; cbn [destination caller app]; parts; split; auto.
Theorem ordinary b : certified (select_body b) result0 0 pair_facts.
Proof.
  apply link with (D:=admitted_entry); [apply both|].
  destruct b; straight 18; parts.
  all: split; [apply inputs0|].
  all: parts; exists [],pair_facts,LastCases.pair,gone;
    split; [reflexivity|]; split; [reflexivity|]; split;
    [split; [reflexivity|apply Core1Typing.OwnMove_owner with
      (old:=mark true LastCases.pair); repeat split; reflexivity]|];
    intros [z|u|[a|a|a a'] [b|b|b b']] H _; try discriminate; parts.
  - route_to 3.
  - route_to 1.
Qed.

Example same_result b a z :
  CallCases.run (select_body b) never (live a z) = Some (Done (int_val 7) vacant []).
Proof. destruct b; reflexivity. Qed.
Example whole_allowed a z :
  DropCases.run hooked never (select_body false) (live a z) =
    Some (Done (int_val 7) vacant []).
Proof. reflexivity. Qed.
Example field_blocked a z :
  DropCases.run hooked never (select_body true) (live a z) = Some Wrong.
Proof. reflexivity. Qed.
Example plain_field a z :
  exists trace, DropCases.run ordinary_layout never (select_body true) (live a z) =
    Some (Done (int_val 7) vacant trace).
Proof. eexists. reflexivity. Qed.

Theorem no_hook_certificate a z post inv R :
  Flags.closed hooked (select_body true) post inv R ->
  ~ Flags.admitted_state inv R (start 0) (live a z).
Proof.
  intros C A. exact (Flags.prefixes _ _ _ _ _ C _ _ _ _ _ _ A (field_blocked a z)).
Qed.

(* Hooked execution rejects the field move early. Independently follow
   ordinary execution to show why postponing the check to pop still
   cannot justify destruction. *)
Fixpoint follow fuel (r : outcome control) :=
  match fuel,r with
  | S n,More M log k =>
      follow n (execute never (decode (select_body true) k) M log)
  | _,_ => r
  end.
Definition at_pop := State
  (Frame (callee_layout 1 d) (callee_scope empty_scope [None]) [] Live.empty)
  [Saved (here (start 0)) d [None] Give] (Unwind (Return (int_val 7)) []).
Definition half a := vacant ++ [Record (Int (Some a)) (Int None)].
Example ordinary_pop a z :
  follow 12 (More (live a z) [] (start 0)) = More (half a) [] at_pop.
Proof. reflexivity. Qed.
Example half_forbidden a :
  ~ Lifetime.permitted hooked (half a)
    (Lifetime.request_of (decode (select_body true) at_pop)).
Proof. intros H. cbv in H. inversion H; discriminate. Qed.

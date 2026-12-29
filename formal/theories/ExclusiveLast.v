From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases.
From Core0 Require Core1 Core1Typing Core2 Core2Soundness Live Exit Panics.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

(* Selecting a writer removes precisely that token for one operation.
   Every other token retains its identity and position. *)
Lemma extract_exact : forall ws n w rest,
  Live.extract n ws = Some (w,rest) ->
  Live.key w = n /\ exists before after,
    ws = before ++ w::after /\ rest = before ++ after.
Proof.
  induction ws as [|a ws IH]; intros n w rest E; simpl in E; [discriminate|].
  destruct (Nat.eqb n (Live.key a)) eqn:H.
  - inversion E; subst. split; [symmetry; now apply Nat.eqb_eq|].
    exists [],rest. auto.
  - destruct (Live.extract n ws) as [[v others]|] eqn:R; [|discriminate].
    inversion E; subst. destruct (IH _ _ _ R) as [K [b [c [-> ->]]]].
    split; [exact K|]. exists (a::b),c. auto.
Qed.

Theorem owner_excluded : forall f extra intent a p via w,
  In w (Live.writers (names_of f)) ->
  authorize (layout_of f) (protect (effective f) extra) intent a = Some (p,via) ->
  overlaps p (local (layout_of f) (Live.root w)) = false.
Proof.
  intros f extra intent a p via w W A.
  pose proof (proj2 (Core2Soundness.authorize_parts _ _ _ _ _ _ A)) as H.
  unfold effective, guarded, guarding, protect, clear_of in H. simpl in H.
  rewrite forallb_forall in H.
  specialize (H (Exclusive,local (layout_of f) (Live.root w))).
  assert (B : In (Exclusive,local (layout_of f) (Live.root w))
    (writer_locks (layout_of f) (Live.writers (names_of f)))).
  { unfold writer_locks. apply in_map_iff. exists w. auto. }
  specialize (H (in_or_app _ _ _ (or_intror
    (in_or_app _ _ _ (or_intror (in_or_app _ _ _ (or_introl B))))))).
  destruct intent; now apply negb_true_iff.
Qed.

Definition acquire := WatchMut 0 x [].
Definition set9 := SetMut 0 (int_val 9).
Definition indexed := graph
  [Eval (Atom (Lit (int_val 1))) (IndexMut 0 x 1);
   Perform set9 2;ReadMut 0 (Ignore 3);Perform (LastMut 0) 4;
   Perform (Assign (Owner (field Fst)) (Lit (int_val 8))) 5;ret].
Example writes_selected : run indexed never pair_store =
  Some (Done (int_val 7) [occupied (Record (int_val 8) (int_val 9))] []).
Proof. reflexivity. Qed.
Example indexed_conflict : run
  (graph [Eval (Atom (Lit (int_val 1))) (IndexMut 0 x 1);
    Perform (Inspect (CopyInt (Owner (field Fst)))) 2;ret]) never pair_store = Some Wrong.
Proof. reflexivity. Qed.
Example two_disjoint : run (chain
  [WatchMut 0 (field Fst) [];WatchMut 1 (field Snd) [];set9;LastMut 0;
   SetMut 1 (int_val 8);LastMut 1]) never pair_store =
  Some (Done (int_val 7) [occupied (Record (int_val 9) (int_val 8))] []).
Proof. reflexivity. Qed.
Example duplicate_key : run (chain
  [WatchMut 0 (field Fst) [];WatchMut 0 (field Snd) []]) never pair_store = Some Wrong.
Proof. reflexivity. Qed.
Example competing : forall post, ~ certified (chain [acquire;watch]) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example premature : forall post, ~ certified (chain [acquire;LastMut 0;set9]) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example delayed : forall post, ~ certified
  (graph [Open Exit.Block 1;Perform acquire 2;Defer [set9] 3;Perform (LastMut 0) 4;ret]) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.

(* A later mut call can reserve the same owner only after release.
   It returns a shared selector, which reads the updated integer. *)
Definition reuse (release : bool) := Program [(view,6)] (nth_error
  [Perform acquire 1;Perform set9 2;ReadMut 0 (Ignore 3);
   if release then Perform (LastMut 0) 4 else Eval (Call 0 [lend]) (BindView 5);
   Eval (Call 0 [lend]) (BindView 5);Eval (Atom (CopyInt via)) Give;ReturnView 0 []])
  (fun _ => None).
Example still_exclusive : forall post, ~ certified (reuse false) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example reused : run (reuse true) never initial =
  Some (Done (int_val 9) [occupied (int_val 9)] []).
Proof. reflexivity. Qed.
Example reuse_checks : certified (reuse true) int_result 0 full.
Proof.
  apply finite_entry with (n:=40). steps. ready_int. steps. ready_int. steps.
  write_int. steps. read_int. steps.
  split; [exact view_inputs|]. steps.
  split; [exact view_inputs|]. split.
  - split; [discriminate|]. split; [repeat constructor; simpl; tauto|].
    constructor; [exists ByMut,int_ty,Exclusive; repeat split|constructor].
  - split; [repeat constructor; discriminate|]. steps.
    split; [simpl; auto|]. split; [exact view_inputs|]. split.
    + split; [now left|]. exists ByMut,int_ty,Exclusive. repeat split.
    + eexists. split; [reflexivity|]. steps.
      exists [],full,int_ty,full. split; [reflexivity|]. split; [reflexivity|].
      split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|].
      intros v S _. steps. split; auto.
Qed.

(* Authorization through a private token still respects every other
   exclusive root, as well as the ordinary shared and cleanup masks. *)
Theorem private_exclusion : forall f n c a extra intent p via w rest other,
  Live.extract n (Live.writers (names_of f)) = Some (w,rest) ->
  private_access f n = Some (c,a) ->
  In other rest ->
  authorize (layout_of f) (protect c extra) intent a = Some (p,via) ->
  overlaps p (local (layout_of f) (Live.root other)) = false.
Proof.
  intros f n c a extra intent p via w rest other E H I A.
  unfold private_access in H. rewrite E in H. inversion H; subst.
  eapply owner_excluded with
    (f:=rename f (Live.replace (names_of f) rest)); [exact I|exact A].
Qed.
Example indexed_checks : certified indexed
  (fun v F => v = int_val 7 /\ F = pair_facts) 0 pair_facts.
Proof.
  apply finite_entry with (n:=40). steps.
  exists [],pair_facts,int_ty,pair_facts. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|constructor]|]. intros ? _ ->. steps.
  eexists. split; [reflexivity|]. steps.
  split; [exists (mark true pair); repeat split; reflexivity|]. steps. ready_int. steps.
  exists [],pair_facts,pair_facts. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnInit_assign_owner with (old:=Int true); reflexivity]|]. steps.
  exists [],pair_facts,int_ty,pair_facts. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|]. intros ? _ _. steps.
  exists [],pair_facts,int_ty,pair_facts. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|constructor]|]. intros ? _ ->. steps.
  exists [],pair_facts,pair_facts. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnInit_assign_owner with (old:=Int true); reflexivity]|]. steps.
  exists [],pair_facts,int_ty,pair_facts. split; [reflexivity|]. split; [reflexivity|].
  split; [split; [reflexivity|constructor]|]. intros ? _ ->. steps. split; reflexivity.
Qed.

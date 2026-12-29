From Stdlib Require Import List Bool.
From Core0 Require Import Syntax Memory Typing Effects Core2Typing Core2Soundness
  CallGraph Callbacks CapturePrefix CaptureSuffix.
From Core0 Require Core1 Core2.
Import ListNotations Core1 Core2 Core2Typing Effects CallGraph.

(* A listed invocation need not be reachable. The saved destination is
   the authority to invoke this particular target and capture count. *)
Lemma listed_invocation g n body entry pc args k :
  receiver_ok g n body entry = true -> In pc body ->
  code g pc = Some (ApplyCallback args k) ->
  Forall (fun a => callback_arg n a = true) args /\ callback_sink body k = true.
Proof.
  intros Check Listed Op. unfold receiver_ok in Check.
  apply andb_true_iff in Check as [_ All]. rewrite forallb_forall in All.
  specialize (All pc Listed). unfold receiver_node in All. rewrite Op in All.
  apply andb_true_iff in All as [Args Sink]. split; [|exact Sink].
  rewrite Forall_forall. now rewrite forallb_forall in Args.
Qed.

Definition invocation f stack fn n args k :=
  State f stack (Compute (Call fn (forward n ++ args)) k).

Lemma decode_invocation g f s tail fn n dst pc args k :
  destination s = Carry fn n dst -> code g pc = Some (ApplyCallback args k) ->
  decode g (State f (s::tail) (At pc)) = Next (invocation f (s::tail) fn n args k).
Proof.
  intros CarryEdge Op. cbn [decode here callers doing]. rewrite Op.
  exact (callback_edge g f s tail fn n dst args k CarryEdge).
Qed.

Definition gathering f stack d target actual k L gs :=
  State (rescope f (protect (current f) L)) stack
    (Gather d target (parameters d) actual [] gs (current f) k).

(* Reserve uses the effective scope, including private guards. Gather
   retains the original current scope for restoration. *)
Lemma reserve_invocation g f stack fn n args k d target P F L gs :
  nth_error (functions g) fn = Some (d,target) ->
  call_plan (layout_of f) (effective f) P F d (forward n ++ args) L gs ->
  let next := gathering f stack d target (forward n ++ args) k L gs in
  decode g (invocation f stack fn n args k) = Reserve (effective f) d gs next /\
  forall fails M log, matches (P ++ F) M ->
    execute fails (decode g (invocation f stack fn n args k)) M log = More M log next.
Proof.
  intros Lookup Plan0. destruct Plan0 as [L gs Plan Inputs]. intro next.
  cbn [invocation decode here callers doing compute_step]. rewrite Lookup, Plan.
  split; [reflexivity|]. intros fails M log Match. cbn [execute].
  now rewrite (live_inputs_sound _ _ _ _ _ Match Inputs).
Qed.

(* Use the graph's own descriptor table. The same witnesses that
   protect the suffix must also drive the decoded reservation. *)
Theorem typed_invocation g f stack fn n args k d target ps P F t G :
  base_ok (layout_of f) P -> nth_error (functions g) fn = Some (d,target) ->
  capture_prefix n ps (parameters d) = true ->
  let T := map fst (functions g) in
  let actual := forward n ++ args in
  let call := invocation f stack fn n args k in
  (expr_type2 T (layout_of f) (effective f) P F (Call fn actual) t G <->
   returns d = Owned t /\ exists L gs,
     call_plan (layout_of f) (effective f) P F d actual L gs /\
     arguments_type T (layout_of f) (protect (effective f) L) P F
       (skipn n (parameters d)) args G /\
     let next := gathering f stack d target actual k L gs in
     decode g call = Reserve (effective f) d gs next /\
     forall fails M log, matches (P ++ F) M ->
       execute fails (decode g call) M log = More M log next).
Proof.
  intros Base Target Prefix T actual call.
  assert (Lookup : nth_error T fn = Some d).
  { unfold T. now rewrite nth_error_map, Target. }
  unfold actual. rewrite (forwarded_call_iff T _ _ _ _ _ _ _ _ _ _ _ Base Lookup Prefix).
  split.
  - intros [Result [L [gs [Plan Args]]]]. split; [exact Result|].
    exists L,gs. split; [exact Plan|]. split; [exact Args|].
    exact (reserve_invocation g f stack fn n args k d target P F L gs Target Plan).
  - intros [Result [L [gs [Plan [Args _]]]]]. split; [exact Result|].
    exists L,gs. now split.
Qed.

(* Passage checks the receiver's listed code. At a listed invocation
   with the matching saved edge, typing supplies the actual reservation
   witnesses; passage by itself supplies no such plan. *)
Theorem passed_invocation g outer stack body recv fn caps initial dst d entry lifted target
    f s tail pc args k P F t G :
  nth_error (functions g) recv = Some (d,entry) ->
  nth_error (functions g) fn = Some (lifted,target) ->
  dispatch_node g outer stack (PassCallback body recv fn caps initial dst) =
    Next (State outer stack (Compute (Call recv (map Lend caps ++ initial))
      (Carry fn (length caps) dst))) ->
  In pc body -> code g pc = Some (ApplyCallback args k) ->
  destination s = Carry fn (length caps) dst -> base_ok (layout_of f) P ->
  let actual := forward (length caps) ++ args in
  let call := invocation f (s::tail) fn (length caps) args k in
  let T := map fst (functions g) in
  Forall (fun a => callback_arg (length caps) a = true) args /\
  callback_sink body k = true /\
  decode g (State f (s::tail) (At pc)) = Next call /\
  (expr_type2 T (layout_of f) (effective f) P F (Call fn actual) t G <->
   returns lifted = Owned t /\ exists L gs,
     call_plan (layout_of f) (effective f) P F lifted actual L gs /\
     arguments_type T (layout_of f) (protect (effective f) L) P F
       (skipn (length caps) (parameters lifted)) args G /\
     let next := gathering f (s::tail) lifted target actual k L gs in
     decode g call = Reserve (effective f) lifted gs next /\
     forall fails M log, matches (P ++ F) M ->
       execute fails (decode g call) M log = More M log next).
Proof.
  intros Receiver Target Passed Listed Op Edge Base actual call T.
  apply (passage_iff _ _ _ _ _ _ _ _ _ _ _ _ _ Receiver Target) in Passed.
  destruct Passed as [_ [_ [_ [Slots Checked]]]].
  destruct (listed_invocation _ _ _ _ _ _ _ Checked Listed Op) as [Visible Sink].
  split; [exact Visible|]. split; [exact Sink|].
  split; [eapply decode_invocation; eassumption|].
  apply (typed_invocation g f (s::tail) fn (length caps) args k lifted target
    (parameters d) P F t G Base Target). now apply capture_prefix_spec.
Qed.

From Core0 Require CallCases CaptureGrants Live.
Module Controls.
Import CaptureGrants.Controls CaptureSuffix.Controls.

(* Index 0 is the lifted target and index 1 is the receiver. *)
Definition recv := CallCases.descriptor ps (Owned int_ty).
Definition pass := PassCallback [1] 1 0 caps [] Give.
Definition graph v := Program [(lifted,2);(recv,1)] (nth_error
  [pass; ApplyCallback [TakeLiteral v] Give; Eval (Atom (CopyInt (Via 0 []))) Give])
  (fun _ => None).
Definition sender := Frame main_layout outer [] Live.empty.
Definition saved0 := Saved sender recv gs (Carry 0 2 Give).
Definition active_frame := Frame frame inner [] Live.empty.
Definition site := State active_frame [saved0] (At 1).
Definition call_at v := invocation active_frame [saved0] 0 2 [TakeLiteral v] Give.
Definition next_at v := gathering active_frame [saved0] lifted 2
  (forward 2 ++ [TakeLiteral v]) Give locks grants0.

Lemma accepted v : dispatch_node (graph v) sender [] pass =
  Next (State sender [] (Compute (Call 1 (map Lend caps ++ [])) (Carry 0 2 Give))).
Proof. reflexivity. Qed.

Example reserved v fails M log : matches (caller ++ holes) M ->
  execute fails (decode (graph v) site) M log = More M log (call_at v) /\
  execute fails (decode (graph v) (call_at v)) M log = More M log (next_at v).
Proof.
  intro Match. split; [reflexivity|].
  apply (proj2 (reserve_invocation (graph v) active_frame [saved0] 0 2 [TakeLiteral v]
    Give lifted 2 caller holes locks grants0 eq_refl (literal_plan v))). exact Match.
Qed.

Definition cells a b := [occupied (int_val a); occupied (int_val b)].
Definition at_site a b := cells a b ++ [empty_cells int_ty; empty_cells int_ty].

(* The sender already holds the outer grant on y. Start at passage,
   rather than assuming the invocation frame and saved edge appear. *)
Lemma site_reached v a b fails log :
  reaches (decode (graph v)) fails (State sender [] (At 0)) (cells a b) log
    site (at_site a b) log.
Proof.
  do 5 (eapply Effects.Step; [reflexivity|]). apply Here.
Qed.

Lemma site_matches a b : matches (caller ++ holes) (at_site a b).
Proof. repeat constructor; try discriminate; intros _; eauto. Qed.

Theorem gather_reached v a b fails log :
  reaches (decode (graph v)) fails (State sender [] (At 0)) (cells a b) log
    (next_at v) (at_site a b) log.
Proof.
  do 5 (eapply Effects.Step; [reflexivity|]).
  destruct (reserved v fails _ log (site_matches a b)) as [Apply ReserveStep].
  eapply Effects.Step; [exact Apply|]. eapply Effects.Step; [exact ReserveStep|]. apply Here.
Qed.

(* With a pending shared loan on y, the same edge still dispatches,
   but the forwarded exclusive lend cannot be reserved. *)
Example blocked v :
  let f := rescope active_frame (protect inner [(Shared,y)]) in
  let call := invocation f [saved0] 0 2 [TakeLiteral v] Give in
  decode (graph v) (State f [saved0] (At 1)) = Next call /\
  decode (graph v) call = Bad.
Proof. split; reflexivity. Qed.

Example no_edge v : decode (graph v) (State active_frame [] (At 1)) = Bad.
Proof. reflexivity. Qed.

(* Reaching Gather does not check the literal. Characterize typing on
   this very graph, not on a separate one-entry table. *)
Theorem literal_typed_iff v G :
  expr_type2 (map fst (functions (graph v))) frame inner caller holes
    (Call 0 (forward 2 ++ [TakeLiteral v])) int_ty G <->
  shape v = int_ty /\ G = holes.
Proof.
  destruct (passed_invocation (graph v) sender [] [1] 1 0 caps [] Give recv 1 lifted 2
    active_frame saved0 [] 1 [TakeLiteral v] Give caller holes int_ty G
    eq_refl eq_refl (accepted v) (or_introl eq_refl) eq_refl eq_refl eq_refl)
    as [_ [_ [_ Criterion]]].
  split.
  - intro Typed. destruct (proj1 Criterion Typed) as [_ [L [grants [_ [Suffix _]]]]].
    change (skipn (length caps) (parameters lifted)) with [(ByTake,int_ty)] in Suffix.
    inversion Suffix; subst.
    match goal with E : owned_argument _ = Some _ |- _ => inversion E; subst end.
    match goal with E : expr_type2 _ _ _ _ _ (Atom _) _ _ |- _ => inversion E; subst end.
    match goal with E : atom_type _ _ _ _ _ _ _ |- _ => destruct E as [_ Atom]; inversion Atom; subst end.
    match goal with E : arguments_type _ _ _ _ _ _ [] _ |- _ => inversion E; subst end.
    split; congruence.
  - intros [Shape ->]. apply (proj2 Criterion). split; [reflexivity|].
    exists locks,grants0. split; [exact (literal_plan v)|]. split.
    + eapply OwnParam_take_expr; [reflexivity| |constructor]. constructor.
      split; [reflexivity|]. rewrite <- Shape. constructor.
    + exact (reserve_invocation (graph v) active_frame [saved0] 0 2 [TakeLiteral v]
        Give lifted 2 caller holes locks grants0 eq_refl (literal_plan v)).
Qed.
End Controls.

From Stdlib Require Import List Bool Arith Lia.
Import ListNotations.

(* D028 reference cases. These propositions are about the explicit
   models below. No solver result or diagnostic string is a proof. *)
Module Finite.
Section Check.
Context {X Y : Type}.
Variables (inputs : list X) (outputs : list Y).
Variables (required admitted : X -> bool) (law : X -> Y -> bool).
Record clause := Rule { guard : X -> bool; permits : X -> Y -> bool }.
Variable rules : list clause.
Definition active x := existsb (fun c => guard c x) rules.
Definition allows x y :=
  forallb (fun c => negb (guard c x) || permits c x y) rules.
Definition inhabited := existsb required inputs.
Definition dead c :=
  negb (existsb (fun x => required x && admitted x && guard c x) inputs).
Definition sound_at x :=
  admitted x && active x && existsb (allows x) outputs &&
  forallb (fun y => negb (allows x y) || law x y) outputs.
Definition adequate :=
  inhabited && forallb (fun x => negb (required x) || sound_at x) inputs.
Definition meaning :=
  (exists x, In x inputs /\ required x = true) /\
  forall x, In x inputs -> required x = true ->
    admitted x = true /\ (exists c, In c rules /\ guard c x = true) /\
    (exists y, In y outputs /\ allows x y = true) /\
    forall y, In y outputs -> allows x y = true -> law x y = true.

(* Dead clauses are reported separately. A redundant unreachable guard
   does not erase a valid guarantee supplied by the remaining rules. *)
Lemma implication : forall a b, negb a || b = true <-> (a = true -> b = true).
Proof. intros [] []; simpl; intuition congruence. Qed.
Theorem exact : adequate = true <-> meaning.
Proof.
  unfold adequate, inhabited, meaning, sound_at, active.
  rewrite andb_true_iff, existsb_exists, forallb_forall.
  split; intros [domain all]; split; [exact domain| |exact domain|].
  - intros x member req. specialize (all x member).
    rewrite req in all. simpl in all.
    rewrite !andb_true_iff, !existsb_exists, forallb_forall in all.
    destruct all as [[[A B] C] D]. split; [exact A|]. split; [exact B|].
    split; [exact C|]. intros y K. apply implication. now apply D.
  - intros x member. apply implication. intro req.
    destruct (all x member req) as [A [B [C D]]].
    rewrite !andb_true_iff, !existsb_exists, forallb_forall.
    split; [tauto|]. intros y K. apply implication. now apply D.
Qed.

(* Keep all applicable diagnostics. A conflict is an inconsistency within
   the declared outcome universe. A counterexample names the outcome.
   A counterexample to the summary need never occur in the current body. *)
Inductive finding :=
| Excluded (x : X)
| MissingCase (x : X)
| NoOutcome (x : X)
| Forbidden (x : X) (y : Y).
Definition diagnose x :=
  if required x then
    if admitted x then
      if active x then
        if existsb (allows x) outputs then
          map (Forbidden x) (filter (fun y => allows x y && negb (law x y)) outputs)
        else [NoOutcome x]
      else [MissingCase x]
    else [Excluded x]
  else [].
Theorem forbidden_exact : forall x y,
  In (Forbidden x y) (diagnose x) <->
  required x = true /\ admitted x = true /\ active x = true /\
  In y outputs /\ allows x y = true /\ law x y = false.
Proof.
  intros x y. unfold diagnose.
  destruct (required x), (admitted x), (active x); simpl;
    try (intuition discriminate).
  destruct (existsb (allows x) outputs) eqn:E.
  - rewrite in_map_iff. split.
    + intros [z [eq H]]. inversion eq; subst.
      rewrite filter_In, andb_true_iff, negb_true_iff in H. tauto.
    + intro H. exists y. rewrite filter_In, andb_true_iff, negb_true_iff. tauto.
  - split; [simpl; intuition discriminate|]. intros [_ [_ [_ [K [A _]]]]].
    assert (existsb (allows x) outputs = true) by (apply existsb_exists; eauto).
    congruence.
Qed.
(* No silent disagreements between the diagnostics and strict check.
   The separate domain test is essential when every input was excluded
   from the requirement itself. *)
Lemma clean_at : forall x, diagnose x = [] <->
  (required x = true -> sound_at x = true).
Proof.
  intro x. unfold diagnose, sound_at.
  destruct (required x); [|simpl; intuition discriminate].
  destruct (admitted x), (active x), (existsb (allows x) outputs);
    simpl; try (intuition discriminate).
  split.
  - intros H _. apply forallb_forall. intros y K. apply implication. intro A.
    destruct (law x y) eqn:L; [reflexivity|].
    assert (B : In (Forbidden x y)
      (map (Forbidden x) (filter (fun z => allows x z && negb (law x z)) outputs))).
    { apply in_map. apply filter_In. rewrite A,L. auto. }
    rewrite H in B. contradiction.
  - intro H. specialize (H eq_refl). rewrite forallb_forall in H.
    destruct (filter _ outputs) as [|y ys] eqn:F; [reflexivity|].
    assert (K : In y (filter (fun z => allows x z && negb (law x z)) outputs))
      by (rewrite F; now left).
    apply filter_In in K as [M B]. apply andb_true_iff in B as [A L].
    specialize (H y M). rewrite A in H. simpl in H. now rewrite H in L.
Qed.
Theorem clean_exact : adequate = true <->
  inhabited = true /\ forall x, In x inputs -> diagnose x = [].
Proof.
  unfold adequate. rewrite andb_true_iff, forallb_forall.
  split; intros [H K]; split; auto; intros x M; specialize (K x M).
  - apply clean_at. now apply implication.
  - apply implication. now apply clean_at.
Qed.
End Check.

Module Boundary.
(* Required input false is insufficient funds. True includes exact funds.
   The observable here is the success tag. The money law below also checks
   the actual balance. *)
Definition both := [false;true].
Definition all (_ : bool) := true.
Definition none (_ : bool) := false.
Definition right := Rule all Bool.eqb.
Definition yes := Rule (fun x : bool => x) (fun _ y : bool => y).
Definition no := Rule negb (fun _ => negb).
Definition wrong := Rule (fun x : bool => x) (fun _ => negb).
Definition loose := Rule all (fun _ _ : bool => true).
Definition report := diagnose both all all Bool.eqb.
Example compatible_partition : adequate both both all all Bool.eqb [yes;no] = true.
Proof. reflexivity. Qed.
Example incompatible_overlap : report [yes;no;wrong] true = [NoOutcome true].
Proof. reflexivity. Qed.
Example overlapping_agreement : adequate both both all all Bool.eqb [yes;no;right] = true.
Proof. reflexivity. Qed.
(* Two clauses disagree only outside the requested domain. Inspect
   reachability before calling an overlap a conflict. *)
Example unreachable_overlap :
  adequate both both negb all Bool.eqb [right;wrong] = true /\
  dead both negb all wrong = true.
Proof. split; reflexivity. Qed.
Example missing_error : report [yes] false = [MissingCase false].
Proof. reflexivity. Qed.
Example narrowed_domain :
  diagnose both all (fun x => x) Bool.eqb [right] false = [Excluded false].
Proof. reflexivity. Qed.
Example empty_domain : adequate both both none all Bool.eqb [right] = false.
Proof. reflexivity. Qed.
Example vacuous_success : dead both all negb yes = true.
Proof. reflexivity. Qed.
Example tautology : report [loose] true = [Forbidden true false].
Proof. reflexivity. Qed.
Example deterministic_but_wrong : report [wrong] true = [Forbidden true false].
Proof. reflexivity. Qed.
Example none_allowed : adequate both [] all all Bool.eqb [right] = false.
Proof. reflexivity. Qed.
(* Both replica IDs are acceptable. Uniqueness here would be a false alarm. *)
Example intended_choice :
  adequate both both all all (fun _ _ => true) [loose] = true.
Proof. reflexivity. Qed.
End Boundary.
End Finite.

Module Debit.
Inductive outcome := Paid (after : nat) | NSF (after : nat).
Definition requirement b w f r :=
  (w + f <= b /\ r = Paid (b - (w + f))) \/
  (b < w + f /\ r = NSF b).
Definition body b w f :=
  if w <=? b then
    if f <=? b - w then Paid (b - w - f) else NSF b
  else NSF b.
Definition weak b r :=
  match r with Paid n => n < b | NSF n => n = b end.
Definition exact_contract b w f r :=
  match r with
  | Paid n => w <= b /\ f <= b - w /\ n = b - w - f
  | NSF n => (b < w \/ b - w < f) /\ n = b
  end.

(* Independent law adds in mathematical naturals. The body checks room
   before subtracting. No machine-width claim is inferred. *)
Theorem implementation : forall b w f, exact_contract b w f (body b w f).
Proof.
  intros. unfold body. destruct (w <=? b) eqn:W.
  - apply Nat.leb_le in W. destruct (f <=? b - w) eqn:F; simpl.
    + apply Nat.leb_le in F. auto.
    + apply Nat.leb_gt in F. auto.
  - apply Nat.leb_gt in W. simpl. auto.
Qed.
Theorem refinement : forall b w f r, exact_contract b w f r <-> requirement b w f r.
Proof.
  intros b w f [n|n]; unfold requirement; simpl; split.
  - intros [W [F N]]. left. split; [lia|f_equal; lia].
  - intros [[H E]|[H E]]; inversion E; subst; repeat split; lia.
  - intros [H ->]. right. split; [lia|reflexivity].
  - intros [[H E]|[H E]]; inversion E; subst. split; [lia|reflexivity].
Qed.
Theorem good_body_weak_summary : forall b w f, 0 < w -> weak b (body b w f).
Proof.
  intros b w f W. pose proof (implementation b w f) as H.
  destruct (body b w f); simpl in *; lia.
Qed.
Example omitted_fee :
  weak 100 (Paid 68) /\ weak 100 (Paid 70) /\
  requirement 100 30 2 (Paid 68) /\ ~ requirement 100 30 2 (Paid 70).
Proof. unfold requirement, weak. split; [lia|]. split; [lia|]. split.
  - left. split; [lia|reflexivity].
  - intros [[_ H]|[_ H]]; discriminate. Qed.
Example nsf_must_preserve : ~ requirement 31 30 2 (NSF 0).
Proof. unfold requirement. intuition congruence. Qed.
Example fee_only :
  100 - 2 < 100 /\ ~ requirement 100 30 2 (Paid 98).
Proof. unfold requirement. split; [lia|]. intros [[_ H]|[_ H]]; discriminate. Qed.

(* A proof inhabits a particular statement. Replacing the proof is fine.
   Replacing the obligation, even with a true one, changes its type. *)
Theorem unique : forall b w f x y,
  exact_contract b w f x -> exact_contract b w f y -> x = y.
Proof.
  intros b w f x y X Y. apply refinement in X. apply refinement in Y.
  destruct X as [[A ->]|[A ->]], Y as [[B ->]|[B ->]]; try reflexivity; lia.
Qed.
Definition goal := forall b w f, requirement b w f (body b w f).
Fail Definition unrelated : goal := @eq_refl nat 1.
Fail Definition swapped : goal := good_body_weak_summary.
(* Indirect weakening through an observer. A helper that forgets the
   amount can establish the tag and still miss an omitted fee. *)
Definition tag r := match r with Paid _ => true | NSF _ => false end.
Definition tag_agrees b w f r := tag r = tag (body b w f).
Example observer_gap : tag_agrees 100 30 2 (Paid 70) /\
  ~ requirement 100 30 2 (Paid 70).
Proof. split; [reflexivity|exact (proj2 (proj2 (proj2 omitted_fee)))]. Qed.
Theorem only_tag : forall b w f, tag_agrees b w f (body b w f).
Proof. reflexivity. Qed.
Fail Definition changed_observer : goal := only_tag.
Theorem direct : goal.
Proof.
  intros b w f. apply refinement. apply implementation.
Qed.
Definition restricted := forall b w f, w + f <= b -> requirement b w f (body b w f).
Lemma success_only : restricted.
Proof. intros b w f _. apply direct. Qed.
Fail Definition dropped_nsf : goal := success_only.
Theorem alternate : goal.
Proof.
  intros b w f. unfold requirement, body.
  destruct (w <=? b) eqn:W.
  - apply Nat.leb_le in W. destruct (f <=? b - w) eqn:F.
    + apply Nat.leb_le in F. left. split; [lia|f_equal; lia].
    + apply Nat.leb_gt in F. right. auto; split; [lia|reflexivity].
  - apply Nat.leb_gt in W. right. split; [lia|reflexivity].
Qed.
End Debit.


Module Lease.
(* A single pool slot, with fresh epochs supplied by acquisition.
   The model checks one acquisition at a time. A failing close leaves
   responsibility with the current owner. Transfer exports that duty.
   A caller can settle it in a subsequent segment. *)
Inductive state := Idle | Held (epoch : nat) | Exported (epoch : nat).
Inductive event :=
| Acquire (epoch : nat) | AcquireError | Read (epoch : nat)
| CloseError (epoch : nat) | Close (epoch : nat)
| Transfer (epoch : nat) | Receive (epoch : nat).
Definition step s e :=
  match s,e with
  | Idle,Acquire n => Some (Held n)
  | Idle,AcquireError => Some Idle
  | Held n,Read k | Held n,CloseError k =>
      if n =? k then Some (Held n) else None
  | Held n,Close k => if n =? k then Some Idle else None
  | Held n,Transfer k => if n =? k then Some (Exported n) else None
  | Exported n,Receive k => if n =? k then Some (Held n) else None
  | _,_ => None
  end.
Fixpoint replay s xs :=
  match xs with
  | [] => Some s
  | e::rest => match step s e with None => None | Some t => replay t rest end
  end.
Definition settled xs := replay Idle xs = Some Idle.
Definition leaks := [Acquire 1; Read 1; CloseError 1].
Definition handoff := leaks ++ [Transfer 1].
Example no_acquisition : settled [AcquireError].
Proof. reflexivity. Qed.
Example cleanup_failure : ~ settled leaks.
Proof. unfold settled. discriminate. Qed.
Example caller_owes : replay Idle handoff = Some (Exported 1) /\ ~ settled handoff.
Proof. split; [reflexivity|unfold settled; discriminate]. Qed.
Example caller_settles : settled (handoff ++ [Receive 1;Close 1]).
Proof. reflexivity. Qed.
Example wrong_identity : replay Idle (handoff ++ [Receive 2;Close 2]) = None.
Proof. reflexivity. Qed.
Example double_close : replay Idle [Acquire 1;Close 1;Close 1] = None.
Proof. reflexivity. Qed.
Example stale_after_reuse :
  replay Idle [Acquire 1;Close 1;Acquire 2;Read 1;Close 2] = None.
Proof. reflexivity. Qed.
Example legal_reuse :
  settled [Acquire 1;Close 1;Acquire 2;Read 2;Close 2].
Proof. reflexivity. Qed.
(* Counting opens and closes or observing just the final returned balance
   misses the stale intermediate read. *)
Example same_result :
  let a := (Debit.Paid 68,[Acquire 1;Read 1;Close 1]) in
  let b := (Debit.Paid 68,[Acquire 1;Close 1;Read 1]) in
  fst a = fst b /\ settled (snd a) /\ ~ settled (snd b).
Proof. split; [reflexivity|]. split; [reflexivity|unfold settled; discriminate]. Qed.

(* The foreign premise must be stated to derive settlement. The result
   code alone has a countermodel. No real driver is certified here. *)
Definition driver := nat -> bool * state.
Definition releases (d : driver) := forall n, fst (d n) = true -> snd (d n) = Idle.
Definition after_success (d : driver) n :=
  if fst (d n) then replay (snd (d n)) [Acquire (S n);Read (S n);Close (S n)]
  else None.
Theorem conditional : forall d, releases d ->
  forall n, fst (d n) = true -> after_success d n = Some Idle.
Proof.
  intros d R n ok. unfold after_success. rewrite ok, (R n ok).
  cbn [replay step]. rewrite Nat.eqb_refl. cbn [step]. now rewrite Nat.eqb_refl.
Qed.
Example lying_driver : exists d : driver, fst (d 1) = true /\ after_success d 1 = None.
Proof. exists (fun n => (true,Held n)). split; reflexivity. Qed.
End Lease.

Module Caller.
(* No assumption about a particular crypto library. A downstream
   precondition rules out a range-only producer. Use a divisibility
   definition rather than a list of convenient examples. *)
Definition prime n := 2 <= n /\ forall a b, n = a*b -> a = 1 \/ b = 1.
Definition range n := 2 <= n <= 10.
Example gap : range 9 /\ ~ prime 9.
Proof.
  split; [unfold range; lia|]. intros [_ H].
  specialize (H 3 3 eq_refl). lia.
Qed.
Theorem filtered : forall n, range n ->
  (forall a b, n = a*b -> a = 1 \/ b = 1) -> prime n.
Proof. unfold range, prime. intuition lia. Qed.
End Caller.

Module Interleaving.
(* Each load and store is atomic. Both transactions debit one unit.
   A successful debit must be equivalent to one serial decrement. *)
Inductive op := ReadA | ReadB | WriteA | WriteB.
Definition step (s : nat * nat * nat) op :=
  let '(balance,a,b) := s in
  match op with
  | ReadA => (balance,balance,b)
  | ReadB => (balance,a,balance)
  | WriteA => (a-1,a,b)
  | WriteB => (b-1,a,b)
  end.
Definition final xs := fst (fst (fold_left step xs (10,0,0))).
Example lost_update : final [ReadA;ReadB;WriteA;WriteB] = 9.
Proof. reflexivity. Qed.
Example serial_ab : final [ReadA;WriteA;ReadB;WriteB] = 8.
Proof. reflexivity. Qed.
Example serial_ba : final [ReadB;WriteB;ReadA;WriteA] = 8.
Proof. reflexivity. Qed.
(* Incompatible global ranks refute this proof technique. They alone
   cannot establish simultaneous blocking or a reachable deadlock. *)
Example cyclic_order : ~ exists a b : nat, a < b /\ b < a.
Proof. intros [a [b H]]. lia. Qed.
End Interleaving.

Example one_is_not_prime : ~ Caller.prime 1.
Proof. unfold Caller.prime. lia. Qed.
Example close_needs_the_epoch :
  Lease.replay Lease.Idle [Lease.Acquire 1; Lease.Close 2] = None.
Proof. reflexivity. Qed.

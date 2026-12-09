From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Semantics Typing Soundness Exit.
From Core0 Require Deferred Destruction Panics.
Import ListNotations.

(* One intraprocedural control graph. Core0 sequencing is a successor,
   If and While use Branch, and Borrow enters a lexical frame. Each loop
   header reopens an Iter frame. A loop result is installed only after
   cleanup, with the surviving loans. Values are owned Core0 trees. *)
Inductive job :=
| OwnerOp (a : Deferred.action)
| Fail
| Assert (condition : bool)
| Bounds (i size : nat)
| Hook (id : nat).
Definition frames := @stack job.
Definition instruction L a :=
  match a with
  | OwnerOp op => Panics.Cleanup L op
  | Fail => Panics.Raise
  | Assert b => Panics.Assert b
  | Bounds i n => Panics.CheckIndex i n
  | Hook id => Panics.DropEvent (Destruction.User id)
  end.
Definition pending out keep :=
  map (fun j => instruction (fst j) (snd j)) (drain [] out keep).

Inductive edge := FallTo (pc : nat) | Again | Give (e : expr) | StopLoop (e : expr).
Definition operand j :=
  match j with Give e | StopLoop e => e | _ => Lit unit_val end.
Definition signal j v :=
  match j with
  | FallTo p => Fall p | Again => Continue
  | Give _ => Return v | StopLoop _ => Break v
  end.
Inductive node :=
| Discard (e : expr) (next : nat)
| StoreAt (a : access) (e : expr) (next : nat)
| Branch (e : expr) (yes no : nat)
| Enter (b : boundary) (next : nat)
| Lend (m : mode) (p : place) (next : nat)
| Defer (body : list job) (next : nat)
| Perform (a : job) (next : nat)
| Jump (j : edge).
Record program := Program {
  code : nat -> option node;
  receive : nat -> option (access * nat)
}.
Definition push body (r : @region job) :=
  Region (kind r) (held r) (body ++ actions r).
Definition trace := list Destruction.event.
Inductive control :=
| At (pc : nat) (s : frames)
| Drain (work : list Panics.instruction) (keep : frames) (t : target).
Record state := State { cells : store; events : trace; point : control }.
Inductive outcome :=
| More (c : state)
| Done (v : value) (M : store) (log : trace)
| Abort (why : Panics.reason) (M : store) (log : trace)
| Wrong.

Definition resume_job fails op M log k :=
  match Panics.one fails M log op with
  | Panics.Resume N t => More (State N t k)
  | Panics.Aborted r t => Abort r M t
  | Panics.Stuck => Wrong
  end.
Definition deliver g M log s t :=
  match t with
  | Go p => More (State M log (At p s))
  | LeaveFn v => match s with [] => Done v M log | _ => Wrong end
  | LeaveLoop p v =>
      match receive g p with
      | Some (a,q) =>
          match write M (live s) a v with
          | Some N => More (State N log (At q s))
          | None => Wrong
          end
      | None => Wrong
      end
  end.
Definition dispatch fails op M log (s : frames) :=
  let L := live s in
  let go := fun N p rs => More (State N log (At p rs)) in
  match op with
  | Discard e q =>
      match eval M L e with Some (_,N) => go N q s | None => Wrong end
  | StoreAt a e q =>
      match eval M L e with
      | Some (v,N) =>
          match write N L a v with Some P => go P q s | None => Wrong end
      | None => Wrong
      end
  | Branch e y n =>
      match eval M L e with
      | Some (Int z,N) => go N (if Z.eqb z 0 then n else y) s
      | _ => Wrong
      end
  | Enter b q => go M q (Region b [] []::s)
  | Lend m p q =>
      if clear_of (borrow_intent m) p L then
        match load M p with
        | Some _ => go M q (Region Block [(m,p)] []::s)
        | None => Wrong
        end
      else Wrong
  | Defer body q =>
      match s with [] => Wrong | r::rs => go M q (push body r::rs) end
  | Perform a q => resume_job fails (instruction L a) M log (At q s)
  | Jump j =>
      match eval M L (operand j) with
      | Some (v,N) =>
          match split_exit (signal j v) s with
          | Some (out,keep,t) => More (State N log (Drain (pending out keep) keep t))
          | None => Wrong
          end
      | None => Wrong
      end
  end.
Definition advance g fails c :=
  let M := cells c in let log := events c in
  match point c with
  | At p s =>
      match code g p with
      | None => Wrong
      | Some op => dispatch fails op M log s
      end
  | Drain [] keep t => deliver g M log keep t
  | Drain (op::rest) keep t => resume_job fails op M log (Drain rest keep t)
  end.

(* Pin aborts to the current instruction, even for untyped states.
   In particular, an invalid access cannot be relabelled as a panic. *)
Definition current g c :=
  match point c with
  | At p s =>
      match code g p with
      | Some (Perform a _) => Some (instruction (live s) a)
      | _ => None
      end
  | Drain [] _ _ => None
  | Drain (op::_) _ _ => Some op
  end.
Definition cause (fails : nat -> bool) log op :=
  match op with
  | Some Panics.Raise => Some (Panics.Explicit,log)
  | Some (Panics.Assert false) => Some (Panics.Assertion,log)
  | Some (Panics.CheckIndex i n) =>
      if Nat.leb n i then Some (Panics.BadIndex (N.of_nat i) n,log) else None
  | Some (Panics.DropEvent (Destruction.User id)) =>
      if fails id then Some (Panics.HookPanic id,log ++ [Destruction.User id]) else None
  | _ => None
  end.
Definition aborted o :=
  match o with Abort r M log => Some (r,M,log) | _ => None end.
Definition report (M : store) (r : Panics.reason * trace) := (fst r,M,snd r).
Lemma job_abort : forall fails op M log k,
  aborted (resume_job fails op M log k) =
  option_map (report M) (cause fails log (Some op)).
Proof.
  intros fails [|b|i n|L a|e] M log k; unfold resume_job; cbn [Panics.one cause].
  - reflexivity.
  - destruct b; reflexivity.
  - destruct (Nat.ltb i n) eqn:E.
    + apply Nat.ltb_lt in E. apply Nat.leb_gt in E. now rewrite E.
    + apply Nat.ltb_ge in E. apply Nat.leb_le in E. now rewrite E.
  - destruct (Deferred.perform M (L,a)); reflexivity.
  - destruct e; try reflexivity. destruct (fails _); reflexivity.
Qed.
Theorem abort_exact : forall g fails c,
  aborted (advance g fails c) =
  option_map (report (cells c)) (cause fails (events c) (current g c)).
Proof.
  intros g fails [M log [p s|work keep t]]; cbn [advance current point events cells].
  - destruct (code g p) as [op|]; [destruct op|reflexivity];
      cbn [dispatch]; try apply job_abort; try reflexivity;
      repeat match goal with |- context [match ?x with _ => _ end] => destruct x end;
      reflexivity.
  - destruct work; [|apply job_abort]. unfold deliver.
    repeat match goal with |- context [match ?x with _ => _ end] => destruct x end;
      reflexivity.
Qed.

(* Independent static obligations. The invariant may distinguish stacks
   and facts at a join. Every successor must be covered. No premise
   inspects a runtime store, predicts the selected branch or assumes
   that a hook will panic. *)
Definition invariant := nat -> frames -> facts -> Prop.
Definition writes L F a t G :=
  exists p base old, resolve L Change a = Some (p,base) /\
    anchor_ready F base /\ get F p = Some old /\ shape old = t /\
    put F p (mark true t) = Some G.
Definition lands g (I : invariant) result (post : facts -> Prop) keep t F : Prop :=
  match t with
  | Go p => I p keep F
  | LeaveFn v => keep = [] /\ shape v = result /\ post F
  | LeaveLoop p v => exists a q G, receive g p = Some (a,q) /\
      writes (live keep) F a (shape v) G /\ I q keep G
  end.
Inductive checks (g : program) (I : invariant) (result : ty) (post : facts -> Prop)
    : frames -> facts -> node -> Prop :=
| DiscardOK : forall s F e t G q, expr_type (live s) F e t G ->
    I q s G -> checks g I result post s F (Discard e q)
| SetOK : forall s F e t G a H q, expr_type (live s) F e t G ->
    writes (live s) G a t H -> I q s H -> checks g I result post s F (StoreAt a e q)
| BranchOK : forall s F e G y n, expr_type (live s) F e int_ty G ->
    I y s G -> I n s G -> checks g I result post s F (Branch e y n)
| EnterOK : forall s F b q, I q (Region b [] []::s) F ->
    checks g I result post s F (Enter b q)
| LendOK : forall s F m p q, clear_of (borrow_intent m) p (live s) = true ->
    place_ready F p -> I q (Region Block [(m,p)] []::s) F ->
    checks g I result post s F (Lend m p q)
| DeferOK : forall r rs F body q, I q (push body r::rs) F ->
    checks g I result post (r::rs) F (Defer body q)
| PerformOK : forall s F a G q, Panics.typed F (instruction (live s) a) G ->
    I q s G -> checks g I result post s F (Perform a q)
| JumpOK : forall s F j t G, expr_type (live s) F (operand j) t G ->
    (forall v, shape v = t -> exists out keep dest H,
      exits (signal j v) s out keep dest /\
      Panics.path G (pending out keep) H /\ lands g I result post keep dest H) ->
    checks g I result post s F (Jump j)
| Weaken : forall s F G op, forgets F G -> checks g I result post s G op ->
    checks g I result post s F op.

Definition closed g (I : invariant) result post :=
  forall p s F, I p s F -> exists op,
    code g p = Some op /\ checks g I result post s F op.
Definition ready g (I : invariant) result post k F :=
  match k with
  | At p s => I p s F
  | Drain work keep t => exists G, Panics.path F work G /\ lands g I result post keep t G
  end.
Definition typed g I result post c :=
  exists F, matches F (cells c) /\ ready g I result post (point c) F.
Definition safe g I result post o :=
  match o with
  | More c => typed g I result post c
  | Done v M _ => shape v = result /\ exists F, matches F M /\ post F
  | Abort r _ _ => Panics.defined r
  | Wrong => False
  end.

Lemma writes_sound : forall L F a v G M, writes L F a (shape v) G ->
  matches F M -> exists N, write M L a v = Some N /\ matches G N.
Proof.
  intros * [p [base [old [R [A [B [C D]]]]]]] H.
  eapply write_sound; eassumption.
Qed.

Section Safety.
Variables (g : program) (I : invariant) (result : ty) (post : facts -> Prop).
Variable fails : nat -> bool.

Lemma job_sound : forall op F G M log k,
  Panics.typed F op G -> matches F M -> ready g I result post k G ->
  safe g I result post (resume_job fails op M log k).
Proof.
  intros * T H K. pose proof (Panics.one_safe fails _ _ _ M log T H) as S.
  unfold resume_job. destruct (Panics.one fails M log op); simpl in S |- *; auto.
  exists G. auto.
Qed.
Lemma deliver_sound : forall s t F M log,
  lands g I result post s t F -> matches F M ->
  safe g I result post (deliver g M log s t).
Proof.
  intros s [p|p v|v] F M log K H; cbn [deliver lands] in *.
  - exists F. auto.
  - destruct K as [a [q [G [R [W J]]]]].
    destruct (writes_sound _ _ _ _ _ _ W H) as [N [E B]].
    rewrite R,E. exists G. auto.
  - destruct K as [-> [S P]]. simpl. eauto.
Qed.
Lemma dispatch_sound : forall s F op,
  checks g I result post s F op -> forall M log, matches F M ->
  safe g I result post (dispatch fails op M log s).
Proof.
  intros s F op T. induction T as
    [s F e t G q E K|s F e t G a H q E W K|s F e G y n E Y N
    |s F b q K|s F m p q C A K|r rs F body q K|s F a G q T K
    |s F j t G E routes|s F G op W T IH]; intros M log init; cbn [dispatch].
  - destruct (eval_sound _ _ _ _ _ _ E init) as [v [P [R [_ B]]]].
    rewrite R. exists G. auto.
  - destruct (eval_sound _ _ _ _ _ _ E init) as [v [P [R [S B]]]].
    rewrite <- S in W. destruct (writes_sound _ _ _ _ _ _ W B) as [Q [D J]].
    rewrite R,D. exists H. auto.
  - destruct (guard_sound _ _ _ _ _ E init) as [z [P [R B]]].
    rewrite R. cbn [int_val]. destruct (Z.eqb z 0); exists G; auto.
  - exists F. auto.
  - destruct (ready_load _ _ _ init A) as [v R]. rewrite C,R. exists F. auto.
  - exists F. auto.
  - eapply job_sound; eassumption.
  - destruct (eval_sound _ _ _ _ _ _ E init) as [v [P [R [S B]]]].
    destruct (routes v S) as [out [keep [dest [H [X [D K]]]]]].
    apply split_exact in X. rewrite R,X. exists G. split; [exact B|].
    exists H. auto.
  - apply IH. eapply weakened_matches; eassumption.
Qed.

Theorem progress_preservation : closed g I result post ->
  forall c, typed g I result post c -> safe g I result post (advance g fails c).
Proof.
  intros graph [M log [p s|work keep t]] [F [init K]];
    cbn [cells point ready advance] in *.
  - destruct (graph p s F K) as [op [R T]]. rewrite R.
    eapply dispatch_sound; eassumption.
  - destruct K as [G [path land]]. destruct path.
    + now apply deliver_sound with F.
    + eapply job_sound; [eassumption|eassumption|]. exists H. auto.
Qed.

Inductive reaches : state -> state -> Prop :=
| Here : forall c, reaches c c
| Step : forall c d r, advance g fails c = More d -> reaches d r -> reaches c r.

Theorem composed_safety : closed g I result post ->
  forall entry F M, I entry [] F -> matches F M ->
  forall c, reaches (State M [] (At entry [])) c ->
    typed g I result post c /\ safe g I result post (advance g fails c).
Proof.
  intros graph entry F M start init c path.
  assert (T : typed g I result post (State M [] (At entry []))) by (exists F; auto).
  clear start init. induction path.
  - auto using progress_preservation.
  - apply IHpath. pose proof (progress_preservation graph c T) as P.
    now rewrite H in P.
Qed.
End Safety.


(* Fuel is only for observing examples. Exhaustion returns None, never
   a panic or evidence of termination. *)
Fixpoint observe fuel g fails c :=
  match fuel with
  | 0 => None
  | S n => match advance g fails c with
           | More d => observe n g fails d
           | terminal => Some terminal
           end
  end.
Lemma observed_safe : forall g I result post, closed g I result post ->
  forall fails fuel c o, typed g I result post c -> observe fuel g fails c = Some o ->
  safe g I result post o.
Proof.
  intros g I result post graph fails fuel. induction fuel; intros c o T run;
    [discriminate|].
  pose proof (progress_preservation g I result post fails graph c T) as H.
  simpl in run. destruct (advance g fails c);
    [eapply IHfuel; eassumption| | |]; inversion run; subst; exact H.
Qed.
Lemma no_wrong : forall g I result post, closed g I result post ->
  forall fails fuel c, typed g I result post c -> observe fuel g fails c <> Some Wrong.
Proof.
  intros * graph fails fuel c T run.
  exact (observed_safe _ _ _ _ graph fails fuel c Wrong T run).
Qed.

Module Examples.
Definition p : place := (0,[]).
Definition owner := Owner p.
Definition view := CopyInt (Via 0 []).
Definition set_to z := OwnerOp (Deferred.SetInt p z).
Definition read := OwnerOp (Deferred.ReadAt p).
Definition loop := Iter 0 6.
Definition sample (inner : job) := Program
  (fun pc => match pc with
   | 0 => Some (Enter loop 1)
   | 1 => Some (Defer [set_to 2] 2)
   | 2 => Some (Lend Shared p 3)
   | 3 => Some (Defer [inner] 4)
   | 4 => Some (Branch view 6 5)
   | 5 => Some (Jump Again)
   | 6 => Some (Jump (StopLoop view))
   | 7 => Some (Enter Block 8)
   | 8 => Some (Defer [set_to 9] 9)
   | 9 => Some (Defer [Hook 3] 10)
   | 10 => Some (Jump (Give (Move p)))
   | _ => None
   end)
  (fun pc => match pc with 6 => Some (owner,7) | _ => None end).

Definition full : facts := [Int true].
Definition empty : facts := [Int false].
Definition iter : @region job := Region loop [] [].
Definition outer := push [set_to 2] iter.
Definition loan : @region job := Region Block [(Shared,p)] [].
Definition inner := push [read] loan.
Definition block : @region job := Region Block [] [].
Definition restore := push [set_to 9] block.
Definition final := push [Hook 3] restore.

Inductive inv : invariant :=
| P0 : inv 0 [] full
| P1 : inv 1 [iter] full
| P2 : inv 2 [outer] full
| P3 : inv 3 [loan;outer] full
| P4 : inv 4 [inner;outer] full
| P5 : inv 5 [inner;outer] full
| P6 : inv 6 [inner;outer] full
| P7 : inv 7 [] full
| P8 : inv 8 [block] full
| P9 : inv 9 [restore] full
| P10 : inv 10 [final] full.
Definition restored (F : facts) := F = full.
Lemma view_ok : expr_type (live [inner;outer]) full view int_ty full.
Proof.
  apply TyCopyInt with (p:=p) (base:=Some p); try reflexivity.
  exists (Int true). split; reflexivity.
Qed.
Lemma loop_cleanup :
  Panics.path full (pending [inner;outer] []) full.
Proof.
  eapply Panics.Next with (G:=full).
  - apply Panics.TCleanup, Deferred.ReadOK.
    apply TyCopyInt with (p:=p) (base:=None); auto; reflexivity.
  - eapply Panics.Next with (G:=full).
    + apply Panics.TCleanup. apply Deferred.SetOK with (old:=Int true); reflexivity.
    + constructor.
Qed.
Lemma final_cleanup : Panics.path empty (pending [final] []) full.
Proof.
  eapply Panics.Next with (G:=empty); [apply Panics.TDrop|].
  eapply Panics.Next with (G:=full).
  - apply Panics.TCleanup. apply Deferred.SetOK with (old:=Int false); reflexivity.
  - constructor.
Qed.

(* Both arms are checked. Continue must restore P0. Break must first
   release the loan and run the outer write, then install its value.
   Return moves the slot before the hook. Normal completion restores
   the slot. Aborting the hook owes no normal postcondition. *)
Example graph_checks : closed (sample read) inv int_ty restored.
Proof.
  intros pc s F H. destruct H; eexists; (split; [reflexivity|]).
  - apply EnterOK. exact P1.
  - apply DeferOK. exact P2.
  - apply LendOK; [reflexivity| |exact P3]. exists (Int true). split; reflexivity.
  - apply DeferOK. exact P4.
  - eapply BranchOK; [exact view_ok|exact P6|exact P5].
  - eapply JumpOK; [apply TyLiteral|]. intros v _.
    exists [inner;outer],[],(Go 0),full.
    split; [apply split_exact; reflexivity|]. exact (conj loop_cleanup P0).
  - eapply JumpOK; [exact view_ok|]. intros v S.
    exists [inner;outer],[],(LeaveLoop 6 v),full.
    split; [apply split_exact; reflexivity|]. split; [exact loop_cleanup|].
    exists owner,7,full. split; [reflexivity|]. split; [|exact P7].
    rewrite S. exists p,None,(Int true). repeat split.
  - apply EnterOK. exact P8.
  - apply DeferOK. exact P9.
  - apply DeferOK. exact P10.
  - eapply JumpOK with (t:=int_ty) (G:=empty).
    + apply TyMove with (t:=Int true); reflexivity.
    + intros v S. exists [final],[],(LeaveFn v),full.
      split; [apply split_exact; reflexivity|]. split; [exact final_cleanup|].
      exact (conj eq_refl (conj S eq_refl)).
Qed.

Definition cell (z : Z) : store := [Int (Some z)].
Definition start z := State (cell z) [] (At 0 []).
Lemma initial : forall z, matches full (cell z).
Proof. intro. constructor; [constructor; intros _; eauto|constructor]. Qed.
Example every_input : forall z fails c,
  reaches (sample read) fails (start z) c ->
  typed (sample read) inv int_ty restored c /\
  safe (sample read) inv int_ty restored (advance (sample read) fails c).
Proof.
  intros z fails. exact (composed_safety _ _ _ _ fails graph_checks 0 full _ P0 (initial z)).
Qed.
Example goes_around_once :
  observe 40 (sample read) (fun _ => false) (start 0) =
  Some (Done (int_val 2) (cell 9) [Destruction.User 3]).
Proof. reflexivity. Qed.
Example saved_before_cleanup :
  observe 40 (sample read) (fun _ => false) (start 4) =
  Some (Done (int_val 4) (cell 9) [Destruction.User 3]).
Proof. reflexivity. Qed.
Example abort_skips_restore :
  observe 40 (sample read) (fun _ => true) (start 4) =
  Some (Abort (Panics.HookPanic 3) [Int None] [Destruction.User 3]).
Proof. reflexivity. Qed.

(* Change the inner read to a write under its own shared loan. No
   invariant, result type or exit predicate can certify this entry. *)
Example bad_cleanup :
  observe 40 (sample (set_to 8)) (fun _ => false) (start 4) = Some Wrong.
Proof. reflexivity. Qed.
Example cannot_certify : forall I result post F,
  closed (sample (set_to 8)) I result post ->
  I 0 [] F -> matches F (cell 4) -> False.
Proof.
  intros I result post F graph entry init.
  apply (no_wrong _ _ _ _ graph (fun _ => false) 40 (start 4)); [|exact bad_cleanup].
  exists F. auto.
Qed.

(* A contradictory normal postcondition cannot certify a returning
   execution, even if another hook environment would abort instead. *)
Example cannot_hide_return : forall I result F,
  closed (sample read) I result (fun _ => False) ->
  I 0 [] F -> matches F (cell 4) -> False.
Proof.
  intros I result F graph entry init.
  assert (T : typed (sample read) I result (fun _ => False) (start 4))
    by (exists F; auto).
  destruct (observed_safe _ _ _ _ graph (fun _ => false) 40 _ _ T saved_before_cleanup)
    as [_ [? [_ impossible]]]. exact impossible.
Qed.

(* A reached registration is different from a syntactically present
   one. Fall drains just the selected block, then resumes at node 4. *)
Definition conditional := Program
  (fun pc => match pc with
   | 0 => Some (Enter Block 1)
   | 1 => Some (Branch (CopyInt owner) 2 3)
   | 2 => Some (Defer [set_to 8] 3)
   | 3 => Some (Jump (FallTo 4))
   | 4 => Some (Jump (Give (CopyInt owner)))
   | _ => None end)
  (fun _ => None).
Example skipped : observe 12 conditional (fun _ => false) (start 0) =
    Some (Done (int_val 0) (cell 0) []).
Proof. reflexivity. Qed.
Example reached : observe 12 conditional (fun _ => false) (start 1) =
    Some (Done (int_val 8) (cell 8) []).
Proof. reflexivity. Qed.

(* Cleanup sees the post-operand store. Reading the moved return slot
   must fail, even though the read would have worked at registration. *)
Definition stale := Program
  (fun pc => match pc with
   | 0 => Some (Enter Block 1)
   | 1 => Some (Defer [read] 2)
   | 2 => Some (Jump (Give (Move p)))
   | _ => None end)
  (fun _ => None).
Example stale_is_wrong : observe 8 stale (fun _ => true) (start 4) = Some Wrong.
Proof. reflexivity. Qed.
Example stale_has_no_typing : forall I result post F,
  closed stale I result post -> I 0 [] F -> matches F (cell 4) -> False.
Proof.
  intros I result post F graph entry init.
  apply (no_wrong _ _ _ _ graph (fun _ => true) 8 (start 4)); [|exact stale_is_wrong].
  exists F. auto.
Qed.
Definition none : nat -> bool := fun _ => false.
Definition prog (c : nat -> option node) := Program c (fun _ => None).
Example falling_to_a_node_with_no_code :
  observe 6 (prog (fun pc => match pc with
     | 0 => Some (Enter (Iter 0 9) 1) | 1 => Some (Jump (FallTo 2))
     | _ => None end)) none (start 4) = Some Wrong.
Proof. reflexivity. Qed.
Example defer_outside_any_frame :
  observe 4 (prog (fun pc => match pc with
     | 0 => Some (Defer [set_to 7] 1) | 1 => Some (Jump (Give (CopyInt owner)))
     | _ => None end)) none (start 4) = Some Wrong.
Proof. reflexivity. Qed.
Example break_outside_any_loop :
  observe 4 (prog (fun pc => match pc with 0 => Some (Jump (StopLoop (CopyInt owner))) | _ => None end))
    none (start 4) = Some Wrong.
Proof. reflexivity. Qed.
End Examples.

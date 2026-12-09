From Stdlib Require Import List Bool Arith ZArith.
From Core0 Require Import Syntax Typing Exit.
From Core0 Require Index IndexSoundness Deferred Destruction.
Import ListNotations.

(* D010. A panic is terminal even inside cleanup. Stuck is distinct
   and cannot discharge a safety goal. No exceptional cleanup edge. *)
Inductive reason :=
| Explicit
| Assertion
| BadIndex (at_index size : nat)
| HookPanic (id : nat).
Inductive instruction :=
| Raise
| Assert (condition : bool)
| CheckIndex (offset size : nat)
| Cleanup (L : loans) (a : Deferred.action)
| DropEvent (e : Destruction.event).
Inductive result :=
| Resume (M : store) (trace : list Destruction.event)
| Aborted (why : reason) (trace : list Destruction.event)
| Stuck.

(* The hook outcome is supplied by the environment. A recorded User
   event means entry, even if the hook aborts immediately. *)
Definition one (fails : nat -> bool) M log op :=
  match op with
  | Raise => Aborted Explicit log
  | Assert true => Resume M log
  | Assert false => Aborted Assertion log
  | CheckIndex i n =>
      if Nat.ltb i n then Resume M log else Aborted (BadIndex i n) log
  | Cleanup L a =>
      match Deferred.perform M (L,a) with
      | None => Stuck
      | Some N => Resume N log
      end
  | DropEvent e =>
      let next := log ++ [e] in
      match e with
      | Destruction.User id =>
          if fails id then Aborted (HookPanic id) next else Resume M next
      | _ => Resume M next
      end
  end.

Fixpoint execute fails ops state :=
  match ops, state with
  | op::rest, Resume M log => execute fails rest (one fails M log op)
  | _,_ => state
  end.

(* Classify every instruction explicitly. In particular cleanup must
   have a derivation, even if some other instruction can panic. *)
Inductive typed : facts -> instruction -> facts -> Prop :=
| TRaise : forall F, typed F Raise F
| TAssert : forall F b, typed F (Assert b) F
| TIndex : forall F i n, typed F (CheckIndex i n) F
| TDrop : forall F e, typed F (DropEvent e) F
| TCleanup : forall F L a G, Deferred.enabled L F a G -> typed F (Cleanup L a) G.
Inductive path : facts -> list instruction -> facts -> Prop :=
| Stop : forall F, path F [] F
| Next : forall F op G rest H, typed F op G -> path G rest H -> path F (op::rest) H.

Definition defined r :=
  match r with BadIndex i n => n <= i | _ => True end.
Definition safe G out :=
  match out with
  | Resume M _ => matches G M
  | Aborted r _ => defined r
  | Stuck => False
  end.

Lemma one_safe : forall fails F op G M log,
    typed F op G -> matches F M -> safe G (one fails M log op).
Proof.
  intros * T init. destruct T; cbn [one safe defined].
  - exact I.
  - destruct b; simpl; auto.
  - destruct (Nat.ltb i n) eqn:E; simpl; [assumption|now apply Nat.ltb_ge].
  - destruct e; simpl; try assumption.
    destruct (fails _); simpl; auto.
  - destruct (Deferred.action_sound _ _ _ _ _ H init) as [N [E V]].
    now rewrite E.
Qed.

Lemma path_safe : forall fails F ops G, path F ops G ->
    forall M log, matches F M -> safe G (execute fails ops (Resume M log)).
Proof.
  intros fails F ops G T. induction T as [F|F op G rest H ok tail IH]; intros M log init.
  - exact init.
  - pose proof (one_safe fails _ _ _ M log ok init) as V.
    cbn [execute]. destruct (one fails M log op); [now apply IH|destruct rest; exact V|contradiction].
Qed.

Lemma append_run : forall fails prefix suffix state,
    execute fails (prefix ++ suffix) state =
    execute fails suffix (execute fails prefix state).
Proof.
  intros fails prefix. induction prefix; intros suffix state; [reflexivity|].
  destruct state; [simpl; apply IHprefix|destruct suffix; reflexivity|destruct suffix; reflexivity].
Qed.
Lemma abort_stops : forall fails prefix suffix state why log,
    execute fails prefix state = Aborted why log ->
    execute fails (prefix ++ suffix) state = Aborted why log.
Proof. intros * E. rewrite append_run, E. destruct suffix; reflexivity. Qed.

(* Connect the actual index machine. A leftover step or Wrong is never
   reported as a panic. Successful completion resumes the outer store.
   The index heap is separate. This projection checks control only. *)
Definition index_exit M log r :=
  match r with
  | Index.Done _ _ => Resume M log
  | Index.Bounds _ i n _ => Aborted (BadIndex i n) log
  | _ => Stuck
  end.
Lemma index_defined : forall D args heap ops F M log,
    Index.check D [] ops = true -> matches F M ->
    safe F (index_exit M log
      (Index.run (S (length ops)) args (Index.Run heap [] ops []))).
Proof.
  intros * ok init. pose proof (IndexSoundness.checked_run D args heap ops ok) as H.
  destruct (Index.run _ _ _); simpl in *; auto.
Qed.

Theorem abort_safety :
  (forall fails F ops G, path F ops G ->
     forall M log, matches F M -> safe G (execute fails ops (Resume M log))) /\
  (forall fails prefix suffix state why log,
     execute fails prefix state = Aborted why log ->
     execute fails (prefix ++ suffix) state = Aborted why log) /\
  (forall D args heap ops F M log,
     Index.check D [] ops = true -> matches F M ->
     safe F (index_exit M log
       (Index.run (S (length ops)) args (Index.Run heap [] ops [])))).
Proof. exact (conj path_safe (conj abort_stops index_defined)). Qed.

Module Examples.
Definition start := Resume [] [].
Definition pending := Cleanup [] (Deferred.TakeAt (0,[])).
Example bad_cleanup_is_stuck : execute (fun _ => false) [pending] start = Stuck.
Proof. reflexivity. Qed.
Example no_unwind :
  execute (fun _ => false) [Assert false;pending] start = Aborted Assertion [].
Proof. reflexivity. Qed.
Example exact_boundary :
  execute (fun _ => false) [CheckIndex 2 2;Raise] start = Aborted (BadIndex 2 2) [].
Proof. reflexivity. Qed.
Definition slots := [(0,Destruction.Leaf 1);
                     (1,Destruction.Pair (Some 2) (Destruction.Leaf 3) (Destruction.Leaf 4))].
Definition clean := map DropEvent (Destruction.expected slots).
Example abort_in_drop :
  execute (fun _ => true) clean start = Aborted (HookPanic 2) [Destruction.User 2].
Proof. reflexivity. Qed.
Example normal_cleanup :
  execute (fun _ => false) clean start = Resume [] (Destruction.expected slots).
Proof. reflexivity. Qed.
End Examples.

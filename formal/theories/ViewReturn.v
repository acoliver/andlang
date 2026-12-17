From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph.
From Core0 Require Core1 Core2 Core2Typing Core2Soundness Exit Live Panics.
Import ListNotations Core1 Core2 Effects CallGraph.

(* Stop at the caller entry, before executing its first instruction.
   A terminal failure absorbs the unused part of the budget. *)
Fixpoint drive (g : program) (fuel : nat) (r : outcome control) :=
  match fuel, r with
  | S n, More M log k =>
      drive g n (execute (fun _ => false) (decode g k) M log)
  | _, _ => r
  end.
Lemma failed : forall g n, drive g n Wrong = Wrong.
Proof. intros g []; reflexivity. Qed.

Section Return.
Variable g : program.
Variable T : table.
Variables I J : layout.
Variables C D : scope.
Variable M : store.
Variable s : statement.
Variable k : kont.
Variable q : nat.
Variable src : list Core2.frame.
Variable dst : list saved.
Variable d : definition.
Variable gs : list (option grant).
Variable outer : list region.
Variable n : nat.
Variable fs : path.

Definition parent := Frame J D outer Live.empty.
Definition stack := Saved parent d gs (BindView q) :: dst.
Definition original :=
  Running T M I C (Core2.Finish (Core2.ReturnView (Via n fs)))
    (Core2.Frame J D (ViewDest d gs s k)::src).
Definition at_return rs pc :=
  State (Frame I C rs Live.empty) stack (At pc).
Definition prefix := firstn (bottom I) M.

(* Both reject, or both resume with exactly the same surviving cells,
   grants and pending restrictions. Each saves D for lexical scope exit. *)
Inductive paired : Core2.outcome -> outcome control -> Prop :=
| Rejected : paired Core2.Wrong Wrong
| Resumed : forall E, paired
    (Core2.More (Running T prefix J E (Run s (EndScope D k)) src))
    (More prefix [] (State (open_region parent Exit.Block E) dst (At q))).

Lemma unwind_empty : forall rs B locks,
  Forall (fun r => jobs r = []) rs ->
  drive g (S (length rs))
    (More M [] (State (Frame I B rs Live.empty) stack (Unwind (ViewResult n fs) locks))) =
  execute (fun _ => false)
    (return_step (Frame I C [] Live.empty) stack (ViewResult n fs)) M [].
Proof.
  intros rs B locks H. revert B. induction H as [|[b E work] rs A _ IH]; intro B.
  - reflexivity.
  - simpl in A. subst work. exact (IH E).
Qed.

Lemma project_pair :
  paired (advance original)
    (execute (fun _ => false)
      (return_step (Frame I C [] Live.empty) stack (ViewResult n fs)) M []).
Proof.
  unfold original, stack, return_step. simpl.
  destruct (returns d) eqn:R; simpl; [constructor| |constructor]. rewrite R. cbn [handed].
  destruct (return_live _ _ _ _ _); [|constructor].
  destruct (return_scope _ _ _ _ _ _ _); constructor.
Qed.

(* The graph checks all advertised origins before unwinding. Core2
   repeats that requirement inside return_scope, even for origins
   other than the selected one. No typing premise is necessary. *)
Theorem view_agreement : forall pc rs,
  code g pc = Some (CallGraph.ReturnView n fs) ->
  Forall (fun r => jobs r = []) rs ->
  paired (advance original)
    (drive g (S (S (length rs))) (More M [] (at_return rs pc))).
Proof.
  intros pc rs Code Empty.
  unfold at_return. cbn [drive decode here callers doing]. rewrite Code.
  change (paired (advance original)
    (drive g (S (length rs)) (execute (fun _ => false)
      (node_step (Frame I C rs Live.empty) stack (CallGraph.ReturnView n fs)) M []))).
  unfold node_step, stack. cbn [signature grants].
  destruct (returns d) as [t|m t o|t o] eqn:R.
  1,3: change (paired (advance original) (drive g (S (length rs)) Wrong));
    rewrite failed; unfold original; simpl; rewrite R; constructor.
  - destruct (origin_locks gs m (origin_indices (parameters d) o)) as [locks|] eqn:L.
    + change (paired (advance original) (drive g (S (length rs))
        (More M [] (State (Frame I C rs Live.empty) stack (Unwind (ViewResult n fs) locks))))).
      rewrite (unwind_empty rs C locks Empty). apply project_pair.
    + change (paired (advance original) (drive g (S (length rs)) Wrong)).
      rewrite failed. unfold original. simpl. rewrite R.
      destruct (return_live _ _ _ _ _); [|constructor].
      unfold Core2.return_scope, Core1.return_scope. rewrite L.
      destruct (nth_error gs n) as [[a|]|]; constructor.
Qed.

Corollary typed_resume : forall pc rs,
  code g pc = Some (CallGraph.ReturnView n fs) ->
  Forall (fun r => jobs r = []) rs ->
  Core2Typing.well_typed original ->
  exists E,
    Core2Typing.well_typed (Running T prefix J E (Run s (EndScope D k)) src) /\
    advance original =
      Core2.More (Running T prefix J E (Run s (EndScope D k)) src) /\
    drive g (S (S (length rs))) (More M [] (at_return rs pc)) =
      More prefix [] (State (open_region parent Exit.Block E) dst (At q)).
Proof.
  intros pc rs Code Empty Typed.
  pose proof (Core2Soundness.advance_sound _ Typed) as Safe.
  destruct (view_agreement pc rs Code Empty); simpl in Safe.
  - contradiction.
  - eexists. split; [exact Safe|]. split; reflexivity.
Qed.
End Return.

(* Boundary fixtures. Slot zero is occupied in every case. Vary whether
   it survives the pop, whether all advertised grants exist, and whether
   the graph has extra work that can abort. *)
Module Cases.
Definition cells := [occupied (int_val 4)].
Definition grants0 := [Some (lend_grant Exclusive (0,[]) [])].
Definition sig0 names := Def (map (fun _ => (ByMut,int_ty)) names)
  (View Shared int_ty (Named names)) [] Skip1 (Core2.ReturnView (Via 0 [])).
Definition graph := Program [] (fun _ => Some (CallGraph.ReturnView 0 [])) (fun _ => None).
Definition before b names :=
  Running [] cells (Layout b []) empty_scope (Core2.Finish (Core2.ReturnView (Via 0 [])))
    [Core2.Frame main_layout empty_scope (ViewDest (sig0 names) grants0 Skip1 Stop)].
Definition caller := Frame main_layout empty_scope [] Live.empty.
Definition run b names work :=
  drive graph 4 (More cells []
    (State (Frame (Layout b []) empty_scope
       [Region Exit.Block empty_scope work; Region (Exit.Iter 2 3) empty_scope []] Live.empty)
       [Saved caller (sig0 names) grants0 (BindView 1)] (At 0))).
Example survives : exists E,
  advance (before 1 [0]) = Core2.More (Running [] cells main_layout E
    (Run Skip1 (EndScope empty_scope Stop)) []) /\
  run 1 [0] [] = More cells [] (State (open_region caller Exit.Block E) [] (At 1)).
Proof. eexists. split; reflexivity. Qed.
Example callee_only :
  advance (before 0 [0]) = Core2.Wrong /\ run 0 [0] [] = Wrong.
Proof. split; reflexivity. Qed.
Example missing_other_origin :
  advance (before 1 [0;1]) = Core2.Wrong /\ run 1 [0;1] [] = Wrong.
Proof. split; reflexivity. Qed.
Example extra_cleanup :
  (exists c, advance (before 1 [0]) = Core2.More c) /\
  run 1 [0] [Raise] = Aborted Panics.Explicit cells [].
Proof. split; [eexists|]; reflexivity. Qed.
End Cases.

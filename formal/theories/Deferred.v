From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Semantics Typing Soundness Exit.
Import ListNotations.

(* One reached registration puts its body ahead of the previous ones.
   Only executed registrations enter this list. A body here is a list
   of atomic owner operations. No jump can replace the saved destination. *)
Inductive action := ReadAt (p : place) | TakeAt (p : place) | SetInt (p : place) (z : Z).
Definition register (body : list action) (r : @region action) :=
  Region (kind r) (held r) (body ++ actions r).
Definition build (r : @region action) (reached : list (list action)) :=
  fold_left (fun acc body => register body acc) reached r.

Lemma lifo : forall reached r,
  actions (build r reached) = concat (rev reached) ++ actions r.
Proof.
  unfold build. induction reached as [|b bs IH]; intros r; simpl; auto.
  rewrite IH, concat_app. simpl. now rewrite app_nil_r, app_assoc.
Qed.

Definition perform (M : store) (job : loans * action) : option store :=
  let '(L,a) := job in
  match a with
  | ReadAt p => option_map snd (eval M L (CopyInt (Owner p)))
  | TakeAt p => option_map snd (eval M L (Move p))
  | SetInt p z => write M L (Owner p) (int_val z)
  end.
Inductive enabled (L : loans) : facts -> action -> facts -> Prop :=
| ReadOK : forall F p G, expr_type L F (CopyInt (Owner p)) int_ty G ->
    enabled L F (ReadAt p) G
| TakeOK : forall F p G t, expr_type L F (Move p) t G ->
    enabled L F (TakeAt p) G
| SetOK : forall F p z G old,
    resolve L Change (Owner p) = Some (p,None) ->
    get F p = Some old -> shape old = int_ty ->
    put F p (mark true int_ty) = Some G ->
    enabled L F (SetInt p z) G.

Inductive checked : facts -> list (loans * action) -> facts -> Prop :=
| Empty : forall F, checked F [] F
| Cons : forall F L a G rest H, enabled L F a G -> checked G rest H ->
    checked F ((L,a)::rest) H.

Fixpoint execute M (work : list (loans * action)) :=
  match work with
  | [] => Some M
  | job::rest =>
      match perform M job with Some N => execute N rest | None => None end
  end.

Lemma action_sound : forall L F a G M,
    enabled L F a G -> matches F M ->
    exists N, perform M (L,a) = Some N /\ matches G N.
Proof.
  intros L F a G M ok init. destruct ok as [F p G E|F p G t E|F p z G old R Get Ty Put].
  - destruct (eval_sound _ _ _ _ _ _ E init) as [v [N [A [_ B]]]].
    exists N. unfold perform. rewrite A. auto.
  - destruct (eval_sound _ _ _ _ _ _ E init) as [v [N [A [_ B]]]].
    exists N. unfold perform. rewrite A. auto.
  - unfold perform. eapply write_sound; eauto. exact I.
Qed.

Lemma execute_sound : forall F work G,
    checked F work G -> forall M, matches F M ->
    exists N, execute M work = Some N /\ matches G N.
Proof.
  intros F work G valid. induction valid as [F|F L a G rest H ok tail IH]; intros M init.
  - exists M. auto.
  - destruct (action_sound _ _ _ _ _ ok init) as [N [E V]].
    cbn [execute]. rewrite E. now apply IH.
Qed.

(* A single edge implementation serves every jump. Resume is exposed
   only after all reachable actions have finished in the current store. *)
Definition leave j s saved M :=
  match route j s saved with
  | Some (work,L,t) => option_map (fun N => (N,L,t)) (execute M work)
  | None => None
  end.

Theorem defer_safety :
  (forall reached r, actions (build r reached) = concat (rev reached) ++ actions r) /\
  (forall j s saved work L t F G M,
     route j s saved = Some (work,L,t) -> checked F work G -> matches F M ->
     exists N, leave j s saved M = Some (N,L,t) /\ matches G N).
Proof.
  split; [exact lifo|]. intros * E ok init.
  destruct (execute_sound _ _ _ ok _ init) as [N [run H]].
  exists N. unfold leave. rewrite E, run. auto.
Qed.

Module Examples.
Definition p : place := (0,[]).
Definition M : store := [Int (Some 0%Z)].
Definition r := build (Region (Iter 1 2) [] []) [[SetInt p 1]; [SetInt p 2]].
Example reverse_on_break :
  leave (Break (int_val 7)) [r] [] M =
    Some ([Int (Some 1%Z)],[],LeaveLoop 2 (int_val 7)).
Proof. reflexivity. Qed.
Example current_store :
  leave Continue [register [ReadAt p] (Region (Iter 1 2) [] [])]
        [] [Int None] = None.
Proof. reflexivity. Qed.
Example protects_return :
  leave (Return unit_val) [r] [(Shared,p)] M = None.
Proof. reflexivity. Qed.
Example no_derivation : forall F G, ~ enabled [(Shared,p)] F (SetInt p 1) G.
Proof. intros F G H. inversion H; subst. discriminate. Qed.
Example checked_write :
  enabled [] [Int true] (SetInt p 1) [Int true].
Proof. eapply SetOK with (old:=Int true); reflexivity. Qed.
Example read_before_move :
  execute M [([],ReadAt p); ([],TakeAt p)] = Some [Int None].
Proof. reflexivity. Qed.
Example move_before_read :
  execute M [([],TakeAt p); ([],ReadAt p)] = None.
Proof. reflexivity. Qed.
Definition writes L := register [SetInt p 7] (Region Block L []).
Example own_loan : leave (Fall 0) [writes [(Shared,p)]] [] M = None.
Proof. reflexivity. Qed.
Example outer_loan :
  leave (Fall 0) [writes [];Region Block [(Shared,p)] []] [] M = None.
Proof. reflexivity. Qed.
Example no_loan :
  leave (Fall 0) [writes []] [] M = Some ([Int (Some 7%Z)],[],Go 0).
Proof. reflexivity. Qed.
End Examples.

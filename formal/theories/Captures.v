From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Semantics Typing Soundness.
Import ListNotations.

(* A non-escaping local closure has a fixed capture vector. The caller
   cannot use the closure's private access names. The body can only use
   captures, so an omitted capture cannot become an unprotected read. *)
Inductive body :=
| Inspect (name : nat) (fs : path)
| ChangeTo (name : nat) (fs : path) (z : Z)
| Both (a b : body).
Fixpoint invoke b :=
  match b with
  | Inspect n fs => Eval (CopyInt (Via n fs))
  | ChangeTo n fs z => Assign (Via n fs) (Lit (int_val z))
  | Both x y => Seq (invoke x) (invoke y)
  end.
Inductive use :=
| Call
| ReadOwner (p : place)
| WriteOwner (p : place) (z : Z)
| SaveClosure.
Definition lower_use b u :=
  match u with
  | Call => Some (invoke b)
  | ReadOwner p => Some (Eval (CopyInt (Owner p)))
  | WriteOwner p z => Some (Assign (Owner p) (Lit (int_val z)))
  | SaveClosure => None
  end.

(* Captures are numbered in the final loan stack, innermost first.
   Install the tail first, retaining ambient names behind the captures. *)
Fixpoint wrap (caps : loans) (s : stmt) :=
  match caps with [] => s | (m,p)::rest => wrap rest (Borrow m p s) end.
Inductive installs (outer : loans) (F : facts) : loans -> Prop :=
| NoCaptures : installs outer F []
| Capture : forall rest m p,
    installs outer F rest -> place_ready F p ->
    clear_of (borrow_intent m) p (rest ++ outer) = true ->
    installs outer F ((m,p)::rest).

(* Body lookup must never fall through into the enclosing loan stack. *)
Fixpoint bound (count : nat) b :=
  match b with
  | Inspect n _ | ChangeTo n _ _ => n < count
  | Both x y => bound count x /\ bound count y
  end.
Fixpoint lower b (uses : list use) :=
  match uses with
  | [] => Some Skip
  | u::us =>
      match lower_use b u, lower b us with
      | Some s, Some k => Some (Seq s k)
      | _,_ => None
      end
  end.
Inductive uses_type (L : loans) (b : body) : facts -> list use -> facts -> Prop :=
| Stop : forall F, uses_type L b F [] F
| NextUse : forall F u s G us H,
    lower_use b u = Some s -> stmt_type L F s G ->
    uses_type L b G us H -> uses_type L b F (u::us) H.

(* Check the body at creation even for an unused closure. Recheck at
   each call against the facts there. No environment slot can escape. *)
Definition closure_type outer F caps b uses H :=
  installs outer F caps /\ bound (length caps) b /\
  (exists G, stmt_type (caps ++ outer) F (invoke b) G) /\
  uses_type (caps ++ outer) b F uses H.

Lemma wrap_typed : forall outer F caps, installs outer F caps ->
    forall s G, stmt_type (caps ++ outer) F s G ->
    stmt_type outer F (wrap caps s) G.
Proof.
  intros outer F caps T. induction T as [|rest m p ok IH ready clear].
  - auto.
  - intros s G typed. simpl. apply IH. now apply TyBorrow.
Qed.

Lemma lower_typed : forall L b F uses G, uses_type L b F uses G ->
    exists s, lower b uses = Some s /\ stmt_type L F s G.
Proof.
  intros * T. induction T as [F|F u s G us H E T K IH].
  - exists Skip. split; [reflexivity|constructor].
  - destruct IH as [k [A B]]. exists (Seq s k). split.
    + simpl. now rewrite E,A.
    + eapply TySeq; eassumption.
Qed.

Lemma no_escape : forall L b F uses G,
    uses_type L b F uses G -> ~ In SaveClosure uses.
Proof.
  intros * T. induction T; simpl; [tauto|].
  intros [E|E]; [subst; discriminate|contradiction].
Qed.

(* The elaborated closure composes with arbitrary typed Core0
   continuations. Borrow frames pop before that continuation runs. *)
Theorem capture_safety : forall outer F caps b uses H,
    closure_type outer F caps b uses H ->
    ~ In SaveClosure uses /\
    exists s, lower b uses = Some s /\ stmt_type outer F (wrap caps s) H /\
      forall M k c, matches F M -> cont_type outer H k ->
        reaches (Run M outer (wrap caps s) k) c ->
        well_typed c /\ ((exists N, advance c = Done N) \/ (exists d, step c d)).
Proof.
  intros * [env [_ [_ typed]]]. split; [eapply no_escape; eassumption|].
  destruct (lower_typed _ _ _ _ _ typed) as [s [E T]].
  pose proof (wrap_typed _ _ _ env _ _ T) as W.
  exists s. split; [exact E|]. split; [exact W|].
  intros M k c init K path. eapply core0_safety; [|exact path].
  exists F,H. auto.
Qed.

Module Examples.
Definition p : place := (0,[]).
Definition F : facts := [Int true].
Definition cap := [(Exclusive,p)].
Definition set := ChangeTo 0 [] 7.
Lemma writer : stmt_type cap F (invoke set) F.
Proof.
  eapply TyAssign with (t:=int_ty) (G:=F) (p:=p) (base:=Some p) (old:=Int true).
  - constructor.
  - reflexivity.
  - exists (Int true). split; reflexivity.
  - reflexivity.
  - reflexivity.
  - reflexivity.
Qed.
Example repeated_call : closure_type [] F cap set [Call;Call] F.
Proof.
  split.
  - apply Capture; [constructor|exists (Int true); split; reflexivity|reflexivity].
  - split; [apply Nat.lt_0_succ|]. split; [exists F; exact writer|].
    change (uses_type cap set F [Call;Call] F).
    eapply NextUse; [reflexivity|exact writer|].
    eapply NextUse; [reflexivity|exact writer|constructor].
Qed.
Example shared_cannot_write : forall G, ~ stmt_type [(Shared,p)] F (invoke set) G.
Proof. intros G T. inversion T; subst. discriminate. Qed.
Example caller_cannot_write : forall G,
    ~ stmt_type cap F (Assign (Owner p) (Lit (int_val 8))) G.
Proof. intros G T. inversion T; subst. discriminate. Qed.
Example cannot_capture_ambient_by_number : ~ bound 1 (Inspect 1 []).
Proof. simpl. apply Nat.lt_irrefl. Qed.
Example cannot_save : forall G, ~ closure_type [] F cap set [SaveClosure] G.
Proof. intros G [_ [_ [_ T]]]. inversion T; subst. discriminate. Qed.
Example released_after_last_call :
  advance (Run [Int (Some 7%Z)] cap Skip [EndLoan]) =
    More (Run [Int (Some 7%Z)] [] Skip []).
Proof. reflexivity. Qed.
(* An unused closure whose body does not type is rejected. *)
Example unused_ill_typed : forall G, ~ closure_type [] F [(Shared,p)] set [] G.
Proof. intros G [_ [_ [[H T] _]]]. inversion T; subst. discriminate. Qed.

(* A body that names the enclosing scope's loan, not a capture, is rejected,
   and only by `bound`: the same body types against that loan. *)
Example names_ambient : forall G, ~ closure_type [(Shared,p)] F [] (Inspect 0 []) [Call] G.
Proof. intros G [_ [B _]]. simpl in B. inversion B. Qed.
Example ambient_would_type : exists G, stmt_type [(Shared,p)] F (invoke (Inspect 0 [])) G.
Proof. eexists. repeat econstructor. Qed.
End Examples.


(* A closed grammar of the lowered body rules out unaccounted accesses.
   Each Via refers to a capture, even if ambient names follow it. *)
Inductive confined (caps : loans) : stmt -> Prop :=
| ReadsCapture : forall n fs c, nth_error caps n = Some c ->
    confined caps (Eval (CopyInt (Via n fs)))
| WritesCapture : forall n fs z c, nth_error caps n = Some c ->
    confined caps (Assign (Via n fs) (Lit (int_val z)))
| Sequence : forall a b, confined caps a -> confined caps b -> confined caps (Seq a b).

Theorem footprint : forall caps b, bound (length caps) b -> confined caps (invoke b).
Proof.
  intros caps b. induction b; simpl; intro H.
  - apply nth_error_Some in H. destruct (nth_error caps name) eqn:E;
      [econstructor; exact E|contradiction].
  - apply nth_error_Some in H. destruct (nth_error caps name) eqn:E;
      [econstructor; exact E|contradiction].
  - constructor; intuition auto.
Qed.

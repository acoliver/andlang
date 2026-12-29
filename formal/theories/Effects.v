From Stdlib Require Import List Bool Arith ZArith.
From Core0 Require Import Syntax Memory Typing.
From Core0 Require Core1 Core1Typing Core1Soundness Core2 Core2Typing Core2Soundness
  Semantics Soundness Panics Destruction.
Import ListNotations Core1 Core2.

(* The graph decoder, never the certificate, constructs these internal
   operations and continuations. Each operates on the same flat store.
   A prefix belongs to suspended callers. *)
Inductive effect (K : Type) :=
| Bad
| Next (k : K)
| ReadAtom (i : layout) (c : scope) (e : expr) (k : value -> K)
| Write (i : layout) (c : scope) (a : access) (v : value) (k : K)
| Retire (p : place) (k : K)
| ShapeOf (p : place) (k : ty -> K)
| Ready (p : place) (k : K)
| Reserve (c : scope) (d : definition) (gs : list (option grant)) (k : K)
| Push (c : scope) (d : definition) (gs : list (option grant))
       (slots : store) (k : nat -> K)
| Pop (base : nat) (k : K)
| Project (base : nat) (c : scope) (d : definition) (gs : list (option grant))
          (n : nat) (fs : path) (k : scope -> K)
| Emit (e : Destruction.event) (k : K)
| Panic (why : Panics.reason)
| Finish (v : value).
Arguments Bad {K}.
Arguments Next {K}.
Arguments ReadAtom {K}.
Arguments Write {K}.
Arguments Retire {K}.
Arguments ShapeOf {K}.
Arguments Ready {K}.
Arguments Reserve {K}.
Arguments Push {K}.
Arguments Pop {K}.
Arguments Project {K}.
Arguments Emit {K}.
Arguments Panic {K}.
Arguments Finish {K}.

Definition trace := list Destruction.event.
Inductive outcome (K : Type) :=
| Wrong
| More (M : store) (log : trace) (k : K)
| Aborted (r : Panics.reason) (M : store) (log : trace)
| Done (v : value) (M : store) (log : trace).
Arguments Wrong {K}.
Arguments More {K}.
Arguments Aborted {K}.
Arguments Done {K}.

Definition clear_slot (M : store) p :=
  match get M p with
  | Some x => put M p (empty_cells (shape x))
  | None => None
  end.
Definition clear_facts (F : facts) p :=
  match get F p with
  | Some x => put F p (mark false (shape x))
  | None => None
  end.
Lemma clear_sound : forall F M p G, matches F M -> clear_facts F p = Some G ->
  exists N, clear_slot M p = Some N /\ matches G N.
Proof.
  intros F M p G H E. unfold clear_facts in E.
  destruct (get F p) eqn:B; [|discriminate].
  destruct (related_get _ _ _ _ _ _ _ H B) as [u [J R]].
  unfold clear_slot. rewrite J, <- (related_shape _ _ _ _ _ R).
  eapply related_put; [exact H|apply Soundness.blank_matches|exact E].
Qed.

Section Machine.
Context {K : Type}.
Variable fails : nat -> bool.
Definition execute (op : effect K) (M : store) (log : trace) : outcome K :=
  match op with
  | Bad => Wrong
  | Next k => More M log k
  | ReadAtom i c e k =>
      match atom_eval i c M e with Some (v,N) => More N log (k v) | None => Wrong end
  | Write i c a v k =>
      match assign_value i c M a v with Some N => More N log k | None => Wrong end
  | Retire p k => match clear_slot M p with Some N => More N log k | None => Wrong end
  | ShapeOf p k => match get M p with Some v => More M log (k (shape v)) | None => Wrong end
  | Ready p k => match Semantics.load M p with Some _ => More M log k | None => Wrong end
  | Reserve _ d gs k =>
      if live_inputs M gs (parameters d) 0 then More M log k else Wrong
  | Push _ d gs slots k =>
      if live_inputs M gs (parameters d) 0 then
        More (M ++ slots ++ map empty_cells (locals d)) log (k (length M))
      else Wrong
  | Pop b k => More (firstn b M) log k
  | Project b c d gs n fs k =>
      let N := firstn b M in
      match handed (parameters d) (returns d) n with
      | None => Wrong
      | Some (m,t,o) =>
          if return_live N gs n fs t then
            match return_scope c gs (parameters d) m o n fs with
            | Some D => More N log (k D) | None => Wrong end
          else Wrong
      end
  | Emit e k =>
      let l := log ++ [e] in
      match e with
      | Destruction.User n =>
          if fails n then Aborted (Panics.HookPanic n) M l else More M l k
      | _ => More M l k
      end
  | Panic r => Aborted r M log
  | Finish v => Done v M log
  end.

Variable post : value -> facts -> Prop.
Variable inv : K -> facts -> Prop.
Definition checks (op : effect K) (F : facts) : Prop :=
  match op with
  | Bad => False
  | Next k => inv k F
  | ReadAtom i c e k =>
      exists P A t B, F = P++A /\ bottom i = length P /\
        Core2Typing.atom_type i c P A e t B /\
        forall v, shape v = t -> (match e with Lit x => v = x | _ => True end) ->
          inv (k v) (P++B)
  | Write i c a v k =>
      exists P A B, F = P++A /\ bottom i = length P /\
        Core2Typing.write_type i c P A a (shape v) B /\ inv k (P++B)
  | Retire p k => exists G, clear_facts F p = Some G /\ inv k G
  | ShapeOf p k => exists t, get F p = Some t /\ inv (k (shape t)) F
  | Ready p k => place_ready F p /\ inv k F
  | Reserve c d gs k => Core2Typing.inputs_ok F c d gs /\ inv k F
  | Push c d gs slots k =>
      Core2Typing.inputs_ok F c d gs /\ valid_origin (parameters d) (returns d) /\
      matches (map Core1Typing.param_fact (parameters d)) slots /\
      inv (k (length F)) (F ++ Core2Typing.entry_facts d)
  | Pop b k => b <= length F /\ inv k (firstn b F)
  | Project b c d gs n fs k =>
      b <= length F /\ Core2Typing.inputs_ok (firstn b F) c d gs /\
      match handed (parameters d) (returns d) n with
      | None => False
      | Some (m,t,o) =>
          Core1Typing.selector (parameters d) m t o n fs /\
          exists D, return_scope c gs (parameters d) m o n fs = Some D /\
                    inv (k D) (firstn b F)
      end
  | Emit _ k => inv k F
  | Panic r => Panics.defined r
  | Finish v => post v F
  end.
Definition typed k M := exists F, matches F M /\ inv k F.
Definition safe (out : outcome K) : Prop :=
  match out with
  | Wrong => False
  | More M _ k => typed k M
  | Aborted r _ _ => Panics.defined r
  | Done v M _ => exists F, matches F M /\ post v F
  end.

Lemma prefix_match : forall b F M, matches F M -> matches (firstn b F) (firstn b M).
Proof.
  induction b; intros F M H; [constructor|].
  inversion H; subst; simpl; constructor; [assumption|apply IHb; assumption].
Qed.
Theorem effect_sound : forall op F M log, checks op F -> matches F M ->
  safe (execute op M log).
Proof.
  intros op F M log T HM. destruct op; cbn [checks] in T; cbn [execute].
  - contradiction.
  - exists F. auto.
  - destruct T as [P [A [t [B [-> [base [atom cont]]]]]]].
    destruct (Core2Soundness.guarded_atom_sound _ _ _ _ _ _ _ _ base HM atom)
      as [v [N [E [S H]]]]. rewrite E. exists (P++B). split; [exact H|].
    apply cont; [exact S|]. destruct e; auto. inversion E. reflexivity.
  - destruct T as [P [A [B [-> [base [write cont]]]]]].
    destruct (Core2Soundness.guarded_write_sound _ _ _ _ _ _ _ _ base HM write)
      as [N [E H]]. rewrite E. exists (P++B). auto.
  - destruct T as [G [E J]]. destruct (clear_sound _ _ _ _ HM E) as [N [R B]].
    rewrite R. exists G. auto.
  - destruct T as [t [E J]]. destruct (related_get _ _ _ _ _ _ _ HM E) as [u [B R]].
    rewrite B, <- (related_shape _ _ _ _ _ R). exists F. auto.
  - destruct (Soundness.ready_load _ _ _ HM (proj1 T)) as [v E].
    rewrite E. exists F. tauto.
  - rewrite (Core2Soundness.live_inputs_sound _ _ _ _ _ HM (proj1 T)).
    exists F. tauto.
  - destruct T as [inputs [_ [slots_ok cont]]].
    rewrite (Core2Soundness.live_inputs_sound _ _ _ _ _ HM inputs).
    rewrite <- (Core1Soundness.matches_length _ _ HM).
    exists (F ++ Core2Typing.entry_facts d). split; [|exact cont].
    apply Core1Soundness.related_app; [exact HM|].
    apply Core1Soundness.related_app; [exact slots_ok|apply Core1Soundness.empty_locals_match].
  - exists (firstn base F). split; [now apply prefix_match|tauto].
  - destruct T as [_ [inputs rest]]. destruct (handed (parameters d) (returns d) n) as [[[m t] o]|]; [|contradiction].
    destruct rest as [[_ [pm [input [source [N [mode [_ path_ok]]]]]]] [D [R cont]]].
    pose proof (prefix_match base F M HM) as H.
    rewrite (Core2Soundness.live_selector_sound _ _ _ _ _ _ _ _ _ _ _ H inputs N mode path_ok), R.
    exists (firstn base F). auto.
  - destruct e; try (exists F; auto). destruct (fails _); [exact Logic.I|exists F; auto].
  - exact T.
  - exists F. auto.
Qed.

Variable decode : K -> effect K.
Definition closed := forall k F, inv k F -> checks (decode k) F.
Theorem progress_preservation : closed -> forall k M log, typed k M ->
  safe (execute (decode k) M log).
Proof. intros graph k M log [F [H J]]. eapply effect_sound; eauto. Qed.

Fixpoint observe fuel k M log :=
  match fuel with
  | 0 => None
  | S n => match execute (decode k) M log with
           | More N l j => observe n j N l
           | terminal => Some terminal
           end
  end.
Theorem all_prefixes : closed -> forall fuel k M log out,
  typed k M -> observe fuel k M log = Some out -> safe out.
Proof.
  intros graph fuel. induction fuel; intros k M log out T run; [discriminate|].
  pose proof (progress_preservation graph _ _ log T) as H. simpl in run.
  destruct (execute (decode k) M log); [|eapply IHfuel; eassumption| |];
    inversion run; subst; exact H.
Qed.
End Machine.


Section Derived.
Context {K : Type}.
Variables (post : value -> facts -> Prop) (decode : K -> effect K).
Lemma widen : forall I J : K -> facts -> Prop,
  (forall k F, I k F -> J k F) ->
  forall op F, checks post I op F -> checks post J op F.
Proof.
  clear decode. intros I J sub op F H. destruct op; cbn [checks] in *; try solve [intuition eauto].
  - destruct H as [P [A [t [B [E [L [T C]]]]]]]. exists P,A,t,B. intuition eauto.
  - destruct H as [P [A [B [E [L [T C]]]]]]. exists P,A,B. intuition eauto.
  - destruct H as [G [E JG]]. exists G. auto.
  - destruct H as [t [E JG]]. exists t. auto.
  - destruct H as [L [T H]]. destruct (handed (parameters d) (returns d) n) as [[[m t] o]|]; [|contradiction]. destruct H as [S [D [E C]]].
    split; [exact L|]. split; [exact T|]. split; [exact S|]. exists D. auto.
Qed.

(* A convenient sufficient proof for finite examples. The general
   invariant need not have a bound on calls, branches or loop trips. *)
Fixpoint pre n k F : Prop :=
  match n with 0 => False | S m => checks post (pre m) (decode k) F end.
Definition finite k F := exists n, pre n k F.
Lemma finite_closed : closed post finite decode.
Proof.
  intros k F [[|n] H]; [contradiction|].
  eapply widen with (I:=pre n); [|exact H]. intros x A B. exists n. exact B.
Qed.

Inductive reaches (fails : nat -> bool) : K -> store -> trace -> K -> store -> trace -> Prop :=
| Here : forall k M l, reaches fails k M l k M l
| Step : forall k M l j N t r P u,
    execute fails (decode k) M l = More N t j ->
    reaches fails j N t r P u -> reaches fails k M l r P u.
Theorem reachable_safe : forall fails inv, closed post inv decode ->
  forall k M l j N t, reaches fails k M l j N t -> typed inv k M ->
  typed inv j N /\ safe post inv (execute fails (decode j) N t).
Proof.
  intros fails inv graph k M l j N t path. induction path; intro T.
  - split; [assumption|eapply progress_preservation; eassumption].
  - apply IHpath. pose proof (progress_preservation fails post inv decode graph k M l T) as S.
    now rewrite H in S.
Qed.
End Derived.


(* A fault cannot silently become an abort, even outside typed code. *)
Theorem abort_source : forall K fails (op : effect K) M l why N t,
  execute fails op M l = Aborted why N t ->
  N = M /\
  ((op = Panic why /\ t = l) \/
   exists id k, op = Emit (Destruction.User id) k /\ fails id = true /\
     why = Panics.HookPanic id /\ t = l ++ [Destruction.User id]).
Proof.
  intros K fails op M l why N t H. destruct op; cbn [execute] in H;
    repeat match type of H with context [match ?x with _ => _ end] => destruct x eqn:? end;
    inversion H; subst; eauto 10.
Qed.

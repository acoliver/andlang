From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix GraphForward.
From Core0 Require Core1 Core1Typing Effects Modular Live Exit Panics.
Import ListNotations Core1 Core2.
Import Effects Modular.
Import CallGraph.

(* A callback interface, keyed by the receiver's entry PC: the capture
   count, the target's parameters and its owned result. *)
Definition iface := nat -> option (nat * formals * ty).

(* A receiver may only be entered from PassCallback with a target that
   has the declared interface and is not itself a receiver. *)
Definition cbdom (g : CallGraph.program) (ifc : iface) pc (inc : option (nat * nat)) : Prop :=
  match ifc pc with
  | None => True
  | Some (count,tp,tr) => exists fn lifted tgt, inc = Some (fn,count) /\
      nth_error (CallGraph.functions g) fn = Some (lifted,tgt) /\
      parameters lifted = tp /\ returns lifted = Owned tr /\ ifc tgt = None
  end.
Definition D10 g ifc : domain := fun _ pc _ _ gs inc => disjoint_grants gs /\ cbdom g ifc pc inc.

Definition incoming_of (k : sink) := match k with Carry fn count _ => Some (fn,count) | _ => None end.
Definition sig_eq (d d' : definition) := parameters d = parameters d' /\ returns d = returns d'.

Fixpoint callfree (x : phase) : bool :=
  match x with
  | Compute _ _ | Deliver _ _ | Gather _ _ _ _ _ _ _ _ => false
  | Capture _ a | Validate _ a | CheckPath _ a | Install _ _ _ a | Jobs _ _ a => callfree a
  | _ => true
  end.

Definition conts (Q : control -> Prop) (op : effect control) : Prop :=
  match op with
  | Next k | Write _ _ _ _ k | Retire _ k | Ready _ k | Reserve _ _ _ k | Emit _ k => Q k
  | ReadAtom _ _ _ k => forall v, Q (k v)
  | ShapeOf _ k => forall t, Q (k t)
  | Push _ _ _ _ _ => False
  | _ => True
  end.

Definition passing_eqb (a b : passing) :=
  match a, b with ByBorrow, ByBorrow | ByMut, ByMut | ByTake, ByTake => true | _, _ => false end.
Definition formals_eqb (xs ys : formals) :=
  (length xs =? length ys) && forallb (fun '((p,t),(q,u)) => passing_eqb p q && shape_eqb t u) (combine xs ys).
Lemma formals_eqb_spec xs ys : formals_eqb xs ys = true -> xs = ys.
Proof.
  revert ys. induction xs as [|[p t] xs IH]; intros [|[q u] ys] E; try discriminate; [reflexivity|].
  unfold formals_eqb in E. cbn [length combine forallb] in E. rewrite !andb_true_iff in E.
  destruct E as [Len [[Pq Tu] Rest]]. apply shape_eqb_spec in Tu. subst u.
  assert (T : formals_eqb xs ys = true) by (unfold formals_eqb; rewrite andb_true_iff; split; assumption).
  destruct p, q; try discriminate Pq. all: f_equal; exact (IH _ T).
Qed.
Definition owned_eqb (r : result) tr := match r with Owned t => shape_eqb t tr | _ => false end.
Lemma owned_eqb_spec r tr : owned_eqb r tr = true -> r = Owned tr.
Proof. destruct r; [|discriminate|discriminate]. intro E. apply shape_eqb_spec in E. now subst. Qed.

(* The instantiation: PassCallback becomes an ordinary call of the
   receiver, and ApplyCallback, at a PC that [own] assigns to a receiver,
   becomes a call of a stand-in function with the declared target
   signature. Stand-ins are appended after the original functions. *)
Definition inst_node (own : nat -> option (nat * nat)) pc (op : node) : option node :=
  match op with
  | PassCallback _ r _ caps args dst => Some (Eval (Call r (map Lend caps ++ args)) dst)
  | ApplyCallback args dst =>
      match own pc with
      | Some (count,phi) => Some (Eval (Call phi (forward count ++ args)) dst)
      | None => None
      end
  | op => Some op
  end.
Definition inst (g : CallGraph.program) own (ph : list (definition * nat)) :=
  CallGraph.Program (CallGraph.functions g ++ ph)
    (fun pc => match code g pc with Some op => inst_node own pc op | None => None end) (receive g).

(* g' is g with callback nodes replaced by ordinary calls. It agrees on
   the original functions and on loop exits. *)
Section Sim.
Variables (g g' : CallGraph.program) (ifc : iface).
Hypothesis Hfun : forall fn x, nth_error (CallGraph.functions g) fn = Some x ->
  nth_error (CallGraph.functions g') fn = Some x.
Hypothesis Hrec : receive g' = receive g.

Definition plain_fn fn :=
  match nth_error (CallGraph.functions g) fn with
  | Some (_,en) => match ifc en with None => true | Some _ => false end
  | None => false
  end.
Fixpoint plain_e (e : expression) : bool :=
  match e with
  | Atom _ => true
  | Call fn args => plain_fn fn &&
      forallb (fun a => match a with TakeExpr e' => plain_e e' | _ => true end) args
  end.
Definition plain_arg a := match a with TakeExpr e => plain_e e | _ => true end.

Definition callee_ok (d : definition) en (k : sink) :=
  In (d,en) (CallGraph.functions g) /\ cbdom g ifc en (incoming_of k) /\
  match k with Carry _ _ _ => exists tr, returns d = Owned tr | _ => True end.

Inductive rsink : sink -> sink -> Prop :=
| SCarry fn count k k' : rsink k k' -> rsink (Carry fn count k) k'
| SArg d en ps args slots gs outer k d' en' k' : sig_eq d d' -> callee_ok d en k ->
    forallb plain_arg args = true -> rsink k k' ->
    rsink (Argument d en ps args slots gs outer k) (Argument d' en' ps args slots gs outer k')
| SPub k : public_sink k = true -> rsink k k.

Definition rtop (e : expression) k (e' : expression) k' :=
  match e, e' with
  | Atom a, Atom a' => a = a' /\ rsink k k'
  | Call fn args, Call fn' args' => args = args' /\ forallb plain_arg args = true /\
      exists d en d' en', nth_error (CallGraph.functions g) fn = Some (d,en) /\
        nth_error (CallGraph.functions g') fn' = Some (d',en') /\
        sig_eq d d' /\ callee_ok d en k /\ rsink k k'
  | _, _ => False
  end.

Inductive rphase : phase -> phase -> Prop :=
| PCompute e k e' k' : rtop e k e' k' -> rphase (Compute e k) (Compute e' k')
| PDeliver v k k' : rsink k k' -> rphase (Deliver v k) (Deliver v k')
| PGather d en ps args slots gs outer k d' en' k' : sig_eq d d' -> callee_ok d en k ->
    forallb plain_arg args = true -> rsink k k' ->
    rphase (Gather d en ps args slots gs outer k) (Gather d' en' ps args slots gs outer k')
| PFree x : callfree x = true -> rphase x x.

Definition R (k k' : control) :=
  here k = here k' /\ callers k = callers k' /\ rphase (doing k) (doing k').

Definition push_rel d d' (kb kb' : control) :=
  exists cf gs k k' en en' st c0 base,
    kb = State (Frame (callee_layout base d) c0 [] Live.empty) (Saved cf d gs k :: st) (At en) /\
    kb' = State (Frame (callee_layout base d') c0 [] Live.empty) (Saved cf d' gs k' :: st) (At en') /\
    callee_ok d en k /\ rsink k k'.

(* The g-side step is related to the g'-side step, or g' is stuck, or g
   takes one extra step through a Carry wrapper back to a state related
   to the current g' state. *)
Definition eff_rel (now' : control) (op op' : effect control) : Prop :=
  op' = Bad \/ (exists k1, op = Next k1 /\ R k1 now') \/
  match op, op' with
  | Next k, Next k' => R k k'
  | ReadAtom i c e k, ReadAtom i' c' e' k' => i = i' /\ c = c' /\ e = e' /\ forall v, R (k v) (k' v)
  | Write i c a v k, Write i' c' a' v' k' => i = i' /\ c = c' /\ a = a' /\ v = v' /\ R k k'
  | Retire p k, Retire p' k' => p = p' /\ R k k'
  | ShapeOf p k, ShapeOf p' k' => p = p' /\ forall t, R (k t) (k' t)
  | Ready p k, Ready p' k' => p = p' /\ R k k'
  | Reserve c d gs k, Reserve c' d' gs' k' => c = c' /\ sig_eq d d' /\ gs = gs' /\ R k k'
  | Push c d gs sl k, Push c' d' gs' sl' k' =>
      c = c' /\ sig_eq d d' /\ gs = gs' /\ sl = sl' /\ forall b, push_rel d d' (k b) (k' b)
  | Pop b k, Pop b' k' => b = b' /\ k = k'
  | Project b c d gs n fs k, Project b' c' d' gs' n' fs' k' =>
      b = b' /\ c = c' /\ d = d' /\ gs = gs' /\ n = n' /\ fs = fs' /\ k = k'
  | Emit e k, Emit e' k' => e = e' /\ R k k'
  | Panic r, Panic r' => r = r'
  | Finish v, Finish v' => v = v'
  | _, _ => False
  end.

Lemma R_free f st x : callfree x = true -> R (State f st x) (State f st x).
Proof. intro C. split; [reflexivity|]. split; [reflexivity|]. now apply PFree. Qed.

Lemma eff_refl now' op : conts (fun k => R k k) op -> eff_rel now' op op.
Proof.
  intro C. destruct op; [now left| | | | | | | | | | | | |]; right; right; cbn in C |- *;
    try exact C; try tauto; repeat split; auto; apply C.
Qed.
(* Call-free phases step identically in both graphs, to call-free phases. *)
Lemma free_same f st x : callfree x = true -> (forall pc, x <> At pc) ->
  decode g (State f st x) = decode g' (State f st x).
Proof.
  intros C NA. destruct x; try discriminate C; try (exfalso; eapply NA; reflexivity);
    cbn [decode doing here callers]; try reflexivity.
  unfold unwind_step. now rewrite Hrec.
Qed.

Lemma free_conts f st x : callfree x = true -> (forall pc, x <> At pc) ->
  conts (fun k => R k k) (decode g (State f st x)).
Proof.
  intros C NA. destruct x; try discriminate C; try (exfalso; eapply NA; reflexivity);
    cbn [decode doing here callers]; cbn [callfree] in C;
    unfold unwind_step, hand_step, return_step, select, select_with.
  all: repeat (match goal with
               | |- context [match ?y with _ => _ end] => destruct y
               | |- context [if ?y then _ else _] => destruct y
               end; cbn [conts]); cbn [conts]; intros;
       try exact Logic.I; apply R_free; cbn [callfree]; try exact C; reflexivity.
Qed.

Lemma deliver_rel f st v k k' : rsink k k' ->
  eff_rel (State f st (Deliver v k')) (decode g (State f st (Deliver v k)))
    (decode g' (State f st (Deliver v k'))).
Proof.
  intro H. cbn [decode doing here callers]. destruct H as [fn count k k' H|d en ps args slots gs outer k d' en' k' Sg Ok Pl H|k Pub].
  - right; left. eexists. split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|]. now apply PDeliver.
  - right; right. cbn [deliver_step]. split; [reflexivity|]. split; [reflexivity|]. cbn [doing]. now apply PGather.
  - apply eff_refl. destruct k; try discriminate Pub; unfold deliver_step;
      repeat (match goal with
              | |- context [match ?y with _ => _ end] => destruct y
              | |- context [if ?y then _ else _] => destruct y
              end; cbn [conts]); cbn [conts]; intros; try exact Logic.I; apply R_free; reflexivity.
Qed.

Lemma plain_call fn args : plain_e (Call fn args) = plain_fn fn && forallb plain_arg args.
Proof. reflexivity. Qed.

Lemma plain_lookup fn : plain_fn fn = true -> exists d en,
  nth_error (CallGraph.functions g) fn = Some (d,en) /\ ifc en = None.
Proof.
  unfold plain_fn. destruct (nth_error (CallGraph.functions g) fn) as [[d en]|]; [|discriminate].
  destruct (ifc en) eqn:I; [discriminate|]. intros _. eauto.
Qed.

(* A plain expression evaluated for an argument of a related call. *)
Lemma plain_top e k k' : plain_e e = true -> rsink k k' ->
  (match k with Carry _ _ _ => False | _ => True end) -> rtop e k e k'.
Proof.
  intros Pl H NC. destruct e as [a|fn args]; cbn [rtop]; [now split|].
  rewrite plain_call in Pl. apply andb_true_iff in Pl as [Pf Pa].
  destruct (plain_lookup fn Pf) as [d [en [L I]]].
  split; [reflexivity|]. split; [exact Pa|]. exists d, en, d, en.
  split; [exact L|]. split; [exact (Hfun _ _ L)|]. split; [split; reflexivity|].
  split; [|exact H]. split; [now apply nth_error_In in L|].
  destruct k; try contradiction; unfold cbdom; cbn [incoming_of]; rewrite I; split; exact Logic.I.
Qed.

Lemma compute_rel f st e k e' k' : rtop e k e' k' ->
  eff_rel (State f st (Compute e' k')) (decode g (State f st (Compute e k)))
    (decode g' (State f st (Compute e' k'))).
Proof.
  intro H. cbn [decode doing here callers]. destruct e as [a|fn args], e' as [a'|fn' args']; try contradiction H.
  - destruct H as [<- H]. right; right. cbn [compute_step]. repeat split; intros; cbn; auto. now apply PDeliver.
  - destruct H as [<- [Pl [d [en [d' [en' [L [L' [[Pe Re] [Ok H]]]]]]]]]].
    unfold compute_step. rewrite L, L', <- Pe.
    destruct (reserve _ _ true [] (parameters d) args) as [[Ls gs]|]; [|now left].
    right; right. split; [reflexivity|]. split; [split; assumption|]. split; [reflexivity|].
    split; [reflexivity|]. split; [reflexivity|]. cbn [doing]. now apply PGather.
Qed.

Local Ltac push_case Pe Ok H :=
  right; right; split; [reflexivity|]; split; [split; [exact Pe|congruence]|]; split; [reflexivity|];
  split; [reflexivity|]; intro; do 9 eexists; split; [reflexivity|]; split; [reflexivity|];
  split; [exact Ok|exact H].

Local Ltac arg_case Pe Re Ok Pl Pa H :=
  right; right; split; [reflexivity|]; split; [reflexivity|]; cbn [doing];
  first [ apply PGather; [split; [exact Pe|exact Re]|exact Ok|exact Pl|exact H]
        | apply PCompute; apply plain_top;
          [first [exact Pa|reflexivity] | apply SArg; [split; [exact Pe|exact Re]|exact Ok|exact Pl|exact H]
          | exact Logic.I] ].

Lemma gather_rel f st d en ps args slots gs outer k d' en' k' :
  sig_eq d d' -> callee_ok d en k -> forallb plain_arg args = true -> rsink k k' ->
  eff_rel (State f st (Gather d' en' ps args slots gs outer k'))
    (decode g (State f st (Gather d en ps args slots gs outer k)))
    (decode g' (State f st (Gather d' en' ps args slots gs outer k'))).
Proof.
  intros [Pe Re] Ok Pl H. cbn [decode doing here callers]. unfold gather_step.
  destruct ps as [|[pm t] ps], args as [|a args]; try (left; destruct pm; reflexivity); try (now left).
  - rewrite <- Re. destruct (returns d) as [tr|m t0 o|t0 o] eqn:Rd.
    + destruct k'; try (now left).
      all: destruct k; try (inversion H; fail); push_case Pe Ok H.
    + destruct k; try (now left); try (destruct Ok as [_ [_ [tr Bad]]]; congruence);
        inversion H; subst; try (now left).
      push_case Pe Ok H.
    + destruct k; try (now left); try (destruct Ok as [_ [_ [tr Bad]]]; congruence);
        inversion H; subst; try (now left).
      push_case Pe Ok H.
  - cbn [forallb] in Pl. apply andb_true_iff in Pl as [Pa Pl].
    destruct pm, a as [acc|q|v|e]; cbn [owned_argument]; try (now left).
    all: arg_case Pe Re Ok Pl Pa H.
Qed.

Lemma inputs_sig P C d d' gs : sig_eq d d' -> inputs_ok P C d' gs -> inputs_ok P C d gs.
Proof. intros [Pe _]. unfold inputs_ok, callee_layout. now rewrite Pe. Qed.

Definition lifted (J' : pred) : pred := fun k F => exists k', R k k' /\ J' k' F.

Lemma lift_push J' post exit c d gs sl kf c' d' gs' sl' kf' F :
  c = c' /\ sig_eq d d' /\ gs = gs' /\ sl = sl' /\ (forall b, push_rel d d' (kf b) (kf' b)) ->
  obligation g' disj post exit J' (Push c' d' gs' sl' kf') F ->
  obligation g (D10 g ifc) post exit (lifted J') (Push c d gs sl kf) F.
Proof.
  intros [<- [[Pe Re] [<- [<- PR]]]] Ob. unfold obligation in *. cbn [checks route] in Ob |- *.
  destruct Ob as [Inp [Vo [Ma [pc' [s' [tail' [_ [Dj [_ [SigE [GrE [E [Gf [Cmp Sub]]]]]]]]]]]]]].
  assert (Sg : sig_eq d d') by (split; assumption).
  split; [exact (inputs_sig _ _ _ _ _ Sg Inp)|]. split; [now rewrite Pe, Re|]. split; [now rewrite Pe|].
  destruct (PR (length F)) as [cf [gs0 [kk [kk' [en [en' [st [c0 [base [Kb [Kb' [Ok Hs]]]]]]]]]]]].
  rewrite Kb' in E. unfold entry in E. injection E as Eb Ec Es Est Ep.
  subst s' tail' pc'. cbn [signature grants] in SigE. cbn [signature grants] in GrE. subst gs0.
  destruct Ok as [In [Cb Cr]].
  exists en, (Saved cf d gs kk), st. split; [exact In|]. split; [split; [exact Dj|exact Cb]|].
  split; [exact (inputs_sig _ _ _ _ _ Sg Inp)|]. split; [reflexivity|]. split; [reflexivity|].
  split; [rewrite Kb; unfold entry; now rewrite Eb, Ec|]. split; [reflexivity|].
  split.
  - unfold compatible in Cmp |- *. cbn [signature destination caller grants] in Cmp |- *.
    rewrite Re. destruct (returns d') as [u|m t o|] eqn:Rd'; [exact Logic.I| |].
    + destruct Cmp as [[q Dq] Iq]; split; [|exact (inputs_sig _ _ _ _ _ Sg Iq)];
        subst kk'; inversion Hs as [fn n k0 k0' H0| | k0 Pub]; subst;
        [destruct Cr as [tr Bad]; congruence|now exists q].
    + destruct Cmp as [[x [q Dq]] Iq]; split; [|exact (inputs_sig _ _ _ _ _ Sg Iq)];
        subst kk'; inversion Hs as [fn n k0 k0' H0| | k0 Pub]; subst;
        [destruct Cr as [tr Bad]; congruence|now exists x, q].
  - intros k G Res. destruct Res as [t v Rt Sv|m t o n fs q c1 Rv Dq Sel Rs|t3 o3 n3 ns3 u3 v3 x3 q3 c3 Rv].
    + cbn [caller destination signature] in *.
      exists (State cf st (Deliver v kk')). split.
      * split; [reflexivity|]. split; [reflexivity|]. now apply PDeliver.
      * apply Sub. apply (ByValue F (Saved cf d' gs kk') st t v); [cbn; congruence|exact Sv].
    + cbn [caller destination signature grants] in *. subst kk.
      inversion Hs as [| |k0 Pub]; subst.
      exists (State (open_region cf Exit.Block c1) st (At q)). split; [apply R_free; reflexivity|].
      apply Sub. apply (ByView F (Saved cf d' gs (BindView q)) st m t o n fs q c1);
        cbn [signature destination grants caller]; [congruence|reflexivity|now rewrite <- Pe|now rewrite <- Pe].
    + cbn [caller destination signature grants] in *. subst kk.
      inversion Hs as [| |k0 Pub]; subst.
      exists (State (bind_block cf c3 x3) st (Install (Owner (x3,[])) v3 []
        (Restore (seal (local (layout_of cf) (x3,[])) c3) q3))).
      split; [apply R_free; reflexivity|].
      apply Sub. eapply (ByScoped F (Saved cf d' gs (BindScoped (Store (Owner (x3,[])) q3))) st);
        cbn [signature destination grants caller];
        [rewrite <- Re; eassumption|reflexivity|first [reflexivity|eassumption]|rewrite <- Pe; eassumption..].
Qed.

Lemma lift J' post exit now' op op' F :
  eff_rel now' op op' -> J' now' F -> obligation g' disj post exit J' op' F ->
  obligation g (D10 g ifc) post exit (lifted J') op F.
Proof.
  intros Rel Now Ob. destruct Rel as [->|[[k1 [-> H]]|Rel]].
  - exact (False_ind _ Ob).
  - unfold obligation. cbn [checks route]. now exists now'.
  - unfold obligation in *. destruct op, op'; try contradiction Rel; cbn [checks route] in Ob |- *.
    + now exists k0.
    + destruct Rel as [-> [-> [-> Rk]]]. destruct Ob as [P0 [A [t [B [E [Bt [Ty K]]]]]]].
      exists P0, A, t, B. split; [exact E|]. split; [exact Bt|]. split; [exact Ty|]. intros v Sv Lv. exists (k0 v). split; [apply Rk|]. now apply K.
    + destruct Rel as [-> [-> [-> [-> Rk]]]]. destruct Ob as [P0 [A [B [E [Bt [Ty K]]]]]].
      exists P0, A, B. split; [exact E|]. split; [exact Bt|]. split; [exact Ty|]. now exists k0.
    + destruct Rel as [-> Rk]. destruct Ob as [G [Cl K]]. exists G. split; [exact Cl|]. now exists k0.
    + destruct Rel as [-> Rk]. destruct Ob as [t [Gt K]]. exists t. split; [exact Gt|]. now exists (k0 (shape t)).
    + destruct Rel as [-> Rk]. destruct Ob as [Rd K]. split; [exact Rd|]. now exists k0.
    + destruct Rel as [-> [Sg [-> Rk]]]. destruct Ob as [Inp K].
      split; [exact (inputs_sig _ _ _ _ _ Sg Inp)|]. now exists k0.
    + apply (lift_push J' post exit c d gs slots k c0 d0 gs0 slots0 k0 F Rel). exact Ob.
    + destruct Rel as [-> ->]. exact Ob.
    + destruct Rel as [-> [-> [-> [-> [-> [-> ->]]]]]]. exact Ob.
    + destruct Rel as [-> Rk]. now exists k0.
    + now destruct Rel as [->].
    + now destruct Rel as [->].
Qed.

End Sim.

Section Inst.
Variables (g : CallGraph.program) (ifc : iface) (own : nat -> option (nat * nat))
  (ph : list (definition * nat)).
Local Notation "'g''" := (inst g own ph).

Lemma inst_fun fn x : nth_error (CallGraph.functions g) fn = Some x ->
  nth_error (CallGraph.functions g') fn = Some x.
Proof.
  intro E. cbn [inst CallGraph.functions]. rewrite nth_error_app1; [exact E|].
  apply nth_error_Some. congruence.
Qed.
Lemma inst_rec : receive g' = receive g.
Proof. reflexivity. Qed.

(* The g-side obligations of one row. [fif] is the interface of the
   frame's function, or None for main and for ordinary functions. *)
Definition cbrow (fif : option (nat * formals * ty)) pc :=
  match code g pc with
  | Some (PassCallback body r fn caps args dst) =>
      forallb (plain_arg g ifc) args &&
      match nth_error (CallGraph.functions g) r, nth_error (CallGraph.functions g) fn with
      | Some (dr,er), Some (lifted,tgt) =>
          public_sink dst && owned_signature dr && owned_signature lifted &&
          capture_prefix (length caps) (parameters dr) (parameters lifted) &&
          receiver_ok g (length caps) body er &&
          match ifc er with
          | Some (count,tp,tr) => (count =? length caps) && formals_eqb (parameters lifted) tp &&
              owned_eqb (returns lifted) tr && match ifc tgt with None => true | Some _ => false end
          | None => false
          end
      | _, _ => false
      end
  | Some (ApplyCallback args dst) =>
      forallb (plain_arg g ifc) args && public_sink dst &&
      match fif, own pc with
      | Some (count,tp,tr), Some (count',phi) => (count =? count') &&
          match nth_error (CallGraph.functions g') phi with
          | Some (dph,_) => formals_eqb (parameters dph) tp && owned_eqb (returns dph) tr
          | None => false
          end
      | _, _ => false
      end
  | Some (Eval e _) => plain_e g ifc e
  | _ => true
  end.

Definition fcb (fif : option (nat * formals * ty)) (inc : option (nat * nat)) : Prop :=
  match fif with
  | None => True
  | Some (count,tp,tr) => exists fn lifted tgt, inc = Some (fn,count) /\
      nth_error (CallGraph.functions g) fn = Some (lifted,tgt) /\
      parameters lifted = tp /\ returns lifted = Owned tr /\ ifc tgt = None
  end.

Lemma lends_plain l : forallb (plain_arg g ifc) (map Lend l) = true.
Proof. induction l; cbn; auto. Qed.
Lemma forward_plain n args : forallb (plain_arg g ifc) args = true ->
  forallb (plain_arg g ifc) (forward n ++ args) = true.
Proof.
  intro A. rewrite forallb_app, A, andb_true_r. unfold forward.
  rewrite <- (map_map (fun n => Via n []) Lend). apply lends_plain.
Qed.

Lemma node_conts f st op :
  match op with
  | PassCallback _ _ _ _ _ _ | ApplyCallback _ _ => False
  | Eval e _ => plain_e g ifc e = true
  | _ => True
  end -> conts (fun k => R g g' ifc k k) (node_step f st op).
Proof.
  intros H. destruct op; try contradiction H; cbn [node_step]; unfold closure_step.
  all: repeat (match goal with
               | |- context [match ?y with _ => _ end] => let E := fresh "E" in destruct y eqn:E
               | |- context [if ?y then _ else _] => let E := fresh "E" in destruct y eqn:E
               end); cbn [conts]; intros; try exact Logic.I.
  all: try (apply R_free; reflexivity).
  all: split; [reflexivity|]; split; [reflexivity|]; cbn [doing].
  all: first [ apply PDeliver; apply SPub; assumption
             | apply PCompute; split; [reflexivity|apply SPub; assumption]
             | apply PCompute; apply (plain_top g g' ifc inst_fun); [exact H|apply SPub; assumption|];
               destruct dst; try discriminate; exact Logic.I ].
Qed.

Lemma at_rel f st pc fif : cbrow fif pc = true -> fcb fif (incoming st) ->
  eff_rel g g' ifc (State f st (At pc)) (decode g (State f st (At pc))) (decode g' (State f st (At pc))).
Proof.
  intros Row Fc. cbn [decode doing here callers]. unfold cbrow in Row. cbn [code inst].
  destruct (code g pc) as [op|] eqn:C; [|now left].
  destruct op as [body r fn caps args dst|args dst| | | | | | | | | | | | |];
    cbn [inst_node dispatch_node]; try (apply eff_refl, node_conts; exact Row || exact Logic.I).
  - apply andb_true_iff in Row as [Pa Row].
    destruct (nth_error (CallGraph.functions g) r) as [[dr er]|] eqn:Lr; [|discriminate].
    destruct (nth_error (CallGraph.functions g) fn) as [[lifted tgt]|] eqn:Lf; [|discriminate].
    cbn [dispatch_node].
    destruct (public_sink dst && owned_signature dr && owned_signature lifted &&
      capture_prefix (length caps) (parameters dr) (parameters lifted) &&
      receiver_ok g (length caps) body er) eqn:Guard; [|discriminate].
    cbn [andb] in Row.
    destruct (ifc er) as [[[count tp] tr]|] eqn:Ie; [|discriminate].
    rewrite !andb_true_iff in Row. destruct Row as [[[Cn Fe] Oe] It].
    apply Nat.eqb_eq in Cn. apply formals_eqb_spec in Fe. apply owned_eqb_spec in Oe.
    destruct (ifc tgt) eqn:Itg; [discriminate|].
    rewrite !andb_true_iff in Guard. destruct Guard as [[[[Pub Od] Ol] _] _].
    cbn [node_step]. rewrite Pub. right; right.
    split; [reflexivity|]. split; [reflexivity|]. cbn [doing]. apply PCompute. cbn [rtop].
    split; [reflexivity|]. split; [rewrite forallb_app, lends_plain; exact Pa|].
    exists dr, er, dr, er. split; [exact Lr|]. split; [exact (inst_fun _ _ Lr)|].
    split; [split; reflexivity|]. split; [|apply SCarry, SPub, Pub].
    split; [now apply nth_error_In in Lr|]. split.
    + unfold cbdom. cbn [incoming_of]. rewrite Ie. exists fn, lifted, tgt. subst count. auto.
    + unfold owned_signature in Od. destruct (returns dr) as [t| |]; [now exists t|discriminate|discriminate].
  - rewrite !andb_true_iff in Row. destruct Row as [[Pa Pub] Row].
    destruct fif as [[[count tp] tr]|]; [|discriminate].
    destruct (own pc) as [[count' phi]|]; [|discriminate].
    rewrite andb_true_iff in Row. destruct Row as [Cn Row]. apply Nat.eqb_eq in Cn. subst count'.
    destruct (nth_error (CallGraph.functions g') phi) as [[dph eph]|] eqn:Lp; [|discriminate].
    rewrite andb_true_iff in Row. destruct Row as [Fe Oe].
    apply formals_eqb_spec in Fe. apply owned_eqb_spec in Oe.
    destruct Fc as [fn [lifted [tgt [Inc [Lf [Pl [Rl It]]]]]]]. rewrite Inc.
    cbn [dispatch_node node_step]. rewrite Pub. right; right.
    split; [reflexivity|]. split; [reflexivity|]. cbn [doing]. apply PCompute. cbn [rtop].
    split; [reflexivity|]. split; [exact (forward_plain _ _ Pa)|].
    exists lifted, tgt, dph, eph. split; [exact Lf|]. split; [exact Lp|].
    split; [split; congruence|]. split; [|apply SPub, Pub].
    split; [now apply nth_error_In in Lf|]. split.
    + destruct dst; try discriminate Pub; unfold cbdom; cbn [incoming_of]; now rewrite It.
    + destruct dst; try discriminate Pub; exact Logic.I.
Qed.
End Inst.

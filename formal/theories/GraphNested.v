From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphCall GraphForward.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Soundness.
Import ListNotations Core1 Core2.

(* Extra pending loans can only deny an authorization; when the place is
   clear of them, the result is unchanged. *)
Lemma authorize_protect I C X i a p via :
  authorize I C i a = Some (p,via) -> clear_of i p X = true ->
  authorize I (protect C X) i a = Some (p,via).
Proof.
  intros Auth Clear. destruct (Core2Soundness.authorize_parts _ _ _ _ _ _ Auth) as [Raw Pend].
  unfold authorize. cbn [granted pending protect]. rewrite Raw, clear_app, Clear, Pend. reflexivity.
Qed.

Lemma reserve_protect I C X first seen ps args L gs :
  reserve I C first seen ps args = Some (L,gs) ->
  (forall g, In (Some g) gs -> clear_of (borrow_intent (grant_mode g)) (target g) X = true) ->
  reserve I (protect C X) first seen ps args = Some (L,gs).
Proof.
  revert first seen args L gs.
  induction ps as [|[pm t] ps IH]; intros first seen [|arg args] L gs Plan Clear;
    cbn [reserve] in Plan |- *; try discriminate; [exact Plan|].
  destruct (loan_mode pm) as [m|]; destruct arg as [src|loc|v|e]; try discriminate.
  { destruct (authorize I C (borrow_intent m) src) as [[p via]|] eqn:Auth; [|discriminate].
    destruct (clear_of (borrow_intent m) p seen) eqn:Seen; [|discriminate].
    destruct (reserve I C false ((m,p)::seen) ps args) as [[locks rest]|] eqn:R; [|discriminate].
    injection Plan as <- <-.
    rewrite (authorize_protect _ _ _ _ _ _ _ Auth (Clear (lend_grant m p via) (or_introl eq_refl))).
    rewrite Seen, (IH _ _ _ _ _ R (fun g In => Clear g (or_intror In))). reflexivity. }
  all: destruct (reserve I C false seen ps args) as [[locks rest]|] eqn:R; try discriminate;
    injection Plan as <- <-;
    rewrite (IH _ _ _ _ _ R (fun g In => Clear g (or_intror In))); reflexivity.
Qed.

Lemma inputs_protect F C d gs X :
  inputs_ok F C d gs -> Forall (fun guard => fst (snd guard) < length F) X ->
  (forall n pm t m g, nth_error (parameters d) n = Some (pm,t) -> loan_mode pm = Some m ->
     nth_error gs n = Some (Some g) -> clear_of (borrow_intent m) (target g) X = true) ->
  inputs_ok F (protect C X) d gs.
Proof.
  intros [Bounded [Pending Params]] B Clear. split; [exact Bounded|]. split.
  - cbn [pending protect]. now apply Forall_app.
  - intros n pm t m Formal Mode. destruct (Params n pm t m Formal Mode) as [g [via [Gn [Gm [Auth R]]]]].
    exists g, via. repeat split; try assumption.
    change (callee_scope (protect C X) gs) with (protect (callee_scope C gs) X).
    exact (authorize_protect _ _ _ _ _ _ _ Auth (Clear n pm t m g Formal Mode Gn)).
Qed.

(* Reservation only inspects the lends; an owned argument's contents do
   not matter, so the symbolic plan runs over a placeholder copy. *)
Definition plain (a : argument) :=
  match a with TakeExpr _ => TakeLiteral (int_val 0) | _ => a end.

Lemma reserve_plain I C first seen ps args :
  reserve I C first seen ps (map plain args) = reserve I C first seen ps args.
Proof.
  revert first seen args. induction ps as [|[pm t] ps IH]; intros first seen [|a args];
    try reflexivity. cbn [map reserve].
  destruct (loan_mode pm) as [m|]; destruct a as [acc|q|v|e]; cbn [plain]; rewrite ?IH;
    try reflexivity.
  destruct (authorize I C (borrow_intent m) acc) as [[p via]|]; [|reflexivity].
  destruct (clear_of (borrow_intent m) p seen); [|reflexivity]. now rewrite IH.
Qed.

Lemma scope_ext (A B : scope) : granted A = granted B -> pending A = pending B -> A = B.
Proof. destruct A, B. cbn. now intros -> ->. Qed.

(* Each pending call contributes one layer of loans. Keeping the layers
   apart makes the frame of a nested call definitionally the protected
   frame of its caller. *)
Fixpoint pend (C : scope) (Ys : list loans) : loans :=
  match Ys with [] => pending C | Y :: r => Y ++ pend C r end.
Definition scopeL C Ys := Scope (granted C) (pend C Ys).
Definition layers I C (Ss : list (list (mode * src))) := map (realL I C) Ss.

Lemma scopeL_layers I C Ss : scopeL C (layers I C Ss) = protect C (realL I C (concat Ss)).
Proof.
  apply scope_ext; [reflexivity|]. cbn [scopeL protect pending].
  induction Ss as [|L Ss IH]; [reflexivity|]. cbn [layers map pend concat].
  unfold layers in IH. rewrite IH. unfold realL. now rewrite map_app, app_assoc.
Qed.

Definition pend_ok (Ss : list (list (mode * src))) gsym :=
  forallb (fun x => forallb (compat_src x) (concat Ss)) (somes gsym).
Definition bounded (G : facts) (Ss : list (list (mode * src))) :=
  forallb (fun y => match snd y with Loc q => Nat.ltb (fst q) (length G) | Par _ _ => true end)
    (concat Ss).
Definition ready d0 Ss d gsym G :=
  aligned2 d0 G (parameters d) gsym && pend_ok Ss gsym && bounded G Ss.

(* Outside any call only the node's own atom runs. Under pending lends,
   owned arguments are literals or moves of locals clear of them. *)
Definition atom_in d0 (Ss : list (list (mode * src))) G a :=
  match Ss with [] => sym_atom d0 G a | _ => arg_atom2 d0 (concat Ss) G a end.
Definition atomK d0 Ss G a (K : ty -> facts -> bool) :=
  match atom_in d0 Ss G a with Some (t,G') => K t G' | None => false end.

Fixpoint args_with (ev : facts -> expression -> (ty -> facts -> bool) -> bool) d0 Ss
    (ps : formals) (args : list argument) (G : facts) (fin : facts -> bool) {struct args} : bool :=
  match ps, args with
  | [], [] => fin G
  | (ByTake,t) :: ps', a :: args' =>
      match a with
      | TakeExpr e => ev G e (fun u G' => shape_eqb u t && args_with ev d0 Ss ps' args' G' fin)
      | TakeMove q => atomK d0 Ss G (Move q) (fun u G' => shape_eqb u t && args_with ev d0 Ss ps' args' G' fin)
      | TakeLiteral v => atomK d0 Ss G (Lit v) (fun u G' => shape_eqb u t && args_with ev d0 Ss ps' args' G' fin)
      | Lend _ => false
      end
  | (_,t) :: ps', Lend _ :: args' => args_with ev d0 Ss ps' args' G fin
  | _, _ => false
  end.

Fixpoint eval_ok (g : CallGraph.program) d0 (Ss : list (list (mode * src))) (G : facts)
    (e : expression) (K : ty -> facts -> bool) {struct e} : bool :=
  match e with
  | Atom a => atomK d0 Ss G a K
  | Call fn args =>
      match nth_error (CallGraph.functions g) fn with
      | Some (d,_) =>
          match returns d with
          | Owned tr =>
              match sym_reserve2 d0 true [] (parameters d) (map plain args) with
              | Some (L,gsym) =>
                  ready d0 Ss d gsym G &&
                  args_with (fun G' e' K' => eval_ok g d0 (L :: Ss) G' e' K') d0 (L :: Ss)
                    (parameters d) args G (fun G' => ready d0 Ss d gsym G' && K tr G')
              | None => false
              end
          | _ => false
          end
      | None => false
      end
  end.

Lemma in_somes {A} (l : list (option A)) x : In (Some x) l -> In x (somes l).
Proof. induction l as [|[y|] l IH]; cbn; intuition congruence. Qed.

Lemma realG_entry I C gs g : In (Some g) (realG I C gs) ->
  exists x, In (Some x) gs /\ g = rgrant I C x.
Proof.
  unfold realG. intro H. apply in_map_iff in H as [[x|] [E Hx]]; [|discriminate].
  injection E as <-. eauto.
Qed.

Section Nested.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Let I := callee_layout (length P) d0.
Let C := callee_scope c gs0.

Lemma pend_clear Ss gsym x : Forall (fun y => valid d0 y = true) (concat Ss) ->
  valid d0 x = true -> In x (somes gsym) -> pend_ok Ss gsym = true ->
  clear_of (borrow_intent (fst x)) (rplace I C (snd x)) (realL I C (concat Ss)) = true.
Proof.
  intros Vs Vx Inx Ok. unfold pend_ok in Ok. rewrite forallb_forall in Ok.
  specialize (Ok x Inx). rewrite forallb_forall in Ok.
  apply clear_each. intros y Iny. unfold realL in Iny. apply in_map_iff in Iny as [y' [<- In']].
  exact (compat_real P c d0 gs0 Inputs Disjoint x y' Vx
    (proj1 (Forall_forall _ _) Vs _ In') (Ok _ In')).
Qed.

Lemma bounded_real G Ss : Forall (fun y => valid d0 y = true) (concat Ss) -> bounded G Ss = true ->
  Forall (fun guard => fst (snd guard) < length (P ++ G)) (realL I C (concat Ss)).
Proof.
  intros Vs B. unfold bounded in B. rewrite forallb_forall in B.
  apply Forall_forall. intros guard Ing. unfold realL in Ing.
  apply in_map_iff in Ing as [[m s] [<- Iny]]. specialize (B _ Iny).
  pose proof (proj1 (Forall_forall _ _) Vs _ Iny) as V. cbn [snd fst] in *. rewrite length_app.
  destruct s as [q|n fs].
  - apply Nat.ltb_lt in B. destruct q. cbn in *. lia.
  - destruct (par_place P c d0 gs0 Inputs m n fs V) as [g [_ [Pl [_ [Below _]]]]].
    fold I C in Pl. rewrite Pl. destruct (target g). cbn in *. lia.
Qed.

Theorem nested_reserve Ss d args L gsym G :
  Forall (fun y => valid d0 y = true) (concat Ss) ->
  sym_reserve2 d0 true [] (parameters d) (map plain args) = Some (L,gsym) ->
  ready d0 Ss d gsym G = true ->
  reserve I (scopeL C (layers I C Ss)) true [] (parameters d) args =
    Some (realL I C L, realG I C gsym) /\ Forall (fun y => valid d0 y = true) L.
Proof.
  intros Vs Plan Ready. unfold ready in Ready. rewrite !andb_true_iff in Ready.
  destruct Ready as [[Al Ok] _].
  destruct (reserve_real P c d0 gs0 Inputs Disjoint true [] (parameters d) (map plain args) L gsym
    (Forall_nil _) Plan) as [R Lv]. rewrite reserve_plain in R.
  split; [|exact Lv]. rewrite scopeL_layers. apply reserve_protect; [exact R|].
  intros g Ing. destruct (realG_entry _ _ _ _ Ing) as [[m s] [Inx ->]].
  destruct (aligned2_in _ _ _ _ _ _ Al Inx) as [V _].
  exact (pend_clear Ss gsym (m,s) Vs V (in_somes _ _ Inx) Ok).
Qed.

Theorem nested_inputs Ss d gsym G :
  Forall (fun y => valid d0 y = true) (concat Ss) -> ready d0 Ss d gsym G = true ->
  disjoint_grants (realG I C gsym) ->
  inputs_ok (P ++ G) (scopeL C (layers I C Ss)) d (realG I C gsym).
Proof.
  intros Vs Ready Dis. unfold ready in Ready. rewrite !andb_true_iff in Ready.
  destruct Ready as [[Al Ok] B]. rewrite scopeL_layers.
  apply inputs_protect.
  - exact (sym_inputs2_sound P c d0 gs0 Inputs d G gsym Dis Al).
  - exact (bounded_real G Ss Vs B).
  - intros n pm t m g Formal Mode Gn.
    destruct (aligned2_spec _ _ _ _ _ _ _ _ Al Formal Mode) as [s [Sn [V _]]].
    unfold realG in Gn. rewrite nth_error_map, Sn in Gn. injection Gn as <-.
    exact (pend_clear Ss gsym (m,s) Vs V (in_somes _ _ (nth_error_In _ _ Sn)) Ok).
Qed.

Theorem nested_atom Ss G a t G' :
  Forall (fun y => valid d0 y = true) (concat Ss) -> atom_in d0 Ss G a = Some (t,G') ->
  atom_type I (scopeL C (layers I C Ss)) P G a t G'.
Proof.
  intros Vs Atom. destruct Ss as [|L Ss].
  - exact (sym_atom_sound P c d0 gs0 G a t G' Inputs Atom).
  - rewrite scopeL_layers. exact (arg_atom2_sound P c d0 gs0 Inputs _ G a t G' Vs Atom).
Qed.
End Nested.

Import Effects Modular.

Definition node4_ok g d0 rows give (r : row) :=
  let '(pc,G) := r in
  match code g pc with
  | Some (Eval e k) => public_sink k && eval_ok g d0 [] G e (fun t G' => sinkG give d0 rows k t G')
  | _ => false
  end.

Lemma valid_app d0 (A B : list (mode * src)) :
  Forall (fun y => valid d0 y = true) (A ++ B) <->
  Forall (fun y => valid d0 y = true) A /\ Forall (fun y => valid d0 y = true) B.
Proof. split; [apply Forall_app|intros [X Y]; now apply Forall_app]. Qed.

Section Frame4.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool).

Definition I4 := callee_layout (length P) d0.
Definition C4 := callee_scope c gs0.
Definition frameL Ss := CallGraph.Frame I4 (scopeL C4 (layers I4 C4 Ss)) [] Live.empty.
Definition finK Ss d gsym tr (K : ty -> facts -> bool) :=
  fun G' => ready d0 Ss d gsym G' && K tr G'.
Definition VS (Ss : list (list (mode * src))) := Forall (fun y => valid d0 y = true) (concat Ss).

(* The chain of calls whose arguments are still being evaluated, with
   the boolean continuation the checker used for each. *)
Inductive ctx : list (list (mode * src)) -> sink -> (ty -> facts -> bool) -> Prop :=
| CTop k : ctx [] k (fun t G => sinkG give d0 rows k t G)
| CArg Ss k K d entry tr L gsym done t ps args slots :
    ctx Ss k K -> In (d,entry) (CallGraph.functions g) -> returns d = Owned tr ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG I4 C4 gsym) ->
    ctx (L :: Ss) (Argument d entry ps args slots (realG I4 C4 gsym) (scopeL C4 (layers I4 C4 Ss)) k)
      (fun u G => shape_eqb u t &&
         args_with (fun G' e' K' => eval_ok g d0 (L :: Ss) G' e' K') d0 (L :: Ss) ps args G
           (finK Ss d gsym tr K)).

Inductive inv4 : pred :=
| QAt pc G : In (pc,G) rows -> inv4 (State (frameL []) stack (CallGraph.At pc)) (P ++ G)
| QCompute Ss e k K G : ctx Ss k K -> VS Ss -> eval_ok g d0 Ss G e K = true ->
    inv4 (State (frameL Ss) stack (CallGraph.Compute e k)) (P ++ G)
| QDeliver Ss v k K G : ctx Ss k K -> VS Ss -> K (shape v) G = true ->
    inv4 (State (frameL Ss) stack (CallGraph.Deliver v k)) (P ++ G)
| QReturn v G : give (shape v) G = true ->
    inv4 (State (frameL []) stack (CallGraph.Unwind (Return v) [])) (P ++ G)
| QGather Ss k K d entry tr L gsym done ps args slots G :
    ctx Ss k K -> VS Ss -> In (d,entry) (CallGraph.functions g) -> returns d = Owned tr ->
    done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG I4 C4 gsym) ->
    args_with (fun G' e' K' => eval_ok g d0 (L :: Ss) G' e' K') d0 (L :: Ss) ps args G
      (finK Ss d gsym tr K) = true ->
    inv4 (State (frameL (L :: Ss)) stack
      (Gather d entry ps args slots (realG I4 C4 gsym) (scopeL C4 (layers I4 C4 Ss)) k)) (P ++ G).
End Frame4.

Definition settled (k : sink) :=
  match k with Ignore _ | Store _ _ | Test _ _ | Give | Argument _ _ _ _ _ _ _ _ => True | _ => False end.

Lemma ctx_settled g d0 rows P c gs0 give Ss k K t G :
  ctx g d0 rows P c gs0 give Ss k K -> K t G = true -> settled k.
Proof.
  intros Ctx Kt. destruct Ctx; [|exact Logic.I].
  destruct k; cbn [sinkG sink_ok] in Kt; try discriminate; exact Logic.I.
Qed.

Section Stable4.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool) (post : spec) (exit : pred).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Hypothesis Nodes : forallb (node4_ok g d0 rows give) rows = true.
Hypothesis RetH : forall v G X, give (shape v) G = true ->
  checks post (route g disj exit X (return_step (frameL d0 P c gs0 []) stack (Return v)) (P ++ G))
    (return_step (frameL d0 P c gs0 []) stack (Return v)) (P ++ G).

Abbreviation J := (inv4 g d0 rows P c gs0 stack give).
Abbreviation FR := (frameL d0 P c gs0).
Abbreviation I := (I4 d0 P).
Abbreviation C := (C4 c gs0).
Abbreviation SC Ss := (scopeL (C4 c gs0) (layers (I4 d0 P) (C4 c gs0) Ss)).

Theorem frame4_stable : stable g disj post exit J.
Proof.
  intros k F Inv. unfold obligation.
  destruct Inv as [pc G In|Ss e k K G Ctx Vs Ev|Ss v k K G Ctx Vs Kv|v G Gv
    |Ss k K d entry tr L gsym done ps args slots G Ctx Vs InF Ret Done Slots Lv Dis Args].
  - pose proof (proj1 (forallb_forall _ _) Nodes _ In) as Node. cbn [node4_ok] in Node.
    destruct (code g pc) as [op|] eqn:Code; [|discriminate]. destruct op; try discriminate.
    apply andb_true_iff in Node as [Public Ev].
    assert (Step : decode g (State (FR []) stack (CallGraph.At pc)) =
      Next (State (FR []) stack (CallGraph.Compute e dst))).
    { unfold decode. cbn [here callers doing]. rewrite Code.
      cbn [dispatch_node node_step]. now rewrite Public. }
    rewrite Step. cbn [route checks].
    exact (QCompute g d0 rows P c gs0 stack give [] e dst _ G
      (CTop g d0 rows P c gs0 give dst) (Forall_nil _) Ev).
  - destruct e as [a|fn args].
    + cbn [eval_ok] in Ev. unfold atomK in Ev.
      destruct (atom_in d0 Ss G a) as [[t G']|] eqn:A; [|discriminate].
      change (decode g (State (FR Ss) stack (CallGraph.Compute (Atom a) k))) with
        (ReadAtom I (SC Ss) a (fun v => State (FR Ss) stack (CallGraph.Deliver v k))).
      cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (nested_atom P c d0 gs0 Inputs Ss G a t G' Vs A)|].
      intros v Sv _. apply (QDeliver g d0 rows P c gs0 stack give Ss v k K G' Ctx Vs).
      now rewrite Sv.
    + cbn [eval_ok] in Ev.
      destruct (nth_error (CallGraph.functions g) fn) as [[d entry]|] eqn:Fn; [|discriminate].
      destruct (returns d) as [tr| |] eqn:Ret; [|discriminate|discriminate].
      destruct (sym_reserve2 d0 true [] (parameters d) (map plain args)) as [[L gsym]|] eqn:Plan;
        [|discriminate].
      apply andb_true_iff in Ev as [Ready Args].
      destruct (nested_reserve P c d0 gs0 Inputs Disjoint Ss d args L gsym G Vs Plan Ready) as [R Lv].
      change (reserve I (SC Ss) true [] (parameters d) args =
        Some (realL I C L, realG I C gsym)) in R.
      pose proof (reserve_disjoint _ _ _ _ _ _ _ _ R) as Dis.
      change (decode g (State (FR Ss) stack (CallGraph.Compute (Call fn args) k))) with
        (match nth_error (CallGraph.functions g) fn with
         | None => Bad
         | Some (d,entry) =>
             match reserve I (SC Ss) true [] (parameters d) args with
             | None => Bad
             | Some (L,gs) => Reserve (SC Ss) d gs (State (rescope (FR Ss) (protect (SC Ss) L)) stack
                                (Gather d entry (parameters d) args [] gs (SC Ss) k))
             end
         end).
      rewrite Fn, R. cbn [route checks].
      split; [exact (nested_inputs P c d0 gs0 Inputs Disjoint Ss d gsym G Vs Ready Dis)|].
      exact (QGather g d0 rows P c gs0 stack give Ss k K d entry tr L gsym [] (parameters d) args [] G
        Ctx Vs (nth_error_In _ _ Fn) Ret eq_refl (Forall2_nil _) Lv Dis Args).
  - destruct Ctx as [k0|Ss0 k0 K0 d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis].
    + change (decode g (State (FR []) stack (CallGraph.Deliver v k0))) with
        (deliver_step (FR []) stack v k0).
      destruct k0; cbn [sinkG sink_ok] in Kv; try discriminate; cbn [deliver_step route checks].
      * apply QAt. now apply present_in.
      * destruct (sym_write d0 G a (shape v)) as [G'|] eqn:W; [|discriminate].
        exists P, G, G'. split; [reflexivity|]. split; [reflexivity|].
        split; [exact (sym_write_sound _ _ _ _ _ _ _ _ Inputs W)|].
        apply QAt. now apply present_in.
      * apply andb_true_iff in Kv as [Kv No]. apply andb_true_iff in Kv as [Int Yes].
        destruct v as [z|u|l r]; try discriminate. cbn [route checks].
        destruct (Z.eqb z 0); apply QAt; now apply present_in.
      * now apply QReturn.
    + change (decode g (State (FR (L :: Ss0)) stack (CallGraph.Deliver v
        (Argument d entry ps args slots (realG I C gsym) (SC Ss0) k0)))) with
        (deliver_step (FR (L :: Ss0)) stack v
          (Argument d entry ps args slots (realG I C gsym) (SC Ss0) k0)).
      cbn [deliver_step route checks].
      apply andb_true_iff in Kv as [U Args]. apply shape_eqb_spec in U.
      unfold VS in Vs. cbn [concat] in Vs. apply valid_app in Vs as [_ Vs0].
      apply (QGather g d0 rows P c gs0 stack give Ss0 k0 K0 d entry tr L gsym (done ++ [(ByTake,t)])
        ps args (slots ++ [occupied v]) G Ctx Vs0 InF Ret); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        subst t. apply Soundness.filled_matches.
  - change (decode g (State (FR []) stack (CallGraph.Unwind (Return v) []))) with
      (return_step (FR []) stack (Return v)).
    exact (RetH v G J Gv).
  - change (decode g (State (FR (L :: Ss)) stack
      (Gather d entry ps args slots (realG I C gsym) (SC Ss) k))) with
      (gather_step (FR (L :: Ss)) stack d entry ps args slots (realG I C gsym) (SC Ss) k).
    assert (VL : VS d0 (L :: Ss)).
    { unfold VS in *. cbn [concat]. apply valid_app. split; assumption. }
    destruct ps as [|[[] t] ps], args as [|a args]; try (cbn [args_with] in Args; discriminate).
    + cbn [args_with] in Args. unfold finK in Args. apply andb_true_iff in Args as [Ready Kt].
      rewrite app_nil_r in Done.
      pose proof (nested_inputs P c d0 gs0 Inputs Disjoint Ss d gsym G Vs Ready Dis) as Inp.
      assert (Back : sub (result_at (P ++ G)
          (Saved (rescope (FR (L :: Ss)) (SC Ss)) d (realG I C gsym) k) stack) J).
      { intros k' F' R. destruct R as [t' v R Sv|m t' o n fs q c' R|t3 o3 n3 ns3 u3 v3 x3 q3 c3 R];
          cbn [signature] in R; [|congruence|congruence].
        rewrite Ret in R. injection R as <-.
        apply (QDeliver g d0 rows P c gs0 stack give Ss v k K G Ctx Vs). now rewrite Sv. }
      pose proof (ctx_settled _ _ _ _ _ _ _ _ _ _ tr G Ctx Kt) as Kind.
      destruct k; try contradiction; cbn [gather_step]; rewrite Ret; cbn [route checks];
        (split; [exact Inp|]);
        (split; [unfold valid_origin; rewrite Ret; exact Logic.I|]);
        (split; [rewrite <- Done; exact Slots|]);
        eexists entry, (Saved _ d _ _), stack;
        (split; [exact InF|]); (split; [exact Dis|]);
        (split; [exact Inp|]);
        (split; [reflexivity|]); (split; [reflexivity|]); (split; [reflexivity|]);
        (split; [reflexivity|]); (split; [unfold compatible; cbn [signature]; now rewrite Ret|]);
        exact Back.
    + destruct a as [acc|q|v|e]; cbn [args_with] in Args; try discriminate.
      cbn [gather_step route checks].
      apply (QGather g d0 rows P c gs0 stack give Ss k K d entry tr L gsym (done ++ [(ByBorrow,t)])
        ps args (slots ++ [empty_cells t]) G Ctx Vs InF Ret); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        apply Soundness.blank_matches.
    + destruct a as [acc|q|v|e]; cbn [args_with] in Args; try discriminate.
      cbn [gather_step route checks].
      apply (QGather g d0 rows P c gs0 stack give Ss k K d entry tr L gsym (done ++ [(ByMut,t)])
        ps args (slots ++ [empty_cells t]) G Ctx Vs InF Ret); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        apply Soundness.blank_matches.
    + destruct a as [acc|q|v|e]; cbn [args_with] in Args; try discriminate;
        cbn [gather_step owned_argument route checks].
      * exact (QCompute g d0 rows P c gs0 stack give (L :: Ss) (Atom (Move q)) _ _ G
          (CArg g d0 rows P c gs0 give Ss k K d entry tr L gsym done t ps args slots
             Ctx InF Ret Done Slots Lv Dis) VL Args).
      * exact (QCompute g d0 rows P c gs0 stack give (L :: Ss) (Atom (Lit v)) _ _ G
          (CArg g d0 rows P c gs0 give Ss k K d entry tr L gsym done t ps args slots
             Ctx InF Ret Done Slots Lv Dis) VL Args).
      * exact (QCompute g d0 rows P c gs0 stack give (L :: Ss) e _ _ G
          (CArg g d0 rows P c gs0 give Ss k K d entry tr L gsym done t ps args slots
             Ctx InF Ret Done Slots Lv Dis) VL Args).
Qed.
End Stable4.

Definition validate4_fn g d entry rows :=
  present rows entry (Core2Typing.entry_facts d) && forallb (node4_ok g d rows (give3_fn d)) rows.

Theorem validated4_fn g d entry rows :
  validate4_fn g d entry rows = true -> function_ok g disj d entry.
Proof.
  intros V P c gs s tail Disj Inputs Sig _ _. apply andb_true_iff in V as [Entry Nodes].
  exists (inv4 g d rows P c gs (s::tail) (give3_fn d)). split.
  - exact (QAt g d rows P c gs (s::tail) (give3_fn d) entry _ (present_in _ _ _ Entry)).
  - apply frame4_stable; [exact Inputs|exact Disj|exact Nodes|].
    intros v G X Give. unfold give3_fn in Give.
    destruct (returns d) as [u| |] eqn:Ret; [|discriminate|discriminate]. apply shape_eqb_spec in Give.
    cbn [return_step]. rewrite Sig, Ret, Give, shape_eqb_refl. cbn [route checks].
    split; [cbn; rewrite length_app; lia|].
    replace (firstn (bottom (layout_of (frameL d P c gs []))) (P ++ G)) with P.
    + apply (ByValue P s tail u v); [now rewrite Sig|exact Give].
    + cbn. now rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r, firstn_all.
Qed.

Definition validate4 (g : CallGraph.program) (evidence : list (list row)) pc F0 main_rows t0 G0 :=
  Nat.eqb (length evidence) (length (CallGraph.functions g)) &&
  forallb (fun x => let '((d,entry),rows) := x in validate4_fn g d entry rows)
    (combine (CallGraph.functions g) evidence) &&
  present main_rows pc F0 &&
  forallb (node4_ok g (main_d t0) main_rows (give3_main t0 G0)) main_rows.

Theorem validated4_certified g evidence pc F0 main_rows t0 G0 :
  validate4 g evidence pc F0 main_rows t0 G0 = true ->
  certified g (spec_of t0 G0) pc F0.
Proof.
  unfold validate4. intro V. rewrite !andb_true_iff in V.
  destruct V as [[[Len Fns] Entry] Nodes]. apply Nat.eqb_eq in Len.
  apply Modular.link with (D:=disj).
  - intros d entry In.
    destruct (in_combine_left _ _ _ In (eq_sym Len)) as [rows Hr].
    pose proof (proj1 (forallb_forall _ _) Fns _ Hr) as V. cbn in V.
    exact (validated4_fn g d entry rows V).
  - exists (inv4 g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0)). split.
    + exact (QAt g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0) pc F0
        (present_in _ _ _ Entry)).
    + apply frame4_stable; [apply main_inputs|intros [|i] ? ? ? _ E; discriminate|exact Nodes|].
      intros v G X Give. apply andb_true_iff in Give as [St Fa].
      apply shape_eqb_spec in St. apply facts_eqb_spec in Fa.
      cbn [return_step route checks]. split; [exact St|exact Fa].
Qed.

Module Controls.
(* put lends two integers mutably and takes a third: it stores the owned
   value through its second parameter and returns the first. get reads
   through one shared lend. main calls put(mut y, mut x, get(&w)). *)
Definition put := CallCases.descriptor [(ByMut,int_ty);(ByMut,int_ty);(ByTake,int_ty)] (Owned int_ty).
Definition get := CallCases.descriptor [(ByBorrow,int_ty)] (Owned int_ty).
Definition x : place := (0,[]).
Definition y : place := (1,[]).
Definition z : place := (2,[]).
Definition body (w : place) := [
  CallGraph.Eval (Atom (Lit (int_val 5))) (Store (Owner x) 1);
  CallGraph.Eval (Atom (Lit (int_val 6))) (Store (Owner y) 2);
  CallGraph.Eval (Call 0 [Lend (Owner y); Lend (Owner x); TakeExpr (Call 1 [Lend (Owner w)])])
    (Store (Owner z) 3);
  CallGraph.Eval (Atom (CopyInt (Owner x))) Give;
  CallGraph.Eval (Atom (CopyInt (Owner (2,[])))) (Store (Via 1 []) 5);
  CallGraph.Eval (Atom (CopyInt (Via 0 []))) Give;
  CallGraph.Eval (Atom (CopyInt (Via 0 []))) Give].
Definition graph_with w :=
  CallGraph.Program [(put,4);(get,6)] (nth_error (body w)) (fun _ => None).
Definition graph := graph_with y.
Definition evidence : list (list row) :=
  [[(4,Core2Typing.entry_facts put);(5,Core2Typing.entry_facts put)];
   [(6,Core2Typing.entry_facts get)]].
Definition main_rows : list row :=
  [(0,[Int false;Int false;Int false]);(1,[Int true;Int false;Int false]);
   (2,[Int true;Int true;Int false]);(3,[Int true;Int true;Int true])].
Definition check g :=
  validate4 g evidence 0 [Int false;Int false;Int false] main_rows int_ty [Int true;Int true;Int true].

Example accepted : check graph = true.
Proof. reflexivity. Qed.

Theorem certified_graph :
  certified graph (spec_of int_ty [Int true;Int true;Int true]) 0 [Int false;Int false;Int false].
Proof. exact (validated4_certified _ _ _ _ _ _ _ accepted). Qed.

(* get reads y (6), put stores it into x and returns y. *)
Example runs : CallCases.run graph CallCases.never
    [empty_cells int_ty; empty_cells int_ty; empty_cells int_ty] =
  Some (Done (int_val 6) [occupied (int_val 6); occupied (int_val 6); occupied (int_val 6)] []).
Proof. reflexivity. Qed.

(* Identical tables. While put's arguments are evaluated, its first lend
   (y) is pending as shared and its second (x) as exclusive. The nested
   call may read y but not x. *)
Example pending_boundary : check (graph_with y) = true /\ check (graph_with x) = false.
Proof. split; reflexivity. Qed.

(* The slice-2b validator rejects this graph: it allows no owned
   expression arguments. *)
Example needs_nesting :
  validate3 graph evidence 0 [Int false;Int false;Int false] main_rows int_ty [Int true;Int true;Int true]
    = false.
Proof. reflexivity. Qed.
End Controls.

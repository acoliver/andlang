From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix
  GraphCheck GraphCall GraphForward GraphNested GraphScope.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Soundness Exit.
Import ListNotations Core1 Core2.

(* Decidable equality for the evidence rows. *)
Fixpoint list_eqb {A} (e : A -> A -> bool) (x y : list A) : bool :=
  match x, y with
  | [], [] => true
  | a :: x', b :: y' => e a b && list_eqb e x' y'
  | _, _ => false
  end.
Lemma list_eqb_spec {A} (e : A -> A -> bool) (He : forall a b, e a b = true -> a = b) x y :
  list_eqb e x y = true -> x = y.
Proof.
  revert y. induction x as [|a x IH]; intros [|b y] H; cbn in H; try discriminate; [reflexivity|].
  apply andb_true_iff in H as [Ab Xy]. now rewrite (He _ _ Ab), (IH _ Xy).
Qed.
Definition field_eqb (a b : field) := match a, b with Fst, Fst | Snd, Snd => true | _, _ => false end.
Lemma field_eqb_spec a b : field_eqb a b = true -> a = b.
Proof. destruct a, b; cbn; congruence. Qed.
Definition path_eqb := list_eqb field_eqb.
Lemma path_eqb_spec x y : path_eqb x y = true -> x = y.
Proof. apply list_eqb_spec, field_eqb_spec. Qed.
Definition src_eqb (a b : src) :=
  match a, b with
  | Loc (n,fs), Loc (n',fs') | Par n fs, Par n' fs' => Nat.eqb n n' && path_eqb fs fs'
  | _, _ => false
  end.
Lemma src_eqb_spec a b : src_eqb a b = true -> a = b.
Proof.
  destruct a as [[n fs]|n fs], b as [[n' fs']|n' fs']; cbn; try discriminate;
    intro H; apply andb_true_iff in H as [N Fs]; apply Nat.eqb_eq in N; apply path_eqb_spec in Fs;
    now subst.
Qed.
Lemma mode_eqb_spec a b : mode_eqb a b = true -> a = b.
Proof. destruct a, b; cbn; congruence. Qed.
Definition ms_eqb (x y : mode * src) := mode_eqb (fst x) (fst y) && src_eqb (snd x) (snd y).
Lemma ms_eqb_spec x y : ms_eqb x y = true -> x = y.
Proof.
  destruct x, y. unfold ms_eqb. cbn. intro H. apply andb_true_iff in H as [M S].
  now rewrite (mode_eqb_spec _ _ M), (src_eqb_spec _ _ S).
Qed.
Definition chain_eqb (a b : chain) := list_eqb Nat.eqb (kids a) (kids b) && src_eqb (root a) (root b).
Lemma chain_eqb_spec a b : chain_eqb a b = true -> a = b.
Proof.
  destruct a, b. unfold chain_eqb. cbn. intro H. apply andb_true_iff in H as [K R].
  apply (list_eqb_spec _ (fun x y E => proj1 (Nat.eqb_eq x y) E)) in K.
  now rewrite K, (src_eqb_spec _ _ R).
Qed.
Definition boundary_eqb (a b : Exit.boundary) :=
  match a, b with
  | Exit.Block, Exit.Block => true
  | Exit.Iter h x, Exit.Iter h' x' => Nat.eqb h h' && Nat.eqb x x'
  | _, _ => false
  end.
Lemma boundary_eqb_spec a b : boundary_eqb a b = true -> a = b.
Proof.
  destruct a, b; cbn; try discriminate; [reflexivity|].
  intro H. apply andb_true_iff in H as [A B]. apply Nat.eqb_eq in A, B. now subst.
Qed.
Definition level_eqb (a b : level) :=
  match a, b with
  | LOpen x, LOpen y => boundary_eqb x y
  | LChild m s ch fp, LChild m' s' ch' fp' =>
      mode_eqb m m' && src_eqb s s' && chain_eqb ch ch' && list_eqb ms_eqb fp fp'
  | LHidden, LHidden => true
  | _, _ => false
  end.
Lemma level_eqb_spec a b : level_eqb a b = true -> a = b.
Proof.
  destruct a, b; cbn; try discriminate; [|intro H|reflexivity].
  - intro H. now rewrite (boundary_eqb_spec _ _ H).
  - rewrite !andb_true_iff in H. destruct H as [[[M S] Ch] Fp].
    rewrite (mode_eqb_spec _ _ M), (src_eqb_spec _ _ S), (chain_eqb_spec _ _ Ch).
    now rewrite (list_eqb_spec _ ms_eqb_spec _ _ Fp).
Qed.

Definition row5 := (nat * facts * list level)%type.
Definition present5 (rows : list row5) q G ls :=
  existsb (fun r => Nat.eqb (fst (fst r)) q && facts_eqb (snd (fst r)) G && list_eqb level_eqb (snd r) ls)
    rows.
Lemma present5_in rows q G ls : present5 rows q G ls = true -> In (q,G,ls) rows.
Proof.
  unfold present5. rewrite existsb_exists. intros [[[q' G'] ls'] [In Eq]].
  rewrite !andb_true_iff in Eq. destruct Eq as [[Hq HG] Hl]. cbn in *.
  apply Nat.eqb_eq in Hq. apply facts_eqb_spec in HG. apply (list_eqb_spec _ level_eqb_spec) in Hl.
  now subst.
Qed.

Definition same_rootb (s r : src) :=
  match s, r with Loc _, Loc _ => true | Par n _, Par n' _ => Nat.eqb n n' | _, _ => false end.
Fixpoint wflb d0 (ls : list level) : bool :=
  match ls with
  | [] => true
  | LChild m s ch fp :: r =>
      valid d0 (m,s) && forallb (valid d0) fp && same_rootb s (root ch) && wflb d0 r
  | _ :: r => wflb d0 r
  end.
Lemma wflb_spec d0 ls : wflb d0 ls = true -> wfl d0 ls.
Proof.
  induction ls as [|[b|m s ch fp|] ls IH]; cbn [wflb wfl]; intro H; auto.
  rewrite !andb_true_iff in H. destruct H as [[[V Fp] Sr] W].
  rewrite forallb_forall in Fp.
  split; [exact V|split; [apply Forall_forall; exact Fp|split; [|exact (IH W)]]].
  destruct s, (root ch); cbn in *; try discriminate; [exact Logic.I|now apply Nat.eqb_eq].
Qed.

(* The expression checker of slice 2c, now over a symbolic frame. *)
Definition atom_in5 d0 ls (Ss : list (list (mode * src))) G a :=
  match Ss with [] => sym_atom3 d0 ls G a | _ => arg_atom3 d0 ls (concat Ss) G a end.
Definition atomK5 d0 ls Ss G a (K : ty -> facts -> bool) :=
  match atom_in5 d0 ls Ss G a with Some (t,G') => K t G' | None => false end.

Fixpoint args5 (ev : facts -> expression -> (ty -> facts -> bool) -> bool) d0 ls Ss
    (ps : formals) (args : list argument) (G : facts) (fin : facts -> bool) {struct args} : bool :=
  match ps, args with
  | [], [] => fin G
  | (ByTake,t) :: ps', a :: args' =>
      match a with
      | TakeExpr e => ev G e (fun u G' => shape_eqb u t && args5 ev d0 ls Ss ps' args' G' fin)
      | TakeMove q => atomK5 d0 ls Ss G (Move q) (fun u G' => shape_eqb u t && args5 ev d0 ls Ss ps' args' G' fin)
      | TakeLiteral v => atomK5 d0 ls Ss G (Lit v) (fun u G' => shape_eqb u t && args5 ev d0 ls Ss ps' args' G' fin)
      | Lend _ => false
      end
  | (_,t) :: ps', Lend _ :: args' => args5 ev d0 ls Ss ps' args' G fin
  | _, _ => false
  end.

Fixpoint eval5 (g : CallGraph.program) d0 ls (Ss : list (list (mode * src))) (G : facts)
    (e : expression) (K : ty -> facts -> bool) {struct e} : bool :=
  match e with
  | Atom a => atomK5 d0 ls Ss G a K
  | Call fn args =>
      match nth_error (CallGraph.functions g) fn with
      | Some (d,_) =>
          match returns d with
          | Owned tr =>
              match sym_reserve3 d0 ls true [] (parameters d) (map plain args) with
              | Some (L,gsym) =>
                  ready5 d0 ls Ss d gsym G &&
                  args5 (fun G' e' K' => eval5 g d0 ls (L :: Ss) G' e' K') d0 ls (L :: Ss)
                    (parameters d) args G (fun G' => ready5 d0 ls Ss d gsym G' && K tr G')
              | None => false
              end
          | _ => false
          end
      | None => false
      end
  end.

Definition sink5 (give : ty -> facts -> bool) d0 rows ls (k : sink) t G :=
  match k with
  | Ignore q => present5 rows q G ls
  | Store a q => match sym_write3 d0 ls G a t with Some G' => present5 rows q G' ls | None => false end
  | Test y n => shape_eqb t int_ty && present5 rows y G ls && present5 rows n G ls
  | Give => give t G
  | _ => false
  end.

(* Regions are opened, borrowed into, ended early and left only through
   the explicit nodes; the levels of each successor row are checked. *)
Definition node5_ok g d0 (rows : list row5) give (r : row5) :=
  let '(pc,G,ls) := r in
  wflb d0 ls &&
  match code g pc with
  | Some (Eval e k) => public_sink k && eval5 g d0 ls [] G e (fun t G' => sink5 give d0 rows ls k t G')
  | Some (Open Exit.Block q) => present5 rows q G (LOpen Exit.Block :: ls)
  | Some (Borrow m a q) =>
      match sauth d0 ls m a with
      | Some (s,ch) => src_ready d0 G s && present5 rows q G (LChild m s ch [(m,s)] :: ls)
      | None => false
      end
  | Some (EndChild q) =>
      match ls with LChild _ _ _ _ :: r => present5 rows q G (LHidden :: r) | _ => false end
  | Some (FallTo q) => match ls with _ :: r => present5 rows q G r | [] => false end
  | _ => false
  end.

Import Effects Modular.

Section Frame5.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row5).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool).

Definition I5 := callee_layout (length P) d0.
Definition C5 := callee_scope c gs0.
Definition frame5 ls Ss := CallGraph.Frame I5 (cur I5 C5 ls Ss) (rregions I5 C5 ls) Live.empty.
Definition finK5 ls Ss d gsym tr (K : ty -> facts -> bool) :=
  fun G' => ready5 d0 ls Ss d gsym G' && K tr G'.

Inductive ctx5 (ls : list level) : list (list (mode * src)) -> sink -> (ty -> facts -> bool) -> Prop :=
| CTop5 k : ctx5 ls [] k (fun t G => sink5 give d0 rows ls k t G)
| CArg5 Ss k K d entry tr L gsym done t ps args slots :
    ctx5 ls Ss k K -> In (d,entry) (CallGraph.functions g) -> returns d = Owned tr ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I5 C5 gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 ls x) ->
    ctx5 ls (L :: Ss) (Argument d entry ps args slots (realG3 I5 C5 gsym) (cur I5 C5 ls Ss) k)
      (fun u G => shape_eqb u t &&
         args5 (fun G' e' K' => eval5 g d0 ls (L :: Ss) G' e' K') d0 ls (L :: Ss) ps args G
           (finK5 ls Ss d gsym tr K)).

Inductive inv5 : pred :=
| RAt pc G ls : In (pc,G,ls) rows -> inv5 (State (frame5 ls []) stack (CallGraph.At pc)) (P ++ G)
| RCompute ls Ss e k K G : wfl d0 ls -> ctx5 ls Ss k K -> VS d0 Ss -> eval5 g d0 ls Ss G e K = true ->
    inv5 (State (frame5 ls Ss) stack (CallGraph.Compute e k)) (P ++ G)
| RDeliver ls Ss v k K G : wfl d0 ls -> ctx5 ls Ss k K -> VS d0 Ss -> K (shape v) G = true ->
    inv5 (State (frame5 ls Ss) stack (CallGraph.Deliver v k)) (P ++ G)
| RReturn ls v G : give (shape v) G = true ->
    inv5 (State (frame5 ls []) stack (CallGraph.Unwind (Return v) [])) (P ++ G)
| RFall ls l q G : In (q,G,ls) rows ->
    inv5 (State (frame5 (l :: ls) []) stack (CallGraph.Unwind (Fall q) [])) (P ++ G)
| RGather ls Ss k K d entry tr L gsym done ps args slots G :
    wfl d0 ls -> ctx5 ls Ss k K -> VS d0 Ss -> In (d,entry) (CallGraph.functions g) ->
    returns d = Owned tr -> done ++ ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    Forall (fun y => valid d0 y = true) L -> disjoint_grants (realG3 I5 C5 gsym) ->
    (forall x, In (Some x) gsym -> entry_ok d0 ls x) ->
    args5 (fun G' e' K' => eval5 g d0 ls (L :: Ss) G' e' K') d0 ls (L :: Ss) ps args G
      (finK5 ls Ss d gsym tr K) = true ->
    inv5 (State (frame5 ls (L :: Ss)) stack
      (Gather d entry ps args slots (realG3 I5 C5 gsym) (cur I5 C5 ls Ss) k)) (P ++ G).
End Frame5.

Lemma eff5 d0 P c gs0 ls Ss :
  effective (frame5 d0 P c gs0 ls Ss) = cur (I5 d0 P) (C5 c gs0) ls Ss.
Proof. unfold effective, frame5. apply guarded_empty. Qed.

Lemma guarded5 d0 P c gs0 ls Ss Y : guarded (frame5 d0 P c gs0 ls Ss) Y = Y.
Proof. unfold frame5. apply guarded_empty. Qed.

Lemma end_child5 d0 P c gs0 m s ch fp r :
  end_child (frame5 d0 P c gs0 (LChild m s ch fp :: r) []) = Some (frame5 d0 P c gs0 (LHidden :: r) []).
Proof.
  unfold end_child, frame5, cur. cbn [regions current fold_right rregions rscope Core2.extend granted
    Core1.extend names active].
  rewrite Nat.eqb_refl, length_app. cbn [length]. rewrite Nat.add_1_r, Nat.eqb_refl. reflexivity.
Qed.

Lemma ctx5_settled g d0 rows P c gs0 give ls Ss k K t G :
  ctx5 g d0 rows P c gs0 give ls Ss k K -> K t G = true -> settled k.
Proof.
  intros Ctx Kt. destruct Ctx; [|exact Logic.I].
  destruct k; cbn [sink5] in Kt; try discriminate; exact Logic.I.
Qed.

Section Stable5.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row5).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool) (post : spec) (exit : pred).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Hypothesis Nodes : forallb (node5_ok g d0 rows give) rows = true.
Hypothesis RetH : forall v G X, give (shape v) G = true ->
  checks post (route g disj exit X (return_step (frame5 d0 P c gs0 [] []) stack (Return v)) (P ++ G))
    (return_step (frame5 d0 P c gs0 [] []) stack (Return v)) (P ++ G).

Abbreviation J := (inv5 g d0 rows P c gs0 stack give).
Abbreviation FR ls Ss := (frame5 d0 P c gs0 ls Ss).
Abbreviation I := (I5 d0 P).
Abbreviation C := (C5 c gs0).
Abbreviation CU ls Ss := (cur (I5 d0 P) (C5 c gs0) ls Ss).
Abbreviation RAt' := (RAt g d0 rows P c gs0 stack give).
Abbreviation CArg' := (CArg5 g d0 rows P c gs0 give).

Theorem frame5_stable : stable g disj post exit J.
Proof.
  intros k F Inv. unfold obligation.
  destruct Inv as [pc G ls In|ls Ss e k K G W Ctx Vs Ev|ls Ss v k K G W Ctx Vs Kv|ls v G Gv|ls l q G In
    |ls Ss k K d entry tr L gsym done ps args slots G W Ctx Vs InF Ret Done Slots Lv Dis Ent Args].
  - pose proof (proj1 (forallb_forall _ _) Nodes _ In) as Node. cbn [node5_ok] in Node.
    apply andb_true_iff in Node as [Wb Node]. pose proof (wflb_spec _ _ Wb) as W.
    destruct (code g pc) as [op|] eqn:Code; [|discriminate].
    assert (Dec : decode g (State (FR ls []) stack (CallGraph.At pc)) = dispatch_node g (FR ls []) stack op).
    { unfold decode. cbn [here callers doing]. now rewrite Code. }
    rewrite Dec. destruct op; try discriminate.
    + apply andb_true_iff in Node as [Public Ev]. cbn [dispatch_node node_step]. rewrite Public.
      cbn [route checks].
      exact (RCompute g d0 rows P c gs0 stack give ls [] e dst _ G W
        (CTop5 g d0 rows P c gs0 give ls dst) (Forall_nil _) Ev).
    + destruct b; [|discriminate]. cbn [dispatch_node node_step route checks].
      exact (RAt' next G (LOpen Exit.Block :: ls) (present5_in _ _ _ _ Node)).
    + destruct (sauth d0 ls m a) as [[s ch]|] eqn:Auth; [|discriminate].
      apply andb_true_iff in Node as [Rs Pr].
      destruct (sauth_sound P c d0 gs0 Inputs Disjoint ls m a s ch W Auth) as [Real [V _]].
      change (authorize (layout_of (FR ls [])) (CU ls []) (borrow_intent m) a =
        Some (rplace I C s, rvia_chain C ch)) in Real.
      cbn [dispatch_node node_step]. rewrite eff5, Real. cbn [route checks].
      split; [exact (src_ready_sound P c d0 gs0 Inputs G m s V Rs)|].
      exact (RAt' next G (LChild m s ch [(m,s)] :: ls) (present5_in _ _ _ _ Pr)).
    + destruct ls as [|[b|m s ch fp|] r]; try discriminate.
      cbn [dispatch_node node_step]. rewrite end_child5. cbn [route checks].
      exact (RAt' next G (LHidden :: r) (present5_in _ _ _ _ Node)).
    + destruct ls as [|l r]; [discriminate|]. cbn [dispatch_node node_step route checks].
      exact (RFall g d0 rows P c gs0 stack give r l next G (present5_in _ _ _ _ Node)).
  - destruct e as [a|fn args].
    + cbn [eval5] in Ev. unfold atomK5 in Ev.
      destruct (atom_in5 d0 ls Ss G a) as [[t G']|] eqn:A; [|discriminate].
      change (decode g (State (FR ls Ss) stack (CallGraph.Compute (Atom a) k))) with
        (ReadAtom (layout_of (FR ls Ss)) (effective (FR ls Ss)) a
          (fun v => State (FR ls Ss) stack (CallGraph.Deliver v k))).
      rewrite eff5. cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (nested_atom5 P c d0 gs0 Inputs Disjoint ls Ss G a t G' W Vs A)|].
      intros v Sv _. apply (RDeliver g d0 rows P c gs0 stack give ls Ss v k K G' W Ctx Vs).
      now rewrite Sv.
    + cbn [eval5] in Ev.
      destruct (nth_error (CallGraph.functions g) fn) as [[d entry]|] eqn:Fn; [|discriminate].
      destruct (returns d) as [tr| |] eqn:Ret; [|discriminate|discriminate].
      destruct (sym_reserve3 d0 ls true [] (parameters d) (map plain args)) as [[L gsym]|] eqn:Plan;
        [|discriminate].
      apply andb_true_iff in Ev as [Ready Args].
      destruct (nested_reserve5 P c d0 gs0 Inputs Disjoint ls Ss d args L gsym G W Vs Plan Ready)
        as [R [Lv Ent]].
      change (reserve (layout_of (FR ls Ss)) (CU ls Ss) true [] (parameters d) args =
        Some (realL I C L, realG3 I C gsym)) in R.
      pose proof (reserve_disjoint _ _ _ _ _ _ _ _ R) as Dis.
      change (decode g (State (FR ls Ss) stack (CallGraph.Compute (Call fn args) k))) with
        (match nth_error (CallGraph.functions g) fn with
         | None => Bad
         | Some (d,entry) =>
             match reserve (layout_of (FR ls Ss)) (effective (FR ls Ss)) true [] (parameters d) args with
             | None => Bad
             | Some (L,gs) => Reserve (effective (FR ls Ss)) d gs
                 (State (rescope (FR ls Ss) (protect (CU ls Ss) L)) stack
                   (Gather d entry (parameters d) args [] gs (CU ls Ss) k))
             end
         end).
      rewrite eff5, Fn, R. cbn [route checks].
      split; [exact (nested_inputs5 P c d0 gs0 Inputs Disjoint ls Ss d gsym G W Vs Ent Ready Dis)|].
      exact (RGather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym [] (parameters d) args [] G
        W Ctx Vs (nth_error_In _ _ Fn) Ret eq_refl (Forall2_nil _) Lv Dis Ent Args).
  - destruct Ctx as [k0|Ss0 k0 K0 d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent].
    + change (decode g (State (FR ls []) stack (CallGraph.Deliver v k0))) with
        (deliver_step (FR ls []) stack v k0).
      destruct k0; cbn [sink5] in Kv; try discriminate; cbn [deliver_step].
      * cbn [route checks]. apply RAt'. now apply present5_in.
      * destruct (sym_write3 d0 ls G a (shape v)) as [G'|] eqn:Wr; [|discriminate].
        rewrite eff5. cbn [route checks].
        exists P, G, G'. split; [reflexivity|]. split; [reflexivity|].
        split; [exact (sym_write3_sound P c d0 gs0 Inputs Disjoint ls G a (shape v) G' W Wr)|].
        apply RAt'. now apply present5_in.
      * apply andb_true_iff in Kv as [Kv No]. apply andb_true_iff in Kv as [Int Yes].
        destruct v as [z|u|l r]; try discriminate. cbn [route checks].
        destruct (Z.eqb z 0); apply RAt'; now apply present5_in.
      * cbn [route checks]. now apply RReturn.
    + change (decode g (State (FR ls (L :: Ss0)) stack (CallGraph.Deliver v
        (Argument d entry ps args slots (realG3 I C gsym) (CU ls Ss0) k0)))) with
        (deliver_step (FR ls (L :: Ss0)) stack v
          (Argument d entry ps args slots (realG3 I C gsym) (CU ls Ss0) k0)).
      cbn [deliver_step route checks].
      apply andb_true_iff in Kv as [U Args]. apply shape_eqb_spec in U.
      unfold VS in Vs. cbn [concat] in Vs. apply valid_app in Vs as [_ Vs0].
      apply (RGather g d0 rows P c gs0 stack give ls Ss0 k0 K0 d entry tr L gsym (done ++ [(ByTake,t)])
        ps args (slots ++ [occupied v]) G W Ctx Vs0 InF Ret); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        subst t. apply Soundness.filled_matches.
  - destruct ls as [|l r].
    + change (decode g (State (FR [] []) stack (CallGraph.Unwind (Return v) []))) with
        (return_step (FR [] []) stack (Return v)).
      exact (RetH v G J Gv).
    + assert (Step : decode g (State (FR (l :: r) []) stack (CallGraph.Unwind (Return v) [])) =
        Next (State (FR r []) stack (CallGraph.Unwind (Return v) []))) by (destruct l; reflexivity).
      rewrite Step. cbn [route checks]. now apply RReturn.
  - assert (Step : decode g (State (FR (l :: ls) []) stack (CallGraph.Unwind (Fall q) [])) =
      Next (State (FR ls []) stack (CallGraph.At q))) by (destruct l; reflexivity).
    rewrite Step. cbn [route checks]. now apply RAt'.
  - change (decode g (State (FR ls (L :: Ss)) stack
      (Gather d entry ps args slots (realG3 I C gsym) (CU ls Ss) k))) with
      (gather_step (FR ls (L :: Ss)) stack d entry ps args slots (realG3 I C gsym) (CU ls Ss) k).
    assert (VL : VS d0 (L :: Ss)).
    { unfold VS in *. cbn [concat]. apply valid_app. split; assumption. }
    destruct ps as [|[[] t] ps], args as [|a args]; try (cbn [args5] in Args; discriminate).
    + cbn [args5] in Args. unfold finK5 in Args. apply andb_true_iff in Args as [Ready Kt].
      rewrite app_nil_r in Done.
      pose proof (nested_inputs5 P c d0 gs0 Inputs Disjoint ls Ss d gsym G W Vs Ent Ready Dis) as Inp.
      assert (Back : sub (result_at (P ++ G)
          (Saved (rescope (FR ls (L :: Ss)) (CU ls Ss)) d (realG3 I C gsym) k) stack) J).
      { intros k' F' R. destruct R as [t' v R Sv|m t' o n fs q c' R|t3 o3 n3 ns3 u3 v3 x3 q3 c3 R]; cbn [signature] in R; [|congruence|congruence].
        rewrite Ret in R. injection R as <-.
        apply (RDeliver g d0 rows P c gs0 stack give ls Ss v k K G W Ctx Vs). now rewrite Sv. }
      pose proof (ctx5_settled _ _ _ _ _ _ _ _ _ _ _ tr G Ctx Kt) as Kind.
      destruct k; try contradiction; cbn [gather_step]; rewrite Ret, guarded5; cbn [route checks];
        (split; [exact Inp|]);
        (split; [unfold valid_origin; rewrite Ret; exact Logic.I|]);
        (split; [rewrite <- Done; exact Slots|]);
        eexists entry, (Saved _ d _ _), stack;
        (split; [exact InF|]); (split; [exact Dis|]);
        (split; [exact Inp|]);
        (split; [reflexivity|]); (split; [reflexivity|]); (split; [reflexivity|]);
        (split; [reflexivity|]); (split; [unfold compatible; cbn [signature]; now rewrite Ret|]);
        exact Back.
    + destruct a as [acc|q|v|e]; cbn [args5] in Args; try discriminate.
      cbn [gather_step route checks].
      apply (RGather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym (done ++ [(ByBorrow,t)])
        ps args (slots ++ [empty_cells t]) G W Ctx Vs InF Ret); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        apply Soundness.blank_matches.
    + destruct a as [acc|q|v|e]; cbn [args5] in Args; try discriminate.
      cbn [gather_step route checks].
      apply (RGather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym (done ++ [(ByMut,t)])
        ps args (slots ++ [empty_cells t]) G W Ctx Vs InF Ret); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        apply Soundness.blank_matches.
    + destruct a as [acc|q|v|e]; cbn [args5] in Args; try discriminate;
        cbn [gather_step owned_argument route checks].
      * exact (RCompute g d0 rows P c gs0 stack give ls (L :: Ss) (Atom (Move q)) _ _ G W
          (CArg' ls Ss k K d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent)
          VL Args).
      * exact (RCompute g d0 rows P c gs0 stack give ls (L :: Ss) (Atom (Lit v)) _ _ G W
          (CArg' ls Ss k K d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent)
          VL Args).
      * exact (RCompute g d0 rows P c gs0 stack give ls (L :: Ss) e _ _ G W
          (CArg' ls Ss k K d entry tr L gsym done t ps args slots Ctx InF Ret Done Slots Lv Dis Ent)
          VL Args).
Qed.
End Stable5.

Definition validate5_fn g d entry (rows : list row5) :=
  present5 rows entry (Core2Typing.entry_facts d) [] && forallb (node5_ok g d rows (give3_fn d)) rows.

Theorem validated5_fn g d entry rows :
  validate5_fn g d entry rows = true -> function_ok g disj d entry.
Proof.
  intros V P c gs s tail Disj Inputs Sig _ _. apply andb_true_iff in V as [Entry Nodes].
  exists (inv5 g d rows P c gs (s::tail) (give3_fn d)). split.
  - exact (RAt g d rows P c gs (s::tail) (give3_fn d) entry _ [] (present5_in _ _ _ _ Entry)).
  - apply frame5_stable; [exact Inputs|exact Disj|exact Nodes|].
    intros v G X Give. unfold give3_fn in Give.
    destruct (returns d) as [u| |] eqn:Ret; [|discriminate|discriminate]. apply shape_eqb_spec in Give.
    cbn [return_step]. rewrite Sig, Ret, Give, shape_eqb_refl. cbn [route checks].
    split; [cbn; rewrite length_app; lia|].
    replace (firstn (bottom (layout_of (frame5 d P c gs [] []))) (P ++ G)) with P.
    + apply (ByValue P s tail u v); [now rewrite Sig|exact Give].
    + cbn. now rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r, firstn_all.
Qed.

Definition validate5 (g : CallGraph.program) (evidence : list (list row5)) pc F0 main_rows t0 G0 :=
  Nat.eqb (length evidence) (length (CallGraph.functions g)) &&
  forallb (fun x => let '((d,entry),rows) := x in validate5_fn g d entry rows)
    (combine (CallGraph.functions g) evidence) &&
  present5 main_rows pc F0 [] &&
  forallb (node5_ok g (main_d t0) main_rows (give3_main t0 G0)) main_rows.

Theorem validated5_certified g evidence pc F0 main_rows t0 G0 :
  validate5 g evidence pc F0 main_rows t0 G0 = true ->
  certified g (spec_of t0 G0) pc F0.
Proof.
  unfold validate5. intro V. rewrite !andb_true_iff in V.
  destruct V as [[[Len Fns] Entry] Nodes]. apply Nat.eqb_eq in Len.
  apply Modular.link with (D:=disj).
  - intros d entry In.
    destruct (in_combine_left _ _ _ In (eq_sym Len)) as [rows Hr].
    pose proof (proj1 (forallb_forall _ _) Fns _ Hr) as V. cbn in V.
    exact (validated5_fn g d entry rows V).
  - exists (inv5 g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0)). split.
    + exact (RAt g (main_d t0) main_rows [] empty_scope [] [] (give3_main t0 G0) pc F0 []
        (present5_in _ _ _ _ Entry)).
    + apply frame5_stable; [apply main_inputs|intros [|i] ? ? ? _ E; discriminate|exact Nodes|].
      intros v G X Give. apply andb_true_iff in Give as [St Fa].
      apply shape_eqb_spec in St. apply facts_eqb_spec in Fa.
      cbn [return_step route checks]. split; [exact St|exact Fa].
Qed.

Module Controls.
(* inc lends an integer mutably and takes another: it stores the owned
   value through the lend and returns it. main writes x, opens a block,
   borrows x mutably, passes that child to inc, stores the result in y,
   ends the child, leaves both regions and returns x. *)
Definition inc := CallCases.descriptor [(ByMut,int_ty);(ByTake,int_ty)] (Owned int_ty).
Definition x : place := (0,[]).
Definition y : place := (1,[]).
Definition body (lend : access) := [
  CallGraph.Eval (Atom (Lit (int_val 5))) (Store (Owner x) 1);
  CallGraph.Open Exit.Block 2;
  CallGraph.Borrow Exclusive (Owner x) 3;
  CallGraph.Eval (Call 0 [Lend lend; TakeLiteral (int_val 4)]) (Store (Owner y) 4);
  CallGraph.EndChild 5;
  CallGraph.FallTo 6;
  CallGraph.FallTo 7;
  CallGraph.Eval (Atom (CopyInt (Owner x))) Give;
  CallGraph.Eval (Atom (CopyInt (Owner (1,[])))) (Store (Via 0 []) 9);
  CallGraph.Eval (Atom (CopyInt (Via 0 []))) Give].
Definition graph_with lend :=
  CallGraph.Program [(inc,8)] (nth_error (body lend)) (fun _ => None).
Definition graph := graph_with (Via 0 []).
Definition child := LChild Exclusive (Loc x) (Chain [] (Loc x)) [(Exclusive,Loc x)].
Definition evidence : list (list row5) :=
  [[(8,Core2Typing.entry_facts inc,[]);(9,Core2Typing.entry_facts inc,[])]].
Definition main_rows : list row5 :=
  [(0,[Int false;Int false],[]);(1,[Int true;Int false],[]);
   (2,[Int true;Int false],[LOpen Exit.Block]);
   (3,[Int true;Int false],[child;LOpen Exit.Block]);
   (4,[Int true;Int true],[child;LOpen Exit.Block]);
   (5,[Int true;Int true],[LHidden;LOpen Exit.Block]);
   (6,[Int true;Int true],[LOpen Exit.Block]);
   (7,[Int true;Int true],[])].
Definition check g rows :=
  validate5 g evidence 0 [Int false;Int false] rows int_ty [Int true;Int true].

Example accepted : check graph main_rows = true.
Proof. reflexivity. Qed.

Theorem certified_graph :
  certified graph (spec_of int_ty [Int true;Int true]) 0 [Int false;Int false].
Proof. exact (validated5_certified _ _ _ _ _ _ _ accepted). Qed.

(* inc stores 4 through the child into x and returns it into y. *)
Example runs : CallCases.run graph CallCases.never [empty_cells int_ty; empty_cells int_ty] =
  Some (Done (int_val 4) [occupied (int_val 4); occupied (int_val 4)] []).
Proof. reflexivity. Qed.

(* Identical tables. While the child is live, x may be lent through it
   but not through its owner. *)
Example borrow_boundary : check (graph_with (Via 0 [])) main_rows = true /\
  check (graph_with (Owner x)) main_rows = false.
Proof. split; reflexivity. Qed.

(* The levels in the table are checked: omitting the live child at the
   call row, or keeping it after EndChild, is rejected. *)
Example levels_checked :
  check graph (map (fun r => if Nat.eqb (fst (fst r)) 3 then (3,[Int true;Int false],[LOpen Exit.Block])
                             else r) main_rows) = false /\
  check graph (map (fun r => if Nat.eqb (fst (fst r)) 5 then (5,[Int true;Int true],[child;LOpen Exit.Block])
                             else r) main_rows) = false.
Proof. split; reflexivity. Qed.

(* The slice-2c validator rejects this graph: it has no region nodes. *)
Example needs_regions :
  validate4 graph (map (map (fun r => (fst (fst r), snd (fst r)))) evidence) 0 [Int false;Int false]
    (map (fun r => (fst (fst r), snd (fst r))) main_rows) int_ty [Int true;Int true] = false.
Proof. reflexivity. Qed.
End Controls.

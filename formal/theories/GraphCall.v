From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix GraphCheck.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Soundness.
Import ListNotations Core1 Core2.

(* Places local to a frame all carry the same offset, so conflicts among
   them do not depend on where the frame sits in the store. *)
Definition shiftL (I : layout) (S : loans) : loans :=
  map (fun mq => (fst mq, local I (snd mq))) S.

Lemma overlaps_local I q q' : overlaps (local I q) (local I q') = overlaps q q'.
Proof.
  destruct q as [a xs], q' as [b ys]. unfold overlaps, local. cbn [fst snd].
  f_equal. destruct (Nat.eqb_spec a b) as [->|Ne].
  - apply Nat.eqb_refl.
  - apply Nat.eqb_neq. lia.
Qed.

Lemma clear_shift I i q S : clear_of i (local I q) (shiftL I S) = clear_of i q S.
Proof.
  induction S as [|[m q'] S IH]; [reflexivity|].
  change (clear_of i (local I q) ((m, local I q') :: shiftL I S) =
          clear_of i q ((m,q') :: S)).
  unfold clear_of in *. cbn [forallb]. rewrite IH, overlaps_local. reflexivity.
Qed.

Lemma clear_app i p A B : clear_of i p (A ++ B) = clear_of i p A && clear_of i p B.
Proof. unfold clear_of. apply forallb_app. Qed.

Fixpoint somes {A} (l : list (option A)) : list A :=
  match l with [] => [] | None :: r => somes r | Some x :: r => x :: somes r end.

Lemma install_live base gs : fst (install base gs) = somes gs.
Proof.
  revert base. induction gs as [|[g|] gs IH]; intro base; [reflexivity| |];
    cbn [install somes]; [specialize (IH (S base))|specialize (IH base)];
    destruct (install _ gs); cbn in *; congruence.
Qed.

Lemma install_name base gs n g : nth_error gs n = Some (Some g) ->
  nth_error (snd (install base gs)) n = Some (Some (base + length (somes (firstn n gs)))) /\
  nth_error (somes gs) (length (somes (firstn n gs))) = Some g.
Proof.
  revert base gs. induction n as [|n IH]; intros base [|[h|] gs] E; try discriminate.
  - injection E as ->. cbn [install firstn somes length].
    destruct (install (S base) gs) as [l b]. cbn [snd nth_error].
    rewrite Nat.add_0_r. split; reflexivity.
  - cbn [install firstn somes length]. destruct (IH (S base) gs E) as [N S'].
    destruct (install (S base) gs) as [l b] eqn:Inst. cbn [snd nth_error] in *. split; [|exact S'].
    rewrite N. do 2 f_equal. lia.
  - cbn [install firstn somes]. destruct (IH base gs E) as [N S'].
    destruct (install base gs) as [l b] eqn:Inst. cbn [snd nth_error] in *. split; assumption.
Qed.

Lemma somes_map {A B} (f : A -> B) l : somes (map (option_map f) l) = map f (somes l).
Proof. induction l as [|[x|] l IH]; cbn; congruence. Qed.

Lemma exclusions_app A B skip n :
  exclusions (A ++ B) skip n = exclusions A skip n ++ exclusions B skip (n + length A).
Proof.
  revert n. induction A as [|a A IH]; intro n; cbn [app exclusions length].
  - now rewrite Nat.add_0_r.
  - rewrite IH, app_assoc. replace (n + S (length A)) with (S n + length A) by lia.
    reflexivity.
Qed.

(* Only the named grant is skipped. Every other live footprint must agree. *)
Lemma exclusions_skip live s n i p :
  (forall j h, n + j <> s -> nth_error live j = Some h -> clear_of i p (footprint h) = true) ->
  clear_of i p (exclusions live [s] n) = true.
Proof.
  revert n. induction live as [|h live IH]; intros n H; [reflexivity|].
  cbn [exclusions existsb]. rewrite orb_false_r, clear_app, andb_true_iff. split.
  - destruct (Nat.eqb_spec n s) as [->|Ne]; [reflexivity|].
    apply (H 0); [lia|reflexivity].
  - apply IH. intros j h' Ne E. apply (H (S j)); [lia|exact E].
Qed.

Definition shiftg (I : layout) (mq : mode * place) := lend_grant (fst mq) (local I (snd mq)) [].
Definition shiftG I (gs : list (option (mode * place))) := map (option_map (shiftg I)) gs.

(* The same plan as reserve, for lends of callee locals and owned
   literals or moves. Places are relative to the frame base. *)
Fixpoint sym_reserve (I0 : layout) (first : bool) (seen : loans) (ps : formals)
    (args : list argument) : option (loans * list (option (mode * place))) :=
  match ps, args with
  | [], [] => Some ([], [])
  | (pm,_) :: ps', a :: args' =>
      match loan_mode pm, a with
      | Some m, Lend (Owner q) =>
          if local_usable I0 (borrow_intent m) q && clear_of (borrow_intent m) q seen then
            match sym_reserve I0 false ((m,q) :: seen) ps' args' with
            | Some (L,gs) => Some ((pending_mode first m, q) :: L, Some (m,q) :: gs)
            | None => None
            end
          else None
      | None, TakeMove _ | None, TakeLiteral _ =>
          match sym_reserve I0 false seen ps' args' with
          | Some (L,gs) => Some (L, None :: gs)
          | None => None
          end
      | _, _ => None
      end
  | _, _ => None
  end.

Theorem reserve_shift P c d0 gs0 first seen ps args L gs :
  inputs_ok P c d0 gs0 ->
  sym_reserve (callee_layout 0 d0) first seen ps args = Some (L,gs) ->
  reserve (callee_layout (length P) d0) (callee_scope c gs0) first
    (shiftL (callee_layout (length P) d0) seen) ps args =
  Some (shiftL (callee_layout (length P) d0) L, shiftG (callee_layout (length P) d0) gs).
Proof.
  intros Inputs. set (I := callee_layout (length P) d0).
  revert first seen args L gs.
  induction ps as [|[pm t] ps IH]; intros first seen [|a args] L gs Plan;
    cbn [sym_reserve] in Plan; try discriminate.
  - injection Plan as <- <-. reflexivity.
  - destruct (loan_mode pm) as [m|] eqn:Mode; destruct a as [[q|n fs]|q|v|e]; try discriminate.
    + destruct (local_usable (callee_layout 0 d0) (borrow_intent m) q &&
                clear_of (borrow_intent m) q seen) eqn:Ok; [|discriminate].
      apply andb_true_iff in Ok as [Usable Clear].
      destruct (sym_reserve _ false ((m,q) :: seen) ps args) as [[L' gs']|] eqn:Rest;
        [|discriminate].
      injection Plan as <- <-.
      pose proof (local_access P c d0 gs0 (borrow_intent m) q Inputs Usable) as Auth. fold I in Auth.
      specialize (IH false ((m,q) :: seen) args L' gs' Rest).
      cbn [reserve]. rewrite Mode, Auth, clear_shift, Clear.
      change (shiftL I ((m,q) :: seen)) with ((m, local I q) :: shiftL I seen) in IH.
      rewrite IH. reflexivity.
    + destruct (sym_reserve _ false seen ps args) as [[L' gs']|] eqn:Rest; [|discriminate].
      injection Plan as <- <-. cbn [reserve]. rewrite Mode, (IH false seen args L' gs' Rest).
      reflexivity.
    + destruct (sym_reserve _ false seen ps args) as [[L' gs']|] eqn:Rest; [|discriminate].
      injection Plan as <- <-. cbn [reserve]. rewrite Mode, (IH false seen args L' gs' Rest).
      reflexivity.
Qed.

Lemma somes_nth {A} (l : list (option A)) n x : nth_error l n = Some (Some x) ->
  nth_error (somes l) (length (somes (firstn n l))) = Some x.
Proof.
  revert l. induction n as [|n IH]; intros [|[y|] l] E; try discriminate.
  - now injection E as ->.
  - exact (IH l E).
  - exact (IH l E).
Qed.

Definition compat (x y : mode * place) := clear_of (borrow_intent (fst x)) (snd x) [y].

Fixpoint pairwise (S : list (mode * place)) : bool :=
  match S with
  | [] => true
  | x :: r => forallb (fun y => compat x y && compat y x) r && pairwise r
  end.

Lemma pairwise_spec S j j' x y : pairwise S = true -> j <> j' ->
  nth_error S j = Some x -> nth_error S j' = Some y -> compat x y = true.
Proof.
  revert j j'. induction S as [|z S IH]; intros j j' Pw Ne Ex Ey; [destruct j; discriminate|].
  cbn [pairwise] in Pw. apply andb_true_iff in Pw as [Here Rest].
  rewrite forallb_forall in Here.
  destruct j as [|j], j' as [|j']; cbn [nth_error] in Ex, Ey; [lia| | |].
  - injection Ex as <-. apply nth_error_In in Ey.
    pose proof (Here _ Ey) as H. now apply andb_true_iff in H as [H _].
  - injection Ey as <-. apply nth_error_In in Ex.
    pose proof (Here _ Ex) as H. now apply andb_true_iff in H as [_ H].
  - apply (IH j j'); auto.
Qed.

Definition ready_b (G : facts) q t :=
  match get G q with Some x => ready_treeb x && shape_eqb (shape x) t | None => false end.
Definition mode_eqb (a b : mode) :=
  match a, b with Shared, Shared | Exclusive, Exclusive => true | _, _ => false end.

Fixpoint aligned (G : facts) (ps : formals) (gs : list (option (mode * place))) : bool :=
  match ps, gs with
  | [], [] => true
  | (pm,t) :: ps', o :: gs' =>
      match loan_mode pm, o with
      | None, None => true
      | Some m, Some (m',q) => mode_eqb m m' && ready_b G q t
      | _, _ => false
      end && aligned G ps' gs'
  | _, _ => false
  end.

Lemma aligned_spec G ps gs n pm t m : aligned G ps gs = true ->
  nth_error ps n = Some (pm,t) -> loan_mode pm = Some m ->
  exists q, nth_error gs n = Some (Some (m,q)) /\ ready_b G q t = true.
Proof.
  revert ps gs. induction n as [|n IH]; intros [|[pm' t'] ps] [|o gs] Al E Mode;
    try discriminate; cbn [aligned] in Al; apply andb_true_iff in Al as [Here Rest].
  - injection E as -> ->. rewrite Mode in Here. destruct o as [[m' q]|]; [|discriminate].
    apply andb_true_iff in Here as [Me R].
    destruct m, m'; try discriminate; exists q; split; first [reflexivity|exact R].
  - exact (IH ps gs Rest E Mode).
Qed.

Definition sym_inputs (d : definition) (G : facts) (gs : list (option (mode * place))) :=
  aligned G (parameters d) gs && pairwise (somes gs) &&
  forallb (fun mq => Nat.ltb (fst (snd mq)) (length G)) (somes gs).

Lemma subplace_nil p : subplace p [] = p.
Proof. destruct p as [n fs]. unfold subplace. cbn. now rewrite app_nil_r. Qed.

Lemma may_use_own m : may_use (borrow_intent m) m = true.
Proof. now destruct m. Qed.

(* Every caller satisfying its own inputs_ok can activate the callee
   with these local lends, at any facts for which the check succeeds. *)
Theorem sym_inputs_sound P c d0 gs0 d G gs :
  inputs_ok P c d0 gs0 -> sym_inputs d G gs = true ->
  inputs_ok (P ++ G) (callee_scope c gs0) d (shiftG (callee_layout (length P) d0) gs).
Proof.
  intros [Bounded [Pending _]] Sym. set (I := callee_layout (length P) d0).
  set (C := callee_scope c gs0). set (A := active (granted C)).
  unfold sym_inputs in Sym. rewrite !andb_true_iff in Sym. destruct Sym as [[Al Pw] Lt].
  rewrite forallb_forall in Lt.
  assert (Fresh : forall i q L, Forall (fun guard => fst (snd guard) < length P) L ->
            clear_of i (local I q) L = true).
  { intros i q L B. apply (Core2Soundness.fresh_pending _ _ _ _ B). destruct q. cbn. lia. }
  assert (Live : fst (install (length A) (shiftG I gs)) = map (shiftg I) (somes gs)).
  { rewrite install_live. unfold shiftG. apply somes_map. }
  split; [|split].
  - unfold Core1Typing.scope_bounded. cbn [granted Core2.callee_scope].
    unfold Core1.callee_scope. fold A.
    destruct (install (length A) (shiftG I gs)) as [live ns] eqn:Inst.
    cbn [fst] in Live. subst live. cbn [active]. apply Forall_app. split.
    + eapply Forall_impl; [|exact Bounded]. intros g' H. eapply Forall_impl; [|exact H].
      intros guard Lt'. cbv beta in *. rewrite length_app. lia.
    + apply Forall_forall. intros g' Ing. apply in_map_iff in Ing as [[m q] [<- Inq]].
      specialize (Lt _ Inq). apply Nat.ltb_lt in Lt. cbn in Lt.
      constructor; [|constructor]. destruct q. cbn in *. rewrite length_app. lia.
  - eapply Forall_impl; [|exact Pending]. intros guard Lt'. cbv beta in *. rewrite length_app. lia.
  - intros n pm t m Formal Mode.
    destruct (aligned_spec _ _ _ _ _ _ _ Al Formal Mode) as [q [Gn Ready]].
    set (j := length (somes (firstn n gs))).
    assert (Sj : nth_error (somes gs) j = Some (m,q)) by exact (somes_nth _ _ _ Gn).
    assert (Gn' : nth_error (shiftG I gs) n = Some (Some (shiftg I (m,q)))).
    { unfold shiftG. now rewrite nth_error_map, Gn. }
    destruct (install_name (length A) _ _ _ Gn') as [Name _].
    assert (J : length (somes (firstn n (shiftG I gs))) = j).
    { unfold shiftG, j. now rewrite firstn_map, somes_map, length_map. }
    rewrite J in Name.
    exists (shiftg I (m,q)), [length A + j].
    split; [exact Gn'|]. split; [reflexivity|]. split.
    + unfold Core2.authorize, Core1.authorize. cbn [granted Core2.callee_scope pending].
      unfold Core1.callee_scope. fold A.
      destruct (install (length A) (shiftG I gs)) as [live ns] eqn:Inst.
      cbn [fst snd] in Live, Name. subst live.
      unfold lookup_grant. cbn [names active]. rewrite Name. cbn [option_map].
      rewrite nth_error_app2 by lia. replace (length A + j - length A) with j by lia.
      rewrite nth_error_map, Sj. cbn [option_map shiftg target ancestors grant_mode fst snd].
      rewrite subplace_nil, may_use_own. cbn [andb].
      unfold permit. cbn [active]. rewrite exclusions_app, clear_app.
      unfold shiftg, lend_grant. cbn [target ancestors fst snd].
      assert (E1 : clear_of (borrow_intent m) (local I q) (exclusions A [length A + j] 0) = true)
        by exact (Fresh _ _ _ (exclusions_bounded _ _ _ _ Bounded)).
      assert (E3 : clear_of (borrow_intent m) (local I q) (pending C) = true)
        by exact (Fresh _ _ _ Pending).
      rewrite E1, exclusions_skip; [cbn [andb]; rewrite E3; reflexivity|].
      intros j' h Ne E. rewrite nth_error_map in E.
        destruct (nth_error (somes gs) j') as [y|] eqn:Ey; [|discriminate].
        injection E as <-. unfold shiftg, lend_grant. cbn [footprint].
        change [(fst y, local I (snd y))] with (shiftL I [y]). rewrite clear_shift.
        apply (pairwise_spec (somes gs) j j' (m,q) y Pw); [lia|exact Sj|exact Ey].
    + cbn [shiftg target lend_grant snd]. unfold ready_b in Ready.
      destruct (get G q) as [x|] eqn:Get; [|discriminate].
      apply andb_true_iff in Ready as [R S]. apply shape_eqb_spec in S.
      exists x. split; [|split; [now apply ready_treeb_spec|exact S]].
      rewrite (Core1Soundness.get_local_base I P G q eq_refl). exact Get.
Qed.

(* Owned arguments run while the planned lends are pending. Only literals
   and moves of locals are accepted, so the extra guards are local too. *)
Definition arg_atom (d : definition) (S : loans) (G : facts) (e : expr) :=
  match e with
  | Lit _ => sym_atom d G e
  | Move q => if clear_of Change q S then sym_atom d G e else None
  | _ => None
  end.

Theorem arg_atom_sound P c d gs S G e t G' :
  inputs_ok P c d gs -> arg_atom d S G e = Some (t,G') ->
  atom_type (callee_layout (length P) d)
    (protect (callee_scope c gs) (shiftL (callee_layout (length P) d) S)) P G e t G'.
Proof.
  intros Inputs Arg. destruct e as [v| |q|]; cbn [arg_atom] in Arg; try discriminate.
  - destruct (sym_atom_sound _ _ _ _ _ _ _ _ Inputs Arg) as [_ Typed].
    split; [reflexivity|exact Typed].
  - destruct (clear_of Change q S) eqn:Clear; [|discriminate].
    destruct (sym_atom_sound _ _ _ _ _ _ _ _ Inputs Arg) as [Allowed Typed].
    split; [|exact Typed]. cbn [atom_allowed pending protect] in *.
    rewrite clear_app, clear_shift, Clear. exact Allowed.
Qed.

(* Arguments in order, from the facts after the reservation. Each
   accepted call leaves the facts the caller resumes with. *)
Fixpoint gather_ok (d : definition) (S : loans) (G : facts) (ps : formals)
    (args : list argument) (final : facts -> bool) : bool :=
  match ps, args with
  | [], [] => final G
  | (ByTake,t) :: ps', a :: args' =>
      match owned_argument a with
      | Some (Atom e) =>
          match arg_atom d S G e with
          | Some (u,G') => shape_eqb u t && gather_ok d S G' ps' args' final
          | None => false
          end
      | _ => false
      end
  | (_,t) :: ps', Lend _ :: args' => gather_ok d S G ps' args' final
  | _, _ => false
  end.

Import Effects Modular.

Definition sinkG (give : ty -> facts -> bool) d rows (k : sink) t G :=
  match k with Give => give t G | _ => sink_ok d rows k t G end.

Definition call_ok g d0 rows give (G : facts) (fn : nat) (args : list argument) k :=
  match nth_error (CallGraph.functions g) fn with
  | Some (d,_) =>
      match returns d with
      | Owned tr =>
          match sym_reserve (callee_layout 0 d0) true [] (parameters d) args with
          | Some (L,gsym) =>
              sym_inputs d G gsym &&
              gather_ok d0 L G (parameters d) args
                (fun G' => sym_inputs d G' gsym && sinkG give d0 rows k tr G')
          | None => false
          end
      | _ => false
      end
  | None => false
  end.

Definition node2_ok g d0 rows give (r : row) :=
  let '(pc,G) := r in
  match code g pc with
  | Some (Eval (Atom e) k) =>
      match sym_atom d0 G e with Some (t,G') => sinkG give d0 rows k t G' | None => false end
  | Some (Eval (Call fn args) k) => public_sink k && call_ok g d0 rows give G fn args k
  | _ => false
  end.

Lemma sinkG_public give d rows k t G : sinkG give d rows k t G = true -> public_sink k = true.
Proof. destruct k; try discriminate; reflexivity. Qed.

Section Frame.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool) (D : domain) (post : spec) (exit : pred).

Definition I0 := callee_layout (length P) d0.
Definition C0 := callee_scope c gs0.
Definition fr := CallGraph.Frame I0 C0 [] Live.empty.
Definition hold S := CallGraph.Frame I0 (protect C0 (shiftL I0 S)) [] Live.empty.
Definition final d gsym k tr := fun G' => sym_inputs d G' gsym && sinkG give d0 rows k tr G'.

Inductive inv : pred :=
| IAt pc G : In (pc,G) rows -> inv (State fr stack (CallGraph.At pc)) (P ++ G)
| IAtom e k G t G' : sym_atom d0 G e = Some (t,G') -> sinkG give d0 rows k t G' = true ->
    inv (State fr stack (CallGraph.Compute (Atom e) k)) (P ++ G)
| IDeliver v k G : sinkG give d0 rows k (shape v) G = true ->
    inv (State fr stack (CallGraph.Deliver v k)) (P ++ G)
| IReturn v G : give (shape v) G = true ->
    inv (State fr stack (CallGraph.Unwind (Return v) [])) (P ++ G)
| ICall fn args k G d entry tr L gsym :
    nth_error (CallGraph.functions g) fn = Some (d,entry) -> returns d = Owned tr ->
    sym_reserve (callee_layout 0 d0) true [] (parameters d) args = Some (L,gsym) ->
    sym_inputs d G gsym = true -> gather_ok d0 L G (parameters d) args (final d gsym k tr) = true ->
    inv (State fr stack (CallGraph.Compute (Call fn args) k)) (P ++ G)
| IGather d entry done ps args slots k G tr L gsym :
    In (d,entry) (CallGraph.functions g) -> returns d = Owned tr -> done ++ ps = parameters d ->
    matches (map Core1Typing.param_fact done) slots ->
    gather_ok d0 L G ps args (final d gsym k tr) = true ->
    inv (State (hold L) stack (Gather d entry ps args slots (shiftG I0 gsym) C0 k)) (P ++ G)
| IArg d entry done t ps args slots k G e u G' tr L gsym :
    In (d,entry) (CallGraph.functions g) -> returns d = Owned tr ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    arg_atom d0 L G e = Some (u,G') -> u = t ->
    gather_ok d0 L G' ps args (final d gsym k tr) = true ->
    inv (State (hold L) stack (CallGraph.Compute (Atom e)
      (Argument d entry ps args slots (shiftG I0 gsym) C0 k))) (P ++ G)
| IArgVal d entry done t ps args slots k G v tr L gsym :
    In (d,entry) (CallGraph.functions g) -> returns d = Owned tr ->
    done ++ (ByTake,t) :: ps = parameters d -> matches (map Core1Typing.param_fact done) slots ->
    shape v = t -> gather_ok d0 L G ps args (final d gsym k tr) = true ->
    inv (State (hold L) stack (CallGraph.Deliver v
      (Argument d entry ps args slots (shiftG I0 gsym) C0 k))) (P ++ G).
End Frame.

Section Stable.
Variables (g : CallGraph.program) (d0 : definition) (rows : list row).
Variables (P : facts) (c : scope) (gs0 : list (option grant)) (stack : list saved).
Variables (give : ty -> facts -> bool) (post : spec) (exit : pred).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Nodes : forallb (node2_ok g d0 rows give) rows = true.
Hypothesis RetH : forall v G X, give (shape v) G = true ->
  checks post (route g any exit X (return_step (fr d0 P c gs0) stack (Return v)) (P ++ G))
    (return_step (fr d0 P c gs0) stack (Return v)) (P ++ G).

Abbreviation J := (inv g d0 rows P c gs0 stack give).
Abbreviation I := (I0 d0 P).
Abbreviation C := (C0 c gs0).

Theorem frame_stable : stable g any post exit J.
Proof.
  intros k F Inv. unfold obligation.
  destruct Inv as [pc G In|e k G t G' Checked Sink|v k G Sink|v G Gv
    |fn args k G d entry tr L gsym Fn Ret Plan Ins Gat
    |d entry done ps args slots k G tr L gsym InF Ret Done Slots Gat
    |d entry done t ps args slots k G e u G' tr L gsym InF Ret Done Slots Arg Eu Gat
    |d entry done t ps args slots k G v tr L gsym InF Ret Done Slots Sv Gat].
  - pose proof (proj1 (forallb_forall _ _) Nodes _ In) as Node. cbn [node2_ok] in Node.
    destruct (code g pc) as [op|] eqn:Code; [|discriminate].
    destruct op; try discriminate. destruct e as [a|fn args].
    + destruct (sym_atom d0 G a) as [[t G']|] eqn:Checked; [|discriminate].
      assert (Step : decode g (State (fr d0 P c gs0) stack (CallGraph.At pc)) =
        Next (State (fr d0 P c gs0) stack (CallGraph.Compute (Atom a) dst))).
      { unfold decode. cbn [here callers doing]. rewrite Code.
        cbn [dispatch_node node_step]. now rewrite (sinkG_public _ _ _ _ _ _ Node). }
      rewrite Step. cbn [route checks]. econstructor; eassumption.
    + apply andb_true_iff in Node as [Public Call]. unfold call_ok in Call.
      destruct (nth_error (CallGraph.functions g) fn) as [[d entry]|] eqn:Fn; [|discriminate].
      destruct (returns d) as [tr| |] eqn:Ret; [|discriminate|discriminate].
      destruct (sym_reserve _ true [] (parameters d) args) as [[L gsym]|] eqn:Plan; [|discriminate].
      apply andb_true_iff in Call as [Ins Gat].
      assert (Step : decode g (State (fr d0 P c gs0) stack (CallGraph.At pc)) =
        Next (State (fr d0 P c gs0) stack (CallGraph.Compute (Call fn args) dst))).
      { unfold decode. cbn [here callers doing]. rewrite Code.
        cbn [dispatch_node node_step]. now rewrite Public. }
      rewrite Step. cbn [route checks]. eapply ICall; eassumption.
  - change (decode g (State (fr d0 P c gs0) stack (CallGraph.Compute (Atom e) k))) with
      (ReadAtom I C e (fun v => State (fr d0 P c gs0) stack (CallGraph.Deliver v k))).
    cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
    split; [exact (sym_atom_sound _ _ _ _ _ _ _ _ Inputs Checked)|].
    intros v Sv _. apply IDeliver. now rewrite Sv.
  - change (decode g (State (fr d0 P c gs0) stack (CallGraph.Deliver v k))) with
      (deliver_step (fr d0 P c gs0) stack v k).
    destruct k; cbn [sinkG sink_ok] in Sink; try discriminate; cbn [deliver_step route checks].
    + econstructor. now apply present_in.
    + destruct (sym_write d0 G a (shape v)) as [G'|] eqn:W; [|discriminate].
      exists P, G, G'. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (sym_write_sound _ _ _ _ _ _ _ _ Inputs W)|].
      econstructor. now apply present_in.
    + apply andb_true_iff in Sink as [Sink No]. apply andb_true_iff in Sink as [Int Yes].
      destruct v as [z|u|l r]; try discriminate. cbn [route checks].
      destruct (Z.eqb z 0); econstructor; now apply present_in.
    + now apply IReturn.
  - change (decode g (State (fr d0 P c gs0) stack (CallGraph.Unwind (Return v) []))) with
      (return_step (fr d0 P c gs0) stack (Return v)).
    exact (RetH v G J Gv).
  - change (decode g (State (fr d0 P c gs0) stack (CallGraph.Compute (Call fn args) k))) with
      (match nth_error (CallGraph.functions g) fn with
       | None => Bad
       | Some (d,entry) =>
           match reserve I C true [] (parameters d) args with
           | None => Bad
           | Some (L,gs) => Reserve C d gs (State (rescope (fr d0 P c gs0) (protect C L)) stack
                              (Gather d entry (parameters d) args [] gs C k))
           end
       end).
    assert (R : reserve I C true [] (parameters d) args = Some (shiftL I L, shiftG I gsym))
      by exact (reserve_shift _ _ _ _ _ [] _ _ _ _ Inputs Plan).
    rewrite Fn, R. cbn [route checks].
    split; [exact (sym_inputs_sound _ _ _ _ _ _ _ Inputs Ins)|].
    apply (IGather g d0 rows P c gs0 stack give d entry [] (parameters d) args [] k G tr L gsym);
      [now apply nth_error_In in Fn|exact Ret|reflexivity|constructor|exact Gat].
  - change (decode g (State (hold d0 P c gs0 L) stack
      (Gather d entry ps args slots (shiftG I gsym) C k))) with
      (gather_step (hold d0 P c gs0 L) stack d entry ps args slots (shiftG I gsym) C k).
    destruct ps as [|[[] t] ps], args as [|a args]; cbn [gather_ok] in Gat; try discriminate.
    + unfold final in Gat. apply andb_true_iff in Gat as [Ins Sink].
      rewrite app_nil_r in Done.
      assert (Fin : forall t' v, returns d = Owned t' -> shape v = t' ->
        J (State (fr d0 P c gs0) stack (CallGraph.Deliver v k)) (P ++ G)).
      { intros t' v R Sv. rewrite Ret in R. injection R as <-. apply IDeliver. now rewrite Sv. }
      destruct k; cbn [sinkG sink_ok] in Sink; try discriminate;
        cbn [gather_step]; rewrite Ret; cbn [route checks];
        (split; [exact (sym_inputs_sound _ _ _ _ _ _ _ Inputs Ins)|]);
        (split; [unfold valid_origin; rewrite Ret; exact Logic.I|]);
        (split; [rewrite <- Done; exact Slots|]);
        eexists entry, (Saved _ d _ _), stack;
        (split; [exact InF|]); (split; [exact Logic.I|]);
        (split; [exact (sym_inputs_sound _ _ _ _ _ _ _ Inputs Ins)|]);
        (split; [reflexivity|]); (split; [reflexivity|]); (split; [reflexivity|]);
        (split; [reflexivity|]); (split; [unfold compatible; cbn [signature]; now rewrite Ret|]);
        intros k' F' R; destruct R as [t' v R Sv|m t' o n fs q c' R|t3 o3 n3 ns3 u3 v3 x3 q3 c3 R]; cbn [signature] in R;
        first [exact (Fin t' v R Sv)|congruence].
    + destruct a; try discriminate. cbn [gather_step route checks].
      apply (IGather g d0 rows P c gs0 stack give d entry (done ++ [(ByBorrow,t)]) ps args
        (slots ++ [empty_cells t]) k G tr L gsym); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        apply Soundness.blank_matches.
    + destruct a; try discriminate. cbn [gather_step route checks].
      apply (IGather g d0 rows P c gs0 stack give d entry (done ++ [(ByMut,t)]) ps args
        (slots ++ [empty_cells t]) k G tr L gsym); try assumption.
      * now rewrite <- app_assoc.
      * rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
        apply Soundness.blank_matches.
    + destruct (owned_argument a) as [[e|]|] eqn:Own; try discriminate.
      destruct (arg_atom d0 L G e) as [[u G']|] eqn:Arg; [|discriminate].
      apply andb_true_iff in Gat as [U Gat]. apply shape_eqb_spec in U.
      cbn [gather_step]. rewrite Own. cbn [route checks].
      eapply IArg; eassumption.
  - change (decode g (State (hold d0 P c gs0 L) stack (CallGraph.Compute (Atom e)
      (Argument d entry ps args slots (shiftG I gsym) C k)))) with
      (ReadAtom I (protect C (shiftL I L)) e (fun v => State (hold d0 P c gs0 L) stack
        (CallGraph.Deliver v (Argument d entry ps args slots (shiftG I gsym) C k)))).
    cbn [route checks]. exists P, G, u, G'. split; [reflexivity|]. split; [reflexivity|].
    split; [exact (arg_atom_sound _ _ _ _ _ _ _ _ _ Inputs Arg)|].
    intros v Sv _. eapply IArgVal; try eassumption. congruence.
  - change (decode g (State (hold d0 P c gs0 L) stack (CallGraph.Deliver v
      (Argument d entry ps args slots (shiftG I gsym) C k)))) with
      (deliver_step (hold d0 P c gs0 L) stack v
        (Argument d entry ps args slots (shiftG I gsym) C k)).
    cbn [deliver_step route checks].
    apply (IGather g d0 rows P c gs0 stack give d entry (done ++ [(ByTake,t)]) ps args
      (slots ++ [occupied v]) k G tr L gsym); try assumption.
    + now rewrite <- app_assoc.
    + rewrite map_app. apply Forall2_app; [exact Slots|]. constructor; [|constructor].
      subst t. apply Soundness.filled_matches.
Qed.
End Stable.

Definition give_fn d t (G : facts) :=
  match returns d with Owned u => shape_eqb t u | _ => false end.

Definition validate_fn2 g d entry rows :=
  present rows entry (Core2Typing.entry_facts d) && forallb (node2_ok g d rows (give_fn d)) rows.

Theorem validated_fn2 g d entry rows :
  validate_fn2 g d entry rows = true -> function_ok g any d entry.
Proof.
  intros V P c gs s tail _ Inputs Sig _ _. apply andb_true_iff in V as [Entry Nodes].
  exists (inv g d rows P c gs (s::tail) (give_fn d)). split.
  - exact (IAt g d rows P c gs (s::tail) (give_fn d) entry _ (present_in _ _ _ Entry)).
  - apply frame_stable; [exact Inputs|exact Nodes|].
    intros v G X Give. unfold give_fn in Give.
    destruct (returns d) as [u| |] eqn:Ret; [|discriminate|discriminate]. apply shape_eqb_spec in Give.
    cbn [return_step]. rewrite Sig, Ret, Give, shape_eqb_refl. cbn [route checks].
    split; [cbn; rewrite length_app; lia|].
    replace (firstn (bottom (layout_of (fr d P c gs))) (P ++ G)) with P.
    + apply (ByValue P s tail u v); [now rewrite Sig|exact Give].
    + cbn. now rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r, firstn_all.
Qed.

Definition give_main t0 G0 t (G : facts) := shape_eqb t t0 && facts_eqb G G0.

Definition validate2 (g : CallGraph.program) (evidence : list (list row)) pc F0 main_rows t0 G0 :=
  Nat.eqb (length evidence) (length (CallGraph.functions g)) &&
  forallb (fun x => let '((d,entry),rows) := x in validate_fn2 g d entry rows)
    (combine (CallGraph.functions g) evidence) &&
  present main_rows pc F0 &&
  forallb (node2_ok g (main_d t0) main_rows (give_main t0 G0)) main_rows.

Theorem validated2_certified g evidence pc F0 main_rows t0 G0 :
  validate2 g evidence pc F0 main_rows t0 G0 = true ->
  certified g (spec_of t0 G0) pc F0.
Proof.
  unfold validate2. intro V. rewrite !andb_true_iff in V.
  destruct V as [[[Len Fns] Entry] Nodes]. apply Nat.eqb_eq in Len.
  apply Modular.link with (D:=Modular.any).
  - intros d entry In.
    destruct (in_combine_left _ _ _ In (eq_sym Len)) as [rows Hr].
    pose proof (proj1 (forallb_forall _ _) Fns _ Hr) as V. cbn in V.
    exact (validated_fn2 g d entry rows V).
  - exists (inv g (main_d t0) main_rows [] empty_scope [] [] (give_main t0 G0)). split.
    + exact (IAt g (main_d t0) main_rows [] empty_scope [] [] (give_main t0 G0) pc F0
        (present_in _ _ _ Entry)).
    + apply frame_stable; [apply main_inputs|exact Nodes|].
      intros v G X Give. apply andb_true_iff in Give as [St Fa].
      apply shape_eqb_spec in St. apply facts_eqb_spec in Fa.
      cbn [return_step route checks]. split; [exact St|exact Fa].
Qed.

Module Controls.
(* bump moves its owned second argument into the exclusive first one and
   returns 7. pair takes two exclusive lends. Main initializes x, lends
   it to bump with the literal 3, then stores the result in y. *)
Definition bump := CallCases.descriptor [(ByMut,int_ty);(ByTake,int_ty)] (Owned int_ty).
Definition pair := CallCases.descriptor [(ByMut,int_ty);(ByMut,int_ty)] (Owned int_ty).
Definition x : place := (0,[]).
Definition y : place := (1,[]).
Definition call0 := CallGraph.Eval (Call 0 [Lend (Owner x); TakeLiteral (int_val 3)]) (Store (Owner y) 2).
Definition body (at1 : node) := [
  CallGraph.Eval (Atom (Lit (int_val 5))) (Store (Owner x) 1);
  at1;
  CallGraph.Eval (Atom (CopyInt (Owner y))) Give;
  CallGraph.Eval (Atom (Move (1,[]))) (Store (Via 0 []) 4);
  CallGraph.Eval (Atom (Lit (int_val 7))) Give;
  CallGraph.Eval (Atom (Lit (int_val 0))) Give].
Definition graph_with fns at1 := CallGraph.Program fns (nth_error (body at1)) (fun _ => None).
Definition fns := [(bump,3);(pair,5)].
Definition graph := graph_with fns call0.
Definition evidence : list (list row) :=
  [[(3,[Int false;Int true]);(4,[Int false;Int false])]; [(5,[Int false;Int false])]].
Definition main_rows : list row :=
  [(0,[Int false;Int false]);(1,[Int true;Int false]);(2,[Int true;Int true])].
Definition check g := validate2 g evidence 0 [Int false;Int false] main_rows int_ty [Int true;Int true].

Example accepted : check graph = true.
Proof. reflexivity. Qed.

Theorem certified_graph : certified graph (spec_of int_ty [Int true;Int true]) 0 [Int false;Int false].
Proof. exact (validated2_certified _ _ _ _ _ _ _ accepted). Qed.

Example runs : CallCases.run graph CallCases.never [empty_cells int_ty; empty_cells int_ty] =
  Some (Done (int_val 7) [occupied (int_val 3); occupied (int_val 7)] []).
Proof. reflexivity. Qed.

(* Each control changes only the call node or one callee signature. *)
Example move_while_lent :
  check (graph_with fns (CallGraph.Eval (Call 0 [Lend (Owner x); TakeMove x]) (Store (Owner y) 2))) = false.
Proof. reflexivity. Qed.

Example lend_uninitialized :
  check (graph_with fns (CallGraph.Eval (Call 0 [Lend (Owner y); TakeLiteral (int_val 3)]) (Store (Owner y) 2)))
    = false.
Proof. reflexivity. Qed.

Example aliased_exclusive :
  check (graph_with fns (CallGraph.Eval (Call 1 [Lend (Owner x); Lend (Owner x)]) (Store (Owner y) 2))) = false.
Proof. reflexivity. Qed.

(* Boundaries with identical tables, where y is initialized on entry:
   distinct exclusive lends are accepted and the aliased pair is not;
   moving y while x is lent is accepted and moving x itself is not. *)
Definition rows_y : list row :=
  [(0,[Int false;Int true]);(1,[Int true;Int true]);(2,[Int true;Int true])].
Definition check_y g := validate2 g evidence 0 [Int false;Int true] rows_y int_ty [Int true;Int true].

Example alias_boundary :
  check_y (graph_with fns (CallGraph.Eval (Call 1 [Lend (Owner x); Lend (Owner y)])
    (Store (Owner y) 2))) = true /\
  check_y (graph_with fns (CallGraph.Eval (Call 1 [Lend (Owner x); Lend (Owner x)])
    (Store (Owner y) 2))) = false.
Proof. split; reflexivity. Qed.

Example move_boundary :
  check_y (graph_with fns (CallGraph.Eval (Call 0 [Lend (Owner x); TakeMove y])
    (Store (Owner y) 2))) = true /\
  check_y (graph_with fns (CallGraph.Eval (Call 0 [Lend (Owner x); TakeMove x])
    (Store (Owner y) 2))) = false.
Proof. split; reflexivity. Qed.

Example shared_callee_write :
  check (graph_with [(CallCases.descriptor [(ByBorrow,int_ty);(ByTake,int_ty)] (Owned int_ty),3);(pair,5)]
    call0) = false.
Proof. reflexivity. Qed.
End Controls.

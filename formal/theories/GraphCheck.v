From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph CapturePrefix.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness CallCases
  Effects Modular Live.
Import ListNotations Core1 Core2.

(* Boolean counterparts of the Core2 atom and write judgments. Only
   acceptance is used by the validator, so soundness is what we prove. *)
Fixpoint ready_treeb (t : tree bit) : bool :=
  match t with
  | Int b | Unit b => b
  | Record l r => ready_treeb l && ready_treeb r
  end.

Lemma ready_treeb_spec t : ready_treeb t = true <-> ready_tree t.
Proof.
  induction t as [b|b|l IHl r IHr]; cbn; [tauto|tauto|].
  rewrite andb_true_iff, IHl, IHr. tauto.
Qed.

Definition atom_infer I C (P F : facts) (e : expr) : option (ty * facts) :=
  if atom_allowed I C e then
    match e with
    | Lit v => Some (shape v, F)
    | CopyInt a =>
        match Core1.authorize I (granted C) Read a with
        | Some (p,_) => match get (P ++ F) p with
                        | Some (Int true) => Some (int_ty, F) | _ => None end
        | None => None
        end
    | Move p =>
        match owner_move_ok I (granted C) p, get F p with
        | true, Some old =>
            if ready_treeb old then
              match put F p (mark false (shape old)) with
              | Some G => Some (shape old, G) | None => None end
            else None
        | _,_ => None
        end
    | _ => None
    end
  else None.

Theorem atom_infer_sound I C P F e t G :
  atom_infer I C P F e = Some (t,G) -> atom_type I C P F e t G.
Proof.
  unfold atom_infer. destruct (atom_allowed I C e) eqn:Allowed; [|discriminate].
  intro H. split; [exact Allowed|].
  destruct e; try discriminate.
  - injection H as <- <-. constructor.
  - destruct (Core1.authorize I (granted C) Read a) as [[p via]|] eqn:Auth; [|discriminate].
    destruct (get (P ++ F) p) as [[[]|?|? ?]|] eqn:Get; try discriminate.
    injection H as <- <-. econstructor; eassumption.
  - destruct (owner_move_ok I (granted C) p) eqn:Ok; [|discriminate].
    destruct (get F p) as [old|] eqn:Get; [|discriminate].
    destruct (ready_treeb old) eqn:Ready; [|discriminate].
    destruct (put F p (mark false (shape old))) as [G'|] eqn:Put; [|discriminate].
    injection H as <- <-. econstructor; try eassumption.
    now apply ready_treeb_spec.
Qed.

Definition write_infer I C (P F : facts) (a : access) (t : ty) : option facts :=
  match authorize I C Change a with
  | None => None
  | Some _ =>
      match a with
      | Owner q =>
          match Core1.authorize I (granted C) Change (Owner q), get F q with
          | Some _, Some old => if shape_eqb (shape old) t then put F q (mark true t) else None
          | _,_ => None
          end
      | Via n fs =>
          match Core1.authorize I (granted C) Change (Via n fs) with
          | Some (p,_) =>
              match get (P ++ F) p with
              | Some x => if ready_treeb x && shape_eqb (shape x) t then Some F else None
              | None => None
              end
          | None => None
          end
      end
  end.

Theorem write_infer_sound I C P F a t G :
  write_infer I C P F a t = Some G -> write_type I C P F a t G.
Proof.
  unfold write_infer. destruct (authorize I C Change a) as [[p0 via0]|] eqn:Outer; [|discriminate].
  intro H. split; [eauto|]. destruct a as [q|n fs].
  - destruct (Core1.authorize I (granted C) Change (Owner q)) as [[p via]|] eqn:Auth;
      [|discriminate].
    destruct (get F q) as [old|] eqn:Get; [|discriminate].
    destruct (shape_eqb (shape old) t) eqn:Shape; [|discriminate].
    apply shape_eqb_spec in Shape. econstructor; eassumption.
  - destruct (Core1.authorize I (granted C) Change (Via n fs)) as [[p via]|] eqn:Auth;
      [|discriminate].
    destruct (get (P ++ F) p) as [x|] eqn:Get; [|discriminate].
    destruct (ready_treeb x && shape_eqb (shape x) t) eqn:Ok; [|discriminate].
    injection H as <-. apply andb_true_iff in Ok as [Ready Shape].
    apply shape_eqb_spec in Shape. econstructor; [eassumption|].
    exists x. split; [exact Get|]. split; [now apply ready_treeb_spec|exact Shape].
Qed.

(* Facts for a callee frame split at length P. Caller grants and pending
   guards all lie below that bound, so callee locals never conflict. *)
Lemma exclusions_bounded L skip n b :
  Forall (fun g => Forall (fun guard => fst (snd guard) < b) (footprint g)) L ->
  Forall (fun guard => fst (snd guard) < b) (exclusions L skip n).
Proof.
  revert n. induction L as [|g L IH]; intros n H; [constructor|].
  inversion H as [|? ? Here Rest]; subst. cbn [exclusions]. apply Forall_app. split.
  - destruct (existsb _ _); [constructor|exact Here].
  - now apply IH.
Qed.

Lemma local_access P c d gs i q :
  inputs_ok P c d gs -> local_usable (callee_layout (length P) d) i q = true ->
  authorize (callee_layout (length P) d) (callee_scope c gs) i (Owner q) =
    Some (local (callee_layout (length P) d) q, []).
Proof.
  intros [Bounded [Pending _]] Usable.
  assert (Fresh : length P <= fst (local (callee_layout (length P) d) q)).
  { destruct q as [k fs]. cbn. lia. }
  unfold authorize, Core1.authorize, permit. rewrite Usable.
  rewrite (Core2Soundness.fresh_pending _ _ _ _ (exclusions_bounded _ _ _ _ Bounded) Fresh).
  cbn [andb]. now rewrite (Core2Soundness.fresh_pending _ _ _ _ Pending Fresh).
Qed.

Lemma clear_read p L : clear_of Change p L = true -> clear_of Read p L = true.
Proof.
  unfold clear_of. rewrite !forallb_forall. intros H [m q] E.
  specialize (H _ E). now destruct m.
Qed.

Lemma read_from_change I C a r :
  authorize I C Change a = Some r -> authorize I C Read a = Some r.
Proof.
  unfold authorize, Core1.authorize, permit. destruct a as [q|n fs].
  - unfold local_usable. destruct (nth_error (modes I) (fst q)) as [[]|]; try discriminate.
    destruct (clear_of Change _ _) eqn:E1; [|discriminate]. rewrite (clear_read _ _ E1).
    cbn [andb]. destruct (clear_of Change _ (pending C)) eqn:E2; [|discriminate].
    now rewrite (clear_read _ _ E2).
  - destruct (lookup_grant (granted C) n) as [[k g]|]; [|discriminate].
    destruct (may_use Change (grant_mode g)); [|discriminate].
    destruct (clear_of Change _ _) eqn:E1; [|discriminate]. rewrite (clear_read _ _ E1).
    cbn [andb may_use]. destruct (clear_of Change _ (pending C)) eqn:E2; [|discriminate].
    now rewrite (clear_read _ _ E2).
Qed.

Lemma get_fields_app {A} (t : tree A) xs ys :
  get_fields t (xs ++ ys) =
    match get_fields t xs with Some u => get_fields u ys | None => None end.
Proof.
  revert t. induction xs as [|x xs IH]; intro t; [reflexivity|].
  destruct x, t; cbn; try reflexivity; apply IH.
Qed.

Lemma ready_field (a : tree bit) fs u :
  ready_tree a -> get_fields (shape a) fs = Some u ->
  exists b, get_fields a fs = Some b /\ ready_tree b /\ shape b = u.
Proof.
  revert a. induction fs as [|f fs IH]; intros a Ready Get.
  - injection Get as <-. exists a. cbn. auto.
  - destruct f, a as [x|x|l r]; cbn in Get; try discriminate; destruct Ready as [Rl Rr];
      cbn; [apply (IH l Rl Get)|apply (IH r Rr Get)].
Qed.

(* Through a borrowed parameter, at any path the declared type allows.
   The caller prefix is never written by the callee in this fragment. *)
Lemma param_access P c d gs n fs pm t m u :
  inputs_ok P c d gs -> nth_error (parameters d) n = Some (pm,t) -> loan_mode pm = Some m ->
  get_fields t fs = Some u ->
  exists p via b,
    authorize (callee_layout (length P) d) (callee_scope c gs) (borrow_intent m) (Via n fs)
      = Some (p,via) /\
    forall G, get (P ++ G) p = Some b /\ ready_tree b /\ shape b = u.
Proof.
  intros [_ [_ Inputs]] Formal Mode Path.
  destruct (Inputs n pm t m Formal Mode) as [g [via [_ [_ [Auth [a [Get [Ready Shape]]]]]]]].
  apply (Core2Soundness.authorized_via_field _ _ _ _ _ _ fs) in Auth.
  subst t. destruct (ready_field a fs u Ready Path) as [b [Field [Rb Sb]]].
  exists (subplace (target g) fs), via, b. split; [exact Auth|]. intro G.
  destruct (target g) as [j ps0] eqn:T. unfold get, subplace in *. cbn in *.
  destruct (nth_error P j) as [x|] eqn:Nth; [|discriminate].
  rewrite nth_error_app1 by (apply nth_error_Some; congruence). rewrite Nth.
  rewrite get_fields_app, Get. auto.
Qed.

Lemma local_permit P c d gs i q :
  inputs_ok P c d gs ->
  permit (granted (callee_scope c gs)) i (local (callee_layout (length P) d) q) [] = true /\
  clear_of i (local (callee_layout (length P) d) q) (pending (callee_scope c gs)) = true.
Proof.
  intros [Bounded [Pending _]].
  assert (Fresh : length P <= fst (local (callee_layout (length P) d) q)).
  { destruct q as [k fs]. cbn. lia. }
  split; [apply (Core2Soundness.fresh_pending _ _ _ _ (exclusions_bounded _ _ _ _ Bounded) Fresh)|].
  exact (Core2Soundness.fresh_pending _ _ _ _ Pending Fresh).
Qed.

(* Symbolic in the caller: only the descriptor and the callee's own
   facts are consulted, never the caller prefix, scope or grants. *)
Definition sym_atom (d : definition) (G : facts) (e : expr) : option (ty * facts) :=
  let I := callee_layout 0 d in
  match e with
  | Lit v => Some (shape v, G)
  | CopyInt (Owner q) =>
      if local_usable I Read q then
        match get G q with Some (Int true) => Some (int_ty, G) | _ => None end
      else None
  | CopyInt (Via n fs) =>
      match nth_error (parameters d) n with
      | Some (pm,t) =>
          match loan_mode pm, get_fields t fs with
          | Some _, Some u => if shape_eqb u int_ty then Some (int_ty, G) else None
          | _,_ => None
          end
      | None => None
      end
  | Move q =>
      if local_usable I Read q then
        match get G q with
        | Some old =>
            if ready_treeb old then
              match put G q (mark false (shape old)) with
              | Some G' => Some (shape old, G') | None => None end
            else None
        | None => None
        end
      else None
  | _ => None
  end.

Theorem sym_atom_sound P c d gs G e t G' :
  inputs_ok P c d gs -> sym_atom d G e = Some (t,G') ->
  atom_type (callee_layout (length P) d) (callee_scope c gs) P G e t G'.
Proof.
  intros Inputs. set (I := callee_layout (length P) d).
  assert (Base : Core1Typing.base_ok I P) by reflexivity.
  assert (Usable : forall i q, local_usable (callee_layout 0 d) i q = local_usable I i q)
    by reflexivity.
  destruct e as [v|[q|n fs]|q|]; cbn [sym_atom]; try discriminate.
  - intro H. injection H as <- <-. split; [reflexivity|constructor].
  - rewrite Usable. destruct (local_usable I Read q) eqn:U; [|discriminate].
    destruct (get G q) as [[[]|?|? ?]|] eqn:Get; try discriminate.
    intro H. injection H as <- <-.
    pose proof (local_access P c d gs Read q Inputs U) as Auth. fold I in Auth.
    destruct (Core2Soundness.authorize_parts _ _ _ _ _ _ Auth) as [Raw _].
    split; [unfold atom_allowed, copy_allowed; now rewrite Auth|].
    econstructor; [exact Raw|]. rewrite (Core1Soundness.get_local_base _ _ _ _ Base). exact Get.
  - destruct (nth_error (parameters d) n) as [[pm t0]|] eqn:Formal; [|discriminate].
    destruct (loan_mode pm) as [m|] eqn:Mode; [|discriminate].
    destruct (get_fields t0 fs) as [u|] eqn:Path; [|discriminate].
    destruct (shape_eqb u int_ty) eqn:IsInt; [|discriminate].
    apply shape_eqb_spec in IsInt. subst u. intro H. injection H as <- <-.
    destruct (param_access P c d gs n fs pm t0 m int_ty Inputs Formal Mode Path)
      as [p [via [b [Auth Reach]]]]. fold I in Auth.
    assert (AuthR : authorize I (callee_scope c gs) Read (Via n fs) = Some (p,via))
      by (destruct m; [exact Auth|exact (read_from_change _ _ _ _ Auth)]).
    destruct (Core2Soundness.authorize_parts _ _ _ _ _ _ AuthR) as [Raw _].
    split; [unfold atom_allowed, copy_allowed; now rewrite AuthR|].
    destruct (Reach G) as [Get [Ready Shape]].
    destruct b as [x|x|l r]; cbn in Shape; try discriminate. cbn in Ready. subst x.
    econstructor; [exact Raw|exact Get].
  - rewrite Usable. destruct (local_usable I Read q) eqn:U; [|discriminate].
    destruct (get G q) as [old|] eqn:Get; [|discriminate].
    destruct (ready_treeb old) eqn:Ready; [|discriminate].
    destruct (put G q (mark false (shape old))) as [G''|] eqn:Put; [|discriminate].
    intro H. injection H as <- <-.
    destruct (local_permit P c d gs Change q Inputs) as [Permit Pending]. fold I in Permit, Pending.
    split; [exact Pending|]. econstructor; try eassumption.
    + unfold owner_move_ok. now rewrite U, Permit.
    + now apply ready_treeb_spec.
Qed.

Definition sym_write (d : definition) (G : facts) (a : access) (t : ty) : option facts :=
  let I := callee_layout 0 d in
  match a with
  | Owner q =>
      if local_usable I Change q then
        match get G q with
        | Some old => if shape_eqb (shape old) t then put G q (mark true t) else None
        | None => None
        end
      else None
  | Via n fs =>
      match nth_error (parameters d) n with
      | Some (pm,t0) =>
          match loan_mode pm, get_fields t0 fs with
          | Some Exclusive, Some u => if shape_eqb u t then Some G else None
          | _,_ => None
          end
      | None => None
      end
  end.

Theorem sym_write_sound P c d gs G a t G' :
  inputs_ok P c d gs -> sym_write d G a t = Some G' ->
  write_type (callee_layout (length P) d) (callee_scope c gs) P G a t G'.
Proof.
  intros Inputs. set (I := callee_layout (length P) d).
  assert (Usable : forall i q, local_usable (callee_layout 0 d) i q = local_usable I i q)
    by reflexivity.
  destruct a as [q|n fs]; cbn [sym_write].
  - rewrite Usable. destruct (local_usable I Change q) eqn:U; [|discriminate].
    destruct (get G q) as [old|] eqn:Get; [|discriminate].
    destruct (shape_eqb (shape old) t) eqn:Shape; [|discriminate].
    apply shape_eqb_spec in Shape. intro Put.
    pose proof (local_access P c d gs Change q Inputs U) as Auth. fold I in Auth.
    destruct (Core2Soundness.authorize_parts _ _ _ _ _ _ Auth) as [Raw _].
    split; [eauto|]. econstructor; eassumption.
  - destruct (nth_error (parameters d) n) as [[pm t0]|] eqn:Formal; [|discriminate].
    destruct (loan_mode pm) as [[|]|] eqn:Mode; try discriminate.
    destruct (get_fields t0 fs) as [u|] eqn:Path; [|discriminate].
    destruct (shape_eqb u t) eqn:Shape; [|discriminate].
    apply shape_eqb_spec in Shape. subst u. intro H. injection H as <-.
    destruct (param_access P c d gs n fs pm t0 Exclusive t Inputs Formal Mode Path)
      as [p [via [b [Auth Reach]]]]. fold I in Auth. cbn [borrow_intent] in Auth.
    destruct (Core2Soundness.authorize_parts _ _ _ _ _ _ Auth) as [Raw _].
    split; [eauto|]. econstructor; [exact Raw|].
    destruct (Reach G) as [Get [Ready Sb]]. exists b. auto.
Qed.

Import Effects Modular.

Fixpoint fact_eqb (a b : tree bit) : bool :=
  match a, b with
  | Int x, Int y | Unit x, Unit y => Bool.eqb x y
  | Record l r, Record l' r' => fact_eqb l l' && fact_eqb r r'
  | _, _ => false
  end.

Lemma fact_eqb_spec a b : fact_eqb a b = true -> a = b.
Proof.
  revert b. induction a as [x|x|l IHl r IHr]; intros [y|y|l' r'] H; try discriminate;
    cbn in H.
  - apply Bool.eqb_prop in H. now subst.
  - apply Bool.eqb_prop in H. now subst.
  - apply andb_true_iff in H as [Hl Hr]. now rewrite (IHl _ Hl), (IHr _ Hr).
Qed.

Fixpoint facts_eqb (F G : facts) : bool :=
  match F, G with
  | [], [] => true
  | a :: F', b :: G' => fact_eqb a b && facts_eqb F' G'
  | _, _ => false
  end.

Lemma facts_eqb_spec F G : facts_eqb F G = true -> F = G.
Proof.
  revert G. induction F as [|a F IH]; intros [|b G] H; try discriminate; [reflexivity|].
  cbn in H. apply andb_true_iff in H as [Ha HF].
  now rewrite (fact_eqb_spec _ _ Ha), (IH _ HF).
Qed.

(* Evidence for one function: the callee's own facts at each listed PC. *)
Definition row := (nat * facts)%type.
Definition present (rows : list row) q G :=
  existsb (fun r => Nat.eqb (fst r) q && facts_eqb (snd r) G) rows.

Lemma present_in rows q G : present rows q G = true -> In (q,G) rows.
Proof.
  unfold present. rewrite existsb_exists. intros [[q' G'] [In Eq]].
  apply andb_true_iff in Eq as [Hq HG]. apply Nat.eqb_eq in Hq. cbn in *.
  apply facts_eqb_spec in HG. now subst.
Qed.

Definition sink_ok d rows (k : sink) t G :=
  match k with
  | Ignore q => present rows q G
  | Store a q =>
      match sym_write d G a t with Some G' => present rows q G' | None => false end
  | Test y n => shape_eqb t int_ty && present rows y G && present rows n G
  | Give => match returns d with Owned u => shape_eqb t u | _ => false end
  | _ => false
  end.

Definition node_ok g d rows (r : row) :=
  let '(pc,G) := r in
  match code g pc with
  | Some (Eval (Atom e) k) =>
      match sym_atom d G e with Some (t,G') => sink_ok d rows k t G' | None => false end
  | _ => false
  end.

Definition validate_fn g d entry rows :=
  present rows entry (Core2Typing.entry_facts d) && forallb (node_ok g d rows) rows.

Lemma sink_public d rows k t G : sink_ok d rows k t G = true -> public_sink k = true.
Proof. destruct k; try discriminate; reflexivity. Qed.

Section Function.
Variables (g : CallGraph.program) (d : definition) (rows : list row).
Variables (P : facts) (c : scope) (gs : list (option grant)) (s : saved) (tail : list saved).

Definition frame := CallGraph.Frame (callee_layout (length P) d) (callee_scope c gs) [] Live.empty.
Definition at_frame ph := State frame (s::tail) ph.

(* Within one Eval node the callee frame and scope never change. *)
Inductive local_inv : pred :=
| LAt pc G : In (pc,G) rows -> local_inv (at_frame (CallGraph.At pc)) (P ++ G)
| LCompute e k G t G' : sym_atom d G e = Some (t,G') -> sink_ok d rows k t G' = true ->
    local_inv (at_frame (CallGraph.Compute (Atom e) k)) (P ++ G)
| LDeliver v k G : sink_ok d rows k (shape v) G = true ->
    local_inv (at_frame (CallGraph.Deliver v k)) (P ++ G)
| LReturn v t G : returns d = Owned t -> shape v = t ->
    local_inv (at_frame (CallGraph.Unwind (Return v) [])) (P ++ G).

Hypothesis Inputs : inputs_ok P c d gs.
Hypothesis Sig : signature s = d.
Hypothesis Nodes : forallb (node_ok g d rows) rows = true.

Theorem local_stable D : stable g D impossible (result_at P s tail) local_inv.
Proof.
  intros k F Inv. unfold obligation.
  destruct Inv as [pc G In|e k G t G' Checked Sink|v k G Sink|v t G Ret Shape].
  - pose proof (proj1 (forallb_forall _ _) Nodes _ In) as Node. cbn [node_ok] in Node.
    destruct (code g pc) as [op|] eqn:Code; [|discriminate].
    destruct op; try discriminate. destruct e as [e|]; [|discriminate].
    destruct (sym_atom d G e) as [[t G']|] eqn:Checked; [|discriminate].
    assert (Step : decode g (at_frame (CallGraph.At pc)) = Next (at_frame (CallGraph.Compute (Atom e) dst))).
    { unfold decode, at_frame. cbn [here callers doing]. rewrite Code.
      cbn [dispatch_node node_step]. now rewrite (sink_public _ _ _ _ _ Node). }
    rewrite Step. cbn [route checks]. econstructor; eassumption.
  - change (decode g (at_frame (CallGraph.Compute (Atom e) k))) with
      (ReadAtom (callee_layout (length P) d) (callee_scope c gs) e
        (fun v => at_frame (CallGraph.Deliver v k))).
    cbn [route checks]. exists P, G, t, G'. split; [reflexivity|]. split; [reflexivity|].
    split; [exact (sym_atom_sound _ _ _ _ _ _ _ _ Inputs Checked)|].
    intros v Sv _. apply LDeliver. now rewrite Sv.
  - change (decode g (at_frame (CallGraph.Deliver v k))) with (deliver_step frame (s::tail) v k).
    destruct k; cbn [sink_ok] in Sink; try discriminate; cbn [deliver_step route checks].
    + econstructor. now apply present_in.
    + destruct (sym_write d G a (shape v)) as [G'|] eqn:W; [|discriminate].
      exists P, G, G'. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (sym_write_sound _ _ _ _ _ _ _ _ Inputs W)|].
      econstructor. now apply present_in.
    + apply andb_true_iff in Sink as [Sink No]. apply andb_true_iff in Sink as [Int Yes].
      destruct v as [z|u|l r]; try discriminate. cbn [route checks].
      destruct (Z.eqb z 0); econstructor; now apply present_in.
    + destruct (returns d) as [u| |] eqn:R; [|discriminate|discriminate]. apply shape_eqb_spec in Sink.
      eapply LReturn; eassumption.
  - change (decode g (at_frame (CallGraph.Unwind (Return v) []))) with
      (return_step frame (s::tail) (Return v)).
    cbn [return_step]. rewrite Sig, Ret, Shape, shape_eqb_refl. cbn [route checks].
    split; [cbn; rewrite length_app; lia|].
    replace (firstn (bottom (layout_of frame)) (P ++ G)) with P.
    + apply (ByValue P s tail t v); [now rewrite Sig|exact Shape].
    + cbn. now rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r, firstn_all.
Qed.
End Function.

Theorem validated_function g d entry rows D :
  validate_fn g d entry rows = true -> function_ok g D d entry.
Proof.
  intros V P c gs s tail _ Inputs Sig _ _.
  apply andb_true_iff in V as [Entry Nodes].
  exists (local_inv d rows P c gs s tail). split.
  - exact (LAt d rows P c gs s tail entry _ (present_in _ _ _ Entry)).
  - now apply local_stable.
Qed.

(* The program entry has an empty stack and no parameters. Its Give
   finishes the run. The postcondition is fixed by result shape and
   final facts, which the validator can decide. *)
Definition spec_of (t : ty) (G : facts) : spec := fun v F => shape v = t /\ F = G.

Definition main_d t0 := Def [] (Owned t0) [] Skip1 (ReturnOwned (Atom (Lit unit_val))).

Definition main_sink_ok t0 G0 rows (k : sink) t G :=
  match k with
  | Give => shape_eqb t t0 && facts_eqb G G0
  | _ => sink_ok (main_d t0) rows k t G
  end.

Definition main_node_ok g t0 G0 rows (r : row) :=
  let '(pc,G) := r in
  match code g pc with
  | Some (Eval (Atom e) k) =>
      match sym_atom (main_d t0) G e with
      | Some (t,G') => main_sink_ok t0 G0 rows k t G' | None => false end
  | _ => false
  end.

Lemma main_inputs t0 : inputs_ok [] empty_scope (main_d t0) [].
Proof.
  split; [constructor|]. split; [constructor|]. intros [|n]; discriminate.
Qed.

Section Main.
Variables (g : CallGraph.program) (t0 : ty) (G0 : facts) (rows : list row).
Definition top ph := State (CallGraph.Frame main_layout empty_scope [] Live.empty) [] ph.

Inductive main_inv : pred :=
| MAt pc G : In (pc,G) rows -> main_inv (top (CallGraph.At pc)) G
| MCompute e k G t G' : sym_atom (main_d t0) G e = Some (t,G') ->
    main_sink_ok t0 G0 rows k t G' = true -> main_inv (top (CallGraph.Compute (Atom e) k)) G
| MDeliver v k G : main_sink_ok t0 G0 rows k (shape v) G = true ->
    main_inv (top (CallGraph.Deliver v k)) G
| MReturn v : shape v = t0 -> main_inv (top (CallGraph.Unwind (Return v) [])) G0.

Hypothesis Nodes : forallb (main_node_ok g t0 G0 rows) rows = true.

Theorem main_stable D : stable g D (spec_of t0 G0) root main_inv.
Proof.
  intros k F Inv. unfold obligation. pose proof (main_inputs t0) as Inputs.
  destruct Inv as [pc G In|e k G t G' Checked Sink|v k G Sink|v Shape].
  - pose proof (proj1 (forallb_forall _ _) Nodes _ In) as Node. cbn [main_node_ok] in Node.
    destruct (code g pc) as [op|] eqn:Code; [|discriminate].
    destruct op; try discriminate. destruct e as [e|]; [|discriminate].
    destruct (sym_atom (main_d t0) G e) as [[t G']|] eqn:Checked; [|discriminate].
    assert (Public : public_sink dst = true) by (destruct dst; try discriminate; reflexivity).
    assert (Step : decode g (top (CallGraph.At pc)) = Next (top (CallGraph.Compute (Atom e) dst))).
    { unfold decode, top. cbn [here callers doing]. rewrite Code.
      cbn [dispatch_node node_step]. now rewrite Public. }
    rewrite Step. cbn [route checks]. econstructor; eassumption.
  - change (decode g (top (CallGraph.Compute (Atom e) k))) with
      (ReadAtom (callee_layout (length (@nil (tree bit))) (main_d t0))
        (callee_scope empty_scope []) e (fun v => top (CallGraph.Deliver v k))).
    cbn [route checks]. exists [], G, t, G'. split; [reflexivity|]. split; [reflexivity|].
    split; [exact (sym_atom_sound _ _ _ _ _ _ _ _ Inputs Checked)|].
    intros v Sv _. apply MDeliver. now rewrite Sv.
  - change (decode g (top (CallGraph.Deliver v k)))
      with (deliver_step (CallGraph.Frame main_layout empty_scope [] Live.empty) [] v k).
    destruct k; cbn [main_sink_ok sink_ok] in Sink; try discriminate;
      cbn [deliver_step route checks].
    + econstructor. now apply present_in.
    + destruct (sym_write (main_d t0) G a (shape v)) as [G'|] eqn:W; [|discriminate].
      exists [], G, G'. split; [reflexivity|]. split; [reflexivity|].
      split; [exact (sym_write_sound _ _ _ _ _ _ _ _ Inputs W)|].
      econstructor. now apply present_in.
    + apply andb_true_iff in Sink as [Sink No]. apply andb_true_iff in Sink as [Int Yes].
      destruct v as [z|u|l r]; try discriminate. cbn [route checks].
      destruct (Z.eqb z 0); econstructor; now apply present_in.
    + apply andb_true_iff in Sink as [St Fa]. apply shape_eqb_spec in St.
      apply facts_eqb_spec in Fa. subst G. now apply MReturn.
  - cbn. now split.
Qed.
End Main.

(* One table per listed function, in order, plus the entry table. *)
Definition validate (g : CallGraph.program) (evidence : list (list row)) pc F0 main_rows t0 G0 :=
  Nat.eqb (length evidence) (length (CallGraph.functions g)) &&
  forallb (fun x => let '((d,entry),rows) := x in validate_fn g d entry rows)
    (combine (CallGraph.functions g) evidence) &&
  present main_rows pc F0 && forallb (main_node_ok g t0 G0 main_rows) main_rows.

Lemma in_combine_left {A B} (l : list A) (l' : list B) x :
  In x l -> length l = length l' -> exists y, In (x,y) (combine l l').
Proof.
  revert l'. induction l as [|a l IH]; intros [|b l'] H E; try discriminate; [destruct H|].
  injection E as E. destruct H as [<-|H]; [exists b; now left|].
  destruct (IH l' H E) as [y Hy]. exists y. now right.
Qed.

Theorem validated_certified g evidence pc F0 main_rows t0 G0 :
  validate g evidence pc F0 main_rows t0 G0 = true ->
  certified g (spec_of t0 G0) pc F0.
Proof.
  unfold validate. intro V. rewrite !andb_true_iff in V.
  destruct V as [[[Len Fns] Entry] Nodes]. apply Nat.eqb_eq in Len.
  apply Modular.link with (D:=Modular.any).
  - intros d entry In.
    destruct (in_combine_left _ _ _ In (eq_sym Len)) as [rows Hr].
    pose proof (proj1 (forallb_forall _ _) Fns _ Hr) as V. cbn in V.
    exact (validated_function g d entry rows Modular.any V).
  - exists (main_inv t0 G0 main_rows). split.
    + exact (MAt t0 G0 main_rows pc F0 (present_in _ _ _ Entry)).
    + now apply main_stable.
Qed.

Module Controls.
(* Function 0 writes through its exclusive parameter. It is not called in
   this slice, but its table is still checked. Main stores, tests, moves. *)
Definition bump := CallCases.descriptor [(ByMut,int_ty)] (Owned int_ty).
Definition x : place := (0,[]).
Definition nodes := [
  Eval (Atom (Lit (int_val 5))) (Store (Owner x) 1);
  Eval (Atom (CopyInt (Owner x))) (Test 2 3);
  Eval (Atom (Move x)) Give;
  Eval (Atom (Move x)) Give;
  Eval (Atom (CopyInt (Via 0 []))) (Store (Via 0 []) 5);
  Eval (Atom (Lit (int_val 1))) Give].
Definition graph := CallGraph.Program [(bump,4)] (nth_error nodes) (fun _ => None).
Definition fn_rows : list row := [(4,[Int false]);(5,[Int false])].
Definition main_rows : list row := [(0,[Int false]);(1,[Int true]);(2,[Int true]);(3,[Int true])].

Example accepted : validate graph [fn_rows] 0 [Int false] main_rows int_ty [Int false] = true.
Proof. reflexivity. Qed.

Theorem certified_graph : certified graph (spec_of int_ty [Int false]) 0 [Int false].
Proof. exact (validated_certified _ _ _ _ _ _ _ accepted). Qed.

Example runs : CallCases.run graph CallCases.never [empty_cells int_ty] =
  Some (Done (int_val 5) [empty_cells int_ty] []).
Proof. reflexivity. Qed.

(* Each change is rejected by the boolean check, without a proof search. *)
(* Same tables; only PC 0 reads x before anything initializes it. *)
Example read_before_write :
  validate (CallGraph.Program [(bump,4)]
    (nth_error (Eval (Atom (CopyInt (Owner x))) (Store (Owner x) 1) :: skipn 1 nodes))
    (fun _ => None)) [fn_rows] 0 [Int false] main_rows int_ty [Int false] = false.
Proof. reflexivity. Qed.

Example shared_write :
  validate (CallGraph.Program [(CallCases.descriptor [(ByBorrow,int_ty)] (Owned int_ty),4)]
    (nth_error nodes) (fun _ => None)) [fn_rows] 0 [Int false] main_rows int_ty [Int false] = false.
Proof. reflexivity. Qed.

Example missing_table : validate graph [] 0 [Int false] main_rows int_ty [Int false] = false.
Proof. reflexivity. Qed.

Example wrong_final_facts :
  validate graph [fn_rows] 0 [Int false] main_rows int_ty [Int true] = false.
Proof. reflexivity. Qed.

Example wrong_result_shape :
  validate graph [fn_rows] 0 [Int false] main_rows (Unit tt) [Int false] = false.
Proof. reflexivity. Qed.
End Controls.

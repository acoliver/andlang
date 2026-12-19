From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph
  GraphCheck GraphCall GraphForward GraphNested.
From Core0 Require Core1 Effects CallCases.
Import ListNotations Core1 Core2.

(* Follow expression arguments only. This relation never enters a callee body. *)
Inductive contains_call (fn : nat) (actuals : list argument) : expression -> Prop :=
| here_call : contains_call fn actuals (Call fn actuals)
| below_call : forall f args e, In (TakeExpr e) args ->
    contains_call fn actuals e -> contains_call fn actuals (Call f args).

Lemma atom_continuation d0 Ss G a K :
  atomK d0 Ss G a K = true -> exists t H, K t H = true.
Proof.
  unfold atomK. destruct (atom_in d0 Ss G a) as [[t H]|]; [eauto|discriminate].
Qed.

(* In particular, a successful earlier expression cannot skip the check
   for the rest of the operands by ignoring its continuation. *)
Lemma reaches_continuation g d0 : forall Ss G e K,
  eval_ok g d0 Ss G e K = true -> exists t H, K t H = true.
Proof.
  fix IH 3. intros Ss G [a|f args] K Check; cbn [eval_ok] in Check.
  - eapply atom_continuation; exact Check.
  - destruct (nth_error (CallGraph.functions g) f) as [[d pc]|]; [|discriminate].
    destruct (returns d) as [t| |]; [|discriminate|discriminate].
    destruct (sym_reserve2 d0 true [] (parameters d) (map plain args)) as [[L gs]|];
      [|discriminate].
    apply andb_true_iff in Check as [_ Args].
    clear f pc. revert G Args.
    generalize (parameters d) at 1.
    induction args as [|a args Step]; intros [|[pm u] ps'] G Args; try discriminate.
    + cbn [args_with] in Args. apply andb_true_iff in Args as [_ End]. eauto.
    + destruct pm; discriminate.
    + destruct pm, a; cbn [args_with] in Args; try discriminate;
        try (eapply Step; exact Args).
      * destruct (atom_continuation _ _ _ _ _ Args) as [result [H Tail]].
        apply andb_true_iff in Tail as [_ Next]. eapply Step; exact Next.
      * destruct (atom_continuation _ _ _ _ _ Args) as [result [H Tail]].
        apply andb_true_iff in Tail as [_ Next]. eapply Step; exact Next.
      * destruct (IH _ _ _ _ Args) as [result [H Tail]].
        apply andb_true_iff in Tail as [_ Next]. eapply Step; exact Next.
Qed.

Lemma checked_operand g d0 Ss ps args G fin e :
  args_with (eval_ok g d0 Ss) d0 Ss ps args G fin = true ->
  In (TakeExpr e) args -> exists H K, eval_ok g d0 Ss H e K = true.
Proof.
  revert ps G. induction args as [|a args IH]; intros [|[pm t] ps] G Check Member;
    try contradiction; try discriminate.
  destruct pm, a; cbn [args_with] in Check; try discriminate;
    destruct Member as [Same|Later]; try discriminate;
    try (eapply IH; exact Check || exact Later).
  - destruct (atom_continuation _ _ _ _ _ Check) as [result [H Tail]].
    apply andb_true_iff in Tail as [_ Next]. eapply IH; eassumption.
  - destruct (atom_continuation _ _ _ _ _ Check) as [result [H Tail]].
    apply andb_true_iff in Tail as [_ Next]. eapply IH; eassumption.
  - injection Same as <-. eauto.
  - destruct (reaches_continuation _ _ _ _ _ _ Check) as [result [H Tail]].
    apply andb_true_iff in Tail as [_ Next]. eapply IH; eassumption.
Qed.

(* The stack may grow along the path, but the original loans remain. *)
Lemma checked_descendant g d0 fn actuals e :
  contains_call fn actuals e -> forall Ss G K,
  eval_ok g d0 Ss G e K = true ->
  exists layers H J, eval_ok g d0 (layers ++ Ss) H (Call fn actuals) J = true.
Proof.
  induction 1 as [|f args child Member Path IH]; intros Ss G K Check.
  - exists [], G, K. exact Check.
  - cbn [eval_ok] in Check.
    destruct (nth_error (CallGraph.functions g) f) as [[d pc]|]; [|discriminate].
    destruct (returns d) as [t| |]; [|discriminate|discriminate].
    destruct (sym_reserve2 d0 true [] (parameters d) (map plain args)) as [[L gs]|];
      [|discriminate].
    apply andb_true_iff in Check as [_ Args].
    destruct (checked_operand g d0 (L::Ss) _ _ _ _ _ Args Member) as [F [C Step]].
    destruct (IH _ _ _ Step) as [more [H [J Valid]]].
    exists (more ++ [L]), H, J. now rewrite <- app_assoc.
Qed.

Theorem descendant_compatible g d0 Ss G e K fn actuals d pc L gs x y :
  eval_ok g d0 Ss G e K = true ->
  contains_call fn actuals e ->
  nth_error (CallGraph.functions g) fn = Some (d,pc) ->
  sym_reserve2 d0 true [] (parameters d) (map plain actuals) = Some (L,gs) ->
  In (Some x) gs -> In y (concat Ss) -> compat_src x y = true.
Proof.
  intros Check Path Lookup Plan Grant Pending.
  destruct (checked_descendant _ _ _ _ _ Path _ _ _ Check) as [more [H [J Valid]]].
  cbn [eval_ok] in Valid. rewrite Lookup in Valid.
  destruct (returns d); [|discriminate|discriminate]. rewrite Plan in Valid.
  apply andb_true_iff in Valid as [R _]. unfold ready in R.
  apply andb_true_iff in R as [R _]. apply andb_true_iff in R as [_ Clear].
  unfold pend_ok in Clear. apply forallb_forall with (x:=x) in Clear; [|now apply in_somes].
  apply forallb_forall with (x:=y) in Clear; [exact Clear|].
  rewrite concat_app. now apply in_or_app; right.
Qed.

Module ThreeSlots.
(* read(&x, e, 9) reads x after e. A nested change writes to the
   chosen integer. The pass-through call adds a layer with no loans. *)
Definition read := CallCases.descriptor
  [(ByBorrow,int_ty);(ByTake,int_ty);(ByTake,int_ty)] (Owned int_ty).
Definition change_one := CallCases.descriptor [(ByMut,int_ty)] (Owned int_ty).
Definition pass := CallCases.descriptor [(ByTake,int_ty)] (Owned int_ty).
Definition x : place := (0,[]).
Definition y : place := (1,[]).
Definition write p := Call 1 [Lend (Owner p)].
Definition wrap e := Call 2 [TakeExpr e].
Definition graph e := CallGraph.Program [(read,1);(change_one,2);(pass,4)]
  (nth_error [
    CallGraph.Eval (Call 0 [Lend (Owner x); TakeExpr e; TakeLiteral (int_val 9)]) Give;
    CallGraph.Eval (Atom (CopyInt (Via 0 []))) Give;
    CallGraph.Eval (Atom (Lit (int_val 8))) (Store (Via 0 []) 3);
    CallGraph.Eval (Atom (CopyInt (Via 0 []))) Give;
    CallGraph.Eval (Atom (CopyInt (Owner x))) Give]) (fun _ => None).
Definition live : facts := [Int true; Int true].

Theorem no_table e evidence rows t G :
  contains_call 1 [Lend (Owner x)] e ->
  validate4 (graph e) evidence 0 live rows t G = false.
Proof.
  intro Path. destruct (validate4 _ _ _ _ _ _ _) eqn:Ok; [|reflexivity].
  unfold validate4 in Ok. apply andb_true_iff in Ok as [Before Nodes].
  apply andb_true_iff in Before as [_ Entry].
  pose proof (proj1 (forallb_forall _ _) Nodes _ (present_in _ _ _ Entry)) as Node.
  cbn [node4_ok graph code nth_error public_sink] in Node.
  apply andb_true_iff in Node as [_ CallOK].
  cbn [eval_ok] in CallOK.
  apply andb_true_iff in CallOK as [_ Args].
  destruct (checked_operand (graph e) (main_d t) [[(Shared,Loc x)]]
    (parameters read) [Lend (Owner x); TakeExpr e; TakeLiteral (int_val 9)] live _ e
    Args (or_intror (or_introl eq_refl))) as [H [K Check]].
  pose proof (descendant_compatible _ _ _ _ _ _ _ _ change_one 2
    [(Shared,Loc x)] [Some (Exclusive,Loc x)] (Exclusive,Loc x) (Shared,Loc x)
    Check Path eq_refl eq_refl (or_introl eq_refl) (or_introl eq_refl)) as Clash.
  discriminate.
Qed.

Definition tables : list (list row) :=
  [[(1,entry_facts read)];[(2,entry_facts change_one);(3,entry_facts change_one)];
   [(4,entry_facts pass)]].

Fixpoint wrapped (n : nat) (p : place) : expression :=
  match n with 0 => write p | S k => wrap (wrapped k p) end.
Theorem same_root n evidence rows t G :
  validate4 (graph (wrapped n x)) evidence 0 live rows t G = false.
Proof.
  apply no_table. induction n as [|n IH].
  - apply here_call.
  - eapply below_call; [now left|exact IH].
Qed.

(* Every wrapper adds an empty layer. Only the bottom layer lends x. *)
Lemma disjoint_operand n e Ss K :
  concat Ss = [(Shared,Loc x)] -> K int_ty live = true ->
  eval_ok (graph e) (main_d int_ty) Ss live (wrapped n y) K = true.
Proof.
  revert Ss K. induction n as [|n IH]; intros Ss K Stack Finish.
  - cbn [wrapped write eval_ok graph CallGraph.functions nth_error parameters returns
      sym_reserve2 map plain loan_mode].
    unfold ready, pend_ok, bounded. rewrite Stack. exact Finish.
  - cbn [wrapped wrap eval_ok graph CallGraph.functions nth_error parameters returns
      sym_reserve2 map plain loan_mode].
    unfold ready, pend_ok, bounded. rewrite Stack.
    apply andb_true_iff. split; [reflexivity|].
    cbn [args_with]. eapply IH; [exact Stack|].
    cbn [args_with]. rewrite Finish. reflexivity.
Qed.

Definition good n := graph (wrapped n y).
Theorem accepted n : validate4 (good n) tables 0 live [(0,live)] int_ty live = true.
Proof.
  unfold validate4. apply andb_true_iff. split; [reflexivity|].
  cbn [forallb]. apply andb_true_iff. split; [|reflexivity].
  cbn [node4_ok good graph code nth_error public_sink].
  apply andb_true_iff. split; [reflexivity|].
  cbn [eval_ok graph CallGraph.functions nth_error parameters returns
      sym_reserve2 map plain loan_mode].
  apply andb_true_iff. split; [reflexivity|].
  cbn [args_with]. eapply disjoint_operand; reflexivity.
Qed.
Theorem safe n : certified (good n) (spec_of int_ty live) 0 live.
Proof. exact (validated4_certified _ _ _ _ _ _ _ (accepted n)). Qed.
Example result a b :
  CallCases.run (good 1) CallCases.never [occupied (int_val a);occupied (int_val b)] =
  Some (Effects.Done (int_val a) [occupied (int_val a);occupied (int_val 8)] []).
Proof. reflexivity. Qed.
End ThreeSlots.

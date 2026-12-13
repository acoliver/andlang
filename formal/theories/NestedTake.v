From Stdlib Require Import List Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing Core2Soundness
  Core2Examples ArgumentLoan.
From Core0 Require Core1 Core1Typing Core1Soundness.
Import ListNotations Core1 Core2 Core2Typing Core2Examples.

(* The ownership shape of argument_take. The inner call moves a pair
   and returns its first field. The outer call reads the borrowed pair
   after the inner call returns. Both reads affect the caller's store. *)
Definition read_int a := Atom (CopyInt a).
Definition consume := Def [(ByTake,pair_ty)] (Owned int_ty) [] Skip1
  (ReturnOwned (read_int (Owner xs_first))).
Definition select_value := Def borrowed (Owned int_ty) [] Skip1
  (ReturnIf (read_int (Via 0 [Fst]))
     (ReturnOwned (read_int (Owner (1,[]))))
     (ReturnOwned (Atom (Lit (int_val 0))))).
Definition functions2 := [select_value;consume].
Definition second : place := (1,[]).
Definition nested_arg p := TakeExpr (Call 1 [TakeMove p]).
Definition example p := Program functions2
  (Assign1 (Owner (0,[Snd])) (Call 0 [Lend name_xs;nested_arg p])).

Lemma read_typed {T : table} I C P F a p via :
  authorize I C Read a = Some (p,via) -> get (P++F) p = Some (Int true) ->
  expr_type2 T I C P F (read_int a) int_ty F.
Proof.
  intros A Get. apply OwnMove_atom. split.
  - unfold atom_allowed, copy_allowed. now rewrite A.
  - eapply Core1Typing.OwnCopy_read; [exact (proj1 (authorize_parts _ _ _ _ _ _ A))|exact Get].
Qed.

Lemma read_slot {T : table} P C gs d p :
  inputs_ok P C d gs ->
  local_usable (callee_layout (length P) d) Read p = true ->
  get (entry_facts d) p = Some (Int true) ->
  expr_type2 T (callee_layout (length P) d) (callee_scope C gs)
    P (entry_facts d) (read_int (Owner p)) int_ty (entry_facts d).
Proof.
  intros [Bound [Mask _]] Usable Get.
  set (I := callee_layout (length P) d).
  assert (Fresh : length P <= fst (local I p)) by (unfold local, I; cbn; lia).
  eapply read_typed with (p:=local I p) (via:=[]).
  - unfold authorize, Core1.authorize. unfold I in *.
    rewrite Usable, (Core1Soundness.fresh_permitted _ _ Read _ [] Bound Fresh).
    cbn [andb].
    change (pending (callee_scope C gs)) with (pending C).
    now rewrite (fresh_pending _ _ Read _ Mask Fresh).
  - rewrite Core1Soundness.get_local_base; [exact Get|reflexivity].
Qed.

Lemma functions_typed : table_type functions2.
Proof.
  constructor.
  - split; [exact Logic.I|]. intros P C gs Inputs.
    destruct (proj2 (proj2 Inputs) 0 ByBorrow pair_ty Shared eq_refl eq_refl)
      as [g [via [_ [_ [A Ready]]]]].
    exists (entry_facts select_value). split; [constructor|].
    eapply OwnInit_tail_if with (G:=entry_facts select_value).
    + eapply read_typed.
      * exact (authorized_via_field _ _ _ _ _ _ [Fst] A).
      * apply int_ready_get, ready_at_append.
        exact (Core1Soundness.ready_subplace _ _ _ [Fst] int_ty Ready eq_refl).
    + eapply OwnMove_return; [reflexivity|]. apply read_slot; [exact Inputs|reflexivity|reflexivity].
    + eapply OwnMove_return; [reflexivity|]. apply OwnMove_atom. split; [reflexivity|constructor].
  - constructor; [|constructor]. split; [exact Logic.I|]. intros P C gs Inputs.
    exists (entry_facts consume). split; [constructor|].
    eapply OwnMove_return; [reflexivity|]. apply read_slot; [exact Inputs|reflexivity|reflexivity].
Qed.

Definition after_move := initial_facts ++ [mark false pair_ty].
Definition outer_grants := [xs_grant Shared;None].

Lemma outer_inputs t :
  inputs_ok (initial_facts ++ [t]) empty_scope select_value outer_grants.
Proof.
  split; [repeat constructor; cbn; lia|]. split; [constructor|].
  intros [|[|n]] pm u m Nth Mode; try (destruct n; discriminate).
  - inversion Nth; subst. inversion Mode; subst. eexists _,[0]; repeat split; try reflexivity.
    eexists; repeat split; reflexivity.
  - inversion Nth; subst. discriminate.
Qed.

Lemma inner_inputs t :
  inputs_ok (initial_facts ++ [t]) (protect empty_scope receiver_mask) consume [None].
Proof.
  split; [repeat constructor|]. split; [repeat constructor; cbn; lia|].
  intros [|n] pm u m Nth Mode; [|destruct n; discriminate].
  inversion Nth; subst. discriminate.
Qed.

Theorem different_root_typed : program_type (example second) two_pairs.
Proof.
  split; [exact functions_typed|]. exists after_move.
  eapply OwnInit_assign with (G:=after_move) (t:=int_ty).
  - eapply OwnParam_call_owned with (d:=select_value) (L:=receiver_mask) (gs:=outer_grants).
    + reflexivity.
    + reflexivity.
    + apply OwnExcl_reserve; [reflexivity|apply outer_inputs].
    + eapply OwnParam_lend; [reflexivity|].
      eapply OwnParam_take_expr; [reflexivity| |constructor].
      eapply OwnParam_call_owned with (d:=consume) (L:=[]) (gs:=[None]).
      * reflexivity.
      * reflexivity.
      * apply OwnExcl_reserve; [reflexivity|apply inner_inputs].
      * eapply OwnParam_take_expr; [reflexivity| |constructor].
        apply OwnMove_atom. split; [reflexivity|].
        eapply Core1Typing.OwnMove_owner with (old:=mark true pair_ty); try reflexivity; cbn; auto.
      * apply inner_inputs.
    + apply outer_inputs.
  - split; [eexists _,[]; reflexivity|].
    eapply Core1Typing.OwnInit_assign_owner with (old:=Int true) (via:=[]); reflexivity.
Qed.

(* Invert both calls to the move itself. In particular, the rejection
   does not depend on the outer recheck after argument evaluation. *)
Local Ltac open_call :=
  match goal with E : expr_type2 _ _ _ _ _ (Call _ _) _ _ |- _ =>
    inversion E; subst; clear E end;
  match goal with E : nth_error functions2 _ = Some _ |- _ =>
    cbn in E; inversion E; subst; clear E end;
  match goal with E : call_plan _ _ _ _ _ _ _ _ |- _ =>
    inversion E; subst; clear E end;
  match goal with E : reserve _ _ _ _ _ _ = Some _ |- _ =>
    inversion E; subst; clear E end.

Local Ltac open_arg :=
  match goal with E : arguments_type _ _ _ _ _ _ (_::_) _ |- _ =>
    inversion E; subst; clear E end;
  repeat match goal with E : owned_argument _ = Some _ |- _ =>
    cbn in E; inversion E; subst; clear E end.

Theorem same_root_rejected F : ~ program_type (example xs) F.
Proof.
  intros [_ [G T]]. change (stmt_type2 functions2 main_layout empty_scope [] F
    (Assign1 (Owner (0,[Snd])) (Call 0 [Lend name_xs;nested_arg xs])) G) in T.
  inversion T; subst; clear T.
  open_call. open_arg. open_arg. open_call. open_arg.
  match goal with E : expr_type2 _ _ _ _ _ (Atom _) _ _ |- _ =>
    inversion E; subst; clear E end.
  pose proof (proj2 (argument_protected main_layout empty_scope borrowed
    [Lend name_xs;nested_arg xs] receiver_mask outer_grants (lend_grant Shared xs [])
    eq_refl (or_introl eq_refl))) as Protected.
  match goal with E : atom_type _ _ _ _ (Move _) _ _ |- _ =>
    pose proof (Protected xs _ _ _ _ E) as Disjoint; discriminate Disjoint end.
Qed.

(* The shared pair survives, the consumed slot is empty, and the
   assignment to the shared pair is permitted only after the return. *)
Theorem different_root_result a b c d :
  replay 48 (start (example second) [occupied (pair_val a b);occupied (pair_val c d)]) =
  Done [occupied (pair_val a (if Z.eqb a 0 then 0%Z else c));empty_cells pair_ty].
Proof. destruct a; reflexivity. Qed.

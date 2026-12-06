From Stdlib Require Import List Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core1 Core1Typing Core1Soundness.
Import ListNotations.

Definition table_place : place := (0,[]).
Definition key_place : place := (1,[]).
Definition pair_ty : ty := Record int_ty int_ty.
Definition lookup_params : formals := [(ByBorrow,pair_ty); (ByBorrow,int_ty)].
Definition lookup_result := View Shared int_ty (Named [0]).
Definition lookup := Def lookup_params lookup_result [] Skip1 (ReturnView (Via 0 [Fst])).
Definition local_escape := Def lookup_params lookup_result [int_ty]
  (Assign1 (Owner (2,[])) (Atom (Lit (int_val 5)))) (ReturnView (Owner (2,[]))).
Definition lookup_args := [Lend (Owner table_place); Lend (Owner key_place)].
Definition lookup_facts : facts := [Record (Int true) (Int true); Int true].
Definition lookup_store : store := [occupied (Record (int_val 7) (int_val 9)); occupied (int_val 3)].
Definition lookup_grants := [Some (lend_grant Shared table_place []); Some (lend_grant Shared key_place [])].

Lemma lookup_inputs : forall d,
    parameters d = lookup_params -> inputs_ok lookup_facts empty_scope d lookup_grants.
Proof.
  intros d D. split.
  { do 2 (constructor; [constructor; [cbn; lia|constructor]|]); constructor. }
  intros [|[|n]] pm t m E L; rewrite D in E; cbn in E;
    try (destruct n; discriminate); inversion E; subst; inversion L; subst; clear E L;
    eexists _,[_]; repeat split; try reflexivity;
    eexists; repeat split; reflexivity.
Qed.

Example local_view_rejected : forall T, ~ function_type T local_escape.
Proof.
  intros T [_ Body].
  destruct (Body lookup_facts empty_scope lookup_grants (lookup_inputs local_escape eq_refl)) as [H [_ Bad]].
  inversion Bad.
Qed.

Lemma lookup_selector : forall n fs,
    selector lookup_params Shared int_ty (Named [0]) n fs -> n = 0 /\ (fs = [Fst] \/ fs = [Snd]).
Proof.
  intros n fs [[<-|[]] [pm [t [m [E [_ [_ Path]]]]]]].
  cbn in E. inversion E; subst. destruct fs as [|f [|f' fs]]; cbn in Path; try discriminate.
  - destruct f; auto.
  - destruct f, f'; discriminate.

Qed.

Lemma lookup_typed : forall T, function_type T lookup.
Proof.
  intro T. split.
  - split; [discriminate|]. split.
    + constructor; [exact (fun h => h)|constructor].
    + constructor; [exists ByBorrow, pair_ty, Shared; (repeat split; reflexivity)|constructor].
  - intros P C gs Inputs. exists (entry_facts lookup). split; [constructor|].
    eapply OwnRefReturn_origin; [reflexivity|]. split; [left; reflexivity|].
    exists ByBorrow,pair_ty,Shared. repeat split; reflexivity.
Qed.

Definition set_key := Assign1 (Owner key_place) (Atom (Lit (int_val 4))).
Definition set_table := Assign1 (Owner table_place) (Atom (Lit (Record (int_val 0) (int_val 0)))).
Definition read_result := Eval1 (Atom (CopyInt (Via 0 []))).
Definition good_lookup := RefCall 0 lookup_args (Seq1 set_key read_result).
Definition bad_lookup := RefCall 0 lookup_args (Seq1 set_table read_result).

Lemma lookup_arguments :
    arguments_type main_layout empty_scope [] [] lookup_facts lookup_params lookup_args lookup_facts lookup_grants.
Proof.
  eapply OwnParam_cons.
  - eapply OwnParam_lend; [reflexivity|reflexivity|reflexivity|].
    eexists; repeat split; reflexivity.
  - eapply OwnParam_cons; [|apply OwnParam_nil].
    eapply OwnParam_lend; [reflexivity|reflexivity|reflexivity|].
    eexists; repeat split; reflexivity.
Qed.

Example lookup_key_write_typed : program_type (Program [lookup] good_lookup) lookup_facts.
Proof.
  split; [constructor; [apply lookup_typed|constructor]|].
  exists lookup_facts. eapply OwnRefReturn_ref_call with (d := lookup) (gs := lookup_grants).
  - reflexivity.
  - reflexivity.
  - exact lookup_arguments.
  - apply lookup_inputs. reflexivity.
  - intros n fs Sel. apply lookup_selector in Sel as [-> [-> | ->]];
      eexists; (split; [reflexivity|]); eapply OwnInit_seq with (G := lookup_facts).
    all: try (eapply OwnMove_eval, OwnMove_atom, OwnCopy_read; reflexivity).
    all: eapply OwnInit_assign; [apply OwnMove_atom, OwnRefWhere_literal|];
      eapply OwnInit_assign_owner with (old := Int true); reflexivity.
Qed.

Lemma arguments_deterministic : forall I C P seen F ps args G gs,
    arguments_type I C P seen F ps args G gs -> forall G' gs',
    arguments_type I C P seen F ps args G' gs' -> G' = G /\ gs' = gs.
Proof.
  intros I C P seen F ps args G gs A. induction A as
    [seen F | seen F p a seen' G g ps args H gs One Rest IH]; intros G' gs' A'; inversion A'; subst.
  - auto.
  - match goal with Other : argument_type _ _ _ _ _ _ _ _ _ _ |- _ =>
      first [constr_eq One Other; fail 1 | rename Other into Two]
    end.
    assert (Eq : forall i c pfx mask facts0 param actual a1 f1 g1,
      argument_type i c pfx mask facts0 param actual a1 f1 g1 ->
      forall a2 f2 g2, argument_type i c pfx mask facts0 param actual a2 f2 g2 ->
      a1 = a2 /\ f1 = f2 /\ g1 = g2).
    { intros i c pfx mask facts0 param actual a1 f1 g1 A1 a2 f2 g2 A2.
      destruct A1; inversion A2; subst; try (repeat split; congruence).
      - repeat split; try reflexivity.
        match goal with X : atom_type _ _ _ _ (Move _) _ _, Y : atom_type _ _ _ _ (Move _) _ _ |- _ =>
          inversion X; inversion Y; subst; congruence
        end. }
    destruct (Eq _ _ _ _ _ _ _ _ _ _ One _ _ _ Two) as [<- [<- <-]].
    destruct (IH _ _ ltac:(eassumption)) as [-> ->]. auto.
Qed.

Example lookup_table_write_rejected : forall G,
    ~ stmt_type1 [lookup] main_layout empty_scope [] lookup_facts bad_lookup G.
Proof.
  intros G H. inversion H; subst.
  match goal with E : nth_error _ 0 = _ |- _ => inversion E; subst end.
  try match goal with E : returns lookup = View _ _ _ |- _ => inversion E; subst end.
  match goal with A : arguments_type _ _ _ _ _ _ _ _ _ |- _ =>
    destruct (arguments_deterministic _ _ _ _ _ _ _ _ _ lookup_arguments _ _ A) as [-> ->]
  end.
  assert (Sel : selector lookup_params Shared int_ty (Named [0]) 0 [Fst]).
  { split; [left; reflexivity|]. exists ByBorrow,pair_ty,Shared. repeat split; reflexivity. }
  match goal with H : forall n fs, selector _ _ _ _ n fs -> _ |- _ =>
    destruct (H 0 [Fst] Sel) as [D [E B]]; cbn in E; inversion E; subst;
    inversion B; subst
  end.
  match goal with B : stmt_type1 _ _ _ _ _ set_table _ |- _ => inversion B; subst end.
  match goal with W : write_type _ _ _ _ (Owner _) _ _ |- _ => inversion W; subst end.
  discriminate.
Qed.

Definition pair_call := Def [(ByMut,int_ty); (ByBorrow,int_ty)] (Owned (shape unit_val))
  [] Skip1 (ReturnOwned (Atom (Lit unit_val))).
Definition alias_call := Eval1 (Call 0 [Lend (Owner table_place); Lend (Owner table_place)]).
Example same_mut_and_borrow_rejected : forall F G,
    ~ stmt_type1 [pair_call] main_layout empty_scope [] F alias_call G.
Proof.
  intros F G S. inversion S; subst.
  match goal with E : expr_type1 _ _ _ _ _ (Call _ _) _ _ |- _ => inversion E; subst end.
  match goal with E : nth_error _ 0 = _ |- _ => inversion E; subst end.
  match goal with A : arguments_type _ _ _ _ _ _ (_::_) _ _ |- _ => inversion A; subst; clear A end.
  match goal with A : argument_type _ _ _ _ _ _ (Lend _) _ _ _ |- _ => inversion A; subst; clear A end.
  cbn in *. repeat match goal with E : Some _ = Some _ |- _ => inversion E; subst; clear E end.
  match goal with A : arguments_type _ _ _ _ _ _ (_::_) _ _ |- _ => inversion A; subst; clear A end.
  match goal with A : argument_type _ _ _ _ _ _ (Lend _) _ _ _ |- _ => inversion A; subst end.
  cbn in *. repeat match goal with E : Some _ = Some _ |- _ => inversion E; subst; clear E end.
  discriminate.
Qed.

Definition take_identity := Def [(ByTake,int_ty)] (Owned int_ty) [] Skip1
  (ReturnOwned (Atom (Move table_place))).
Definition call_take := Eval1 (Call 0 [TakeMove table_place]).
Definition use_after_take := Seq1 call_take (Eval1 (Atom (CopyInt (Owner table_place)))).
Example use_after_take_rejected : forall G,
    ~ stmt_type1 [take_identity] main_layout empty_scope [] [Int true] use_after_take G.
Proof.
  intros G S. inversion S; subst.
  match goal with A : stmt_type1 _ _ _ _ _ call_take _ |- _ => inversion A; subst; clear A end.
  match goal with A : expr_type1 _ _ _ _ _ (Call _ _) _ _ |- _ => inversion A; subst; clear A end.
  match goal with E : nth_error _ 0 = _ |- _ => inversion E; subst end.
  match goal with A : arguments_type _ _ _ _ _ _ (_::_) _ _ |- _ => inversion A; subst; clear A end.
  match goal with A : argument_type _ _ _ _ _ _ (TakeMove _) _ _ _ |- _ => inversion A; subst; clear A end.
  match goal with A : atom_type _ _ _ _ (Move _) _ _ |- _ => inversion A; subst; clear A end.
  cbn in *. repeat match goal with E : Some _ = Some _ |- _ => inversion E; subst; clear E end.
  match goal with A : arguments_type _ _ _ _ _ _ [] _ _ |- _ => inversion A; subst; clear A end.
  match goal with A : stmt_type1 _ _ _ _ _ (Eval1 _) _ |- _ => inversion A; subst; clear A end.
  match goal with A : expr_type1 _ _ _ _ _ (Atom _) _ _ |- _ => inversion A; subst; clear A end.
  match goal with A : atom_type _ _ _ _ (CopyInt _) _ _ |- _ => inversion A; subst; clear A end.
  cbn in *. repeat match goal with E : Some _ = Some _ |- _ => inversion E; subst; clear E end.
  discriminate.
Qed.

Fixpoint replay (fuel : nat) (c : config) : outcome :=
  match fuel with
  | 0 => More c
  | S n => match advance c with More next => replay n next | o => o end
  end.

Example lookup_executes : replay 25 (start (Program [lookup] good_lookup) lookup_store) =
    Done [occupied (Record (int_val 7) (int_val 9)); occupied (int_val 4)].
Proof. reflexivity. Qed.

Example take_and_return_executes :
    replay 20 (start (Program [take_identity] call_take) [occupied (int_val 5)]) = Done [Int None].
Proof. reflexivity. Qed.

Definition recursive := Def [] (Owned int_ty) [] Skip1 (ReturnOwned (Call 0 [])).
Example recursion_typed : program_type (Program [recursive] (Eval1 (Call 0 []))) [].
Proof.
  assert (Calls : forall I C P F, scope_bounded (length (P++F)) C ->
      expr_type1 [recursive] I C P F (Call 0 []) int_ty F).
  { intros. eapply OwnParam_call_owned with (d := recursive) (gs := []).
    - reflexivity.
    - reflexivity.
    - constructor.
    - split.
      + unfold scope_bounded, callee_scope; simpl. now rewrite app_nil_r.
      + intros [|n] * E; discriminate. }
  split.
  - constructor; [|constructor]. split; [exact Logic.I|].
    intros P C gs [Bound _]. eexists. split; [apply OwnInit_skip|].
    eapply OwnMove_return; [reflexivity|apply Calls].
    now change (scope_bounded (length (P++[])) (callee_scope C gs)); rewrite app_nil_r.
  - eexists. eapply OwnMove_eval, Calls. constructor.
Qed.

Lemma take_identity_typed : forall T, function_type T take_identity.
Proof.
  intro T. split; [exact Logic.I|]. intros P C gs [Bound _].
  exists (entry_facts take_identity). split; [constructor|].
  eapply OwnMove_return; [reflexivity|]. apply OwnMove_atom.
  eapply OwnMove_owner with (old := Int true).
  - unfold owner_move_ok. cbn [local_usable callee_layout modes parameters map fst andb].
    change (permit (callee_scope C gs) Change (local (callee_layout (length P) take_identity) table_place) [] = true).
    eapply fresh_permitted; [exact Bound|]. unfold local. simpl. lia.
  - reflexivity.
  - reflexivity.
  - reflexivity.
Qed.

Example take_identity_program_typed : program_type (Program [take_identity] call_take) [Int true].
Proof.
  split; [constructor; [apply take_identity_typed|constructor]|].
  exists [Int false]. eapply OwnMove_eval, OwnParam_call_owned with (d := take_identity) (gs := [None]).
  - reflexivity.
  - reflexivity.
  - eapply OwnParam_cons; [|apply OwnParam_nil]. apply OwnParam_take_move; [reflexivity|].
    eapply OwnMove_owner with (old := Int true); reflexivity.
  - split; [constructor|]. intros [|n] * E L.
    + inversion E; subst; discriminate.
    + destruct n; discriminate.
Qed.

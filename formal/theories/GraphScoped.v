From Stdlib Require Import List Bool Arith ZArith.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing GraphForward
  GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Soundness Semantics CallGraph CallCases Live.
Import ListNotations Core1 Core2.

(* Caller side only, after cleanup has restored the caller prefix. The
   callee still owes a provenance proof: a shape alone does not say where
   borrowed components came from. This is not a case of validate10. *)
Record scoped_result := ScopedResult { payload : ty; derives : origins }.

(* Retain the whole argument even for a result with no active payload
   (e.g. None). Do not silently pick one of several declared origins. *)
Definition single_origin (ps : formals) (r : scoped_result) : option (nat * ty) :=
  match origin_indices ps (derives r) with
  | [i] => match nth_error ps i with
           | Some (ByBorrow,t) => Some (i,t)
           | _ => None
           end
  | _ => None
  end.

(* The first carrier is immutable. Its fresh slot and the borrowed
   argument are protected together, in addition to all outer loans. *)
Definition bind_scoped (ps : formals) r gs (X : scope) (M : store) (v : value) :=
  match single_origin ps r with
  | Some (i,_) =>
      match nth_error gs i, origin_locks gs Shared [i] with
      | Some (Some g), Some L =>
          match grant_mode g with
          | Shared => if shape_eqb (shape v) (payload r) then
              Some (M ++ [occupied v], protect X ((Shared,(length M,[])) :: L))
            else None
          | Exclusive => None
          end
      | _, _ => None
      end
  | None => None
  end.

(* A row without the carrier association cannot justify this successor.
   Test both halves on the same row, never by independent searches. *)
Definition scoped_row := (row8 * (nat * src))%type.
Definition scoped_cont (rows : list scoped_row) (ps : formals) r
    (gsym : list (option plan)) q (G : facts) ls nm :=
  match single_origin ps r with
  | Some (i,_) =>
      match nth_error gsym i with
      | Some (Some ((Shared,s),_)) =>
          existsb (fun row =>
            present8 [fst row] q (G ++ [mark true (payload r)]) ls nm &&
            Nat.eqb (fst (snd row)) (length G) && src_eqb (snd (snd row)) s) rows
      | _ => false
      end
  | None => false
  end.

Lemma scoped_cont_in rows ps r gsym q G ls nm :
  scoped_cont rows ps r gsym q G ls nm = true ->
  exists i t s ch,
    single_origin ps r = Some (i,t) /\ nth_error ps i = Some (ByBorrow,t) /\
    nth_error gsym i = Some (Some ((Shared,s),ch)) /\
    In ((q,G ++ [mark true (payload r)],ls,nm),(length G,s)) rows.
Proof.
  unfold scoped_cont. destruct (single_origin ps r) as [[i t]|] eqn:One; [|discriminate].
  destruct (nth_error gsym i) as [[[[m s] ch]|]|] eqn:At; try discriminate.
  destruct m; [|discriminate]. rewrite existsb_exists.
  intros [[row [k source]] [Hin Ok]]. rewrite !andb_true_iff in Ok.
  destruct Ok as [[Present Slot] Origin]. cbn [fst snd] in Present, Slot, Origin.
  apply Nat.eqb_eq in Slot. apply src_eqb_spec in Origin.
  apply present8_in in Present. destruct Present as [Eq|[]]. subst row k source.
  exists i,t,s,ch. split; [reflexivity|]. split; [|auto].
  unfold single_origin in One.
  destruct (origin_indices ps (derives r)) as [|n [|j rest]]; try discriminate.
  destruct (nth_error ps n) as [[pm u]|] eqn:E; [|discriminate].
  destruct pm; try discriminate. now injection One as <- <-.
Qed.

Lemma append_payload F M v t : matches F M -> shape v = t ->
  matches (F ++ [mark true t]) (M ++ [occupied v]).
Proof.
  intros H <-. apply Core1Soundness.related_app; [exact H|].
  constructor; [apply Soundness.filled_matches|constructor].
Qed.

(* I and C interpret the caller's symbolic sources. X is the scope at
   the call site, including its private names and enclosing holds. *)
Theorem scoped_back_single I C X P G d r gsym rows q ls nm M v :
  bottom I = length P ->
  inputs_ok (P ++ G) X d (realG3 I C gsym) ->
  matches (P ++ G) M -> shape v = payload r ->
  scoped_cont rows (parameters d) r gsym q G ls nm = true ->
  exists i t s,
    single_origin (parameters d) r = Some (i,t) /\
    (exists ch, nth_error gsym i = Some (Some ((Shared,s),ch))) /\
    In ((q,G ++ [mark true (payload r)],ls,nm),(length G,s)) rows /\
    Core1Typing.ready_at (P ++ G) (rplace I C s) t /\
    bind_scoped (parameters d) r (realG3 I C gsym) X M v =
      Some (M ++ [occupied v], protect X (realL I C
        [(Shared,Loc (length G,[])); (Shared,s)])) /\
    matches (P ++ (G ++ [mark true (payload r)])) (M ++ [occupied v]).
Proof.
  intros Base Inputs Match Shape Cont.
  destruct (scoped_cont_in _ _ _ _ _ _ _ _ Cont) as [i [t [s [ch [One [Formal [At Row]]]]]]].
  destruct (param_grant _ _ _ _ i ByBorrow t Shared Inputs Formal eq_refl)
    as [g [Gn [_ [_ [_ Ready]]]]].
  unfold realG3 in Gn. rewrite nth_error_map, At in Gn. injection Gn as <-.
  exists i,t,s. split; [exact One|]. split; [now exists ch|].
  split; [exact Row|]. split; [exact Ready|].
  split.
  - unfold bind_scoped. rewrite One, origin_locks_real.
    cbn [vfp]. rewrite At. unfold realG3. rewrite nth_error_map, At.
    cbn [option_map rg3 lend_grant grant_mode fst snd].
    rewrite Shape, shape_eqb_refl, <- (Core1Soundness.matches_length _ _ Match), length_app.
    unfold realL, rplace, local. cbn [map fst snd]. now rewrite Base.
  - rewrite app_assoc. exact (append_payload _ _ _ _ Match Shape).
Qed.

(* Derive the saved grants from the caller's reservation, not merely a
   list of ready addresses. In particular an unresolved Par cannot rely
   on rplace's fallback address. The effective scope keeps the caller's
   private names as well as its pending argument layers. *)
Section Caller.
Variables (d0 : definition) (P : facts) (c : scope) (gs0 : list (option grant)).
Let I := I5 d0 P.
Let C := C5 c gs0.

Theorem scoped_back_frame (ls : list lj) Ss nm ns d args L gsym G r rows q M v :
  inputs_ok P c d0 gs0 -> disjoint_grants gs0 ->
  wfl d0 (map fst ls) -> nrel d0 I C nm ns -> VS d0 Ss ->
  sym_reserve3 d0 (map fst ls) true [] (parameters d) (map plain args) = Some (L,gsym) ->
  ready5 d0 (map fst ls) (Ss ++ [nl nm]) d gsym G = true ->
  matches (P ++ G) M -> shape v = payload r ->
  scoped_cont rows (parameters d) r gsym q G ls nm = true ->
  let X := CallGraph.effective (frame8 d0 P c gs0 ls Ss ns) in
  exists i t s,
    single_origin (parameters d) r = Some (i,t) /\ found C s /\
    In ((q,G ++ [mark true (payload r)],ls,nm),(length G,s)) rows /\
    Core1Typing.ready_at (P ++ (G ++ [mark true (payload r)])) (rplace I C s) t /\
    bind_scoped (parameters d) r (realG3 I C gsym) X M v =
      Some (M ++ [occupied v], protect X (realL I C
        [(Shared,Loc (length G,[])); (Shared,s)])) /\
    matches (P ++ (G ++ [mark true (payload r)])) (M ++ [occupied v]).
Proof.
  intros Inputs Dis W R Vs Plan Ready Match Shape Cont X.
  destruct (nested_reserve5 P c d0 gs0 Inputs Dis (map fst ls) (Ss ++ [nl nm])
    d args L gsym G W (VS_names d0 Ss _ Vs (nrel_valid _ _ _ _ _ R)) Plan Ready) as [Res [_ Ent]].
  assert (Call : inputs_ok (P ++ G) X d (realG3 I C gsym)).
  { unfold X. rewrite (eff8 d0 P c gs0 ls Ss nm ns R).
    exact (pushed_inputs d0 P c gs0 Inputs Dis ls Ss d gsym G nm ns W R Vs Ent Ready
      (reserve_disjoint _ _ _ _ _ _ _ _ Res)). }
  destruct (scoped_back_single I C X P G d r gsym rows q ls nm M v eq_refl Call Match Shape Cont)
    as [i [t [s [One [[ch Nth] [Row [At [Bind Store]]]]]]]].
  exists i,t,s. split; [exact One|]. split.
  - exact (found_valid P c d0 gs0 Inputs Shared s (proj1 (Ent _ (nth_error_In _ _ Nth)))).
  - split; [exact Row|]. split.
    + rewrite app_assoc. now apply Core2Soundness.ready_at_append.
    + now split.
Qed.
End Caller.

(* Pending protections apply even when an access uses a grant whose
   ancestors would otherwise permit the change. Reads retain all prior
   restrictions. *)
Lemma scoped_access I X slot origin i a p via :
  authorize I (protect X [(Shared,slot);(Shared,origin)]) i a = Some (p,via) <->
  authorize I X i a = Some (p,via) /\
  (i = Read \/ (overlaps p slot = false /\ overlaps p origin = false)).
Proof.
  split.
  - intro A. destruct (Core2Soundness.authorize_parts _ _ _ _ _ _ A) as [Raw Clear].
    cbn [granted pending protect] in Raw, Clear.
    rewrite GraphCall.clear_app in Clear. apply andb_true_iff in Clear as [Extra Old].
    split; [unfold authorize; now rewrite Raw, Old|].
    destruct i; [now left|right]. cbn [clear_of forallb] in Extra.
    rewrite !andb_true_iff, !negb_true_iff in Extra. tauto.
  - intros [A E]. apply authorize_protect; [exact A|].
    destruct E as [->|[S O]]; [reflexivity|].
    destruct i; [reflexivity|]. cbn [clear_of forallb]. now rewrite S, O.
Qed.

Lemma scoped_move I X slot origin p :
  atom_allowed I (protect X [(Shared,slot);(Shared,origin)]) (Move p) = true ->
  overlaps (local I p) slot = false /\ overlaps (local I p) origin = false /\
  atom_allowed I X (Move p) = true.
Proof.
  unfold atom_allowed. cbn [protect pending]. rewrite GraphCall.clear_app.
  intros H. apply andb_true_iff in H as [Extra Old].
  cbn [clear_of forallb] in Extra.
  rewrite !andb_true_iff, !negb_true_iff in Extra. tauto.
Qed.

Module Controls.
Definition ps : formals := [(ByTake,int_ty);(ByBorrow,int_ty)].
Definition pair := ScopedResult (Record int_ty int_ty) (Default false).
Definition field_source := Loc (0,[Fst]).
Definition plans : list (option plan) :=
  [None; Some ((Shared,field_source),Chain [] field_source)].
Definition G : facts := [Record (Int true) (Int true)].
Definition next pc k s : scoped_row :=
  ((pc,G ++ [mark true (payload pair)],[],no_names),(k,s)).
Definition check rows := scoped_cont rows ps pair plans 7 G [] no_names.

Example accepts : check [next 7 1 field_source] = true.
Proof. reflexivity. Qed.
Example cannot_mix_rows :
  check [next 7 1 (Loc (0,[Snd])); next 8 1 field_source; next 7 0 field_source] = false.
Proof. reflexivity. Qed.
Example needs_initialized_result :
  check [((7,G ++ [mark false (payload pair)],[],no_names),(1,field_source))] = false.
Proof. reflexivity. Qed.
Example restricted :
  single_origin ps (ScopedResult int_ty (Named [])) = None /\
  single_origin ps (ScopedResult int_ty (Named [0])) = None /\
  single_origin ps (ScopedResult int_ty (Named [2])) = None /\
  single_origin [(ByMut,int_ty)] pair = None /\
  single_origin [(ByBorrow,int_ty);(ByBorrow,int_ty)] pair = None /\
  scoped_cont [next 7 1 field_source] ps pair [None;None] 7 G [] no_names = false.
Proof. repeat split; reflexivity. Qed.

(* Nonzero caller base, a prior pending loan, and a projected argument. *)
Definition layout1 := Layout 1 [].
Definition outer := protect empty_scope [(Shared,(0,[]))].
Definition args := realG3 layout1 empty_scope plans.
Definition M := [occupied unit_val; occupied (Record (int_val 3) (int_val 4))].
Definition v := Record (int_val 5) (int_val 6).
Example handoff :
  bind_scoped ps pair args outer M v =
  Some (M ++ [occupied v], protect outer [(Shared,(2,[]));(Shared,(1,[Fst]))]).
Proof. reflexivity. Qed.
Example malformed :
  bind_scoped ps pair args outer M unit_val = None /\
  bind_scoped ps pair [None;None] outer M v = None /\
  bind_scoped ps pair [None;Some (lend_grant Exclusive (1,[Fst]) [])] outer M v = None.
Proof. repeat split; reflexivity. Qed.
Example exclusion :
  match bind_scoped ps pair args outer M v with
  | Some (_,X) =>
      authorize layout1 X Change (Owner (0,[])) = None /\
      authorize layout1 X Change (Owner (0,[Snd])) = Some ((1,[Snd]),[]) /\
      authorize layout1 X Read (Owner (0,[Fst])) = Some ((1,[Fst]),[]) /\
      authorize layout1 X Change (Owner (1,[Snd])) = None /\
      atom_allowed layout1 X (Move (0,[Fst])) = false /\
      atom_allowed layout1 X (Move (1,[])) = false
  | None => False
  end.
Proof. repeat split; reflexivity. Qed.

(* Exercise the same handoff through reservation and frame realization.
   The descriptors supply formal modes only, not a proof of the callee. *)
Example checked_frame :
  exists s, In (next 7 1 s) [next 7 1 field_source] /\
    bind_scoped ps pair args outer M v = Some (M ++ [occupied v],
      protect outer (realL layout1 empty_scope [(Shared,Loc (1,[]));(Shared,s)])).
Proof.
  pose (d0 := CallCases.descriptor [] (Owned int_ty)).
  pose (d := CallCases.descriptor ps (Owned (payload pair))).
  assert (Inputs : inputs_ok [Unit true] outer d0 []).
  { split; [constructor|]. split; [constructor; constructor|].
    intros [|n] pm t m E; discriminate. }
  assert (Dis : disjoint_grants []).
  { intros [|i] j a b Ne E; discriminate. }
  assert (Store : matches ([Unit true] ++ G) M).
  { constructor; [exact (Soundness.filled_matches unit_val)|].
    constructor; [exact (Soundness.filled_matches (Record (int_val 3) (int_val 4)))|constructor]. }
  destruct (scoped_back_frame d0 [Unit true] outer [] [] [] no_names Live.empty d
    [TakeLiteral (int_val 0);Lend (Owner (0,[Fst]))] [(Shared,field_source)] plans G pair
    [next 7 1 field_source] 7 M v Inputs Dis Logic.I (nrel_empty _ _ _) (Forall_nil _)
    eq_refl eq_refl Store eq_refl accepts) as [i [t [s [_ [_ [Row [_ [Bind _]]]]]]]].
  exists s. split; [exact Row|exact Bind].
Qed.

(* A preexisting exclusive grant can still read but cannot use its
   delegation chain to bypass the pending protection. *)
Example delegated :
  let X := extend outer (lend_grant Exclusive (1,[]) []) in
  authorize layout1 X Change (Via 0 [Fst]) = Some ((1,[Fst]),[0]) /\
  match bind_scoped ps pair [None;Some (lend_grant Shared (1,[Fst]) [0])] X M v with
  | Some (_,Y) => authorize layout1 Y Change (Via 0 [Fst]) = None /\
                  authorize layout1 Y Read (Via 0 [Fst]) = Some ((1,[Fst]),[0]) /\
                  authorize layout1 Y Change (Via 0 [Snd]) = Some ((1,[Snd]),[0])
  | None => False
  end.
Proof. repeat split; reflexivity. Qed.
End Controls.

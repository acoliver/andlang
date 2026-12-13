From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph
  GraphCheck GraphCall GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Live Origins Soundness.
Import ListNotations Core1 Core2.

(* A frame's private names: shared named views over its own locals, the
   path suffix of each view, and the exclusive writers. Places are local,
   so a row does not depend on the caller. *)
Definition snm := (Origins.env * list (nat * path) * list Live.writer)%type.
Definition sact (nm : snm) := fst (fst nm).
Definition ssx (nm : snm) := snd (fst nm).
Definition sws (nm : snm) := snd nm.
Definition no_names : snm := ([],[],[]).

Fixpoint sfx (sx : list (nat * path)) k : path :=
  match sx with [] => [] | (m,p) :: r => if k =? m then p else sfx r k end.
Definition sdel n (sx : list (nat * path)) := filter (fun e => negb (fst e =? n)) sx.
Definition sput n fs sx : list (nat * path) := (n,fs) :: sdel n sx.
Lemma sfx_del n sx k : k <> n -> sfx (sdel n sx) k = sfx sx k.
Proof.
  intro Ne. induction sx as [|[m p] sx IH]; [reflexivity|]. unfold sdel in *. cbn [filter fst].
  destruct (m =? n) eqn:E; cbn [negb sfx].
  - apply Nat.eqb_eq in E. subst m. rewrite (proj2 (Nat.eqb_neq k n) Ne). exact IH.
  - destruct (k =? m); [reflexivity|exact IH].
Qed.
Lemma sfx_put n fs sx k : sfx (sput n fs sx) k = if k =? n then fs else sfx sx k.
Proof.
  unfold sput. cbn [sfx]. destruct (k =? n) eqn:E; [reflexivity|].
  apply sfx_del. now apply Nat.eqb_neq.
Qed.

Definition rorigin I (o : Origins.origin) :=
  match o with Origins.Loan q => Origins.Loan (local I q) | Origins.Scalar => Origins.Scalar end.
Definition renv I (E : Origins.env) : Origins.env := map (fun b => (fst b, rorigin I (snd b))) E.

Lemma renv_forget I n E : renv I (Origins.forget n E) = Origins.forget n (renv I E).
Proof.
  unfold renv, Origins.forget. induction E as [|[k o] E IH]; [reflexivity|]. cbn [filter map fst snd].
  destruct (negb (n =? k)); cbn [map fst snd]; now rewrite IH.
Qed.
Lemma renv_insert I n o E : renv I (Origins.insert n o E) = Origins.insert n (rorigin I o) (renv I E).
Proof.
  unfold renv. induction E as [|[k v] E IH]; [reflexivity|]. cbn [Origins.insert map fst snd].
  destruct (n <? k); cbn [map fst snd]; [reflexivity|]. now rewrite IH.
Qed.
Lemma renv_bind I n o E : renv I (Origins.bind n o E) = Origins.bind n (rorigin I o) (renv I E).
Proof. unfold Origins.bind. now rewrite renv_insert, renv_forget. Qed.
Lemma renv_lookup I n E : Origins.lookup n (renv I E) = option_map (rorigin I) (Origins.lookup n E).
Proof.
  unfold renv. induction E as [|[k v] E IH]; [reflexivity|]. cbn [Origins.lookup map fst snd].
  destruct (n =? k); [reflexivity|exact IH].
Qed.
Lemma lookup_forget_other E n k : k <> n -> Origins.lookup k (Origins.forget n E) = Origins.lookup k E.
Proof.
  intro Ne. unfold Origins.forget. induction E as [|[j v] E IH]; [reflexivity|]. cbn [filter fst].
  destruct (n =? j) eqn:N; cbn [negb Origins.lookup].
  - apply Nat.eqb_eq in N. subst j. rewrite (proj2 (Nat.eqb_neq k n) Ne). exact IH.
  - destruct (k =? j); [reflexivity|exact IH].
Qed.
Lemma lookup_bind E n o k :
  Origins.lookup k (Origins.bind n o E) = if k =? n then Some o else Origins.lookup k E.
Proof.
  unfold Origins.bind. rewrite Origins.lookup_insert by apply Origins.absent. cbn [Origins.lookup].
  destruct (k =? n) eqn:K; [reflexivity|]. apply lookup_forget_other. now apply Nat.eqb_neq.
Qed.

(* Real names agree with symbolic ones: the same environment after
   rebasing its local places, the same writers, and the same suffix for
   every name that holds a loan. Stale suffixes are irrelevant. *)
Definition nrel I (nm : snm) (ns : Live.names) :=
  Live.active ns = renv I (sact nm) /\ Live.writers ns = sws nm /\
  forall k q, Origins.lookup k (sact nm) = Some (Origins.Loan q) -> Live.suffix ns k = sfx (ssx nm) k.

Lemma nrel_empty I : nrel I no_names Live.empty.
Proof. split; [reflexivity|]. split; [reflexivity|]. intros k q H. discriminate. Qed.

Definition sbind (nm : snm) n q fs : snm :=
  (Origins.bind n (Origins.Loan q) (sact nm), sput n fs (ssx nm), sws nm).
Lemma nrel_bind I nm ns n q fs : nrel I nm ns -> nrel I (sbind nm n q fs) (Live.bind ns n (local I q) fs).
Proof.
  intros [A [W S]]. split; [|split].
  - cbn [Live.bind Live.active sbind sact fst]. rewrite A, renv_bind. reflexivity.
  - exact W.
  - intros k q' L. cbn [Live.bind Live.suffix sbind ssx sact fst snd] in *. rewrite sfx_put.
    rewrite lookup_bind in L. destruct (k =? n) eqn:K; [reflexivity|]. exact (S k q' L).
Qed.

Definition schange (nm : snm) (a : Origins.op) : option snm :=
  match a with
  | Origins.AssignView dst src =>
      match Origins.lookup src (sact nm) with
      | Some o => Some (Origins.bind dst o (sact nm), sput dst (sfx (ssx nm) src) (ssx nm), sws nm)
      | None => None
      end
  | Origins.Last n => Some (Origins.forget n (sact nm), sdel n (ssx nm), sws nm)
  | _ => None
  end.
Lemma nrel_change I nm ns a nm' : nrel I nm ns -> schange nm a = Some nm' ->
  exists ns', Live.change ns a = Some ns' /\ nrel I nm' ns'.
Proof.
  intros [A [W S]] Ch. unfold Live.change. rewrite A.
  destruct a as [n o|dst src|n|n|p| |]; cbn [schange] in Ch; try discriminate; cbn [Origins.transfer].
  - rewrite renv_lookup. destruct (Origins.lookup src (sact nm)) as [o|] eqn:Src; [|discriminate].
    injection Ch as <-. cbn [option_map]. eexists. split; [reflexivity|]. split; [|split].
    + cbn [Live.active sact fst]. now rewrite renv_bind.
    + exact W.
    + intros k q L. cbn [Live.suffix ssx sact fst snd] in *. rewrite sfx_put.
      rewrite lookup_bind in L. destruct (k =? dst) eqn:K.
      * injection L as ->. exact (S src q Src).
      * exact (S k q L).
  - injection Ch as <-. eexists. split; [reflexivity|]. split; [|split].
    + cbn [Live.active sact fst]. now rewrite renv_forget.
    + exact W.
    + intros k q L. cbn [Live.suffix ssx sact fst snd] in *.
      destruct (Origins.lookup_forget _ _ _ _ L) as [Ne L0]. rewrite sfx_del by exact Ne. exact (S k q L0).
Qed.

Definition swriters (nm : snm) ws : snm := (sact nm, ssx nm, ws).
Lemma nrel_writers I nm ns ws : nrel I nm ns -> nrel I (swriters nm ws) (Live.replace ns ws).
Proof. intros [A [W S]]. split; [exact A|]. split; [reflexivity|exact S]. Qed.

(* The atom a named shared view reads. *)
Definition snamed (nm : snm) n :=
  match Origins.lookup n (sact nm) with
  | Some (Origins.Loan q) => Some (CopyInt (Owner (fst q, snd q ++ sfx (ssx nm) n)))
  | _ => None
  end.
Lemma named_rel I X regs nm ns n : nrel I nm ns ->
  named (CallGraph.Frame I X regs ns) n = snamed nm n.
Proof.
  intros [A [_ S]]. unfold named, Live.selected, snamed. cbn [names_of layout_of]. rewrite A, renv_lookup.
  destruct (Origins.lookup n (sact nm)) as [[|[x fs]]|] eqn:L; try reflexivity. cbn [option_map rorigin local fst snd].
  rewrite (S n (x,fs) L). replace (bottom I <=? bottom I + x) with true by (symmetry; apply Nat.leb_le; lia).
  now replace (bottom I + x - bottom I) with x by lia.
Qed.

(* The protections a frame's names add to its scope. *)
Definition nlocks (E : Origins.env) (ws : list Live.writer) : list (mode * src) :=
  flat_map (fun b => match snd b with Origins.Loan q => [(Shared, Loc q)] | Origins.Scalar => [] end) E
  ++ map (fun w => (Exclusive, Loc (Live.root w))) ws.
Definition nl (nm : snm) := nlocks (sact nm) (sws nm).

Lemma nlocks_valid d0 E ws : Forall (fun y => valid d0 y = true) (nlocks E ws).
Proof.
  apply Forall_forall. intros [m s] In. unfold nlocks in In. apply in_app_or in In as [In|In].
  - apply in_flat_map in In as [[k [|q]] [_ In]]; cbn in In; [contradiction|].
    destruct In as [E'|[]]. injection E' as <- <-. reflexivity.
  - apply in_map_iff in In as [w [E' _]]. injection E' as <- <-. reflexivity.
Qed.

Lemma locks_real I C E : Live.locks (renv I E) =
  realL I C (flat_map (fun b => match snd b with Origins.Loan q => [(Shared, Loc q)] | Origins.Scalar => [] end) E).
Proof.
  unfold renv. induction E as [|[k [|q]] E IH]; cbn; [reflexivity|exact IH|]. now rewrite IH.
Qed.

Lemma realL_app I C A B : realL I C (A ++ B) = realL I C A ++ realL I C B.
Proof. unfold realL. apply map_app. Qed.

Lemma names_locks I C E ws : Live.locks (renv I E) ++ writer_locks I ws = realL I C (nlocks E ws).
Proof.
  unfold nlocks. rewrite realL_app, (locks_real I C). f_equal. unfold writer_locks, realL. rewrite map_map. reflexivity.
Qed.

Lemma guarding_rel I C X0 X regs nm ns others : nrel I nm ns ->
  guarding (CallGraph.Frame I X0 regs ns) X others = protect X (realL I C (nlocks (sact nm) others)).
Proof.
  intros [A _]. apply scope_ext; [reflexivity|]. unfold guarding. cbn [protect pending names_of layout_of].
  rewrite A, app_assoc. f_equal. apply (names_locks I C).
Qed.

Lemma effective_rel I C X regs nm ns : nrel I nm ns ->
  effective (CallGraph.Frame I X regs ns) = protect X (realL I C (nl nm)).
Proof.
  intro R. unfold effective, guarded. pose proof R as [_ [W _]]. cbn [names_of current]. rewrite W.
  exact (guarding_rel I C X X regs nm ns (sws nm) R).
Qed.

Lemma guarded_rel I C X0 Y regs nm ns : nrel I nm ns ->
  guarded (CallGraph.Frame I X0 regs ns) Y = protect Y (realL I C (nl nm)).
Proof.
  intro R. unfold guarded. pose proof R as [_ [W _]]. cbn [names_of]. rewrite W.
  exact (guarding_rel I C X0 Y regs nm ns (sws nm) R).
Qed.

(* Adding protections: reads and writes stay typed when their place is
   clear of the added loans. *)
Lemma atom_protect I X L P F e t G :
  atom_type I X P F e t G ->
  (match e with
   | CopyInt a => forall p via, authorize I X Read a = Some (p,via) -> clear_of Read p L = true
   | Move q => clear_of Change (local I q) L = true
   | _ => True end) ->
  atom_type I (protect X L) P F e t G.
Proof.
  intros [Allowed Typed] Cl. split; [|exact Typed].
  destruct e as [v|a|q|q]; cbn [atom_allowed] in *; try reflexivity; try exact Allowed.
  - unfold copy_allowed in *. destruct (authorize I X Read a) as [[p via]|] eqn:Auth; [|discriminate].
    now rewrite (authorize_protect _ _ _ _ _ _ _ Auth (Cl p via eq_refl)).
  - cbn [pending protect]. now rewrite clear_app, Cl, Allowed.
Qed.

Lemma write_protect I X L P F a t G :
  write_type I X P F a t G ->
  (forall p via, authorize I X Change a = Some (p,via) -> clear_of Change p L = true) ->
  write_type I (protect X L) P F a t G.
Proof.
  intros [[p [via Auth]] Typed] Cl. split; [|exact Typed].
  exists p, via. exact (authorize_protect _ _ _ _ _ _ _ Auth (Cl p via Auth)).
Qed.

(* Checks depend on pending loans only as a set, so two scopes with the
   same grants and the same pending loans in another order agree. *)
Definition same (X Y : scope) := granted X = granted Y /\ forall x, In x (pending X) <-> In x (pending Y).

Lemma clear_same i p A B : (forall x, In x A <-> In x B) -> clear_of i p A = clear_of i p B.
Proof.
  intro E. unfold clear_of. apply eq_true_iff_eq. rewrite !forallb_forall.
  split; intros H x In; apply H, E, In.
Qed.

Lemma authorize_same I X Y i a : same X Y -> authorize I X i a = authorize I Y i a.
Proof.
  intros [Gr Pe]. unfold authorize. rewrite Gr. destruct (Core1.authorize I (granted Y) i a) as [[p via]|]; [|reflexivity].
  now rewrite (clear_same i p _ _ Pe).
Qed.

Lemma reserve_same I X Y first seen ps args : same X Y ->
  reserve I X first seen ps args = reserve I Y first seen ps args.
Proof.
  intro S. revert first seen args. induction ps as [|[pm t] ps IH]; intros first seen [|a args]; try reflexivity.
  cbn [reserve]. destruct (loan_mode pm); destruct a; rewrite ?IH; try reflexivity.
  rewrite (authorize_same I X Y _ _ S). destruct (authorize I Y _ _) as [[p via]|]; [|reflexivity].
  now rewrite IH.
Qed.

Lemma atom_same I X Y P F e t G : same X Y -> atom_type I X P F e t G -> atom_type I Y P F e t G.
Proof.
  intros S [Allowed Typed]. pose proof S as [Gr Pe]. split; [|now rewrite <- Gr].
  destruct e; cbn [atom_allowed] in *.
  - reflexivity.
  - unfold copy_allowed in *. now rewrite <- (authorize_same I X Y _ _ S).
  - now rewrite <- (clear_same _ _ _ _ Pe).
  - reflexivity.
Qed.

Lemma write_same I X Y P F a t G : same X Y -> write_type I X P F a t G -> write_type I Y P F a t G.
Proof.
  intros S [[p [via Auth]] Typed]. pose proof S as [Gr _]. split; [|now rewrite <- Gr].
  exists p, via. now rewrite <- (authorize_same I X Y _ _ S).
Qed.

Lemma callee_same X Y gs : same X Y -> same (callee_scope X gs) (callee_scope Y gs).
Proof. intros [Gr Pe]. split; [cbn; now rewrite Gr|exact Pe]. Qed.

Lemma inputs_same F X Y d gs : same X Y -> inputs_ok F X d gs -> inputs_ok F Y d gs.
Proof.
  intros S [B [Pd Params]]. pose proof S as [Gr Pe]. split; [|split].
  - cbn [callee_scope granted] in *. now rewrite <- Gr.
  - apply Forall_forall. intros x In. apply (proj1 (Forall_forall _ _) Pd), Pe, In.
  - intros n pm t m Formal Mode. destruct (Params n pm t m Formal Mode) as [g [via [Gn [Gm [Auth R]]]]].
    exists g, via. repeat split; try assumption.
    rewrite <- (authorize_same _ _ _ _ _ (callee_same X Y gs S)). exact Auth.
Qed.

Lemma same_sym X Y : same X Y -> same Y X.
Proof. intros [Gr Pe]. split; [easy|]. intro x. now rewrite Pe. Qed.

(* The effective scope of a frame with names is the scope checked with
   the names as the outermost pending layer. *)
Lemma eff_same I C ls Ss N :
  same (protect (cur I C ls Ss) (realL I C N)) (cur I C ls (Ss ++ [N])).
Proof.
  rewrite !cur_flat. split; [reflexivity|]. intro x. cbn [protect pending].
  rewrite concat_app, realL_app. cbn [concat]. rewrite app_nil_r. rewrite !in_app_iff. tauto.
Qed.

(* Reads and writes at a node, clear of the names' protections. *)
Definition nclear m (s : src) (N : list (mode * src)) := forallb (compat_src (m,s)) N.

Definition top_atom d0 ls N G (e : expr) : option (ty * facts) :=
  match e with
  | Lit _ => sym_atom3 d0 ls G e
  | CopyInt acc =>
      match sauth d0 ls Shared acc with
      | Some (s,_) => if nclear Shared s N then sym_atom3 d0 ls G e else None
      | None => None
      end
  | Move q => if nclear Exclusive (Loc q) N then sym_atom3 d0 ls G e else None
  | _ => None
  end.

Definition top_write d0 ls N G (a : access) t : option facts :=
  match sauth d0 ls Exclusive a with
  | Some (s,_) => if nclear Exclusive s N then sym_write3 d0 ls G a t else None
  | None => None
  end.

Definition place_readyb (G : facts) (q : place) :=
  match get G q with Some x => ready_treeb x | None => false end.

Section Top.
Variables (P : facts) (c : scope) (d0 : definition) (gs0 : list (option grant)).
Hypothesis Inputs : inputs_ok P c d0 gs0.
Hypothesis Disjoint : disjoint_grants gs0.
Let I := I5 d0 P.
Let C := C5 c gs0.

Lemma nclear_sound m s N : valid d0 (m,s) = true -> Forall (fun y => valid d0 y = true) N ->
  nclear m s N = true -> clear_of (borrow_intent m) (rplace I C s) (realL I C N) = true.
Proof.
  intros V VN Ok. apply clear_each. intros y Iny. unfold realL in Iny.
  apply in_map_iff in Iny as [y' [<- In']]. unfold nclear in Ok. rewrite forallb_forall in Ok.
  exact (compat_real P c d0 gs0 Inputs Disjoint (m,s) y' V (proj1 (Forall_forall _ _) VN _ In') (Ok _ In')).
Qed.

Lemma top_atom_sound ls N G e t G' : wfl d0 ls -> Forall (fun y => valid d0 y = true) N ->
  top_atom d0 ls N G e = Some (t,G') -> atom_type I (protect (rscope I C ls) (realL I C N)) P G e t G'.
Proof.
  intros W VN A. destruct e as [v|acc|q|q]; cbn [top_atom] in A; try discriminate.
  - apply atom_protect; [exact (sym_atom3_sound P c d0 gs0 Inputs Disjoint ls G _ t G' W A)|exact Logic.I].
  - destruct (sauth d0 ls Shared acc) as [[s ch]|] eqn:Au; [|discriminate].
    destruct (nclear Shared s N) eqn:Nc; [|discriminate].
    apply atom_protect; [exact (sym_atom3_sound P c d0 gs0 Inputs Disjoint ls G _ t G' W A)|].
    destruct (sauth_sound P c d0 gs0 Inputs Disjoint ls Shared acc s ch W Au) as [Real [V _]].
    intros p via Auth. cbn [borrow_intent] in Real. unfold I, C, I5, C5 in *. rewrite Real in Auth.
    injection Auth as <- _. exact (nclear_sound Shared s N V VN Nc).
  - destruct (nclear Exclusive (Loc q) N) eqn:Nc; [|discriminate].
    apply atom_protect; [exact (sym_atom3_sound P c d0 gs0 Inputs Disjoint ls G _ t G' W A)|].
    exact (nclear_sound Exclusive (Loc q) N eq_refl VN Nc).
Qed.

Lemma top_write_sound ls N G a t G' : wfl d0 ls -> Forall (fun y => valid d0 y = true) N ->
  top_write d0 ls N G a t = Some G' -> write_type I (protect (rscope I C ls) (realL I C N)) P G a t G'.
Proof.
  intros W VN Wr. unfold top_write in Wr.
  destruct (sauth d0 ls Exclusive a) as [[s ch]|] eqn:Au; [|discriminate].
  destruct (nclear Exclusive s N) eqn:Nc; [|discriminate].
  apply write_protect; [exact (sym_write3_sound P c d0 gs0 Inputs Disjoint ls G a t G' W Wr)|].
  destruct (sauth_sound P c d0 gs0 Inputs Disjoint ls Exclusive a s ch W Au) as [Real [V _]].
  intros p via Auth. cbn [borrow_intent] in Real. unfold I, C, I5, C5 in *. rewrite Real in Auth.
  injection Auth as <- _. exact (nclear_sound Exclusive s N V VN Nc).
Qed.

(* Authorizing a whole local under the names: the place is the local. *)
Lemma owner_sound ls N m q s ch : wfl d0 ls -> Forall (fun y => valid d0 y = true) N ->
  sauth d0 ls m (Owner q) = Some (s,ch) -> nclear m (Loc q) N = true ->
  exists via, authorize I (protect (rscope I C ls) (realL I C N)) (borrow_intent m) (Owner q) =
    Some (local I q, via).
Proof.
  intros W VN Au Nc. pose proof (sauth_owner _ _ _ _ _ _ Au) as ->.
  destruct (sauth_sound P c d0 gs0 Inputs Disjoint ls m _ _ ch W Au) as [Real _].
  exists (rvia_chain C ch). apply authorize_protect; [exact Real|].
  exact (nclear_sound m (Loc q) N (eq_refl) VN Nc).
Qed.

Lemma place_readyb_sound G q : place_readyb G q = true -> place_ready (P ++ G) (local I q).
Proof.
  intro R. pose proof (src_ready_sound P c d0 gs0 Inputs G Shared (Loc q) eq_refl) as H.
  cbn [src_ready rplace] in H. apply H. exact R.
Qed.
End Top.

(* Jobs with names. Memory jobs run only without origin locks; jobs
   that only rename run in any case. Each Watch also checks the
   readiness the machine asks for, of the root and the selected path. *)
Fixpoint jobs8 d0 (ls : list level) (free : bool) (js : list job) (nm : snm) (G : facts)
    (K : snm -> facts -> bool) {struct js} : bool :=
  match js with
  | [] => K nm G
  | a :: rest =>
      match a with
      | Hook _ => jobs8 d0 ls free rest nm G K
      | Assert b => if b then jobs8 d0 ls free rest nm G K else true
      | Raise => true
      | Alias dst src =>
          match schange nm (Origins.AssignView dst src) with
          | Some nm' => jobs8 d0 ls free rest nm' G K | None => false end
      | Last n =>
          match schange nm (Origins.Last n) with
          | Some nm' => jobs8 d0 ls free rest nm' G K | None => false end
      | LastMut n =>
          match Live.extract n (sws nm) with
          | Some (_,others) => jobs8 d0 ls free rest (swriters nm others) G K | None => false end
      | Inspect e =>
          if free then false else
          match top_atom d0 ls (nl nm) G e with
          | Some (_,G') => jobs8 d0 ls free rest nm G' K | None => false end
      | Assign x e =>
          if free then false else
          match top_atom d0 ls (nl nm) G e with
          | Some (t,G1) =>
              match top_write d0 ls (nl nm) G1 x t with
              | Some G2 => jobs8 d0 ls free rest nm G2 K | None => false end
          | None => false
          end
      | RetireLocal slot =>
          if free then false else
          match sauth d0 ls Exclusive (Owner (slot,[])), Effects.clear_facts G (slot,[]) with
          | Some _, Some G' => nclear Exclusive (Loc (slot,[])) (nl nm) && jobs8 d0 ls free rest nm G' K
          | _, _ => false
          end
      | Touch n =>
          if free then false else
          match snamed nm n with
          | Some e => match top_atom d0 ls (nl nm) G e with
                      | Some (_,G') => jobs8 d0 ls free rest nm G' K | None => false end
          | None => false
          end
      | Watch n p fs =>
          if free then false else
          match sauth d0 ls Shared (Owner p) with
          | Some _ => nclear Shared (Loc p) (nl nm) && place_readyb G p &&
              place_readyb G (fst p, snd p ++ fs) && jobs8 d0 ls free rest (sbind nm n p fs) G K
          | None => false
          end
      | WatchMut n p fs =>
          if free then false else
          match Live.extract n (sws nm), sauth d0 ls Exclusive (Owner p) with
          | None, Some _ => nclear Exclusive (Loc p) (nl nm) && place_readyb G p &&
              place_readyb G (fst p, snd p ++ fs) &&
              jobs8 d0 ls free rest (swriters nm (Live.Writer n p fs :: sws nm)) G K
          | _, _ => false
          end
      | SetMut n v =>
          if free then false else
          match Live.extract n (sws nm) with
          | Some (w,others) =>
              match top_write d0 ls (nlocks (sact nm) others) G
                      (Owner (subplace (Live.root w) (Live.fields w))) (shape v) with
              | Some G' => jobs8 d0 ls free rest nm G' K | None => false end
          | None => false
          end
      end
  end.

Lemma jobs8_cons d0 ls free a rest nm G K :
  jobs8 d0 ls free (a :: rest) nm G K =
  jobs8 d0 ls free [a] nm G (fun nm' G' => jobs8 d0 ls free rest nm' G' K).
Proof.
  destruct a; cbn [jobs8]; try reflexivity; try (destruct free; [reflexivity|]);
    repeat match goal with |- context [match ?x with _ => _ end] => destruct x end;
    rewrite ?andb_true_r; reflexivity.
Qed.

(* Decidable equality of symbolic names, for exact table rows. *)
Definition origin_eqb (a b : Origins.origin) :=
  match a, b with
  | Origins.Scalar, Origins.Scalar => true
  | Origins.Loan (n,fs), Origins.Loan (n',fs') => Nat.eqb n n' && path_eqb fs fs'
  | _, _ => false
  end.
Lemma origin_eqb_spec a b : origin_eqb a b = true -> a = b.
Proof.
  destruct a as [|[n fs]], b as [|[n' fs']]; cbn; try discriminate; [reflexivity|].
  intro H. apply andb_true_iff in H as [N Fs]. apply Nat.eqb_eq in N. apply path_eqb_spec in Fs. now subst.
Qed.
Definition pair_eqb {A B} (ea : A -> A -> bool) (eb : B -> B -> bool) (x y : A * B) :=
  ea (fst x) (fst y) && eb (snd x) (snd y).
Lemma pair_eqb_spec {A B} ea eb (Ha : forall a b : A, ea a b = true -> a = b)
  (Hb : forall a b : B, eb a b = true -> a = b) x y : pair_eqb ea eb x y = true -> x = y.
Proof.
  destruct x, y. unfold pair_eqb. cbn. intro H. apply andb_true_iff in H as [A' B'].
  now rewrite (Ha _ _ A'), (Hb _ _ B').
Qed.
Definition writer_eqb (a b : Live.writer) :=
  Nat.eqb (Live.key a) (Live.key b) && Nat.eqb (fst (Live.root a)) (fst (Live.root b)) &&
  path_eqb (snd (Live.root a)) (snd (Live.root b)) && path_eqb (Live.fields a) (Live.fields b).
Lemma writer_eqb_spec a b : writer_eqb a b = true -> a = b.
Proof.
  destruct a as [k [r rs] fs], b as [k' [r' rs'] fs']. unfold writer_eqb. cbn. intro H.
  rewrite !andb_true_iff in H. destruct H as [[[K R] Rs] Fs].
  apply Nat.eqb_eq in K, R. apply path_eqb_spec in Rs, Fs. now subst.
Qed.
Definition snm_eqb (a b : snm) :=
  list_eqb (pair_eqb Nat.eqb origin_eqb) (sact a) (sact b) &&
  list_eqb (pair_eqb Nat.eqb path_eqb) (ssx a) (ssx b) && list_eqb writer_eqb (sws a) (sws b).
Lemma snm_eqb_spec a b : snm_eqb a b = true -> a = b.
Proof.
  destruct a as [[E sx] ws], b as [[E' sx'] ws']. unfold snm_eqb, sact, ssx, sws. cbn. intro H.
  rewrite !andb_true_iff in H. destruct H as [[He Hs] Hw].
  rewrite (list_eqb_spec _ (pair_eqb_spec _ _ (fun a b H => proj1 (Nat.eqb_eq a b) H) origin_eqb_spec) _ _ He).
  rewrite (list_eqb_spec _ (pair_eqb_spec _ _ (fun a b H => proj1 (Nat.eqb_eq a b) H) path_eqb_spec) _ _ Hs).
  now rewrite (list_eqb_spec _ writer_eqb_spec _ _ Hw).
Qed.

From Stdlib Require Import List Bool Arith ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph.
From Core0 Require Core1 Core2 Destruction Panics.
Import ListNotations.

(* A resolved layout labels leaf destruction and record hooks by
   absolute place. Labels are trace observations, never permissions.
   Slot reuse must have compatible layout in this model. *)
Record layout := Layout {
  leaf : place -> nat;
  hook : place -> option nat
}.
Definition child (p : place) f := (fst p,snd p ++ [f]).
Definition pair h a b :=
  match a,b with
  | Destruction.Absent,Destruction.Absent => Destruction.Absent
  | _,_ => Destruction.Pair h a b
  end.
Fixpoint project L p (x : tree option) :=
  match x with
  | Int None | Unit None => Destruction.Absent
  | Int (Some _) | Unit (Some _) => Destruction.Leaf (leaf L p)
  | Record a b => pair (hook L p) (project L (child p Fst) a) (project L (child p Snd) b)
  end.
Definition old L M p :=
  match get M p with Some x => project L p x | None => Destruction.Absent end.
Fixpoint bindings L base (xs : store) : list Destruction.binding :=
  match xs with
  | [] => []
  | x::rest =>
      let tail := bindings L (S base) rest in
      match project L (base,[]) x with
      | Destruction.Absent => tail
      | cell => (base,cell)::tail
      end
  end.

(* Moving a descendant of a hooked record is forbidden even when
   moving it would leave the entire record empty. *)
Fixpoint movable L p fs :=
  match fs with
  | [] => true
  | f::rest => match hook L p with
               | None => movable L (child p f) rest
               | Some _ => false end
  end.
Inductive request :=
| Plain
| Moving (p : place)
| Replacing (p : place)
| Leaving (p : place)
| Popping (base : nat).
Definition request_of (op : effect control) :=
  match op with
  | ReadAtom i _ (Move p) _ => Moving (Core1.local i p)
  | Write i c a _ _ =>
      match Core2.authorize i c Change a with
      | Some (p,_) => Replacing p
      | None => Plain (* underlying operation is Wrong *)
      end
  | Retire p _ => Leaving p
  | Pop b _ | Project b _ _ _ _ _ _ => Popping b
  | Finish _ => Popping 0
  | _ => Plain
  end.
Definition departing L M b := bindings L b (skipn b M).
Definition permitted L M r : Prop :=
  match r with
  | Plain => True
  | Moving (x,fs) => movable L (x,[]) fs = true
  | Replacing p | Leaving p => Destruction.legal (old L M p) = true
  | Popping b => Forall (fun item => Destruction.legal (snd item) = true) (departing L M b)
  end.
Definition expected L M r :=
  match r with
  | Plain | Moving _ => []
  | Replacing p => Destruction.Evaluated :: Destruction.order (old L M p) ++ [Destruction.Install]
  | Leaving p => Destruction.order (old L M p) ++ [Destruction.Retire (fst p)]
  | Popping b => Destruction.expected (departing L M b)
  end.
Definition plan L M r :=
  match r with
  | Plain => Some []
  | Moving (x,fs) => if movable L (x,[]) fs then Some [] else None
  | Replacing p =>
      let x := old L M p in
      if Destruction.legal x then
        option_map (fun es => Destruction.Evaluated :: es ++ [Destruction.Install])
          (Destruction.execute (Destruction.nodes x) [Destruction.Visit x])
      else None
  | Leaving p =>
      let x := old L M p in
      if Destruction.legal x then
        Destruction.execute (Destruction.cost (Destruction.schedule [(fst p,x)]))
          (Destruction.schedule [(fst p,x)])
      else None
  | Popping b =>
      let bs := departing L M b in
      if forallb (fun item => Destruction.legal (snd item)) bs then
        Destruction.execute (Destruction.cost (Destruction.schedule bs)) (Destruction.schedule bs)
      else None
  end.
Theorem plan_exact : forall L M r,
  permitted L M r -> plan L M r = Some (expected L M r).
Proof.
  intros L M [|[x fs]|p|p|b] H; cbn [permitted] in H; cbn [plan expected].
  - reflexivity.
  - now rewrite H.
  - rewrite H, Destruction.run_exact; simpl; [now rewrite app_nil_r|now rewrite Nat.add_0_r].
  - rewrite H, Destruction.scope_order. unfold Destruction.expected. simpl.
    unfold Destruction.binding_order. simpl. now rewrite app_nil_r.
  - assert (B : forallb (fun item => Destruction.legal (snd item)) (departing L M b) = true).
    { rewrite forallb_forall. now rewrite Forall_forall in H. }
    now rewrite B, Destruction.scope_order.
Qed.

(* Compute a prospective pure successor. Commit it only after the
   destructor trace succeeds. On failure the trace stops at hook entry.
   The abort store is a diagnostic pre-commit snapshot, never resumed. *)
Definition failing (fails : nat -> bool) e :=
  match e with Destruction.User n => if fails n then Some n else None | _ => None end.
Fixpoint drain fails M log es (commit : trace -> outcome control) :=
  match es with
  | [] => commit log
  | e::rest =>
      let next := log ++ [e] in
      match failing fails e with
      | Some n => Aborted (Panics.HookPanic n) M next
      | None => drain fails M next rest commit
      end
  end.
Lemma drain_exact : forall fails M log es commit,
  drain fails M log es commit = commit (log ++ es) \/
  exists prefix id suffix, es = prefix ++ Destruction.User id :: suffix /\
    Forall (fun e => failing fails e = None) prefix /\ fails id = true /\
    drain fails M log es commit =
      Aborted (Panics.HookPanic id) M (log ++ prefix ++ [Destruction.User id]).
Proof.
  intros fails M log es. revert log. induction es as [|e es IH]; intros log commit.
  - left. now rewrite app_nil_r.
  - cbn [drain]. destruct (failing fails e) eqn:E.
    + destruct e; simpl in E; try discriminate.
      destruct (fails _) eqn:H; inversion E; subst.
      right. exists [],n,es. repeat split; auto.
    + destruct (IH (log ++ [e]) commit) as [H|[pre [id [tail [A [B [C D]]]]]]].
      * left. rewrite H, <- app_assoc. reflexivity.
      * right. exists (e::pre),id,tail. split; [now rewrite A|].
        split; [now constructor|]. split; [exact C|]. rewrite D, <- app_assoc. reflexivity.
Qed.

Definition advance L fails g k M log :=
  let op := decode g k in
  match plan L M (request_of op) with
  | None => Wrong
  | Some es =>
      match execute fails op M log with
      | Wrong => Wrong
      | _ => drain fails M log es (execute fails op M)
      end
  end.
Definition closed L g post inv :=
  Effects.closed post inv (decode g) /\
  forall k F, inv k F -> forall M, matches F M -> permitted L M (request_of (decode g k)).
Theorem progress_preservation : forall L fails g post inv,
  closed L g post inv -> forall k M log, typed inv k M ->
  safe post inv (advance L fails g k M log).
Proof.
  intros L fails g post inv [graph legal] k M log [F [H J]].
  assert (T : typed inv k M) by (exists F; auto).
  pose proof (Effects.progress_preservation fails post inv (decode g) graph k M log T) as S.
  unfold advance. rewrite (plan_exact _ _ _ (legal k F J M H)).
  destruct (execute fails (decode g k) M log) eqn:E; try contradiction;
    destruct (drain_exact fails M log (expected L M (request_of (decode g k)))
      (execute fails (decode g k) M)) as [D|[pre [id [tail [_ [_ [_ D]]]]]]];
    rewrite D; try exact Logic.I; eapply Effects.progress_preservation; eassumption.
Qed.


Fixpoint observe fuel L fails g k M log :=
  match fuel with
  | 0 => None
  | S n => match advance L fails g k M log with
           | More N t j => observe n L fails g j N t
           | out => Some out end
  end.
Theorem all_prefixes : forall L fails g post inv, closed L g post inv ->
  forall fuel k M log out, typed inv k M ->
  observe fuel L fails g k M log = Some out -> safe post inv out.
Proof.
  intros L fails g post inv C fuel. induction fuel; intros k M log out T run;
    [discriminate|].
  pose proof (progress_preservation L fails g post inv C k M log T) as H.
  cbn [observe] in run. destruct (advance L fails g k M log);
    [|eapply IHfuel; eassumption| |]; inversion run; subst; exact H.
Qed.

Definition plain ids := Layout ids (fun _ => None).
Lemma plain_tree : forall ids x p,
  Destruction.legal (project (plain ids) p x) = true.
Proof.
  intros ids x. induction x as [[z|]|[u|]|a A b B]; intro p; try reflexivity.
  specialize (A (child p Fst)). specialize (B (child p Snd)).
  cbn [project pair plain hook].
  destruct (project _ (child p Fst) _), (project _ (child p Snd) _);
    simpl in *; try reflexivity; rewrite ?A, ?B; simpl; auto.
Qed.
Lemma plain_slots : forall ids xs b,
  Forall (fun item => Destruction.legal (snd item) = true) (bindings (plain ids) b xs).
Proof.
  intros ids xs. induction xs as [|x xs IH]; intro b; [constructor|].
  cbn [bindings]. pose proof (plain_tree ids x (b,[])) as H.
  destruct (project _ _ _); auto; constructor; auto.
Qed.
Theorem plain_lift : forall ids g post inv,
  Effects.closed post inv (decode g) -> closed (plain ids) g post inv.
Proof.
  intros ids g post inv H. split; [exact H|]. intros k F J M T.
  destruct (request_of _) as [|[x fs]|p|p|b]; simpl; auto using plain_slots.
  - generalize (x, @nil field). induction fs; intro p; [reflexivity|apply IHfs].
  - unfold old. destruct (get M p); [apply plain_tree|reflexivity].
  - unfold old. destruct (get M p); [apply plain_tree|reflexivity].
  - apply plain_slots.
Qed.


(* Tie the specified trace to the actual graph step. Even a failing
   hook cannot mask an invalid underlying operation. *)
Theorem ordered_step : forall L fails g post inv, closed L g post inv ->
  forall k M log, typed inv k M ->
  let es := expected L M (request_of (decode g k)) in
  advance L fails g k M log = execute fails (decode g k) M (log ++ es) \/
  exists pre id rest, es = pre ++ Destruction.User id :: rest /\
    Forall (fun e => failing fails e = None) pre /\ fails id = true /\
    advance L fails g k M log =
      Aborted (Panics.HookPanic id) M (log ++ pre ++ [Destruction.User id]).
Proof.
  intros L fails g post inv [C V] k M log T.
  pose proof (Effects.progress_preservation fails post inv (decode g) C k M log T) as H.
  destruct T as [F [A B]]. unfold advance. rewrite (plan_exact _ _ _ (V k F B M A)).
  destruct (execute fails (decode g k) M log) eqn:E; [contradiction| | |];
    apply drain_exact.
Qed.

Fixpoint pre n L g post k F : Prop :=
  match n with
  | 0 => False
  | S m => (forall M, matches F M -> permitted L M (request_of (decode g k))) /\
           checks post (pre m L g post) (decode g k) F
  end.
Definition finite L g post k F := exists n, pre n L g post k F.
Theorem finite_closed : forall L g post, closed L g post (finite L g post).
Proof.
  intros L g post. split.
  - intros k F [[|n] H]; [contradiction|]. destruct H as [_ T].
    refine (Effects.widen post (pre n L g post) (finite L g post) _ _ _ T).
    intros j G J. now exists n.
  - intros k F [[|n] H]; [contradiction|]. exact (proj1 H).
Qed.

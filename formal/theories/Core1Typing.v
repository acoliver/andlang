From Stdlib Require Import List Bool.
From Core0 Require Import Syntax Memory Typing Core1.
Import ListNotations.

Definition ready_at (F : facts) (p : place) (t : ty) : Prop :=
  exists a, get F p = Some a /\ ready_tree a /\ shape a = t.
Definition base_ok (I : layout) (P : facts) := bottom I = length P.
Definition param_fact '(p,t) := mark (match p with ByTake => true | _ => false end) t.
Definition entry_facts d := map param_fact (parameters d) ++ map (mark false) (locals d).

Inductive atom_type I C (P : facts) : facts -> expr -> ty -> facts -> Prop :=
| OwnRefWhere_literal : forall F v, atom_type I C P F (Lit v) (shape v) F
| OwnCopy_read : forall F a p via,
    authorize I C Read a = Some (p,via) -> get (P++F) p = Some (Int true) ->
    atom_type I C P F (CopyInt a) int_ty F
| OwnMove_owner : forall F p old G,
    owner_move_ok I C p = true -> get F p = Some old -> ready_tree old ->
    put F p (mark false (shape old)) = Some G ->
    atom_type I C P F (Move p) (shape old) G.

Inductive write_type I C (P : facts) : facts -> access -> ty -> facts -> Prop :=
| OwnInit_assign_owner : forall F q p via old t G,
    authorize I C Change (Owner q) = Some (p,via) ->
    get F q = Some old -> shape old = t -> put F q (mark true t) = Some G ->
    write_type I C P F (Owner q) t G
| OwnRef_assign_mut : forall F n fs p via t,
    authorize I C Change (Via n fs) = Some (p,via) -> ready_at (P++F) p t ->
    write_type I C P F (Via n fs) t F.

Inductive argument_type I C P : loans -> facts -> passing * ty -> argument ->
                               loans -> facts -> option grant -> Prop :=
| OwnParam_take_literal : forall seen F v,
    argument_type I C P seen F (ByTake,shape v) (TakeLiteral v) seen F None
| OwnParam_take_move : forall seen F p t G,
    clear_of Change (local I p) seen = true -> atom_type I C P F (Move p) t G ->
    argument_type I C P seen F (ByTake,t) (TakeMove p) ((Exclusive,local I p)::seen) G None
| OwnParam_lend : forall seen F pm t a m p via,
    loan_mode pm = Some m -> authorize I C (borrow_intent m) a = Some (p,via) ->
    clear_of (borrow_intent m) p seen = true -> ready_at (P++F) p t ->
    argument_type I C P seen F (pm,t) (Lend a) ((m,p)::seen) F (Some (lend_grant m p via)).
Inductive arguments_type I C P : loans -> facts -> formals -> list argument ->
                                facts -> list (option grant) -> Prop :=
| OwnParam_nil : forall seen F, arguments_type I C P seen F [] [] F []
| OwnParam_cons : forall seen F p a seen' G g ps args H gs,
    argument_type I C P seen F p a seen' G g ->
    arguments_type I C P seen' G ps args H gs ->
    arguments_type I C P seen F (p::ps) (a::args) H (g::gs).

(* Interface of a function body: instantiated entry addresses and their
   shapes/permissions. The caller checks this on the final argument state.
   All entry locks are below the fresh callee segment. No premise about
   evaluating a call or about its eventual return. *)
Definition scope_bounded (bound : nat) (C : scope) : Prop :=
  Forall (fun g => Forall (fun guard => fst (snd guard) < bound) (footprint g)) (active C).
Definition inputs_ok (P : facts) (C : scope) (d : definition) (gs : list (option grant)) : Prop :=
  scope_bounded (length P) (callee_scope C gs) /\
  forall n pm t m, nth_error (parameters d) n = Some (pm,t) -> loan_mode pm = Some m ->
    exists g via, nth_error gs n = Some (Some g) /\ grant_mode g = m /\
      authorize (callee_layout (length P) d) (callee_scope C gs)
                (borrow_intent m) (Via n []) = Some (target g,via) /\ ready_at P (target g) t.

Definition selector (ps : formals) m t o n fs : Prop :=
  In n (origin_indices ps o) /\
  exists pm input source, nth_error ps n = Some (pm,input) /\ loan_mode pm = Some source /\
                         view_mode m source /\ get_fields input fs = Some t.

Inductive expr_type1 (T : table) I C P : facts -> expression -> ty -> facts -> Prop :=
| OwnMove_atom : forall F e t G, atom_type I C P F e t G -> expr_type1 T I C P F (Atom e) t G
| OwnParam_call_owned : forall F f args d t G gs,
    nth_error T f = Some d -> returns d = Owned t ->
    arguments_type I C P [] F (parameters d) args G gs -> inputs_ok (P++G) C d gs ->
    expr_type1 T I C P F (Call f args) t G.

Local Set Warnings "-register-all". (* No generated nested induction is used. *)
Inductive stmt_type1 (T : table) I : scope -> facts -> facts -> statement -> facts -> Prop :=
| OwnInit_skip : forall C P F, stmt_type1 T I C P F Skip1 F
| OwnMove_eval : forall C P F e t G,
    expr_type1 T I C P F e t G -> stmt_type1 T I C P F (Eval1 e) G
| OwnInit_assign : forall C P F a e t G H,
    expr_type1 T I C P F e t G -> write_type I C P G a t H ->
    stmt_type1 T I C P F (Assign1 a e) H
| OwnInit_seq : forall C P F a G b H,
    stmt_type1 T I C P F a G -> stmt_type1 T I C P G b H -> stmt_type1 T I C P F (Seq1 a b) H
| OwnInit_if : forall C P F e G y n Y N H,
    expr_type1 T I C P F e int_ty G ->
    stmt_type1 T I C P G y Y -> stmt_type1 T I C P G n N ->
    forgets Y H -> forgets N H -> stmt_type1 T I C P F (If1 e y n) H
| OwnInit_while : forall C P F e G b B,
    expr_type1 T I C P F e int_ty G -> stmt_type1 T I C P G b B -> forgets B F ->
    stmt_type1 T I C P F (While1 e b) G
| OwnRefWhere_borrow : forall C P F m a s p via G,
    authorize I C (borrow_intent m) a = Some (p,via) -> place_ready (P++F) p ->
    stmt_type1 T I (extend C (lend_grant m p via)) P F s G ->
    stmt_type1 T I C P F (Borrow1 m a s) G
| OwnRefReturn_ref_call : forall C P F f args s d m t o G gs H,
    nth_error T f = Some d -> returns d = View m t o ->
    arguments_type I C P [] F (parameters d) args G gs -> inputs_ok (P++G) C d gs ->
    (forall n fs, selector (parameters d) m t o n fs ->
       exists D, return_scope C gs (parameters d) m o n fs = Some D /\ stmt_type1 T I D P G s H) ->
    stmt_type1 T I C P F (RefCall f args s) H.

Local Set Warnings "+register-all".

(* Tail positions only. A returned selector uses the parameter namespace,
   not a lexical local; the result shape is checked at its selected path. *)
Inductive tail_type T I C P : facts -> definition -> tail -> Prop :=
| OwnMove_return : forall F d e t G,
    returns d = Owned t -> expr_type1 T I C P F e t G -> tail_type T I C P F d (ReturnOwned e)
| OwnRefReturn_origin : forall F d m t o n fs,
    returns d = View m t o -> selector (parameters d) m t o n fs ->
    tail_type T I C P F d (ReturnView (Via n fs))
| OwnInit_tail_if : forall F d e G y n,
    expr_type1 T I C P F e int_ty G -> tail_type T I C P G d y -> tail_type T I C P G d n ->
    tail_type T I C P F d (ReturnIf e y n).

Definition function_type T d :=
  valid_origin (parameters d) (returns d) /\
  forall P C gs, inputs_ok P C d gs ->
    let I := callee_layout (length P) d in let D := callee_scope C gs in
    exists H, stmt_type1 T I D P (entry_facts d) (body d) H /\ tail_type T I D P H d (final d).
Definition table_type T := Forall (function_type T) T.

Inductive kont_type T I P : scope -> facts -> kont -> option definition -> Prop :=
| KStop : forall F, kont_type T I P empty_scope F Stop None
| KNext : forall C F s G k r,
    stmt_type1 T I C P F s G -> kont_type T I P C G k r -> kont_type T I P C F (Next s k) r
| KScope : forall C D F k r,
    kont_type T I P C F k r -> kont_type T I P D F (EndScope C k) r
| KBody : forall C F d z, tail_type T I C P F d z -> kont_type T I P C F (EndBody z) (Some d)
| KForget : forall C F G k r,
    forgets F G -> kont_type T I P C G k r -> kont_type T I P C F k r.
Inductive consumer_type T I C P : facts -> ty -> consumer -> option definition -> Prop :=
| UDiscard : forall F t k r, kont_type T I P C F k r -> consumer_type T I C P F t (Discard k) r
| UPlace : forall F a t G k r,
    write_type I C P F a t G -> kont_type T I P C G k r -> consumer_type T I C P F t (ToPlace a k) r
| UChoose : forall F y n Y N H k r,
    stmt_type1 T I C P F y Y -> stmt_type1 T I C P F n N -> forgets Y H -> forgets N H ->
    kont_type T I P C H k r -> consumer_type T I C P F int_ty (Choose y n k) r
| URepeat : forall F e G b B k r,
    expr_type1 T I C P F e int_ty G -> stmt_type1 T I C P G b B -> forgets B F ->
    kont_type T I P C G k r -> consumer_type T I C P G int_ty (Repeat e b k) r
| UReturn : forall F d t, returns d = Owned t -> consumer_type T I C P F t ToCaller (Some d)
| UChooseReturn : forall F d y n,
    tail_type T I C P F d y -> tail_type T I C P F d n ->
    consumer_type T I C P F int_ty (ChooseReturn y n) (Some d).
Inductive control_type T I C P F : control -> option definition -> Prop :=
| CRun : forall s G k r,
    stmt_type1 T I C P F s G -> kont_type T I P C G k r -> control_type T I C P F (Run s k) r
| CCompute : forall e u t G r,
    expr_type1 T I C P F e t G -> consumer_type T I C P G t u r -> control_type T I C P F (Compute e u) r
| CDeliver : forall v u r,
    consumer_type T I C P F (shape v) u r -> control_type T I C P F (Deliver v u) r
| CFinish : forall d z, tail_type T I C P F d z -> control_type T I C P F (Finish z) (Some d).

(* Suspended facts remain a prefix. Only full, shape-preserving writes
   through mut grants affect that prefix while the callee runs. *)
Inductive stack_type T : facts -> option definition -> list frame -> Prop :=
| Bottom : stack_type T [] None []
| SaveValue : forall I C P F d t u r stack,
    base_ok I P -> stack_type T P r stack -> returns d = Owned t ->
    consumer_type T I C P F t u r -> stack_type T (P++F) (Some d) (Frame I C (ValueDest u)::stack)
| SaveView : forall I C P F d m t o gs s G k r stack,
    base_ok I P -> stack_type T P r stack -> returns d = View m t o -> inputs_ok (P++F) C d gs ->
    (forall n fs, selector (parameters d) m t o n fs -> exists D,
       return_scope C gs (parameters d) m o n fs = Some D /\ stmt_type1 T I D P F s G) ->
    kont_type T I P C G k r -> stack_type T (P++F) (Some d) (Frame I C (ViewDest d gs s k)::stack).

Definition well_typed (cfg : config) : Prop :=
  let '(Running T M J C c stack) := cfg in
  table_type T /\ exists P F r,
    base_ok J P /\ matches (P++F) M /\ control_type T J C P F c r /\ stack_type T P r stack.

Definition program_type p F := table_type (functions p) /\
  exists G, stmt_type1 (functions p) main_layout empty_scope [] F (main p) G.

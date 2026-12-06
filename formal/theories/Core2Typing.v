From Stdlib Require Import List Bool.
From Core0 Require Import Syntax Memory Typing Core2.
From Core0 Require Core1 Core1Typing.
Import ListNotations.
Import Core1.
Import Core2.

Definition entry_facts d := map Core1Typing.param_fact (parameters d) ++ map (mark false) (locals d).


Definition atom_type I C P F e t G :=
  atom_allowed I C e = true /\ Core1Typing.atom_type I (granted C) P F e t G.
Definition write_type I C P F a t G :=
  (exists p via, authorize I C Change a = Some (p,via)) /\
  Core1Typing.write_type I (granted C) P F a t G.

(* The caller proves this at reservation and again at activation. The
   callee sees its new grants but all enclosing pending protections remain. *)
Definition inputs_ok P C d gs :=
  Core1Typing.scope_bounded (length P) (granted (callee_scope C gs)) /\
  Forall (fun guard => fst (snd guard) < length P) (pending C) /\
  forall n pm t m, nth_error (parameters d) n = Some (pm,t) -> loan_mode pm = Some m ->
    exists g via, nth_error gs n = Some (Some g) /\ grant_mode g = m /\
      authorize (callee_layout (length P) d) (callee_scope C gs)
                (borrow_intent m) (Via n []) = Some (target g,via) /\ Core1Typing.ready_at P (target g) t.

Inductive call_plan I C P F d args : loans -> list (option grant) -> Prop :=
| OwnExcl_reserve : forall L gs,
    reserve I C true [] (parameters d) args = Some (L,gs) ->
    inputs_ok (P++F) C d gs -> call_plan I C P F d args L gs.

Inductive expr_type2 (T : table) I C P : facts -> expression -> ty -> facts -> Prop :=
| OwnMove_atom : forall F e t G, atom_type I C P F e t G -> expr_type2 T I C P F (Atom e) t G
| OwnParam_call_owned : forall F f args d t G L gs,
    nth_error T f = Some d -> returns d = Owned t ->
    call_plan I C P F d args L gs ->
    arguments_type T I (protect C L) P F (parameters d) args G ->
    inputs_ok (P++G) C d gs -> expr_type2 T I C P F (Call f args) t G
with arguments_type (T : table) I C P : facts -> formals -> list argument -> facts -> Prop :=
| OwnParam_nil : forall F, arguments_type T I C P F [] [] F
| OwnParam_lend : forall F pm t a m ps args G,
    loan_mode pm = Some m -> arguments_type T I C P F ps args G ->
    arguments_type T I C P F ((pm,t)::ps) (Lend a::args) G
| OwnParam_take_expr : forall F t a e ps args G H,
    owned_argument a = Some e -> expr_type2 T I C P F e t G ->
    arguments_type T I C P G ps args H ->
    arguments_type T I C P F ((ByTake,t)::ps) (a::args) H.

Local Set Warnings "-register-all". (* No generated nested induction is used. *)
Inductive stmt_type2 (T : table) I : scope -> facts -> facts -> statement -> facts -> Prop :=
| OwnInit_skip : forall C P F, stmt_type2 T I C P F Skip1 F
| OwnMove_eval : forall C P F e t G,
    expr_type2 T I C P F e t G -> stmt_type2 T I C P F (Eval1 e) G
| OwnInit_assign : forall C P F a e t G H,
    expr_type2 T I C P F e t G -> write_type I C P G a t H ->
    stmt_type2 T I C P F (Assign1 a e) H
| OwnInit_seq : forall C P F a G b H,
    stmt_type2 T I C P F a G -> stmt_type2 T I C P G b H -> stmt_type2 T I C P F (Seq1 a b) H
| OwnInit_if : forall C P F e G y n Y N H,
    expr_type2 T I C P F e int_ty G ->
    stmt_type2 T I C P G y Y -> stmt_type2 T I C P G n N ->
    forgets Y H -> forgets N H -> stmt_type2 T I C P F (If1 e y n) H
| OwnInit_while : forall C P F e G b B,
    expr_type2 T I C P F e int_ty G -> stmt_type2 T I C P G b B -> forgets B F ->
    stmt_type2 T I C P F (While1 e b) G
| OwnRefWhere_borrow : forall C P F m a s p via G,
    authorize I C (borrow_intent m) a = Some (p,via) -> place_ready (P++F) p ->
    stmt_type2 T I (extend C (lend_grant m p via)) P F s G ->
    stmt_type2 T I C P F (Borrow1 m a s) G
| OwnRefReturn_ref_call : forall C P F f args s d m t o G L gs H,
    nth_error T f = Some d -> returns d = View m t o ->
    call_plan I C P F d args L gs ->
    arguments_type T I (protect C L) P F (parameters d) args G ->
    inputs_ok (P++G) C d gs ->
    (forall n fs, Core1Typing.selector (parameters d) m t o n fs ->
       exists D, return_scope C gs (parameters d) m o n fs = Some D /\ stmt_type2 T I D P G s H) ->
    stmt_type2 T I C P F (RefCall f args s) H.

Local Set Warnings "+register-all".

(* Tail positions only. A returned selector uses the parameter namespace,
   not a lexical local; the result shape is checked at its selected path. *)
Inductive tail_type T I C P : facts -> definition -> tail -> Prop :=
| OwnMove_return : forall F d e t G,
    returns d = Owned t -> expr_type2 T I C P F e t G -> tail_type T I C P F d (ReturnOwned e)
| OwnRefReturn_origin : forall F d m t o n fs,
    returns d = View m t o -> Core1Typing.selector (parameters d) m t o n fs ->
    tail_type T I C P F d (ReturnView (Via n fs))
| OwnInit_tail_if : forall F d e G y n,
    expr_type2 T I C P F e int_ty G -> tail_type T I C P G d y -> tail_type T I C P G d n ->
    tail_type T I C P F d (ReturnIf e y n).

Definition base_ok := Core1Typing.base_ok.
Definition function_type T d :=
  valid_origin (parameters d) (returns d) /\
  forall P C gs, inputs_ok P C d gs ->
    let I := callee_layout (length P) d in let D := callee_scope C gs in
    exists H, stmt_type2 T I D P (entry_facts d) (body d) H /\ tail_type T I D P H d (final d).
Definition table_type T := Forall (function_type T) T.

Inductive kont_type T I P : scope -> facts -> kont -> option definition -> Prop :=
| KStop : forall F, kont_type T I P empty_scope F Stop None
| KNext : forall C F s G k r,
    stmt_type2 T I C P F s G -> kont_type T I P C G k r -> kont_type T I P C F (Next s k) r
| KScope : forall C D F k r,
    kont_type T I P C F k r -> kont_type T I P D F (EndScope C k) r
| KBody : forall C F d z, tail_type T I C P F d z -> kont_type T I P C F (EndBody z) (Some d)
| KForget : forall C F G k r,
    forgets F G -> kont_type T I P C G k r -> kont_type T I P C F k r.
(* Collected values match precisely the prefix of completed parameters. *)
Definition assembled d (slots : store) (remaining : formals) :=
  exists done, parameters d = done ++ remaining /\
               matches (map Core1Typing.param_fact done) slots.

Inductive consumer_type T I P : scope -> facts -> ty -> consumer -> option definition -> Prop :=
| UDiscard : forall C F t k r, kont_type T I P C F k r -> consumer_type T I P C F t (Discard k) r
| UPlace : forall C F a t G k r,
    write_type I C P F a t G -> kont_type T I P C G k r -> consumer_type T I P C F t (ToPlace a k) r
| UChoose : forall C F y n Y N H k r,
    stmt_type2 T I C P F y Y -> stmt_type2 T I C P F n N -> forgets Y H -> forgets N H ->
    kont_type T I P C H k r -> consumer_type T I P C F int_ty (Choose y n k) r
| URepeat : forall C F e G b B k r,
    expr_type2 T I C P F e int_ty G -> stmt_type2 T I C P G b B -> forgets B F ->
    kont_type T I P C G k r -> consumer_type T I P C G int_ty (Repeat e b k) r
| UReturn : forall C F d t, returns d = Owned t -> consumer_type T I P C F t ToCaller (Some d)
| UChooseReturn : forall C F d y n,
    tail_type T I C P F d y -> tail_type T I C P F d n ->
    consumer_type T I P C F int_ty (ChooseReturn y n) (Some d)
| OwnParam_take_result : forall C F t d ps args slots gs outer dst G r,
    In d T -> assembled d slots ((ByTake,t)::ps) ->
    arguments_type T I C P F ps args G -> inputs_ok (P++G) outer d gs ->
    request_type T I P outer G d gs dst r ->
    consumer_type T I P C F t (ToArgument d ps args slots gs outer dst) r
with request_type T I P : scope -> facts -> definition -> list (option grant) ->
                            request -> option definition -> Prop :=
| OwnParam_owned_destination : forall C F d gs u t r,
    returns d = Owned t -> consumer_type T I P C F t u r ->
    request_type T I P C F d gs (WantValue u) r
| OwnRefReturn_view_destination : forall C F d gs s k m t o G r,
    returns d = View m t o ->
    (forall n fs, Core1Typing.selector (parameters d) m t o n fs -> exists D,
       return_scope C gs (parameters d) m o n fs = Some D /\ stmt_type2 T I D P F s G) ->
    kont_type T I P C G k r -> request_type T I P C F d gs (WantView s k) r.
Inductive control_type T I C P F : control -> option definition -> Prop :=
| CRun : forall s G k r,
    stmt_type2 T I C P F s G -> kont_type T I P C G k r -> control_type T I C P F (Run s k) r
| CCompute : forall e u t G r,
    expr_type2 T I C P F e t G -> consumer_type T I P C G t u r -> control_type T I C P F (Compute e u) r
| CDeliver : forall v u r,
    consumer_type T I P C F (shape v) u r -> control_type T I C P F (Deliver v u) r
| CFinish : forall d z, tail_type T I C P F d z -> control_type T I C P F (Finish z) (Some d)
| OwnExcl_activate : forall d slots ps args gs outer dst G r,
    In d T -> assembled d slots ps ->
    arguments_type T I C P F ps args G -> inputs_ok (P++G) outer d gs ->
    request_type T I P outer G d gs dst r ->
    control_type T I C P F (Arguments d ps args slots gs outer dst) r.

(* Suspended facts remain a prefix. Only full, shape-preserving writes
   through mut grants affect that prefix while the callee runs. *)
Inductive stack_type T : facts -> option definition -> list frame -> Prop :=
| Bottom : stack_type T [] None []
| SaveValue : forall I C P F d t u r stack,
    base_ok I P -> stack_type T P r stack -> returns d = Owned t ->
    consumer_type T I P C F t u r -> stack_type T (P++F) (Some d) (Frame I C (ValueDest u)::stack)
| SaveView : forall I C P F d m t o gs s G k r stack,
    base_ok I P -> stack_type T P r stack -> returns d = View m t o -> inputs_ok (P++F) C d gs ->
    (forall n fs, Core1Typing.selector (parameters d) m t o n fs -> exists D,
       return_scope C gs (parameters d) m o n fs = Some D /\ stmt_type2 T I D P F s G) ->
    kont_type T I P C G k r -> stack_type T (P++F) (Some d) (Frame I C (ViewDest d gs s k)::stack).

Definition well_typed (cfg : config) : Prop :=
  let '(Running T M J C c stack) := cfg in
  table_type T /\ exists P F r,
    base_ok J P /\ matches (P++F) M /\ control_type T J C P F c r /\ stack_type T P r stack.

Definition program_type p F := table_type (functions p) /\
  exists G, stmt_type2 (functions p) main_layout empty_scope [] F (main p) G.

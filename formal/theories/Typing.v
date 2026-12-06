From Stdlib Require Import List Bool.
From Core0 Require Import Syntax Memory Semantics.
Import ListNotations.

Fixpoint ready_tree (t : tree bit) : Prop :=
  match t with
  | Int b | Unit b => b = true
  | Record l r => ready_tree l /\ ready_tree r
  end.

Definition place_ready (F : facts) (p : place) : Prop :=
  exists t, get F p = Some t /\ ready_tree t.

Definition anchor_ready (F : facts) (base : option place) : Prop :=
  match base with None => True | Some p => place_ready F p end.

(* [forgets strong weak]: every true leaf in weak is true in strong. *)
Definition forgets (strong weak : facts) : Prop :=
  mem_rel (fun _ (s w : bool) => w = true -> s = true) strong weak.

Inductive expr_type (L : loans) : facts -> expr -> ty -> facts -> Prop :=
(* own.ref.where: literals have owned, reference-free types. *)
| TyLiteral : forall F v,
    expr_type L F (Lit v) (shape v) F
(* own.copy, own.init, own.excl, own.ref: copy a live integer, via a loan or owner. *)
| TyCopyInt : forall F a p base,
    resolve L Read a = Some (p, base) -> anchor_ready F base ->
    get F p = Some (Int true) ->
    expr_type L F (CopyInt a) int_ty F
(* own.move, own.excl: owner-only; clear just the moved subtree. *)
| TyMove : forall F p t G,
    clear_of Change p L = true -> get F p = Some t -> ready_tree t ->
    put F p (mark false (shape t)) = Some G ->
    expr_type L F (Move p) (shape t) G.
(* own.ref.where: no rule for ViewAsValue. *)

Inductive stmt_type (L : loans) : facts -> stmt -> facts -> Prop :=
(* Structural: no change to own.init or own.excl facts. *)
| TySkip : forall F, stmt_type L F Skip F
(* own.move: discarding an expression does not undo its moves. *)
| TyEval : forall F e t G,
    expr_type L F e t G -> stmt_type L F (Eval e) G
(* own.init, own.excl, own.ref: check permission after the RHS; set all
   leaves of the destination to initialized, keeping its declared shape. *)
| TyAssign : forall F a e t G p base old H,
    expr_type L F e t G -> resolve L Change a = Some (p, base) ->
    anchor_ready G base -> get G p = Some old -> shape old = t ->
    put G p (mark true t) = Some H -> stmt_type L F (Assign a e) H
(* own.init, own.excl: thread initialization facts and preserve ambient loans. *)
| TySeq : forall F s1 G s2 H,
    stmt_type L F s1 G -> stmt_type L G s2 H -> stmt_type L F (Seq s1 s2) H
(* own.move, own.init, own.excl: both arms see the same live loans;
   a postcondition must be justified on both arms. *)
| TyIf : forall F test G yes no Y N H,
    expr_type L F test int_ty G ->
    stmt_type L G yes Y -> stmt_type L G no N ->
    forgets Y H -> forgets N H -> stmt_type L F (If test yes no) H
(* own.init, own.excl: F is the header invariant, G is the false-edge state.
   The body must re-establish F including on subsequent iterations. *)
| TyWhile : forall F test G body B,
    expr_type L F test int_ty G -> stmt_type L G body B ->
    forgets B F -> stmt_type L F (While test body) G
(* own.ref, own.ref.where, own.excl: introduce a lexical loan, not a value. *)
| TyBorrow : forall F m p body G,
    clear_of (borrow_intent m) p L = true -> place_ready F p ->
    stmt_type ((m, p) :: L) F body G -> stmt_type L F (Borrow m p body) G.

Inductive cont_type : loans -> facts -> list frame -> Prop :=
(* own.ref.where: a completed program has no active loan. *)
| TyStop : forall F, cont_type [] F []
(* Structural: continuation consumes the current flow facts. *)
| TyNext : forall L F s G k,
    stmt_type L F s G -> cont_type L G k -> cont_type L F (Next s :: k)
(* own.ref.where: pop the innermost loan at lexical scope exit. *)
| TyEndLoan : forall l L F k,
    cont_type L F k -> cont_type (l :: L) F (EndLoan :: k)
(* own.init: forget definite-init facts at a branch join or loop back edge. *)
| TyForget : forall L F G k,
    forgets F G -> cont_type L G k -> cont_type L F k.

Definition present (A : Type) (b : bit A) (v : option A) : Prop :=
  b = true -> exists x, v = Some x.
Definition matches : facts -> store -> Prop := mem_rel present.

Definition well_typed (c : config) : Prop :=
  let '(Run M L s k) := c in
  exists F G, matches F M /\ stmt_type L F s G /\ cont_type L G k.

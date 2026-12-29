From Stdlib Require Import List Bool Arith ZArith.
From Core0 Require Import Syntax Memory Typing.
From Core0 Require Semantics Core1.
Import ListNotations.
Import Core1.
Local Open Scope list_scope.

(* An owned argument can run a whole expression, not just transfer a place. *)
Local Set Warnings "-register-all".
Inductive expression := Atom (e : expr) | Call (f : nat) (args : list argument)
with argument := Lend (a : access) | TakeMove (p : place) | TakeLiteral (v : value)
               | TakeExpr (e : expression).
Local Set Warnings "+register-all".

Inductive statement :=
| Skip1 | Eval1 (e : expression) | Assign1 (dst : access) (e : expression)
| Seq1 (a b : statement) | If1 (e : expression) (yes no : statement)
| While1 (e : expression) (body : statement)
| Borrow1 (m : mode) (src : access) (body : statement)
| RefCall (f : nat) (args : list argument) (body : statement).
Inductive tail := ReturnOwned (e : expression) | ReturnView (a : access)
                | ReturnIf (test : expression) (yes no : tail).
Record definition := Def {
  parameters : formals;
  returns : result;
  locals : list ty;
  body : statement;
  final : tail
}.
Definition table := list definition.
Record program := Program { functions : table; main : statement }.

(* Pending protections are not grants. There is no name or delegation
   chain that can bypass them, even in a suspended caller's descendants. *)
Record scope := Scope { granted : Core1.scope; pending : loans }.
Definition empty_scope := Scope Core1.empty_scope [].
Definition protect C L := Scope (granted C) (L ++ pending C).
Definition extend C g := Scope (Core1.extend (granted C) g) (pending C).
Definition callee_scope C gs := Scope (Core1.callee_scope (granted C) gs) (pending C).
Definition callee_layout base d := Layout base (map fst (parameters d)).
Definition return_scope C gs ps m o n fs :=
  option_map (fun D => Scope D (pending C)) (Core1.return_scope (granted C) gs ps m o n fs).

Definition authorize I C i a : option (place * list nat) :=
  match Core1.authorize I (granted C) i a with
  | Some (p,via) => if clear_of i p (pending C) then Some (p,via) else None
  | None => None
  end.
Definition copy_allowed I C a :=
  match authorize I C Read a with Some _ => true | None => false end.
Definition atom_allowed I C e :=
  match e with
  | CopyInt a => copy_allowed I C a
  | Move p => clear_of Change (local I p) (pending C)
  | _ => true
  end.
Definition atom_eval I C M e :=
  if atom_allowed I C e then Core1.atom_eval I (granted C) M e else None.
Definition assign_value I C M a v :=
  match authorize I C Change a with
  | Some (p,_) => Semantics.write M [] (Owner p) v
  | None => None
  end.

(* Resolve the lends without granting them. [seen] uses the modes at
   activation; the separate result mask uses the modes during evaluation.
   In particular, a later shared lend still conflicts with the receiver. *)
Definition pending_mode (first : bool) (m : mode) := if first then Shared else m.
Fixpoint reserve I C (first : bool) seen (ps : formals) args : option (loans * list (option grant)) :=
  match ps,args with
  | [],[] => Some ([],[])
  | (pm,_)::ps', a::args' =>
      match loan_mode pm, a with
      | Some m, Lend a' =>
          match authorize I C (borrow_intent m) a' with
          | Some (p,via) =>
              if clear_of (borrow_intent m) p seen then
                match reserve I C false ((m,p)::seen) ps' args' with
                | Some (L,gs) => Some ((pending_mode first m,p)::L, Some (lend_grant m p via)::gs)
                | None => None
                end
              else None
          | None => None
          end
      | None, TakeMove _ | None, TakeLiteral _ | None, TakeExpr _ =>
          match reserve I C false seen ps' args' with
          | Some (L,gs) => Some (L,None::gs)
          | None => None
          end
      | _,_ => None
      end
  | _,_ => None
  end.

Fixpoint live_inputs M gs ps n : bool :=
  match ps with
  | [] => true
  | (pm,t)::ps' =>
      (match loan_mode pm with None => true | Some _ => return_live M gs n [] t end)
      && live_inputs M gs ps' (S n)
  end.

Definition owned_argument a :=
  match a with
  | TakeExpr e => Some e
  | TakeMove p => Some (Atom (Move p))
  | TakeLiteral v => Some (Atom (Lit v))
  | Lend _ => None
  end.

Inductive kont := Stop | Next (s : statement) (k : kont)
                 | EndScope (outer : scope) (k : kont) | EndBody (r : tail).
Inductive consumer := Discard (k : kont) | ToPlace (a : access) (k : kont)
  | Choose (yes no : statement) (k : kont) | Repeat (test : expression) (s : statement) (k : kont)
  | ToCaller | ChooseReturn (yes no : tail)
  | ToArgument (d : definition) (ps : formals) (args : list argument)
      (slots : store) (gs : list (option grant)) (outer : scope) (dst : request)
with request := WantValue (u : consumer) | WantView (s : statement) (k : kont).
Inductive control := Run (s : statement) (k : kont) | Compute (e : expression) (u : consumer)
  | Deliver (v : value) (u : consumer) | Finish (r : tail)
  | Arguments (d : definition) (ps : formals) (args : list argument)
      (slots : store) (gs : list (option grant)) (outer : scope) (dst : request).
Inductive destination := ValueDest (u : consumer)
  | ViewDest (d : definition) (gs : list (option grant)) (s : statement) (k : kont).
Record frame := Frame { caller_layout : layout; caller_scope : scope; dest : destination }.
Inductive config := Running (T : table) (M : store) (I : layout) (C : scope)
                            (c : control) (stack : list frame).
Inductive outcome := More (c : config) | Done (M : store) | Wrong.
Definition start (p : program) (M : store) :=
  Running (functions p) M main_layout empty_scope (Run (main p) Stop) [].
Definition begin_call T M I C f args dst stack : outcome :=
  match nth_error T f with
  | Some d =>
      match reserve I C true [] (parameters d) args with
      | Some (L,gs) =>
          if live_inputs M gs (parameters d) 0 then
            More (Running T M I (protect C L) (Arguments d (parameters d) args [] gs C dst) stack)
          else Wrong
      | None => Wrong
      end
  | None => Wrong
  end.

Definition call_destination d gs dst :=
  match dst, returns d with
  | WantValue u, Owned _ => Some (ValueDest u)
  | WantView s k, View _ _ _ => Some (ViewDest d gs s k)
  | _,_ => None
  end.
Definition activate T M I outer d slots gs dst stack : outcome :=
  if live_inputs M gs (parameters d) 0 then
    match call_destination d gs dst with
    | Some dst' =>
        More (Running T (M ++ slots ++ map empty_cells (locals d))
                (callee_layout (length M) d) (callee_scope outer gs)
                (Run (body d) (EndBody (final d))) (Frame I outer dst' :: stack))
    | None => Wrong
    end
  else Wrong.

Definition advance (cfg : config) : outcome :=
  let '(Running T M J C c stack) := cfg in
  let go N D code := More (Running T N J D code stack) in
  match c with
  | Run Skip1 k =>
      match k with
      | Stop => match stack with [] => Done M | _ => Wrong end
      | Next s k' => go M C (Run s k')
      | EndScope outer k' => go M outer (Run Skip1 k')
      | EndBody r => go M C (Finish r)
      end
  | Run (Eval1 e) k => go M C (Compute e (Discard k))
  | Run (Assign1 a e) k => go M C (Compute e (ToPlace a k))
  | Run (Seq1 a b) k => go M C (Run a (Next b k))
  | Run (If1 e y n) k => go M C (Compute e (Choose y n k))
  | Run (While1 e b) k => go M C (Compute e (Repeat e b k))
  | Run (Borrow1 m a s) k =>
      match authorize J C (borrow_intent m) a with
      | Some (p,via) =>
          match Semantics.load M p with
          | Some _ => go M (extend C (lend_grant m p via)) (Run s (EndScope C k))
          | None => Wrong
          end
      | None => Wrong
      end
  | Run (RefCall f args s) k => begin_call T M J C f args (WantView s k) stack
  | Compute (Atom e) u =>
      match atom_eval J C M e with Some (v,N) => go N C (Deliver v u) | None => Wrong end
  | Compute (Call f args) u => begin_call T M J C f args (WantValue u) stack
  | Arguments d ps args slots gs outer dst =>
      match ps,args with
      | [],[] => activate T M J outer d slots gs dst stack
      | (ByTake,_)::ps', a::args' =>
          match owned_argument a with
          | Some e => go M C (Compute e (ToArgument d ps' args' slots gs outer dst))
          | None => Wrong
          end
      | (_,t)::ps', Lend _ :: args' =>
          go M C (Arguments d ps' args' (slots ++ [empty_cells t]) gs outer dst)
      | _,_ => Wrong
      end
  | Deliver v (ToArgument d ps args slots gs outer dst) =>
      go M C (Arguments d ps args (slots ++ [occupied v]) gs outer dst)
  | Deliver v (Discard k) => go M C (Run Skip1 k)
  | Deliver v (ToPlace a k) =>
      match assign_value J C M a v with Some N => go N C (Run Skip1 k) | None => Wrong end
  | Deliver v (Choose y n k) =>
      match v with Int z => go M C (Run (if Z.eqb z 0 then n else y) k) | _ => Wrong end
  | Deliver v (Repeat e b k) =>
      match v with Int z => if Z.eqb z 0 then go M C (Run Skip1 k)
                            else go M C (Run b (Next (While1 e b) k)) | _ => Wrong end
  | Deliver v (ChooseReturn y n) =>
      match v with Int z => go M C (Finish (if Z.eqb z 0 then n else y)) | _ => Wrong end
  | Deliver v ToCaller =>
      match stack with
      | Frame parent D (ValueDest u) :: rest =>
          More (Running T (firstn (bottom J) M) parent D (Deliver v u) rest)
      | _ => Wrong
      end
  | Finish (ReturnOwned e) => go M C (Compute e ToCaller)
  | Finish (ReturnIf e y n) => go M C (Compute e (ChooseReturn y n))
  | Finish (ReturnView (Owner _)) => Wrong
  | Finish (ReturnView (Via n fs)) =>
      match stack with
      | Frame parent D (ViewDest d gs s k) :: rest =>
          match returns d with
          | Owned _ | Scoped _ _ => Wrong
          | View m t o =>
              let N := firstn (bottom J) M in
              if return_live N gs n fs t then
                match return_scope D gs (parameters d) m o n fs with
                | Some D' => More (Running T N parent D' (Run s (EndScope D k)) rest)
                | None => Wrong
                end
              else Wrong
          end
      | _ => Wrong
      end
  end.
Definition step c c' := advance c = More c'.
Inductive reaches : config -> config -> Prop :=
| Refl2 : forall c, reaches c c
| Step2 : forall c c' c'', step c c' -> reaches c' c'' -> reaches c c''.

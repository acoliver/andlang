From Stdlib Require Import List Bool Arith ZArith.
From Core0 Require Import Syntax Memory Typing.
From Core0 Require Semantics.
Import ListNotations.
Local Open Scope list_scope.

Inductive passing := ByBorrow | ByMut | ByTake.
Definition formals := list (passing * ty).
Definition loan_mode (p : passing) : option mode :=
  match p with ByBorrow => Some Shared | ByMut => Some Exclusive | ByTake => None end.

(* An elaborated name is its position in the signature. The receiver, when
   present, is position zero. Ordinary first parameters are not receivers. *)
Inductive origins := Default (has_self : bool) | Named (names : list nat).
Fixpoint borrowed_indices (ps : formals) (i : nat) : list nat :=
  match ps with
  | [] => []
  | (ByTake, _) :: rest => borrowed_indices rest (S i)
  | _ :: rest => i :: borrowed_indices rest (S i)
  end.
Definition origin_indices (ps : formals) (o : origins) : list nat :=
  match o with Default true => [0] | Default false => borrowed_indices ps 0 | Named ns => ns end.
(* A scoped result is an owned tree that also holds shared loans on its
   declared origins until the caller's binding ends. *)
Inductive result := Owned (t : ty) | View (m : mode) (t : ty) (o : origins)
                  | Scoped (t : ty) (o : origins).
Definition view_mode (m source : mode) : Prop := may_use (borrow_intent m) source = true.
Definition valid_origin (ps : formals) (r : result) : Prop :=
  match r with
  | Owned _ => True
  | View m _ o =>
      let ns := origin_indices ps o in
      ns <> [] /\ NoDup ns /\
      Forall (fun i => exists p t source, nth_error ps i = Some (p,t) /\
                   loan_mode p = Some source /\ view_mode m source) ns
  | Scoped _ o =>
      let ns := origin_indices ps o in
      ns <> [] /\ NoDup ns /\
      Forall (fun i => exists p t source, nth_error ps i = Some (p,t) /\
                   loan_mode p = Some source /\ view_mode Shared source) ns
  end.
Definition scoped_origin (r : result) : option origins :=
  match r with Scoped _ o => Some o | _ => None end.
(* The loan a return hands to its caller, selected through parameter n.
   A scoped return hands a shared view of the whole origin parameter. *)
Definition handed (ps : formals) (r : result) (n : nat) : option (mode * ty * origins) :=
  match r with
  | Owned _ => None
  | View m t o => Some (m,t,o)
  | Scoped _ o =>
      match nth_error ps n with Some (_,u) => Some (Shared,u,o) | None => None end
  end.
Lemma handed_view : forall ps m t o n, handed ps (View m t o) n = Some (m,t,o).
Proof. reflexivity. Qed.
Lemma valid_origin_scoped : forall ps t u o,
  valid_origin ps (Scoped t o) <-> valid_origin ps (View Shared u o).
Proof. reflexivity. Qed.

Inductive argument := Lend (a : access) | TakeMove (p : place) | TakeLiteral (v : value).
Inductive expression := Atom (e : expr) | Call (f : nat) (args : list argument).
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

(* The flat store consists of contiguous stack segments. Indices in grants
   are absolute (from the bottom), so pushing a segment cannot rebase them.
   Each grant records the earlier grants from which it was delegated. *)
Record grant := Grant {
  grant_mode : mode;
  target : place;
  ancestors : list nat;
  footprint : loans
}.
Record scope := Scope { active : list grant; names : list (option nat) }.
Record layout := Layout { bottom : nat; modes : list passing }.
Definition empty_scope := Scope [] [].
Definition main_layout := Layout 0 [].
Definition local (I : layout) (p : place) : place := (bottom I + fst p, snd p).
Definition local_usable (I : layout) (i : intent) (p : place) : bool :=
  match nth_error (modes I) (fst p), i with
  | None, _ | Some ByTake, Read => true
  | _, _ => false
  end.
Definition subplace (p : place) (fs : path) : place := (fst p, snd p ++ fs).

Fixpoint exclusions (L : list grant) (skip : list nat) (n : nat) : loans :=
  match L with
  | [] => []
  | g :: rest =>
      (if existsb (Nat.eqb n) skip then [] else footprint g) ++ exclusions rest skip (S n)
  end.
Definition permit (C : scope) (i : intent) (p : place) (via : list nat) : bool :=
  clear_of i p (exclusions (active C) via 0).
Definition lookup_grant (C : scope) (n : nat) : option (nat * grant) :=
  match nth_error (names C) n with
  | Some (Some k) => option_map (pair k) (nth_error (active C) k)
  | _ => None
  end.
Definition authorize (I : layout) (C : scope) (i : intent) (a : access)
    : option (place * list nat) :=
  match a with
  | Owner p => if local_usable I i p && permit C i (local I p) []
               then Some (local I p, []) else None
  | Via n fs =>
      match lookup_grant C n with
      | Some (k,g) =>
          let p := subplace (target g) fs in
          let via := k :: ancestors g in
          if may_use i (grant_mode g) && permit C i p via then Some (p,via) else None
      | None => None
      end
  end.
Definition owner_move_ok I C p := local_usable I Read p && permit C Change (local I p) [].
Definition lend_grant m p via := Grant m p via [(m,p)].
Definition extend (C : scope) (g : grant) : scope :=
  Scope (active C ++ [g]) (Some (length (active C)) :: names C).

(* Calls extend the live grant table but replace the accessible names. *)
Fixpoint install (base : nat) (gs : list (option grant)) : list grant * list (option nat) :=
  match gs with
  | [] => ([], [])
  | None :: rest => let '(L,B) := install base rest in (L, None :: B)
  | Some g :: rest => let '(L,B) := install (S base) rest in (g :: L, Some base :: B)
  end.
Definition callee_scope (C : scope) (gs : list (option grant)) : scope :=
  let '(L,B) := install (length (active C)) gs in Scope (active C ++ L) B.
Definition callee_layout (base : nat) (d : definition) := Layout base (map fst (parameters d)).

Fixpoint origin_locks (gs : list (option grant)) (m : mode) (ns : list nat) : option loans :=
  match ns with
  | [] => Some []
  | n :: rest =>
      match nth_error gs n, origin_locks gs m rest with
      | Some (Some g), Some L => Some ((m,target g) :: L)
      | _, _ => None
      end
  end.
Definition return_scope (C : scope) gs ps m o n fs : option scope :=
  let ns := origin_indices ps o in
  match nth_error gs n, origin_locks gs m ns with
  | Some (Some g), Some L =>
      if existsb (Nat.eqb n) ns && may_use (borrow_intent m) (grant_mode g)
      then Some (extend C (Grant m (subplace (target g) fs) (ancestors g) L)) else None
  | _, _ => None
  end.

Definition return_live (M : store) gs n fs t : bool :=
  match nth_error gs n with
  | Some (Some g) =>
      match Semantics.load M (subplace (target g) fs) with
      | Some v => shape_eqb (shape v) t
      | None => false
      end
  | _ => false
  end.

Definition atom_eval (I : layout) (C : scope) (M : store) (e : expr) : option (value * store) :=
  match e with
  | Lit v => Some (v,M)
  | CopyInt a =>
      match authorize I C Read a with
      | Some (p,_) => Semantics.eval M [] (CopyInt (Owner p))
      | None => None
      end
  | Move p => if owner_move_ok I C p then Semantics.eval M [] (Move (local I p)) else None
  | ViewAsValue _ => None
  end.
Definition assign_value I C M a v :=
  match authorize I C Change a with
  | Some (p,_) => Semantics.write M [] (Owner p) v
  | None => None
  end.

(* Seen places include moves as well as loans. They are checked in physical
   coordinates, independently of delegation, even for two syntactic aliases. *)
Definition next_argument I C M seen (param : passing * ty) a
    : option (store * tree option * option grant * loans) :=
  let '(p,t) := param in
  match p,a with
  | ByTake, TakeLiteral v =>
      if shape_eqb (shape v) t then Some (M,occupied v,None,seen) else None
  | ByTake, TakeMove q =>
      if clear_of Change (local I q) seen then
        match atom_eval I C M (Move q) with
        | Some (v,N) => if shape_eqb (shape v) t
                        then Some (N,occupied v,None,(Exclusive,local I q) :: seen) else None
        | None => None
        end else None
  | _, Lend a =>
      match loan_mode p with
      | Some m =>
          match authorize I C (borrow_intent m) a with
          | Some (q,via) => if clear_of (borrow_intent m) q seen
              then match Semantics.load M q with
                   | Some v => if shape_eqb (shape v) t
                     then Some (M,empty_cells t,Some (lend_grant m q via),(m,q) :: seen) else None
                   | None => None
                   end else None
          | None => None
          end
      | None => None
      end
  | _,_ => None
  end.
Fixpoint prepare I C M seen ps args : option (store * store * list (option grant)) :=
  match ps,args with
  | [],[] => Some (M,[],[])
  | p::ps', a::as' =>
      match next_argument I C M seen p a with
      | Some (N,c,g,seen') =>
          match prepare I C N seen' ps' as' with
          | Some (K,cs,gs) => Some (K,c::cs,g::gs)
          | None => None
          end
      | None => None
      end
  | _,_ => None
  end.

Inductive kont := Stop | Next (s : statement) (k : kont)
                 | EndScope (outer : scope) (k : kont) | EndBody (r : tail).
Inductive consumer := Discard (k : kont) | ToPlace (a : access) (k : kont)
  | Choose (yes no : statement) (k : kont) | Repeat (test : expression) (s : statement) (k : kont)
  | ToCaller | ChooseReturn (yes no : tail).
Inductive control := Run (s : statement) (k : kont) | Compute (e : expression) (u : consumer)
  | Deliver (v : value) (u : consumer) | Finish (r : tail).
Inductive destination := ValueDest (u : consumer)
  | ViewDest (d : definition) (gs : list (option grant)) (s : statement) (k : kont).
Record frame := Frame { caller_layout : layout; caller_scope : scope; dest : destination }.
Inductive config := Running (T : table) (M : store) (I : layout) (C : scope)
                            (c : control) (stack : list frame).
Inductive outcome := More (c : config) | Done (M : store) | Wrong.
Definition start (p : program) (M : store) :=
  Running (functions p) M main_layout empty_scope (Run (main p) Stop) [].
Definition enter T M I C f args dst k : outcome :=
  match nth_error T f with
  | None => Wrong
  | Some d =>
      match prepare I C M [] (parameters d) args with
      | None => Wrong
      | Some (N,slots,gs) =>
          match dst d gs with
          | None => Wrong
          | Some dst' =>
              More (Running T (N ++ slots ++ map empty_cells (locals d))
                    (callee_layout (length N) d) (callee_scope C gs)
                    (Run (body d) (EndBody (final d))) (Frame I C dst' :: k))
          end
      end
  end.
Definition do_owned_call u d (_ : list (option grant)) :=
  match returns d with Owned _ => Some (ValueDest u) | _ => None end.
Definition do_view_call s k d gs :=
  match returns d with View _ _ _ => Some (ViewDest d gs s k) | _ => None end.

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
  | Run (RefCall f args s) k => enter T M J C f args (do_view_call s k) stack
  | Compute (Atom e) u =>
      match atom_eval J C M e with Some (v,N) => go N C (Deliver v u) | None => Wrong end
  | Compute (Call f args) u => enter T M J C f args (do_owned_call u) stack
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
| Refl1 : forall c, reaches c c
| Step1 : forall c c' c'', step c c' -> reaches c' c'' -> reaches c c''.

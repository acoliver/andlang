From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory.
Import ListNotations.

(* Read all leaves before materializing an owned value. *)
Fixpoint load_tree (t : tree option) : option value :=
  match t with
  | Int x => option_map (@Int carrier) x
  | Unit x => option_map (@Unit carrier) x
  | Record l r =>
      match load_tree l, load_tree r with
      | Some vl, Some vr => Some (Record vl vr)
      | _, _ => None
      end
  end.

Definition load (M : store) (p : place) : option value :=
  match get M p with Some t => load_tree t | None => None end.

Definition anchor_live (M : store) (base : option place) : bool :=
  match base with
  | None => true
  | Some p => match load M p with Some _ => true | None => false end
  end.

(* None is a dynamic fault, not a successful expression of type unit. *)
Definition eval (M : store) (L : loans) (e : expr) : option (value * store) :=
  match e with
  | Lit v => Some (v, M)
  | CopyInt a =>
      match resolve L Read a with
      | Some (p, base) =>
          if anchor_live M base then
            match load M p with
            | Some (Int z) => Some (int_val z, M)
            | _ => None
            end
          else None
      | None => None
      end
  | Move p =>
      if clear_of Change p L then
        match load M p with
        | Some v => option_map (fun N => (v, N)) (put M p (empty_cells (shape v)))
        | None => None
        end
      else None
  | ViewAsValue _ => None
  end.

Definition write (M : store) (L : loans) (a : access) (v : value) : option store :=
  match resolve L Change a with
  | Some (p, base) =>
      if anchor_live M base then
        match get M p with
        | Some t => if shape_eqb (shape t) (shape v) then put M p (occupied v) else None
        | None => None
        end
      else None
  | None => None
  end.

Inductive frame := Next (s : stmt) | EndLoan.
Inductive config := Run (M : store) (L : loans) (s : stmt) (k : list frame).
Inductive outcome := More (c : config) | Done (M : store) | Wrong.

Definition start (M : store) (s : stmt) : config := Run M [] s [].

Definition resume (M : store) (L : loans) (k : list frame) : outcome :=
  match k with
  | [] => match L with [] => Done M | _ => Wrong end
  | Next s :: k' => More (Run M L s k')
  | EndLoan :: k' =>
      match L with
      | _ :: L' => More (Run M L' Skip k')
      | [] => Wrong
      end
  end.

(* Evaluate a guard once, preserving effects (e.g. Move); zero is false. *)
Definition choose (M : store) (L : loans) (test : expr)
    (yes no : store -> outcome) : outcome :=
  match eval M L test with
  | Some (Int z, N) => if Z.eqb z 0 then no N else yes N
  | _ => Wrong
  end.

(* Expression operands are atomic; statements and scope exits take steps. *)
Definition advance (c : config) : outcome :=
  let '(Run M L s k) := c in
  match s with
  | Skip => resume M L k
  | Eval e =>
      match eval M L e with Some (_, N) => More (Run N L Skip k) | None => Wrong end
  | Assign a e =>
      match eval M L e with
      | Some (v, N) =>
          match write N L a v with
          | Some N' => More (Run N' L Skip k)
          | None => Wrong
          end
      | None => Wrong
      end
  | Seq s1 s2 => More (Run M L s1 (Next s2 :: k))
  | If test yes no => choose M L test
      (fun N => More (Run N L yes k)) (fun N => More (Run N L no k))
  | While test body => choose M L test
      (fun N => More (Run N L body (Next (While test body) :: k)))
      (fun N => More (Run N L Skip k))
  | Borrow m p body =>
      if clear_of (borrow_intent m) p L then
        match load M p with
        | Some _ => More (Run M ((m, p) :: L) body (EndLoan :: k))
        | None => Wrong
        end
      else Wrong
  end.

Definition step (c c' : config) : Prop := advance c = More c'.

Inductive reaches : config -> config -> Prop :=
| ReachesRefl : forall c, reaches c c
| ReachesStep : forall c c' c'', step c c' -> reaches c' c'' -> reaches c c''.

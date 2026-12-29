From Stdlib Require Import List Bool Arith ZArith.
From Core0 Require Import Syntax.
From Core0 Require Core1 Core2.
Import ListNotations.

(* Integer collections at distinct leaves of an already resolved layout.
   A place ends immediately before the index. The checker sees that place,
   never the selected offset. Only the runtime can address the element. *)
Definition heap := place -> list Z.
Definition inputs := nat -> nat.
Definition address := (mode * place * nat)%type.
Definition mask (L : list address) : loans := map fst L.
Definition protected C L := Core2.protect C (mask L).

Definition same_place (p q : place) : {p = q} + {p <> q}.
Proof. decide equality; [apply list_eq_dec; decide equality | apply Nat.eq_dec]. Defined.

Definition put (M : heap) p xs : heap :=
  fun q => if same_place p q then xs else M q.

Fixpoint set_at (xs : list Z) (k : nat) (z : Z) : list Z :=
  match xs, k with
  | [], _ => []
  | _ :: rest, O => z :: rest
  | x :: rest, S j => x :: set_at rest j z
  end.

(* Straight-line control after scope elaboration. Bind pushes a view,
   End pops it. Copy and Store name a live view by stack depth. Replace
   includes clearing or growing the collection. An input slot supplies
   an already evaluated index, independent of the typing derivation. *)
Inductive op :=
| Bind (m : mode) (p : place) (slot : nat)
| End
| Copy (n : nat)
| Store (n : nat) (z : Z)
| Replace (p : place) (xs : list Z).

(* D lists collection leaves. The surrounding layout supplies their
   paths. No array lengths, runtime indices or contents enter check. *)
Definition member (D : list place) p :=
  if in_dec same_place p D then true else false.
(* Use the existing permission rules on absolute owner places. Ambient
   grants and pending call reservations apply before a new view is made. *)
Record context := Context { leaves : list place; ambient : Core2.scope }.
Definition allowed D L i p :=
  match Core2.authorize Core1.main_layout (Core2.protect (ambient D) L) i (Owner p) with
  | Some _ => true
  | None => false
  end.
Fixpoint check (D : context) (L : loans) (code : list op) : bool :=
  match code with
  | [] => match L with [] => true | _ => false end
  | Bind m p _ :: k =>
      member (leaves D) p && allowed D L (borrow_intent m) p && check D ((m,p)::L) k
  | End :: k => match L with [] => false | _::R => check D R k end
  | Copy n :: k =>
      match nth_error L n with Some _ => check D L k | None => false end
  | Store n _ :: k =>
      match nth_error L n with
      | Some (Exclusive,_) => check D L k
      | _ => false
      end
  | Replace p _ :: k => member (leaves D) p && allowed D L Change p && check D L k
  end.

Record config := Run {
  mem : heap;
  views : list address;
  code : list op;
  reads : list Z
}.

Inductive outcome :=
| More (c : config)
| Done (M : heap) (trace : list Z)
| Bounds (p : place) (index size : nat) (trace : list Z)
| Wrong.

(* No call to check. A bad fresh index aborts. Losing a previously
   acquired element, on the other hand, would be a stuck execution. *)
Definition advance (args : inputs) (c : config) : outcome :=
  let '(Run M L todo log) := c in
  match todo with
  | [] => match L with [] => Done M log | _ => Wrong end
  | Bind m p slot :: k =>
      let i := args slot in
      match nth_error (M p) i with
      | None => Bounds p i (length (M p)) log
      | Some _ => More (Run M ((m,p,i)::L) k log)
      end
  | End :: k =>
      match L with [] => Wrong | _::R => More (Run M R k log) end
  | Copy n :: k =>
      match nth_error L n with
      | Some (_,p,i) =>
          match nth_error (M p) i with
          | Some z => More (Run M L k (z::log))
          | None => Wrong
          end
      | None => Wrong
      end
  | Store n z :: k =>
      match nth_error L n with
      | Some (Exclusive,p,i) =>
          match nth_error (M p) i with
          | Some _ => More (Run (put M p (set_at (M p) i z)) L k log)
          | None => Wrong
          end
      | _ => Wrong
      end
  | Replace p xs :: k => More (Run (put M p xs) L k log)
  end.

Inductive reaches (args : inputs) (c : config) : config -> Prop :=
| Here : reaches args c c
| Later : forall d e, reaches args c d -> advance args d = More e -> reaches args c e.

Fixpoint run (fuel : nat) (args : inputs) (c : config) : outcome :=
  match fuel with
  | O => More c
  | S n => match advance args c with More d => run n args d | r => r end
  end.

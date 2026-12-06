From Stdlib Require Import List Bool Arith ZArith.
Import ListNotations.

(* Binary records suffice for nested, statically selected fields. The same
   shape describes a type, an owned value, static facts, or runtime cells. *)
Inductive tree (F : Type -> Type) : Type :=
| Int : F Z -> tree F
| Unit : F unit -> tree F
| Record : tree F -> tree F -> tree F.
Arguments Int {F} _.
Arguments Unit {F} _.
Arguments Record {F} _ _.

Definition carrier (A : Type) := A.
Definition erased (_ : Type) := unit.
Definition bit (_ : Type) := bool.
Definition value := tree carrier.
Definition ty := tree erased.
Definition facts := list (tree bit).
Definition store := list (tree option).
Definition int_ty : ty := Int tt.
Definition int_val (z : Z) : value := Int z.
Definition unit_val : value := Unit tt.

Inductive field := Fst | Snd.
Definition path := list field.
Definition place := (nat * path)%type.

(* own.excl: different locals, or paths that first differ at a field,
   are disjoint. Equal paths and ancestor/descendant paths overlap. *)
Fixpoint path_overlap (p q : path) : bool :=
  match p, q with
  | [], _ | _, [] => true
  | Fst :: p', Fst :: q' | Snd :: p', Snd :: q' => path_overlap p' q'
  | _, _ => false
  end.

Definition overlaps (p q : place) : bool :=
  Nat.eqb (fst p) (fst q) && path_overlap (snd p) (snd q).

Definition prefix (p q : path) : Prop := exists suffix, q = p ++ suffix.

Lemma path_overlap_prefix : forall p q,
    path_overlap p q = true <-> prefix p q \/ prefix q p.
Proof.
  induction p as [|a p IH]; intros [|b q].
  - split; [intro; left; exists []; reflexivity|reflexivity].
  - split; [intro; left; exists (b :: q); reflexivity|reflexivity].
  - split; [intro; right; exists (a :: p); reflexivity|destruct a; reflexivity].
  - destruct a, b; cbn [path_overlap].
    all: try (split; [discriminate|intros [[r E]|[r E]]; discriminate]).
    all: rewrite IH; unfold prefix; split;
      intros [[r E]|[r E]]; [left|right|left|right];
      exists r; cbn in E |- *; congruence.
Qed.

Lemma overlaps_prefix : forall p q,
    overlaps p q = true <-> fst p = fst q /\
      (prefix (snd p) (snd q) \/ prefix (snd q) (snd p)).
Proof.
  intros p q. unfold overlaps. now rewrite andb_true_iff, Nat.eqb_eq, path_overlap_prefix.
Qed.

Inductive mode := Shared | Exclusive.
Definition loans := list (mode * place).

(* Borrow names are de Bruijn indices, 0 being the innermost binding. *)
Inductive access := Owner (p : place) | Via (name : nat) (fields : path).
Inductive intent := Read | Change.

Definition clear_of (i : intent) (p : place) (L : loans) : bool :=
  forallb (fun '(m, q) =>
    match i, m with
    | Read, Shared => true
    | _, _ => negb (overlaps p q)
    end) L.

(* Look up a loan and remove just that entry from the conflict check. *)
Fixpoint select_loan (n : nat) (L : loans) : option ((mode * place) * loans) :=
  match n, L with
  | _, [] => None
  | O, l :: rest => Some (l, rest)
  | S n', l :: rest =>
      match select_loan n' rest with
      | Some (picked, others) => Some (picked, l :: others)
      | None => None
      end
  end.

Definition may_use (i : intent) (m : mode) : bool :=
  match i, m with Change, Shared => false | _, _ => true end.

(* A resolved reference also names its anchor; it must still be live. *)
Definition resolve (L : loans) (i : intent) (a : access)
    : option (place * option place) :=
  match a with
  | Owner p => if clear_of i p L then Some (p, None) else None
  | Via n fs =>
      match select_loan n L with
      | Some ((m, (x, base)), others) =>
          let p := (x, base ++ fs) in
          if may_use i m && clear_of i p others
          then Some (p, Some (x, base)) else None
      | None => None
      end
  end.

Definition borrow_intent (m : mode) : intent :=
  match m with Shared => Read | Exclusive => Change end.

Inductive expr :=
| Lit (v : value)
| CopyInt (a : access)
| Move (p : place)
(* Rejected input syntax, not a value constructor: e.g. w = s.as_str(). *)
| ViewAsValue (p : place).

Inductive stmt :=
| Skip
| Eval (e : expr)
| Assign (a : access) (e : expr)
| Seq (s1 s2 : stmt)
| If (test : expr) (yes no : stmt)
| While (test : expr) (body : stmt)
| Borrow (m : mode) (p : place) (body : stmt).

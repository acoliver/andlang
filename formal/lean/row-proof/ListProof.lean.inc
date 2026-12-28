import Engine

open Validator
namespace RowProof

def gate (a b : Bool) : Bool :=
  match a with
  | true => b
  | false => false

theorem gate_ok {a b : Bool} (ha : a = true) (hb : b = true) : gate a b = true := by
  cases ha
  exact hb

variable {α : Type} {p q : α → Bool} {x : α} {xs ys : List α}

theorem all_nil (p : α → Bool) : r_forallb p [] = true := rfl

theorem all_cons (head : p x = true) (tail : r_forallb p xs = true) :
    r_forallb p (x :: xs) = true :=
  gate_ok head tail

theorem all_append (left : r_forallb p xs = true) (right : r_forallb p ys = true) :
    r_forallb p (r_app xs ys) = true := by
  induction xs with
  | nil => exact right
  | cons a rest ih =>
    change gate (p a) (r_forallb p rest) = true at left
    cases h : p a with
    | false => rw [h] at left; contradiction
    | true =>
      rw [h] at left
      exact all_cons h (ih left)

-- Keep both traversals on the same spine, even when several rows share a pc.
structure Both (p q : α → Bool) (xs : List α) : Prop where
  nodes : r_forallb p xs = true
  callbacks : r_forallb q xs = true

theorem empty (p q : α → Bool) : Both p q [] := ⟨all_nil p, all_nil q⟩

theorem push (node : p x = true) (callback : q x = true) (tail : Both p q xs) :
    Both p q (x :: xs) :=
  ⟨all_cons node tail.nodes, all_cons callback tail.callbacks⟩

theorem joinRows (left : Both p q xs) (right : Both p q ys) : Both p q (r_app xs ys) :=
  ⟨all_append left.nodes right.nodes, all_append left.callbacks right.callbacks⟩

end RowProof

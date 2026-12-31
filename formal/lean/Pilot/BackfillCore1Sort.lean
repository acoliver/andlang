import Pilot.BackfillCore1Soundness

namespace Core1
open Pilot.Memory Pilot.Ownership PLift

set_option autoImplicit false
universe u v

-- Model the two Forall2 rules used by related_app. Only the lists need
-- a lift. The head premise still applies R to the original payloads.
inductive Paired {A : Sort u} {B : Sort v} (R : A → B → Prop) :
    List (PLift A) → List (PLift B) → Prop where
  | nil : Paired R [] []
  | cons {x : A} {y : B} {xs : List (PLift A)} {ys : List (PLift B)} :
      R x y → Paired R xs ys → Paired R (up x :: xs) (up y :: ys)

section
variable {A : Sort u} {B : Sort v} (R : A → B → Prop)

theorem pairedIff (xs : List (PLift A)) (ys : List (PLift B)) :
    Paired R xs ys ↔ All₂ (fun x y => R (down x) (down y)) xs ys := by
  constructor
  · intro h
    induction h with
    | nil => exact .nil
    | cons head _ ih => exact .cons head ih
  · intro h
    induction h with
    | nil => exact .nil
    | @cons x y _ _ head _ ih =>
      exact Paired.cons (x := x.down) (y := y.down) head ih

theorem relatedAppLifted (P : List (PLift A)) (Q : List (PLift B))
    (F : List (PLift A)) (M : List (PLift B))
    (h : Paired R P Q) (k : Paired R F M) : Paired R (P ++ F) (Q ++ M) :=
  (pairedIff R _ _).mpr (relatedApp ((pairedIff R P Q).mp h) ((pairedIff R F M).mp k))
end

-- A caller with one ordinary list need not change its representation.
theorem relatedAppLeft {A : Sort u} {B : Type v} (R : A → B → Prop)
    (P : List (PLift A)) (Q : List B) (F : List (PLift A)) (M : List B)
    (h : All₂ (fun x => R (down x)) P Q) (k : All₂ (fun x => R (down x)) F M) :
    All₂ (fun x => R (down x)) (P ++ F) (Q ++ M) := relatedApp h k

theorem relatedAppRight {A : Type u} {B : Sort v} (R : A → B → Prop)
    (P : List A) (Q : List (PLift B)) (F : List A) (M : List (PLift B))
    (h : All₂ (fun x y => R x (down y)) P Q) (k : All₂ (fun x y => R x (down y)) F M) :
    All₂ (fun x y => R x (down y)) (P ++ F) (Q ++ M) := relatedApp h k

section
variable (t : True)

example : Paired (fun (x y : True) => x = y) [up t, up t] [up t, up t] :=
  relatedAppLifted (fun (x y : True) => x = y) [up t] [up t] [up t] [up t]
    (Paired.cons (x := t) (y := t) rfl .nil)
    (Paired.cons (x := t) (y := t) rfl .nil)

example : All₂ (fun (_ : PLift True) (b : Bool) => b = true) [up t, up t] [true, true] :=
  relatedAppLeft (fun (_ : True) (b : Bool) => b = true) [up t] [true] [up t] [true]
    (.cons rfl .nil) (.cons rfl .nil)

example : All₂ (fun (n : Nat) (_ : PLift True) => n = 3) [3, 3] [up t, up t] :=
  relatedAppRight (fun (n : Nat) (_ : True) => n = 3) [3] [up t] [3] [up t]
    (.cons rfl .nil) (.cons rfl .nil)

example : ¬ Paired (fun (_ : True) (b : Bool) => b = true) [up t] [up false] := by
  intro h
  have bad := (pairedIff _ _ _).mp h
  cases bad with
  | cons head _ => exact Bool.noConfusion head
end

end Core1

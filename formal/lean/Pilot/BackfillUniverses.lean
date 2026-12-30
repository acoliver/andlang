import Pilot.BackfillCore0
import Pilot.Determination
import Pilot.BackfillCore1Soundness

/- Universe contracts for the six type-generic helpers of `Core1Soundness.v`.
   Each is restated above level 0 and then applied at `Type`, so fixing a helper
   or its `Pilot.Memory` declarations at small types fails `lake build` here.
   The named correspondences below are Lean helpers, not historical claims. -/

set_option autoImplicit false

open Pilot.Ownership Pilot.Memory

universe u v

example {A : Type u} {B : Type v} {R : A → B → Prop} {P F : List A} {Q M : List B}
    (h : All₂ R P Q) (k : All₂ R F M) : All₂ R (P++F) (Q++M) := Core1.relatedApp h k

example {A : Type u} (P F : List A) (n : Nat) (a : A) :
    replaceLocal (P.length+n) (P++F) a = (replaceLocal n F a).map (P ++ ·) :=
  Core1.replaceLocalShift P F n a

example {A : Type u} {xs : List A} {n : Nat} {a : A} (h : xs[n]? = some a) :
    replaceLocal n xs a = some xs := Core1.replaceLocalSame h

example {F : Type → Type u} {fs : path} {t x : Tree F} (h : getFields fs t = some x) :
    setFields fs t x = some t := Core1.putGetSameFields h

example {F : Type → Type u} {M : List (Tree F)} {p : place} {a : Tree F}
    (h : Pilot.Memory.get M p = some a) : put M p a = some M := Core1.putGetSame h

example {F : Type → Type u} (a : Tree F) (xs ys : path) :
    getFields (xs++ys) a =
      match getFields xs a with
      | some b => getFields ys b
      | none => none := Core1.getFieldsApp a xs ys

/- A tree applies `F` only to `Int` and `Unit`, and `F` can take any two types
   there, so keeping the domain at `Type` loses no payload type. -/
open Classical in
example (X Y : Type u) : ∃ F : Type → Type u, F Int = X ∧ F Unit = Y := by
  have ne : Unit ≠ Int := by
    intro h
    have all : ∀ a b : Unit, a = b := fun _ _ => rfl
    rw [h] at all
    exact absurd (all 0 1) (by decide)
  exact ⟨fun A => if A = Int then X else Y, if_pos rfl, if_neg ne⟩

/- Applications with types as the data. The hypotheses hold by computation,
   so none of these is vacuous. -/

example : All₂ (A := Type) (B := Type 1) (fun _ _ => True) [Nat, Int] [Type, Type] :=
  Core1.relatedApp (P := [Nat]) (Q := [Type]) (F := [Int]) (M := [Type])
    (.cons trivial .nil) (.cons trivial .nil)

example : replaceLocal (A := Type) 1 ([Nat] ++ [Int]) Bool = some [Nat, Bool] :=
  Core1.replaceLocalShift [Nat] [Int] 0 Bool

example : replaceLocal (A := Type) 1 [Nat, Int] Int = some [Nat, Int] :=
  Core1.replaceLocalSame rfl

example : setFields (F := fun _ => Type) [.Snd] (.record (.int Nat) (.unit Bool)) (.unit Bool) =
    some (.record (.int Nat) (.unit Bool)) :=
  Core1.putGetSameFields rfl

example : put (F := fun _ => Type) [.record (.int Nat) (.unit Bool)] (0, [.Fst]) (.int Nat) =
    some [.record (.int Nat) (.unit Bool)] :=
  Core1.putGetSame rfl

example : getFields (F := fun _ => Type) ([.Snd] ++ []) (.record (.int Nat) (.unit Bool)) =
    some (.unit Bool) :=
  (Core1.getFieldsApp _ [.Snd] []).trans rfl

/- `Syntax.v` `carrier`, `erased` and `bit` take a `Type`, which Rocq also lets
   a proposition inhabit. Lean needs `Sort u` to accept the same arguments. -/

example (A : Sort u) : Core0.carrier A = A := rfl
example (A : Sort u) : Core0.erased A = Unit := rfl
example (A : Sort u) : Core0.bit A = Bool := rfl

example (A : Type u) : Core0.carrier (Type u) := A
example : Core0.carrier True := trivial
example : Prop := Core0.carrier True
example : Core0.erased (Type u) := ()
example : Core0.erased True := ()
example : Core0.bit (Type u) := true
example : Core0.bit True := false

/- The source builds its values, types and facts from these three. -/
example : Tree Core0.carrier = Value := rfl
example : Tree Core0.erased = Ty := rfl
example : Tree Core0.bit = Fact := rfl

/- `Typing.v:81–83` quantifies over the original payload. Only the option
   needs a lift. Keep `Matches` on the ordinary options in the store. -/
theorem Core0.presentLifted (A : Sort u) (b : Core0.bit A) (v : Option (PLift A)) :
    Core0.present (PLift A) b v ↔ (b = true → ∃ x : A, v = some (PLift.up x)) := by
  constructor
  · intro h hb
    obtain ⟨y, hy⟩ := h hb
    exact ⟨y.down, hy⟩
  · intro h hb
    obtain ⟨x, hx⟩ := h hb
    exact ⟨PLift.up x, hx⟩

theorem Core0.presentMap (A : Type u) (b : Bool) (v : Option A) :
    Core0.present (PLift A) b (v.map PLift.up) ↔ Core0.present A b v := by
  cases v with
  | none =>
    constructor
    · intro h hb
      obtain ⟨_, he⟩ := h hb
      cases he
    · intro h hb
      obtain ⟨_, he⟩ := h hb
      cases he
  | some x =>
    exact ⟨fun _ _ => ⟨x, rfl⟩, fun _ _ => ⟨PLift.up x, rfl⟩⟩

example : Core0.present (PLift True) true (some (PLift.up True.intro)) :=
  (Core0.presentLifted True true _).mpr (fun _ => ⟨True.intro, rfl⟩)

example : ¬ Core0.present (PLift True) true none := by
  intro h
  obtain ⟨_, he⟩ := (Core0.presentLifted True true none).mp h rfl
  cases he

example : Core0.present (PLift True) false none :=
  (Core0.presentLifted True false none).mpr (fun h => Bool.noConfusion h)

example (f : Core0.Facts) (m : Store) :
    Core0.Matches f m ↔ MemRel (F := fun _ => Bool) Core0.present f m := Iff.rfl

/- `present` also accepts a payload type above `Type`. -/
example (X : Type u) : Core0.present (Type u) true (some X) := by
  intro _
  exact ⟨X, rfl⟩

/- Memory simulation and bounded search must also work with independent
   payload levels, beyond the concrete Core0 stores and debit controls. -/
section
variable {F : Type → Type u} {G : Type → Type v} {R : ∀ A, F A → G A → Prop}

example {a : Tree F} {b : Tree G} (rel : TreeRel R a b) : shape a = shape b :=
  relatedShape rel

example {xs xs' : List (Tree F)} {ys : List (Tree G)} {a : Tree F} {b : Tree G}
    {p : place} (h : MemRel R xs ys) (v : TreeRel R a b) (e : put xs p a = some xs') :
    ∃ ys', put ys p b = some ys' ∧ MemRel R xs' ys' := relatedPut h v e

example {xs : List (Tree F)} {ys : List (Tree G)} {a : Tree F} {p : place}
    (h : MemRel R xs ys) (e : get xs p = some a) :
    ∃ b, get ys p = some b ∧ TreeRel R a b := relatedGet h e
end

open D028 Finite Bounded in
example {X : Type u} {Y : Type v} (xs : List X) (ys : List Y) (req adm : X → Bool)
    (law : X → Y → Bool) (rs : List (Clause X Y)) (obs : X → Y → Nat) (want : Bool) :
    accept xs ys req adm law rs obs want = true ↔
    meaning xs ys req adm law rs ∧ (want = true → universal xs ys req adm rs obs) :=
  strictAcceptance xs ys req adm law rs obs want

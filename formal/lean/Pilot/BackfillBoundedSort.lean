import Pilot.Determination

/- Adequacy.v and Determination.v allow a proposition on either side of
   the search. Keep the executable lists and quantify over the original sorts. -/
namespace D028.Lifted
open Finite Bounded PLift

set_option autoImplicit false
universe u v
variable {X : Sort u} {Y : Sort v} (xs : List (PLift X)) (ys : List (PLift Y))
  (req adm : X → Bool) (law : X → Y → Bool) (rs : List (Clause (PLift X) (PLift Y)))
  (obs : X → Y → Nat)

def coverage : Prop :=
  (∃ x : X, up x ∈ xs ∧ req x = true) ∧
  ∀ x : X, up x ∈ xs → req x = true →
    adm x = true ∧ (∃ c ∈ rs, c.guard (up x) = true) ∧
    (∃ y : Y, up y ∈ ys ∧ allows rs (up x) (up y) = true) ∧
    ∀ y : Y, up y ∈ ys → allows rs (up x) (up y) = true → law x y = true

theorem adequateIff :
    adequate xs ys (fun x => req x.down) (fun x => adm x.down)
      (fun x y => law x.down y.down) rs = true ↔ coverage xs ys req adm law rs := by
  rw [exactCheck]
  constructor
  · rintro ⟨⟨x, hx, hr⟩, h⟩
    refine ⟨⟨x.down, hx, hr⟩, ?_⟩
    intro a ha ra
    obtain ⟨ad, guard, ⟨y, hy, ok⟩, valid⟩ := h (up a) ha ra
    exact ⟨ad, guard, ⟨y.down, hy, ok⟩, fun b => valid (up b)⟩
  · rintro ⟨⟨x, hx, hr⟩, h⟩
    refine ⟨⟨up x, hx, hr⟩, ?_⟩
    intro a ha ra
    obtain ⟨ad, guard, ⟨y, hy, ok⟩, valid⟩ := h a.down ha ra
    exact ⟨ad, guard, ⟨up y, hy, ok⟩, fun b => valid b.down⟩

def determined : Prop :=
  ∀ (x : X) (y z : Y), up x ∈ xs → req x = true → adm x = true →
    active rs (up x) = true → up y ∈ ys → up z ∈ ys →
    allows rs (up x) (up y) = true → allows rs (up x) (up z) = true → obs x y = obs x z

theorem searchSome (x : X) (y z : Y)
    (found : search xs ys (fun a => req a.down) (fun a => adm a.down) rs
      (fun a b => obs a.down b.down) = some (up x, up y, up z)) :
    up x ∈ xs ∧ req x = true ∧ adm x = true ∧ active rs (up x) = true ∧
    up y ∈ ys ∧ up z ∈ ys ∧ allows rs (up x) (up y) = true ∧
    allows rs (up x) (up z) = true ∧ obs x y ≠ obs x z :=
  searchSound xs ys (fun a => req a.down) (fun a => adm a.down) rs
    (fun a b => obs a.down b.down) (up x, up y, up z) found

theorem searchNone :
    search xs ys (fun x => req x.down) (fun x => adm x.down) rs
      (fun x y => obs x.down y.down) = none ↔ determined xs ys req adm rs obs := by
  rw [noWitnessUniversal]
  exact ⟨fun h x y z => h (up x) (up y) (up z), fun h x y z => h x.down y.down z.down⟩

theorem acceptIff (requested : Bool) :
    accept xs ys (fun x => req x.down) (fun x => adm x.down)
      (fun x y => law x.down y.down) rs (fun x y => obs x.down y.down) requested = true ↔
    coverage xs ys req adm law rs ∧ (requested = true → determined xs ys req adm rs obs) := by
  rw [accept, Bool.and_eq_true, adequateIff xs ys req adm law rs, implication,
    noWitnessNone, searchNone xs ys req adm rs obs]

-- Distinguishing outputs can fail even when the only input is a proof.
private def proofs := [up True.intro]
private def bits := [up false, up true]
private def loose : Clause (PLift True) (PLift Bool) := ⟨fun _ => true, fun _ _ => true⟩
private def bitObs (_ : PLift True) (y : PLift Bool) := if y.down then 1 else 0

example : search proofs bits (fun _ => true) (fun _ => true) [loose] bitObs =
    some (up True.intro, up false, up true) := rfl
example : accept proofs bits (fun _ => true) (fun _ => true) (fun _ _ => true)
    [loose] bitObs false = true := rfl
example : accept proofs bits (fun _ => true) (fun _ => true) (fun _ _ => true)
    [loose] bitObs true = false := rfl

-- No disagreement on proof outputs. An empty output list still fails feasibility.
private def strict (ys : List (PLift True)) :=
  accept proofs ys (fun _ => true) (fun _ => true) (fun _ _ => true)
    [⟨fun _ => true, fun _ _ => true⟩] (fun _ _ => 0) true
example : strict proofs = true := rfl
example : strict [] = false := rfl

end D028.Lifted

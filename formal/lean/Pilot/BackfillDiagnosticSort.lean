import Pilot.Adequacy

namespace D028.Lifted
open Finite PLift

set_option autoImplicit false
universe u v
variable {X : Sort u} {Y : Sort v} (xs : List (PLift X)) (ys : List (PLift Y))
  (req adm : X → Bool) (law : X → Y → Bool) (rs : List (Clause (PLift X) (PLift Y)))

-- A report concerns a particular input. Only cleanIff needs the input list.
theorem forbiddenIff (x : X) (y : Y) :
    Finding.forbidden (up x) (up y) ∈ diagnose ys (fun a => req a.down)
      (fun a => adm a.down) (fun a b => law a.down b.down) rs (up x) ↔
    req x = true ∧ adm x = true ∧ active rs (up x) = true ∧
    up y ∈ ys ∧ allows rs (up x) (up y) = true ∧ law x y = false :=
  forbiddenExact ys (fun a => req a.down) (fun a => adm a.down)
    (fun a b => law a.down b.down) rs (up x) (up y)

theorem cleanAtIff (x : X) :
    diagnose ys (fun a => req a.down) (fun a => adm a.down)
      (fun a b => law a.down b.down) rs (up x) = [] ↔
    (req x = true → adm x = true ∧ active rs (up x) = true ∧
      (∃ y : Y, up y ∈ ys ∧ allows rs (up x) (up y) = true) ∧
      ∀ y : Y, up y ∈ ys → allows rs (up x) (up y) = true → law x y = true) := by
  rw [cleanAt]
  simp only [soundAt, Bool.and_eq_true, List.any_eq_true, List.all_eq_true,
    implication, and_assoc]
  constructor
  · intro h r
    obtain ⟨ad, guard, ⟨y, hy, ok⟩, valid⟩ := h r
    exact ⟨ad, guard, ⟨y.down, hy, ok⟩, fun b => valid (up b)⟩
  · intro h r
    obtain ⟨ad, guard, ⟨y, hy, ok⟩, valid⟩ := h r
    exact ⟨ad, guard, ⟨up y, hy, ok⟩, fun b => valid b.down⟩

theorem cleanIff :
    adequate xs ys (fun a => req a.down) (fun a => adm a.down)
      (fun a b => law a.down b.down) rs = true ↔
    (∃ x : X, up x ∈ xs ∧ req x = true) ∧
    ∀ x : X, up x ∈ xs → diagnose ys (fun a => req a.down) (fun a => adm a.down)
      (fun a b => law a.down b.down) rs (up x) = [] := by
  rw [cleanExact, Finite.inhabited, List.any_eq_true]
  constructor
  · rintro ⟨⟨x, hx, hr⟩, clean⟩
    exact ⟨⟨x.down, hx, hr⟩, fun a => clean (up a)⟩
  · rintro ⟨⟨x, hx, hr⟩, clean⟩
    exact ⟨⟨up x, hx, hr⟩, fun a => clean a.down⟩

section
open Finding
private def permitAll {A : Type u} {B : Type v} : Clause A B :=
  ⟨fun _ => true, fun _ _ => true⟩

-- Keep both occurrences of the forbidden output and skip the lawful one.
example (t : True) :
    diagnose [up false, up true, up false] (fun _ : PLift True => true) (fun _ => true)
      (fun _ b => b.down) [permitAll] (up t) =
    [forbidden (up t) (up false), forbidden (up t) (up false)] := rfl

example (t : True) :
    diagnose [up t] (fun _ : PLift Bool => true) (fun _ => true)
      (fun _ _ => false) [permitAll] (up false) = [forbidden (up false) (up t)] := rfl

example (t : True) :
    diagnose [up t] (fun _ : PLift True => false) (fun _ => true)
      (fun _ _ => true) [permitAll] (up t) = [] ∧
    adequate [up t] [up t] (fun _ => false) (fun _ => true)
      (fun _ _ => true) [permitAll] = false := ⟨rfl, rfl⟩

example (t : True) :
    diagnose [up t] (fun _ : PLift True => true) (fun _ => false)
      (fun _ _ => true) [permitAll] (up t) = [excluded (up t)] ∧
    diagnose [up t] (fun _ : PLift True => true) (fun _ => true)
      (fun _ _ => true) [] (up t) = [missingCase (up t)] ∧
    diagnose ([] : List (PLift True)) (fun _ : PLift True => true) (fun _ => true)
      (fun _ _ => true) [permitAll] (up t) = [noOutcome (up t)] := ⟨rfl, rfl, rfl⟩
end

end D028.Lifted

import Pilot.BackfillOgData

set_option autoImplicit false
namespace Core0.OgRows
open Pilot.Memory Pilot.Ownership CallGraph GraphForward GraphNames GraphIndex GraphCallback GraphApply GraphHandoff

theorem joined {α : Type} (xs ys : List α) (p : α → Bool) :
    (xs ++ ys).all p = (xs.all p && ys.all p) := by
  induction xs with
  | nil => simp
  | cons x xs ih => simp [ih, Bool.and_assoc]

-- Split the traversal, not the table used for successor lookup.
theorem cut {α : Type} {xs : List α} {p : α → Bool} (n : Nat)
    (front : (xs.take n).all p = true) (back : (xs.drop n).all p = true) :
    xs.all p = true := by
  rw [← List.take_append_drop n xs, joined, front, back]
  rfl

theorem miss {α : Type} {xs : List α} {p : α → Bool} (n : Nat)
    (bad : (xs.drop n).all p = false) : xs.all p = false := by
  rw [← List.take_append_drop n xs, joined, bad, Bool.and_false]

theorem frame {g : Program} {d : Core2.Definition} {pc : Nat} {rs : List Row8}
    (entry : present8 rs pc (Core2.entryFacts d) [] no_names = true)
    (steps : rs.all (node11_ok g d rs (give3Fn d)) = true) :
    validate11_fn g d pc rs = true := by
  rw [validate11_fn, entry, steps]; rfl

theorem both {a b : Bool} (ha : a = true) (hb : b = true) : (a && b) = true :=
  by rw [ha, hb]; rfl

theorem left {a b : Bool} (ha : a = false) : (a && b) = false := by rw [ha]; rfl

theorem right {a b : Bool} (hb : b = false) : (a && b) = false := by rw [hb, Bool.and_false]

def segment (xs : List Row8) (p : Row8 → Bool) (i n : Nat) :=
  ((xs.drop i).take n).all p

theorem advance {xs : List Row8} {p : Row8 → Bool} {i n : Nat}
    (a : segment xs p i n = true) (b : (xs.drop (i+n)).all p = true) :
    (xs.drop i).all p = true := by
  apply cut n a
  rw [List.drop_drop, Nat.add_comm n i]
  exact b

def rows (ev : List (List Row8)) (fn : Nat) : List Row8 := ev[fn]?.getD []

def check (g : Program) (own : Nat → Option (Nat × Nat)) (ph : List (Core2.Definition × Nat))
    (ev : List (List Row8)) (fn : Nat) (r : Row8) :=
  match g.functions[fn]? with
  | some (d, _) => node11_ok (inst g own ph) d (rows ev fn) (give3Fn d) r
  | none => false

end Core0.OgRows

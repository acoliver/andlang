import Pilot.BackfillCapturePrefix
import Pilot.BackfillCore1

set_option autoImplicit false

namespace Core0.GraphCallback
open Core1 Pilot.Memory

def passingEqb : Passing → Passing → Bool
  | .byBorrow, .byBorrow | .byMut, .byMut | .byTake, .byTake => true
  | _, _ => false

theorem passingEqbSpec (x y : Passing) : passingEqb x y = true → x = y := by
  cases x <;> cases y <;> simp [passingEqb]

def ownedEqb (r : Result) (t : Ty) : Bool :=
  match r with
  | .owned u => shapeEq u t
  | _ => false

theorem ownedEqbSpec (r : Result) (t : Ty) : ownedEqb r t = true → r = .owned t := by
  cases r with
  | owned u =>
    intro h
    have eq := (CapturePrefix.shapeEqSpec u t).mp h
    subst u
    rfl
  | view m u o => simp [ownedEqb]
  | scopedTree u o => simp [ownedEqb]

end Core0.GraphCallback

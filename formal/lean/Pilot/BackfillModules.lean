import Pilot.BackfillModular

set_option autoImplicit false

namespace Core0.Modules
open Pilot.Memory

-- The two declarations from Modules.v used by Loops.v.
theorem intForm (v : Value) (h : shape v = intTy) : ∃ z : Int, v = .int z := by
  cases v with
  | int z => exact ⟨z, rfl⟩
  | unit | record => cases h

def output (v : Value) (F : Facts) := shape v = intTy ∧ F = []

end Core0.Modules

import Pilot.BackfillSelection

set_option autoImplicit false

namespace Core0.Usize
open Pilot.Memory Pilot.Ownership CallGraph

theorem boundsIff (n : Nat) (p : place) (i q : Nat) (t : Ty) (go : Phase → Control) :
    select n p i q t go = .panic (.badIndex i (elements t).length) ↔
      (elements t).length ≤ i := by
  by_cases h : i < (elements t).length
  · simp [select, selectWith, h, List.getElem?_eq_getElem h, Nat.not_le_of_lt h]
  · simp [select, selectWith, h, Nat.le_of_not_lt h]

end Core0.Usize

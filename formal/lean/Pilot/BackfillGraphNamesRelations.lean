import Pilot.BackfillGraphNamesLocks

set_option autoImplicit false

namespace Core0.GraphNames

open Pilot.Ownership Core2

-- GraphNames.v:224. Replacing the writer set preserves name-lock validity.
theorem nrel_others (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope)
    (nm : snm) (ns : Live.Names) (ws : List Live.Writer)
    (rel : nrel d0 I C nm ns) :
    ∀ y ∈ nlocks (sact nm) ws, Core0.GraphForward.valid d0 y = true := by
  exact nrel_valid d0 I C (swriters nm ws) (Live.replace ns ws)
    (nrel_writers d0 I C nm ns ws rel)

end Core0.GraphNames

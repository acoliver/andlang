import Pilot.BackfillGraphNamesRelations

set_option autoImplicit false

namespace Core0.GraphNames.Statements

open Pilot.Ownership Core2

-- Full inherited contract, including the arbitrary replacement writer list.
theorem nrel_others_contract :
    ∀ (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope)
      (nm : snm) (ns : Live.Names) (ws : List Live.Writer),
      nrel d0 I C nm ns →
      ∀ y ∈ nlocks (sact nm) ws, Core0.GraphForward.valid d0 y = true :=
  Core0.GraphNames.nrel_others

end Core0.GraphNames.Statements

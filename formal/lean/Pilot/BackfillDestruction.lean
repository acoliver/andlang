import Pilot.Destruction

set_option autoImplicit false

namespace Core0.Destruction
open Pilot.Memory

namespace Examples

def slots : List Binding :=
  [(0, Cell.pair none .absent (.leaf 3)),
   (1, Cell.pair (some 4) (.leaf 5) (.leaf 6))]

theorem reverseBindingsForwardFields : execute (cost (schedule slots)) (schedule slots) =
    some [.user 4, .destroy 5, .destroy 6, .retire 1, .destroy 3, .retire 0] := by
  rfl

theorem movedByRhs : assign (some (.absent, .leaf 1)) = some ([.evaluated, .install], .leaf 1) := by
  rfl

theorem overwrite : assign (some (.leaf 2, .leaf 1)) =
    some ([.evaluated, .destroy 2, .install], .leaf 1) := by
  rfl

theorem incompleteReceiver : assign (some (.pair (some 3) .absent (.leaf 4), .leaf 5)) = none := by
  rfl

theorem failedRhs : assign none = none := by
  rfl

def observe (m : Store) : List Binding :=
  [(0, match m with
    | .int (some _) :: _ => .leaf 9
    | _ => .absent)]

theorem deferredMove : closeRegion observe [.int (some 0)]
    [([], Deferred.Action.takeAt (0, []))] = some [.retire 0] := by
  rfl

theorem noDeferredMove : closeRegion observe [.int (some 0)] [] =
    some [.destroy 9, .retire 0] := by
  rfl

end Examples

theorem afterDefers (slots : Store → List Binding) (m : Store)
    (work : Exit.Jobs Deferred.Action) (n : Store)
    (run : Deferred.execute m work = some n)
    (valid : (slots n).all (fun b => legal b.2) = true) :
    closeRegion slots m work = some (expected (slots n)) := by
  exact destructionOrder.1 slots m work n run valid

end Core0.Destruction

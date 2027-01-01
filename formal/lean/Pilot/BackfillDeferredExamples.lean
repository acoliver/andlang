import Pilot.Deferred

/- Port of the model and executable examples from formal/theories/Deferred.v.
   The definitions and proof terms are inherited from Pilot.Deferred. -/

namespace Core0.Deferred.Examples
open Pilot.Memory Pilot.Ownership Core0.Exit

def p : place := (0, [])
def M : Store := [.int (some 0)]
def r := build (.mk (.iter 1 2) [] []) [[.setInt p 1], [.setInt p 2]]

theorem reverseOnBreak : leave (.brk (.int 7)) [r] [] M =
    some ([.int (some 1)], [], .leaveLoop 2 (.int 7)) := by
  rfl

theorem currentStore : leave .next [register [.readAt p] (.mk (.iter 1 2) [] [])]
    [] [.int none] = none := by
  rfl

theorem protectsReturn : leave (.ret (.unit ())) [r] [(.Shared, p)] M = none := by
  rfl

theorem noDerivation {F G : Facts} : ¬ Enabled [(.Shared, p)] F (.setInt p 1) G := by
  intro h
  cases h with
  | setOK resolved _ _ _ =>
      simp [Pilot.Ownership.resolve, Pilot.Ownership.clear_of,
        Pilot.Ownership.overlaps, Pilot.Ownership.path_overlap, p] at resolved

theorem checkedWrite : Enabled [] [.int true] (.setInt p 1) [.int true] := by
  apply Enabled.setOK (old := .int true) <;> rfl

theorem readBeforeMove : execute M [([], .readAt p), ([], .takeAt p)] = some [.int none] := by
  rfl

theorem moveBeforeRead : execute M [([], .takeAt p), ([], .readAt p)] = none := by
  rfl

def writes (L : loans) := register [.setInt p 7] (.mk .block L [])

theorem ownLoan : leave (.fall 0) [writes [(.Shared, p)]] [] M = none := by
  rfl

theorem outerLoan : leave (.fall 0) [writes [], .mk .block [(.Shared, p)] []] [] M = none := by
  rfl

theorem noLoan : leave (.fall 0) [writes []] [] M =
    some ([.int (some 7)], [], .go 0) := by
  rfl

end Core0.Deferred.Examples

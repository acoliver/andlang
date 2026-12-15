import Lean
import Lean.Replay
open Lean
open Lean.Elab.Command

-- No pilot module is imported into this checker at elaboration time.
def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `Pilot }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  let mut goals := #[]
  for (n,ci) in candidate.constants.toList do
    if base.contains n then continue
    if ci.isUnsafe || ci.isPartial then continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"local axiom {n}")
    delta := delta.insert n ci
    if let .thmInfo _ := ci then goals := goals.push n
  let checked ← Lean.Environment.replay delta base
  let mut state : CollectAxioms.State := {}
  for n in goals do
    unless checked.contains n do throw (IO.userError s!"skipped {n}")
    state := ((CollectAxioms.collect n).run checked).run state |>.2
  for ax in state.axioms do
    unless [`propext, `Classical.choice, `Quot.sound].contains ax do
      throw (IO.userError s!"unexpected assumption {ax}")
  for root in [`Pilot.Ownership.Graph.certified, `Pilot.Ownership.Graph.noTable,
      `Pilot.exactClause, `Pilot.clauseAll, `Pilot.bodyExact, `Pilot.Boundary.correct,
      `Pilot.Window.correct, `Pilot.Window.rejects, `Pilot.Window.predicate,
      `Pilot.Window.determined, `Pilot.Window.ensures,
      `Pilot.Ownership.Fact.moveSafety, `Pilot.Ownership.overlaps_prefix,
      `Pilot.sameFull, `Pilot.sameRejects, `Pilot.skipMutation,
      `Pilot.bodyAll, `Pilot.determination, `Pilot.ensuresOnReturn, `Pilot.guardedAdd,
      `Pilot.withdrawal, `Pilot.inadequate, `Pilot.distinctJobs,
      `Pilot.boundMutation, `Pilot.resultMutation, `Pilot.clauseMutation] do
    unless goals.contains root do throw (IO.userError s!"missing {root}")
  IO.println s!"Kernel replay over Std: {delta.size} declarations, {goals.size} theorem constants (including generated lemmas)"
  IO.println s!"Transitive assumptions: {state.axioms}"

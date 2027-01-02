import Lean
import Lean.Replay
open Lean Lean.Elab.Command

def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `VarBorrowerDelta }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (n, ci) in candidate.constants.toList do
    if base.contains n || ci.isUnsafe || ci.isPartial then continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"local axiom {n}")
    delta := delta.insert n ci
  let checked ← Lean.Environment.replay delta base
  let roots := [`VarBorrowerDelta.unreachable_snapshot,
    `VarBorrowerDelta.snapshot_retains_prior,
    `VarBorrowerDelta.snapshot_records_reached,
    `VarBorrowerDelta.replacement_uses_new,
    `VarBorrowerDelta.replacement_kills_old_live,
    `VarBorrowerDelta.projection_preserves_live,
    `VarBorrowerDelta.ordinary_store_preserves_live,
    `VarBorrowerDelta.live_exact_overlap,
    `VarBorrowerDelta.live_inexact_free_overlap,
    `VarBorrowerDelta.live_inexact_nonfree_overlap,
    `VarBorrowerDelta.dead_loan_no_conflict,
    `VarBorrowerDelta.disjoint_no_conflict]
  let mut state : CollectAxioms.State := {}
  for n in roots do
    let some (.thmInfo _) := checked.find? n | throw (IO.userError s!"missing theorem {n}")
    state := ((CollectAxioms.collect n).run checked).run state |>.2
  for ax in state.axioms do
    unless [`propext, `Classical.choice, `Quot.sound].contains ax do
      throw (IO.userError s!"unexpected assumption {ax}")
  IO.println s!"VarBorrowerDelta kernel replay: {delta.size} declarations, {roots.length} roots"
  IO.println s!"Transitive assumptions: {state.axioms}"

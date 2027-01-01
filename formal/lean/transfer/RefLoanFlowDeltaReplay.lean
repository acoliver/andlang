import Lean
import Lean.Replay
open Lean Lean.Elab.Command

def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `RefLoanFlowDelta }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (n, ci) in candidate.constants.toList do
    if base.contains n || ci.isUnsafe || ci.isPartial then continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"local axiom {n}")
    delta := delta.insert n ci
  let checked ← Lean.Environment.replay delta base
  let roots := [`RefLoanFlowDelta.exact_chain, `RefLoanFlowDelta.opaque_stays_outer,
    `RefLoanFlowDelta.invalid_projection_keeps_outer, `RefLoanFlowDelta.partial_projection_is_inexact,
    `RefLoanFlowDelta.widen_covers_extension, `RefLoanFlowDelta.joined_presence,
    `RefLoanFlowDelta.joined_any_opaque_left, `RefLoanFlowDelta.joined_any_opaque_right,
    `RefLoanFlowDelta.assign_replaces, `RefLoanFlowDelta.assign_other_unchanged,
    `RefLoanFlowDelta.extend_keeps_old, `RefLoanFlowDelta.join_keeps_either,
    `RefLoanFlowDelta.unreachable_left, `RefLoanFlowDelta.unreachable_right]
  let mut state : CollectAxioms.State := {}
  for n in roots do
    let some (.thmInfo _) := checked.find? n | throw (IO.userError s!"missing theorem {n}")
    state := ((CollectAxioms.collect n).run checked).run state |>.2
  for ax in state.axioms do
    unless [`propext, `Classical.choice, `Quot.sound].contains ax do
      throw (IO.userError s!"unexpected assumption {ax}")
  IO.println s!"RefLoanFlowDelta kernel replay: {delta.size} declarations, {roots.length} roots"
  IO.println s!"Transitive assumptions: {state.axioms}"

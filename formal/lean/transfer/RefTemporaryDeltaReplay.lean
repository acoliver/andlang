import Lean
import Lean.Replay
open Lean
open Lean.Elab.Command

-- The candidate is loaded after elaborating this checker. Do not import it here.
def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `RefTemporaryDelta }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  let mut goals := #[]
  for (n, ci) in candidate.constants.toList do
    if base.contains n then continue
    -- As in formal/lean/Replay.lean, exclude compiler-generated runtime
    -- artifacts from the logical environment. Source-level unsafe/partial
    -- declarations are rejected by the focused driver before compilation.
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
  for root in [`RefTemporaryDelta.marker_precedes_storage,
      `RefTemporaryDelta.both_temporary_bindings_reject,
      `RefTemporaryDelta.owned_binding_retains_gate,
      `RefTemporaryDelta.marked_path_rejects,
      `RefTemporaryDelta.unmarked_explicit_gate,
      `RefTemporaryDelta.unmarked_flow_gate,
      `RefTemporaryDelta.storage_equal] do
    unless goals.contains root do throw (IO.userError s!"missing {root}")
  IO.println s!"RefTemporaryDelta kernel replay: {delta.size} declarations, {goals.size} theorem constants"
  IO.println s!"Transitive assumptions: {state.axioms}"

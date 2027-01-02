import Lean
import Lean.Replay
open Lean Lean.Elab.Command

def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `StoredViewDelta }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (n, ci) in candidate.constants.toList do
    if base.contains n || ci.isUnsafe || ci.isPartial then continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"local axiom {n}")
    delta := delta.insert n ci
  let checked ← Lean.Environment.replay delta base
  let roots := [`StoredViewDelta.path_append,
    `StoredViewDelta.deref_blocks,
    `StoredViewDelta.nonsolo_field_blocks,
    `StoredViewDelta.rejected_index_blocks,
    `StoredViewDelta.nested_stored_path,
    `StoredViewDelta.list_index_stores,
    `StoredViewDelta.new_array_eligible,
    `StoredViewDelta.unscoped_array_not_eligible,
    `StoredViewDelta.alias_not_eligible,
    `StoredViewDelta.static_not_root,
    `StoredViewDelta.alias_not_root,
    `StoredViewDelta.unscoped_not_root,
    `StoredViewDelta.const_stored_element,
    `StoredViewDelta.var_stored_element,
    `StoredViewDelta.existing_preferred,
    `StoredViewDelta.stored_fallback,
    `StoredViewDelta.mut_array_read,
    `StoredViewDelta.mut_ineligible]
  let mut state : CollectAxioms.State := {}
  for n in roots do
    let some (.thmInfo _) := checked.find? n | throw (IO.userError s!"missing theorem {n}")
    state := ((CollectAxioms.collect n).run checked).run state |>.2
  for ax in state.axioms do
    unless [`propext, `Classical.choice, `Quot.sound].contains ax do
      throw (IO.userError s!"unexpected assumption {ax}")
  IO.println s!"StoredViewDelta kernel replay: {delta.size} declarations, {roots.length} roots"
  IO.println s!"Transitive assumptions: {state.axioms}"

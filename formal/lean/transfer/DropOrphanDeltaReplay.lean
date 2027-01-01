import Lean
import Lean.Replay
open Lean Lean.Elab.Command

def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `DropOrphanDelta }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (n, ci) in candidate.constants.toList do
    if base.contains n || ci.isUnsafe || ci.isPartial then continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"local axiom {n}")
    delta := delta.insert n ci
  let checked ← Lean.Environment.replay delta base
  let roots := [`DropOrphanDelta.shared_library_guard, `DropOrphanDelta.package_drop_iff_foreign,
    `DropOrphanDelta.library_drop_not_orphan, `DropOrphanDelta.own_trait_not_orphan,
    `DropOrphanDelta.package_own_struct, `DropOrphanDelta.package_own_enum,
    `DropOrphanDelta.package_library_struct, `DropOrphanDelta.package_library_enum,
    `DropOrphanDelta.package_builtin_enum, `DropOrphanDelta.package_builtin]
  let mut state : CollectAxioms.State := {}
  for n in roots do
    let some (.thmInfo _) := checked.find? n | throw (IO.userError s!"missing theorem {n}")
    state := ((CollectAxioms.collect n).run checked).run state |>.2
  for ax in state.axioms do
    unless [`propext, `Classical.choice, `Quot.sound].contains ax do
      throw (IO.userError s!"unexpected assumption {ax}")
  IO.println s!"DropOrphanDelta kernel replay: {delta.size} declarations, {roots.length} roots"
  IO.println s!"Transitive assumptions: {state.axioms}"

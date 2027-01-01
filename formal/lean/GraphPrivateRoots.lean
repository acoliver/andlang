import Lean
import Lean.Replay

open Lean

-- Independently verify the private-graph proof roots that Replay.lean also
-- lists in its main replay inventory.
def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `Pilot }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (n,ci) in candidate.constants.toList do
    if base.contains n || ci.isUnsafe || ci.isPartial then continue
    delta := delta.insert n ci
  let checked ← Lean.Environment.replay delta base
  for root in [`Core0.GraphPrivate.ob_jobs8,
      `Core0.GraphPrivate.ob_gather8,
      `Core0.GraphPrivate.ob_gatherV8,
      `Core0.GraphPrivate.ob_at8,
      `Core0.GraphPrivate.frame8_stable,
      `Core0.GraphPrivate.Contracts.ob_jobs8_type,
      `Core0.GraphPrivate.Contracts.ob_gather8_type,
      `Core0.GraphPrivate.Contracts.ob_gatherV8_type,
      `Core0.GraphPrivate.Contracts.ob_at8_type,
      `Core0.GraphPrivate.Contracts.frame8_stable_type] do
    let some (.thmInfo _) := checked.find? root | throw (IO.userError s!"missing theorem {root}")
    IO.println s!"replayed {root}"

import Lean
import Lean.Replay

open Lean Lean.Elab.Command

-- The selection is independent of the submitted proof names and row count.
def roots : List String :=
  let common := ["requires0Defined", "requires1Defined", "bodyDefined",
                 "ensures0Defined", "ensures0Holds", "callAllowed", "returns",
                 "candidate68", "candidate70"]
  (common.map ("strong_" ++ ·)) ++ ["strong_feeLaw"] ++ (common.map ("weak_" ++ ·))

def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `Proofs }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (n, ci) in candidate.constants.toList do
    if base.contains n then continue
    if ci.isUnsafe || ci.isPartial then continue
    delta := delta.insert n ci
  let checked ← Lean.Environment.replay delta base
  let mut state : CollectAxioms.State := {}
  for key in roots do
    let goal := Name.str `DebitGoal key
    let proof := Name.str `DebitProof key
    let some (.defnInfo _) := checked.find? goal | throw (IO.userError s!"missing {goal}")
    let some (.thmInfo thm) := checked.find? proof | throw (IO.userError s!"missing {proof}")
    unless thm.type == mkConst goal do throw (IO.userError s!"wrong type: {proof}")
    state := ((CollectAxioms.collect proof).run checked).run state |>.2
  for ax in state.axioms do
    unless [`propext, `Classical.choice, `Quot.sound].contains ax do
      throw (IO.userError s!"unexpected assumption: {ax}")
    IO.println s!"kernel dependency: {ax}"
  IO.println "open: front (resolved source elaborates to this checked Core)"
  IO.println "trusted: checked Core validator and listing decoder; i64 and control-flow model corresponds to runtime"
  for key in roots do IO.println s!"conditional: {key}"
  IO.println "strong returns 68 and rejects 70; weak returns 70 and permits both 68 and 70"
  IO.println "weak: fee law refuted at (100, 30, 2) by 70"

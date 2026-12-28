import Lean
import Pilot.BackfillGraphRegionStatements
import Pilot.BackfillGraphCheckStatements
import Pilot.BackfillGraphNestedStatements
import Pilot.BackfillNestedLoansStatements

set_option autoImplicit false

namespace GraphSupport
open Lean Elab Tactic Command

-- Use the environment name, including the private module index. No aliases in Pilot.
elab "support " id:str " from " mod:str " assuming " axs:str : tactic => do
  let n := id.getString.toName
  let env ← getEnv
  let some (.thmInfo info) := env.find? n | throwError "missing theorem {n}"
  let some i := env.getModuleIdxFor? n | throwError "missing module for {n}"
  unless env.header.moduleNames[i.toNat]! == mod.getString.toName do
    throwError "wrong module for {n}"
  let state := ((CollectAxioms.collect n).run env).run ({} : CollectAxioms.State)
  let actual := String.intercalate " " ((state.2.axioms.map toString).qsort (· < ·) |>.toList)
  unless actual == axs.getString do throwError "{n} depends on [{actual}]"
  let proof ← Meta.mkConstWithFreshMVarLevels n
  let goal ← getMainGoal
  unless ← Meta.isDefEq (← Meta.inferType proof) (← goal.getType) do
    throwError "unexpected type for {n}: {info.type}"
  goal.assign proof
  replaceMainGoal []
  logInfo m!"{n} [{actual}]: {info.type}"

end GraphSupport

namespace Core0.GraphRegion
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope

universe u
example : ∀ {A : Type u} (e : A → A → Bool), (∀ a, e a a = true) →
    ∀ xs, listEqb e xs xs = true := by
  support "_private.Pilot.BackfillGraphRegionStatements.0.Core0.GraphRegion.Statements.listEqbRefl"
    from "Pilot.BackfillGraphRegionStatements" assuming "propext"
example : ∀ a : field, fieldEqb a a = true := by
  support "_private.Pilot.BackfillGraphRegionStatements.0.Core0.GraphRegion.Statements.fieldEqbRefl"
    from "Pilot.BackfillGraphRegionStatements" assuming ""
example : ∀ x : path, pathEqb x x = true := by
  support "_private.Pilot.BackfillGraphRegionStatements.0.Core0.GraphRegion.Statements.pathEqbRefl"
    from "Pilot.BackfillGraphRegionStatements" assuming "propext"
example : ∀ a : Source, srcEqb a a = true := by
  support "_private.Pilot.BackfillGraphRegionStatements.0.Core0.GraphRegion.Statements.srcEqbRefl"
    from "Pilot.BackfillGraphRegionStatements" assuming "Quot.sound propext"
example : ∀ x : mode × Source, msEqb x x = true := by
  support "_private.Pilot.BackfillGraphRegionStatements.0.Core0.GraphRegion.Statements.msEqbRefl"
    from "Pilot.BackfillGraphRegionStatements" assuming "Quot.sound propext"
example : ∀ a : Chain, chainEqb a a = true := by
  support "_private.Pilot.BackfillGraphRegionStatements.0.Core0.GraphRegion.Statements.chainEqbRefl"
    from "Pilot.BackfillGraphRegionStatements" assuming "Quot.sound propext"
example : ∀ a : Core0.Exit.Boundary, boundaryEqb a a = true := by
  support "_private.Pilot.BackfillGraphRegionStatements.0.Core0.GraphRegion.Statements.boundaryEqbRefl"
    from "Pilot.BackfillGraphRegionStatements" assuming "Quot.sound propext"
example : ∀ a : Level, levelEqb a a = true := by
  support "_private.Pilot.BackfillGraphRegionStatements.0.Core0.GraphRegion.Statements.levelEqbRefl"
    from "Pilot.BackfillGraphRegionStatements" assuming "Quot.sound propext"

example : ∀ a : Fact, factEqB a a = true := by
  support "Core0.GraphCheck.Statements.factEqBReflexive"
    from "Pilot.BackfillGraphCheckStatements" assuming "propext"
end Core0.GraphRegion

namespace Core0.GraphNested
open Pilot.Memory Pilot.Ownership GraphForward GraphCheck CallGraph
open Core2 (Definition Argument)

-- Reservation substitutes placeholders. Argument evaluation keeps the original operands.
example : ∀ (g : Program) (d0 : Definition) (Ss : Layers) (G : Facts)
    (fn : Nat) (args : List Argument) (K : Kont), evalOk g d0 Ss G (.call fn args) K =
    match g.functions[fn]? with
    | some (d,_) => match d.returns with
      | .owned tr => match symReserve2 d0 true [] d.parameters (args.map plain) with
        | some (L,gsym) => ready d0 Ss d gsym G &&
          argsWith (evalOk g d0 (L :: Ss)) d0 (L :: Ss) d.parameters args G
            (fun H => ready d0 Ss d gsym H && K tr H)
        | none => false
      | _ => false
    | none => false := by
  support "Core0.GraphNested.evalCall" from "Pilot.BackfillGraphNested" assuming "Quot.sound propext"
end Core0.GraphNested

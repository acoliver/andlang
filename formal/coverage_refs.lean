import Lean
open Lean
open Lean.Elab.Command

/- Print one JSON object per constant of the loaded `Pilot` modules: the names
   in its statement and in its body, and its transitive axioms. Run through
   coverage_refs.py, which builds the modules and pins their source hashes. -/

def strings (names : Array Name) : Json :=
  .arr (names.map fun n => .str n.toString)

/-- Constructors, recursors and projections belong to their type. -/
def parent (env : Environment) (n : Name) : ConstantInfo → Option Name
  | .ctorInfo v => some v.induct
  | .recInfo _ => some n.getPrefix
  | _ => (env.getProjectionFnInfo? n).map fun p => p.ctorName.getPrefix

def statementNames (env : Environment) (info : ConstantInfo) : Array Name :=
  match info with
  | .inductInfo v => v.ctors.foldl (init := info.type.getUsedConstants) fun names c =>
      names ++ ((env.find? c).map fun i => i.type.getUsedConstants).getD #[]
  | _ => info.type.getUsedConstants

def main (args : List String) : IO Unit := do
  initSearchPath (← findSysroot)
  let env ← importModules (args.toArray.map fun m => { module := m.toName }) {}
  for (n, info) in env.constants.toList do
    let some index := env.getModuleIdxFor? n | continue
    let module := env.header.moduleNames[index.toNat]!
    if module.getRoot != `Pilot then continue
    let axioms := (((CollectAxioms.collect n).run env).run {}).2.axioms
    IO.println <| Json.compress <| Json.mkObj [
      ("name", .str n.toString),
      ("module", .str module.toString),
      ("internal", .bool n.isInternal),
      ("parent", ((parent env n info).map fun p => Json.str p.toString).getD .null),
      ("type", strings (statementNames env info)),
      ("value", strings ((info.value?.map fun v => v.getUsedConstants).getD #[])),
      ("axioms", strings axioms)]

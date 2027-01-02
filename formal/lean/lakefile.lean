import Lake
open Lake DSL

package «andlang-pilot» where
  moreLeanArgs := #["-DwarningAsError=true"]

@[default_target]
lean_lib Pilot

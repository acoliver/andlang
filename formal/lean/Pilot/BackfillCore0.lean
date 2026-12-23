import Pilot.Memory

/- Names from `formal/theories/Syntax.v` that the existing port
   writes inline. Definitions only: the `Memory.v`, `Semantics.v`
   and `Examples.v` claims already have theorems, listed in
   `Backfill.md`. -/

namespace Core0
open Pilot.Memory

/-- `Syntax.v` `carrier`: the identity carrier for values. -/
abbrev carrier (A : Type) := A

/-- `Syntax.v` `erased`: the unit carrier for types. -/
abbrev erased (_ : Type) := Unit

/-- `Syntax.v` `bit`: the boolean carrier for facts. -/
abbrev bit (_ : Type) := Bool

/-- `Syntax.v` `int_val`. -/
def intVal (z : Int) : Value := .int z

/-- `Syntax.v` `unit_val`. -/
def unitVal : Value := .unit ()

end Core0

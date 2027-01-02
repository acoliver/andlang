import FieldReservationDelta
open FieldReservationDelta

example (a : List Nat) : pathPrefix a a = true := prefix_self a
example (a : List Nat) : onOnePath [] a = true := whole_comparable a
example (a b : List Nat) : onOnePath a b = onOnePath b a := comparable_symmetry a b
example : onOnePath [0,1] [0,2] = false := sibling_disjoint
example : onOnePath [0] [0,2] = true := ancestor_comparable
example (h : List Nat) : forgetHeld true [] h = true := replacement_whole h
example : forgetHeld true [0,1] [0] = false := replacement_keeps_ancestor
example : forgetHeld true [0] [0,1] = true := replacement_kills_descendant
example : forgetHeld true [0,1] [0,2] = false := replacement_keeps_sibling
example (p h : List Nat) : forgetHeld false p h = false := nonfield_keeps p h
example : leadingFields [.field 0,.other,.field 3] = [0] := leading_stops
example : heldAt [.field 1,.field 2] [3] = [1,2,3] := held_at_fields
example : heldAt [.field 1,.other,.field 2] [3] = [1] := held_at_other
example : heldWithin [0,1] [.field 0] = some [1] := held_within_residual
example : heldWithin [0,1] [.field 0,.field 2] = none := held_within_disjoint
example : heldWithin [] [.field 0] = some [] := held_within_whole
example : heldWithin [0,1] [.field 0,.other] = some [] := held_within_other
example (r o : Bool) : recordBreak r o .read = false := read_allowed r o
example (o : Bool) (c : Change) : recordBreak false o c = false := not_reached o c
example (r : Bool) (c : Change) : recordBreak r false c = false := disjoint_allowed r c
example : recordBreak true true .write = true := write_breaks
example : recordBreak true true .move = true := move_breaks
example : recordBreak true true .lend = true := lend_breaks
example (b : Bool) : reportBreak false b = false := abandoned_no_report b
example : reportBreak true true = true := activation_reports

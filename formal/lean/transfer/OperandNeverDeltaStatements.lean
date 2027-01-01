import OperandNeverDelta
open OperandNeverDelta

example (ty : Bool) (tail : List Operand) (held : List Nat) :
    scan (⟨ty, .never⟩ :: tail) held = .stopped held.reverse := never_stops ty tail held
example (ty : Bool) (tail : List Operand) (held : List Nat) :
    scan (⟨ty, .unit⟩ :: tail) held = scan tail held := unit_is_not_never ty tail held
example (xs held : List Nat) :
    scan (values xs) held = .finished (held ++ xs) := completed_prefix xs held
example (xs held : List Nat) (ty : Bool) (tail : List Operand) :
    scan (values xs ++ (⟨ty, .never⟩ :: tail)) held =
      .stopped (held ++ xs).reverse := stop_after_prefix xs held ty tail
example (xs held : List Nat) (ty : Bool) (tail : List Operand) :
    emitsEnclosing (scan (values xs ++ (⟨ty, .never⟩ :: tail)) held) = false :=
  no_enclosing_after_abrupt xs held ty tail

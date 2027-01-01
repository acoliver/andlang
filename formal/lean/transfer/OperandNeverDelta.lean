import Std

namespace OperandNeverDelta

-- Abstract emitted operand result and held-token order; not extracted emitter code.
inductive Value where
  | c (token : Nat)
  | unit
  | never
  deriving DecidableEq

structure Operand where
  typeNever : Bool
  value : Value

inductive Outcome where
  | finished (held : List Nat)
  | stopped (cleanup : List Nat)
  deriving DecidableEq

def scan : List Operand → List Nat → Outcome
  | [], held => .finished held
  | op :: tail, held =>
    match op.value with
    | .c token => scan tail (held ++ [token])
    | .unit => scan tail held
    | .never => .stopped held.reverse

def values (xs : List Nat) : List Operand :=
  xs.map (fun x => ⟨false, .c x⟩)

def emitsEnclosing : Outcome → Bool
  | .finished _ => true
  | .stopped _ => false

theorem never_stops (ty : Bool) (tail : List Operand) (held : List Nat) :
    scan (⟨ty, .never⟩ :: tail) held = .stopped held.reverse := by
  rfl

theorem unit_is_not_never (ty : Bool) (tail : List Operand) (held : List Nat) :
    scan (⟨ty, .unit⟩ :: tail) held = scan tail held := by
  rfl

theorem completed_prefix (xs held : List Nat) :
    scan (values xs) held = .finished (held ++ xs) := by
  induction xs generalizing held with
  | nil => simp [values, scan]
  | cons x xs ih =>
    change scan (values xs) (held ++ [x]) = .finished (held ++ (x :: xs))
    simpa [List.append_assoc] using ih (held ++ [x])

theorem stop_after_prefix (xs held : List Nat) (ty : Bool) (tail : List Operand) :
    scan (values xs ++ (⟨ty, .never⟩ :: tail)) held =
      .stopped (held ++ xs).reverse := by
  induction xs generalizing held with
  | nil => simp [values, scan]
  | cons x xs ih =>
    change scan (values xs ++ (⟨ty, .never⟩ :: tail)) (held ++ [x]) =
      .stopped (held ++ (x :: xs)).reverse
    simpa [List.append_assoc] using ih (held ++ [x])

theorem no_enclosing_after_abrupt (xs held : List Nat) (ty : Bool) (tail : List Operand) :
    emitsEnclosing (scan (values xs ++ (⟨ty, .never⟩ :: tail)) held) = false := by
  simp [stop_after_prefix, emitsEnclosing]

end OperandNeverDelta

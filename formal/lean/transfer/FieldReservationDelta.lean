import Std

namespace FieldReservationDelta

def pathPrefix : List Nat → List Nat → Bool
  | [], _ => true
  | _ :: _, [] => false
  | a :: xs, b :: ys => (a == b) && pathPrefix xs ys

def onOnePath (a b : List Nat) : Bool := pathPrefix a b || pathPrefix b a

def forgetHeld (fieldsOnly : Bool) (replacement held : List Nat) : Bool :=
  fieldsOnly && pathPrefix replacement held

inductive Projection where
  | field (n : Nat)
  | other

def leadingFields : List Projection → List Nat
  | .field n :: rest => n :: leadingFields rest
  | _ => []

def heldAt : List Projection → List Nat → List Nat
  | [], held => held
  | .field n :: rest, held => n :: heldAt rest held
  | .other :: _, _ => []

def heldWithin : List Nat → List Projection → Option (List Nat)
  | held, [] => some held
  | [], _ :: _ => some []
  | n :: ns, .field m :: rest => if n == m then heldWithin ns rest else none
  | _ :: _, .other :: _ => some []

inductive Change where
  | read
  | write
  | move
  | lend

def breaking : Change → Bool
  | .read => false
  | _ => true

def recordBreak (reached overlaps : Bool) (change : Change) : Bool :=
  reached && overlaps && breaking change

def reportBreak (activationReached previouslyBroken : Bool) : Bool :=
  activationReached && previouslyBroken

theorem prefix_self (a : List Nat) : pathPrefix a a = true := by
  induction a with
  | nil => rfl
  | cons n ns ih => simp [pathPrefix, ih]

theorem whole_comparable (a : List Nat) : onOnePath [] a = true := rfl

theorem comparable_symmetry (a b : List Nat) : onOnePath a b = onOnePath b a := by
  simp [onOnePath, Bool.or_comm]

theorem sibling_disjoint : onOnePath [0, 1] [0, 2] = false := rfl
theorem ancestor_comparable : onOnePath [0] [0, 2] = true := rfl
theorem replacement_whole (held : List Nat) : forgetHeld true [] held = true := rfl
theorem replacement_keeps_ancestor : forgetHeld true [0, 1] [0] = false := rfl
theorem replacement_kills_descendant : forgetHeld true [0] [0, 1] = true := rfl
theorem replacement_keeps_sibling : forgetHeld true [0, 1] [0, 2] = false := rfl
theorem nonfield_keeps (a b : List Nat) : forgetHeld false a b = false := rfl
theorem leading_stops : leadingFields [.field 0, .other, .field 3] = [0] := rfl
theorem held_at_fields : heldAt [.field 1, .field 2] [3] = [1, 2, 3] := rfl
theorem held_at_other : heldAt [.field 1, .other, .field 2] [3] = [1] := rfl
theorem held_within_residual : heldWithin [0, 1] [.field 0] = some [1] := rfl
theorem held_within_disjoint : heldWithin [0, 1] [.field 0, .field 2] = none := rfl
theorem held_within_whole : heldWithin [] [.field 0] = some [] := rfl
theorem held_within_other : heldWithin [0, 1] [.field 0, .other] = some [] := rfl
theorem read_allowed (r o : Bool) : recordBreak r o .read = false := by
  cases r <;> cases o <;> rfl
theorem not_reached (o : Bool) (c : Change) : recordBreak false o c = false := rfl
theorem disjoint_allowed (r : Bool) (c : Change) : recordBreak r false c = false := by
  cases r <;> rfl
theorem write_breaks : recordBreak true true .write = true := rfl
theorem move_breaks : recordBreak true true .move = true := rfl
theorem lend_breaks : recordBreak true true .lend = true := rfl
theorem abandoned_no_report (b : Bool) : reportBreak false b = false := rfl
theorem activation_reports : reportBreak true true = true := rfl

end FieldReservationDelta

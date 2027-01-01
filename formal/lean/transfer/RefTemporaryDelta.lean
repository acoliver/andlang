import Std

/- Restricted reference model for the new ref-temporary move gate.
   A storage kind is not ownership. These lemmas do not prove the
   compiler's lowering, origin tracking, copy typing, or other move checks. -/
namespace RefTemporaryDelta

inductive Storage where
  | constSlot | varSlot | takeParam | borrowedParam | refSlot
  deriving DecidableEq

structure Local where
  storage : Storage
  refTemporary : Bool
  deriving DecidableEq

def bindTemporary (mutable : Bool) : Local :=
  ⟨if mutable then .varSlot else .constSlot, true⟩

def bindOwned (mutable : Bool) : Local :=
  ⟨if mutable then .varSlot else .constSlot, false⟩

-- Explicit take of a local after the place and type checks.
def explicitAllowed (l : Local) : Bool :=
  if l.refTemporary then false else
    match l.storage with
    | .constSlot | .varSlot | .takeParam => true
    | .borrowedParam | .refSlot => false

-- Only the new ref-specific flow rejection, not the rest of flow checking.
def refFlowRejected (l : Local) : Bool :=
  if l.refTemporary then true else
    match l.storage with
    | .refSlot => true
    | _ => false

-- A path retains its root's ref gate; other projection checks are separate.
def pathRefRejected (l : Local) (_path : List Nat) : Bool :=
  refFlowRejected l

theorem marker_precedes_storage (s : Storage) :
    explicitAllowed ⟨s, true⟩ = false ∧ refFlowRejected ⟨s, true⟩ = true := by
  constructor <;> rfl

theorem both_temporary_bindings_reject (mutable : Bool) :
    explicitAllowed (bindTemporary mutable) = false ∧
    refFlowRejected (bindTemporary mutable) = true := by
  cases mutable <;> constructor <;> rfl

theorem owned_binding_retains_gate (mutable : Bool) :
    explicitAllowed (bindOwned mutable) = true ∧
    refFlowRejected (bindOwned mutable) = false := by
  cases mutable <;> constructor <;> rfl

theorem marked_path_rejects (s : Storage) (p : List Nat) :
    pathRefRejected ⟨s, true⟩ p = true := rfl

theorem unmarked_explicit_gate (s : Storage) :
    explicitAllowed ⟨s, false⟩ = true ↔
      s = .constSlot ∨ s = .varSlot ∨ s = .takeParam := by
  cases s <;> decide

theorem unmarked_flow_gate (s : Storage) :
    refFlowRejected ⟨s, false⟩ = true ↔ s = .refSlot := by
  cases s <;> decide

-- Both owned and ref-temporary bindings have the same storage kind; the
-- marker is the only difference at these two gate decisions.
theorem storage_equal (mutable : Bool) :
    (bindTemporary mutable).storage = (bindOwned mutable).storage := by
  cases mutable <;> rfl

end RefTemporaryDelta

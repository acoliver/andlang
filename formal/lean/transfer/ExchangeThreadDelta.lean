import Std

namespace ExchangeThreadDelta

/-- Membership of one resolved origin in the ordinary assignment input and
    in the explicitly retained exchange-only origin set. Origin identities,
    aliases, type resolution and fixed-point traversal are not modeled. -/
inductive FlowMode where
  | replace
  | ordinary
  | toParameter (ownOrigin lent : Bool)
  | fromParameter (sourceOrigin : Bool)

def transfer (mode : FlowMode) (present : Bool) : Bool × Bool :=
  match mode with
  | .replace | .ordinary => (present, false)
  | .toParameter ownOrigin lent => (present && !(ownOrigin && !lent), false)
  | .fromParameter sourceOrigin =>
    (present && !sourceOrigin, present && sourceOrigin)

theorem replace_uses_assignment (present : Bool) :
    transfer .replace present = (present, false) := rfl

theorem ordinary_uses_assignment (present : Bool) :
    transfer .ordinary present = (present, false) := rfl

theorem unrelated_origin_preserved (lent present : Bool) :
    transfer (.toParameter false lent) present = (present, false) := by
  cases present <;> cases lent <;> rfl

theorem ordinary_origin_preserved (ownOrigin present : Bool) :
    transfer (.toParameter ownOrigin true) present = (present, false) := by
  cases ownOrigin <;> cases present <;> rfl

theorem own_exchange_return (present : Bool) :
    transfer (.toParameter true false) present = (false, false) := by
  cases present <;> rfl

theorem source_parameter_retained (present : Bool) :
    transfer (.fromParameter true) present = (false, present) := by
  cases present <;> rfl

theorem from_parameter_conserves (sourceOrigin present : Bool) :
    ((transfer (.fromParameter sourceOrigin) present).1 ||
      (transfer (.fromParameter sourceOrigin) present).2) = present := by
  cases sourceOrigin <;> cases present <;> rfl

def ordinaryAdd (prior : Bool × Bool) (incoming : Bool) : Bool × Bool :=
  (prior.1 || incoming, prior.2 || incoming)

def exchangeAdd (prior : Bool × Bool) (incoming : Bool) : Bool × Bool :=
  (prior.1 || incoming, prior.2)

theorem ordinary_add_marks_lent (prior : Bool × Bool) :
    (ordinaryAdd prior true).2 = true := by
  rcases prior with ⟨origins, lent⟩
  cases origins <;> cases lent <;> rfl

theorem exchange_does_not_mark_lent (prior : Bool × Bool) (incoming : Bool) :
    (exchangeAdd prior incoming).2 = prior.2 := rfl

theorem exchange_preserves_origin (prior : Bool × Bool) :
    (exchangeAdd prior true).1 = true := by
  rcases prior with ⟨origins, lent⟩
  cases origins <;> cases lent <;> rfl

/-- Abstract location of the caller slot. None denotes the single program
    slot, some denotes a thread-specific library slot. This models slot
    classification, not C semantics or a whole-runtime data-race theorem. -/
def callerSlot (library : Bool) (thread : Nat) : Option Nat :=
  if library then some thread else none

def writesIoFlag (library windows : Bool) : Bool :=
  !library && !windows

def countsAllocations (library debug : Bool) : Bool :=
  debug && !library

theorem distinct_library_caller_slots (a b : Nat) (distinct : a ≠ b) :
    callerSlot true a ≠ callerSlot true b := by
  intro h
  exact distinct (Option.some.inj h)

theorem program_caller_slot (thread : Nat) :
    callerSlot false thread = none := rfl

theorem library_no_io_flag (windows : Bool) :
    writesIoFlag true windows = false := rfl

theorem library_no_alloc_count (debug : Bool) :
    countsAllocations true debug = false := by
  cases debug <;> rfl

theorem program_alloc_count (debug : Bool) :
    countsAllocations false debug = debug := by
  cases debug <;> rfl

end ExchangeThreadDelta

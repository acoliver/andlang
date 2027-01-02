import ExchangeThreadDelta
open ExchangeThreadDelta

example (present : Bool) :
    transfer .replace present = (present, false) := replace_uses_assignment present
example (present : Bool) :
    transfer .ordinary present = (present, false) := ordinary_uses_assignment present
example (lent present : Bool) :
    transfer (.toParameter false lent) present = (present, false) :=
  unrelated_origin_preserved lent present
example (ownOrigin present : Bool) :
    transfer (.toParameter ownOrigin true) present = (present, false) :=
  ordinary_origin_preserved ownOrigin present
example (present : Bool) :
    transfer (.toParameter true false) present = (false, false) := own_exchange_return present
example (present : Bool) :
    transfer (.fromParameter true) present = (false, present) := source_parameter_retained present
example (sourceOrigin present : Bool) :
    ((transfer (.fromParameter sourceOrigin) present).1 ||
      (transfer (.fromParameter sourceOrigin) present).2) = present :=
  from_parameter_conserves sourceOrigin present
example (prior : Bool × Bool) :
    (ordinaryAdd prior true).2 = true := ordinary_add_marks_lent prior
example (prior : Bool × Bool) (incoming : Bool) :
    (exchangeAdd prior incoming).2 = prior.2 := exchange_does_not_mark_lent prior incoming
example (prior : Bool × Bool) :
    (exchangeAdd prior true).1 = true := exchange_preserves_origin prior
example (a b : Nat) (distinct : a ≠ b) :
    callerSlot true a ≠ callerSlot true b := distinct_library_caller_slots a b distinct
example (thread : Nat) : callerSlot false thread = none := program_caller_slot thread
example (windows : Bool) : writesIoFlag true windows = false := library_no_io_flag windows
example (debug : Bool) : countsAllocations true debug = false := library_no_alloc_count debug
example (debug : Bool) : countsAllocations false debug = debug := program_alloc_count debug

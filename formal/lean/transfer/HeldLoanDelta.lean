import Std

namespace HeldLoanDelta

/-- Guard for a resolved overlap. Types, referent inference and place
    normalization are inputs, not modeled here. -/
def overlapGuard (overlap frees refers isExact : Bool) : Bool :=
  overlap && (frees || refers || isExact)

/-- Membership of one held argument ID in the path-local broken set. -/
def recordBreak (prior reached overlap copyMove : Bool) : Bool :=
  prior || (reached && overlap && !copyMove)

def joinBroken (leftReached left rightReached right : Bool) : Bool :=
  (leftReached && left) || (rightReached && right)

def reportAtReturn (reached broken stillHeld : Bool) : Bool :=
  reached && broken && stillHeld

/-- Argument storage adds a possible, not definite, loan. -/
def storedLoan (mutableDestination otherArgument takenScoped incoming : Bool) : Bool × Bool :=
  (mutableDestination && otherArgument && takenScoped && incoming, false)

/-- One membership bit in the closure back-edge; local bindings cannot
    appear in the captured exit set. -/
def closureExit (read bodyLocal : Bool) : Bool := read && !bodyLocal

def indexConflict (overlap mentions receiverTwoPhase : Bool) : Bool :=
  overlap || (mentions && !receiverTwoPhase)

def mixedMode (copyValue firstBorrow secondBorrow : Bool) : Bool :=
  !copyValue && (firstBorrow != secondBorrow)

/-- Returned borrow qualification over previously computed type reachability. -/
def lendsTo (storage generic referentMatch : Bool) : Bool :=
  storage || generic || referentMatch

theorem storage_lends (generic referentMatch : Bool) :
    lendsTo true generic referentMatch = true := by
  cases generic <;> cases referentMatch <;> rfl

theorem generic_lends (storage referentMatch : Bool) :
    lendsTo storage true referentMatch = true := by
  cases storage <;> cases referentMatch <;> rfl

theorem referent_lends (storage generic : Bool) :
    lendsTo storage generic true = true := by
  cases storage <;> cases generic <;> rfl

theorem unrelated_plain_does_not_lend : lendsTo false false false = false := rfl

theorem reference_overlap (isExact : Bool) :
    overlapGuard true false true isExact = true := by
  cases isExact <;> rfl

theorem exact_overlap : overlapGuard true false false true = true := rfl
theorem disjoint_overlap (frees refers isExact : Bool) :
    overlapGuard false frees refers isExact = false := by
  cases frees <;> cases refers <;> cases isExact <;> rfl

theorem inexact_unrelated_copy : overlapGuard true false false false = false := rfl

theorem unreachable_break (prior overlap copyMove : Bool) :
    recordBreak prior false overlap copyMove = prior := by
  cases prior <;> cases overlap <;> cases copyMove <;> rfl

theorem copy_move_skipped (prior reached overlap : Bool) :
    recordBreak prior reached overlap true = prior := by
  cases prior <;> cases reached <;> cases overlap <;> rfl

theorem new_break (prior : Bool) :
    recordBreak prior true true false = true := by
  cases prior <;> rfl

theorem join_reached_left (rightReached right : Bool) :
    joinBroken true true rightReached right = true := by
  cases rightReached <;> cases right <;> rfl

theorem join_reached_right (leftReached left : Bool) :
    joinBroken leftReached left true true = true := by
  cases leftReached <;> cases left <;> rfl

theorem join_unreachable (left right : Bool) :
    joinBroken false left false right = false := by
  cases left <;> cases right <;> rfl

theorem no_return_no_report (broken stillHeld : Bool) :
    reportAtReturn false broken stillHeld = false := by
  cases broken <;> cases stillHeld <;> rfl

theorem expired_id_no_report (reached broken : Bool) :
    reportAtReturn reached broken false = false := by
  cases reached <;> cases broken <;> rfl

theorem reached_broken_reports : reportAtReturn true true true = true := rfl

theorem taken_scoped_stored : storedLoan true true true true = (true, false) := rfl

theorem borrowed_not_stored (incoming : Bool) :
    storedLoan true true false incoming = (false, false) := by
  cases incoming <;> rfl

theorem closure_local_not_carried (read : Bool) :
    closureExit read true = false := by
  cases read <;> rfl

theorem captured_read_carried : closureExit true false = true := rfl

theorem sibling_index_conflict : indexConflict false true false = true := rfl
theorem receiver_index_exception : indexConflict false true true = false := rfl
theorem direct_overlap_not_exempt (mentions twoPhase : Bool) :
    indexConflict true mentions twoPhase = true := by
  cases mentions <;> cases twoPhase <;> rfl

theorem mixed_noncopy_moves : mixedMode false false true = true := rfl
theorem mixed_noncopy_borrows : mixedMode false true false = true := rfl
theorem copy_mode_allowed (first second : Bool) :
    mixedMode true first second = false := by
  cases first <;> cases second <;> rfl

end HeldLoanDelta

import HeldLoanDelta
open HeldLoanDelta

example (generic referentMatch : Bool) :
    lendsTo true generic referentMatch = true := storage_lends generic referentMatch

example (storage referentMatch : Bool) :
    lendsTo storage true referentMatch = true := generic_lends storage referentMatch

example (storage generic : Bool) :
    lendsTo storage generic true = true := referent_lends storage generic

example : lendsTo false false false = false := unrelated_plain_does_not_lend

example (isExact : Bool) :
    overlapGuard true false true isExact = true := reference_overlap isExact

example : overlapGuard true false false true = true := exact_overlap

example (frees refers isExact : Bool) :
    overlapGuard false frees refers isExact = false := disjoint_overlap frees refers isExact

example : overlapGuard true false false false = false := inexact_unrelated_copy

example (prior overlap copyMove : Bool) :
    recordBreak prior false overlap copyMove = prior := unreachable_break prior overlap copyMove

example (prior reached overlap : Bool) :
    recordBreak prior reached overlap true = prior := copy_move_skipped prior reached overlap

example (prior : Bool) :
    recordBreak prior true true false = true := new_break prior

example (rightReached right : Bool) :
    joinBroken true true rightReached right = true := join_reached_left rightReached right

example (leftReached left : Bool) :
    joinBroken leftReached left true true = true := join_reached_right leftReached left

example (left right : Bool) :
    joinBroken false left false right = false := join_unreachable left right

example (broken stillHeld : Bool) :
    reportAtReturn false broken stillHeld = false := no_return_no_report broken stillHeld

example (reached broken : Bool) :
    reportAtReturn reached broken false = false := expired_id_no_report reached broken

example : reportAtReturn true true true = true := reached_broken_reports

example : storedLoan true true true true = (true, false) := taken_scoped_stored

example (incoming : Bool) :
    storedLoan true true false incoming = (false, false) := borrowed_not_stored incoming

example (read : Bool) :
    closureExit read true = false := closure_local_not_carried read

example : closureExit true false = true := captured_read_carried

example : indexConflict false true false = true := sibling_index_conflict

example : indexConflict false true true = false := receiver_index_exception

example (mentions twoPhase : Bool) :
    indexConflict true mentions twoPhase = true := direct_overlap_not_exempt mentions twoPhase

example : mixedMode false false true = true := mixed_noncopy_moves

example : mixedMode false true false = true := mixed_noncopy_borrows

example (first second : Bool) :
    mixedMode true first second = false := copy_mode_allowed first second

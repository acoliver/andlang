import Pilot.BackfillBytesAt

namespace Pilot.Historical

-- Typed report aliases are definitions, not additional proof roots.
def reportEvidence1 : byteBodyGoal := byteIsBody
def reportEvidence2 : bytePredicateGoal := byteIsPredicate
def reportEvidence3 : byteEnsuresGoal := byteIsEnsures
def reportEvidence4 : byteAdequacyGoal := byteIsAdequate
def reportEvidence5 : fullGoal := sameBytesFull
def reportEvidence6 : rejectGoal := sameBytesRejectsRequires
def reportEvidence7 : boundaryGoal := sameBytesBoundary
def reportEvidence8 : bytesBodyGoal := bytesAtBody
def reportEvidence9 : bytesRejectGoal := bytesAtRejectsRequires
def reportEvidence10 : bytesPredicateGoal := bytesAtPredicate
def reportEvidence11 : bytesEnsuresGoal := bytesAtEnsures
def reportEvidence12 : bytesAdequacyGoal := bytesAtAdequate

end Pilot.Historical

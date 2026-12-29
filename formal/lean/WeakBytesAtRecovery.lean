import Pilot.BackfillObserved
import Pilot.BackfillReport
import WeakBytesAt

namespace Pilot.WeakBytesAtRecovery

-- Keep the two calls distinct. The extra quote moves the second match by one byte.
theorem false_1 :
    bytes_at_predicate_run 47 true WeakBytesAt.bytes_at_ensures_0 same_bytes
      [114, 35, 34, 97, 34, 35] 4 [34, 35] false = .returned true ∧
    bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes
      [114, 35, 34, 97, 34, 35] 4 [34, 35] false = .returned false :=
  ⟨rfl, Historical.bytes_at_false_1_alternative⟩

theorem prefix_false_2 :
    bytes_at_predicate_run 47 true WeakBytesAt.bytes_at_ensures_0 same_bytes
      [114, 35, 34, 34, 97, 34, 35] 5 [34, 35] false = .returned true ∧
    bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes
      [114, 35, 34, 34, 97, 34, 35] 5 [34, 35] false = .returned false :=
  ⟨rfl, Historical.bytes_at_prefix_false_2_alternative⟩

#print axioms false_1
#print axioms prefix_false_2
#print axioms Pilot.Window.predicate
#print axioms Historical.bytesAtAdequate
#print axioms Historical.reportEvidence12

end Pilot.WeakBytesAtRecovery

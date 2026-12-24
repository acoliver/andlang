import Pilot.BackfillByteIs

namespace Pilot.Historical
open Outcome

/-- Check the source predicate contract against the historical implementation,
including its well-formed input premise and both fuel guarantees. -/
example :
    ∀ c s i b r, wellFormed s i b →
      (∀ n, predicate_run n c byte_is_ensures_0 s i b r = timeout ∨
        predicate_run n c byte_is_ensures_0 s i b r =
          returned (r == matchesByte s i b)) ∧
      (∀ n, byte_is_ensures_0.blocks.length ≤ n →
        predicate_run n c byte_is_ensures_0 s i b r =
          returned (r == matchesByte s i b)) := by
  exact byteIsPredicate

/-- Check that successful predicate runs determine the returned Boolean under
exactly the source contract's well-formedness premise. -/
example :
    ∀ s i b r t c d m n, wellFormed s i b →
      predicate_run m c byte_is_ensures_0 s i b r = returned true →
      predicate_run n d byte_is_ensures_0 s i b t = returned true → r = t := by
  exact byteIsAdequate

end Pilot.Historical

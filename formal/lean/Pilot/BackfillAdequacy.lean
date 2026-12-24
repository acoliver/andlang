import Pilot.Adequacy

/- Backfill for `formal/theories/Adequacy.v` at 61a9b104.
   `Pilot.Adequacy` groups several Rocq examples into `controls`
   theorems and renames some definitions. The theorems below state
   grouped Rocq claims separately, with the same premises and
   domain, over the existing `D028` definitions. Rocq `only_tag`
   and `success_only` are `Debit.tagOnly` and `Debit.successOnly`
   there and are not repeated. -/

namespace D028
namespace Finite
open Finding
namespace Boundary

/-- Rocq `Finite.Boundary.compatible_partition`. -/
theorem compatiblePartition :
    adequate both both allB allB (· == ·) [yes, no] = true := rfl

/-- Rocq `Finite.Boundary.incompatible_overlap`. -/
theorem incompatibleOverlap :
    report [yes, no, wrong] true = [noOutcome true] := rfl

/-- Rocq `Finite.Boundary.overlapping_agreement`. -/
theorem overlappingAgreement :
    adequate both both allB allB (· == ·) [yes, no, right] = true := rfl

/-- Rocq `Finite.Boundary.unreachable_overlap`, one theorem per
    conjunct of the source `Example`. -/
theorem unreachableOverlapAdequate :
    adequate both both Bool.not allB (· == ·) [right, wrong] = true := rfl

theorem unreachableOverlapDead :
    dead both Bool.not allB wrong = true := rfl

theorem unreachableOverlap :
    adequate both both Bool.not allB (· == ·) [right, wrong] = true ∧
    dead both Bool.not allB wrong = true :=
  ⟨unreachableOverlapAdequate, unreachableOverlapDead⟩

/-- Rocq `Finite.Boundary.missing_error`. -/
theorem missingError : report [yes] false = [missingCase false] := rfl

/-- Rocq `Finite.Boundary.narrowed_domain`. The Rocq statement uses
    `fun x => x` for the admitted predicate; Lean `id` is the same
    function. -/
theorem narrowedDomain :
    diagnose both allB id (· == ·) [right] false = [excluded false] := rfl

/-- Rocq `Finite.Boundary.empty_domain`. -/
theorem emptyDomain :
    adequate both both noneB allB (· == ·) [right] = false := rfl

/-- Rocq `Finite.Boundary.vacuous_success`. -/
theorem vacuousSuccess : dead both allB Bool.not yes = true := rfl

/-- Rocq `Finite.Boundary.tautology`. -/
theorem tautology : report [loose] true = [forbidden true false] := rfl

/-- Rocq `Finite.Boundary.deterministic_but_wrong`. -/
theorem deterministicButWrong :
    report [wrong] true = [forbidden true false] := rfl

/-- Rocq `Finite.Boundary.none_allowed`. -/
theorem noneAllowed :
    adequate both [] allB allB (· == ·) [right] = false := rfl

/-- Rocq `Finite.Boundary.intended_choice`. -/
theorem intendedChoice :
    adequate both both allB allB (fun _ _ => true) [loose] = true := rfl

end Boundary
end Finite

namespace Debit
open Outcome

/-- Rocq `Debit.omitted_fee`, split into the exact conjuncts in the
    source rather than folded into `controls`. -/
theorem omittedFeeWeak68 : weak 100 (paid 68) := by simp [weak]
theorem omittedFeeWeak70 : weak 100 (paid 70) := by simp [weak]
theorem omittedFeeRequirement68 :
    requirement 100 30 2 (paid 68) := Or.inl ⟨by decide, rfl⟩
theorem omittedFeeNotRequirement70 :
    ¬ requirement 100 30 2 (paid 70) := by
  rintro (⟨_, h⟩ | ⟨_, h⟩) <;> simp at h

theorem omittedFee :
    weak 100 (paid 68) ∧ weak 100 (paid 70) ∧
    requirement 100 30 2 (paid 68) ∧ ¬ requirement 100 30 2 (paid 70) :=
  ⟨omittedFeeWeak68, omittedFeeWeak70, omittedFeeRequirement68, omittedFeeNotRequirement70⟩

/-- Rocq `Debit.nsf_must_preserve`. -/
theorem nsfMustPreserve : ¬ requirement 31 30 2 (nsf 0) := by
  rintro (⟨_, h⟩ | ⟨_, h⟩) <;> simp at h

/-- Rocq `Debit.fee_only`, split into the source conjuncts. -/
theorem feeOnlyBound : 100 - 2 < 100 := by decide
theorem feeOnlyNotRequirement :
    ¬ requirement 100 30 2 (paid 98) := by
  rintro (⟨_, h⟩ | ⟨_, h⟩) <;> simp at h

theorem feeOnly : 100 - 2 < 100 ∧ ¬ requirement 100 30 2 (paid 98) :=
  ⟨feeOnlyBound, feeOnlyNotRequirement⟩

/-- Rocq `Debit.tag_agrees`. -/
def tagAgrees (b w f : Nat) (r : Outcome) : Prop :=
  tag r = tag (body b w f)

/-- Rocq `Debit.observer_gap`. -/
theorem observerGap :
    tagAgrees 100 30 2 (paid 70) ∧ ¬ requirement 100 30 2 (paid 70) :=
  ⟨rfl, omittedFeeNotRequirement70⟩

/-- Rocq `Debit.restricted`, the statement proved by `successOnly`. -/
def restricted : Prop := ∀ b w f, w + f ≤ b → requirement b w f (body b w f)

end Debit

namespace Lease
open State Event

/-- Rocq `Lease.no_acquisition`. -/
theorem noAcquisition : settled [acquireError] := rfl

/-- Rocq `Lease.cleanup_failure`. -/
theorem cleanupFailure : ¬ settled leaks := by unfold settled; decide

/-- Rocq `Lease.caller_owes`, split into the source conjuncts. -/
theorem callerOwesState :
    replay idle handoff = some (exported 1) := rfl
theorem callerOwesNotSettled : ¬ settled handoff := by unfold settled; decide

theorem callerOwes : replay idle handoff = some (exported 1) ∧ ¬ settled handoff :=
  ⟨callerOwesState, callerOwesNotSettled⟩

/-- Rocq `Lease.caller_settles`. -/
theorem callerSettles : settled (handoff ++ [receive 1, close 1]) := rfl

/-- Rocq `Lease.wrong_identity`. -/
theorem wrongIdentity :
    replay idle (handoff ++ [receive 2, close 2]) = none := rfl

/-- Rocq `Lease.double_close`. -/
theorem doubleClose :
    replay idle [acquire 1, close 1, close 1] = none := rfl

/-- Rocq `Lease.stale_after_reuse`. -/
theorem staleAfterReuse :
    replay idle [acquire 1, close 1, acquire 2, read 1, close 2] = none := rfl

/-- Rocq `Lease.legal_reuse`. -/
theorem legalReuse :
    settled [acquire 1, close 1, acquire 2, read 2, close 2] := rfl

/-- Rocq `Lease.close_needs_the_epoch` (top-level example in
    `Adequacy.v`, after `Interleaving`). -/
theorem closeNeedsTheEpoch :
    replay idle [acquire 1, close 2] = none := rfl

end Lease

namespace Caller

/-- Rocq `Caller.gap`. `Pilot.Adequacy` `gap` also carries the
    `one_is_not_prime` claim. -/
theorem gap9 : inRange 9 ∧ ¬ prime 9 := by
  refine ⟨⟨by decide, by decide⟩, fun h => ?_⟩
  have h9 := h.2 3 3 rfl
  exact (by decide : ¬ (3 = 1 ∨ 3 = 1)) h9

/-- Rocq top-level `one_is_not_prime`. -/
theorem oneIsNotPrime : ¬ prime 1 := by
  intro h; exact (by decide : ¬ (2 ≤ 1)) h.1

end Caller

namespace Interleaving
open Op

/-- Rocq `Interleaving.lost_update`. -/
theorem lostUpdate : final [readA, readB, writeA, writeB] = 9 := by decide

/-- Rocq `Interleaving.serial_ab`. -/
theorem serialAb : final [readA, writeA, readB, writeB] = 8 := by decide

/-- Rocq `Interleaving.serial_ba`. -/
theorem serialBa : final [readB, writeB, readA, writeA] = 8 := by decide

end Interleaving
end D028

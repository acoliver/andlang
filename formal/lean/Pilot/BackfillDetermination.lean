import Pilot.Determination

/- Backfill for `formal/theories/Determination.v` at 61a9b104.
   The theorems below state the conjuncts of the grouped Rocq
   examples separately, over the existing `search`/`accept`
   definitions, which fix the input universe `[tx]` and outputs
   `[paid 68, paid 70]`. `fee_pair_pinned` and
   `fee_law_rejects_even_without_determination` are
   `DebitControls.feePair` and `rejectWeak` there and are not
   repeated. -/

namespace D028
namespace DebitControls
open Debit Debit.Outcome

/-- Rocq `DebitControls.forgetting_amount_hides_pair`, split
    into the four source conjuncts. -/
theorem forgettingAmountSearch :
    search weakB tagOnly = none := rfl
theorem forgettingAmountSuccessAmount :
    accept weakB success amount true = false := rfl
theorem forgettingAmountSuccessTagOnly :
    accept weakB success tagOnly true = true := rfl
theorem forgettingAmountExactTagOnly :
    accept weakB exactMoney tagOnly true = false := rfl

/-- Rocq `DebitControls.positive_exact_contract`, split. -/
theorem positiveExactSearch : search exactMoney amount = none := rfl
theorem positiveExactAccept :
    accept exactMoney exactMoney amount true = true := rfl

/-- Rocq `DebitControls.deterministic_but_wrong`, split. -/
theorem deterministicWrongSearch : search wrong amount = none := rfl
theorem deterministicWrongAccept :
    accept wrong exactMoney amount true = false := rfl

end DebitControls

namespace Choice

/-- Rocq `ChoiceControl.intentional_choice`, split. -/
theorem intentionalChoiceSearch :
    Bounded.search Finite.Boundary.both Finite.Boundary.both
      Finite.Boundary.allB Finite.Boundary.allB [Finite.Boundary.loose]
      obs = some (false, false, true) := rfl
theorem intentionalChoiceAcceptFalse : accept false = true := rfl
theorem intentionalChoiceAcceptTrue : accept true = false := rfl

/-- Rocq `ChoiceControl.no_vacuous_acceptance`, split into the
    seven source conjuncts. `strict` is the Rocq `strict` with
    its `requested = true` fixed. -/
theorem noVacuousEmptyDomain :
    strict [] Finite.Boundary.both Finite.Boundary.allB
      [Finite.Boundary.right] = false := rfl
theorem noVacuousRequiredNone :
    Bounded.accept Finite.Boundary.both Finite.Boundary.both
      Finite.Boundary.noneB Finite.Boundary.allB (· == ·)
      [Finite.Boundary.right] obs true = false := rfl
theorem noVacuousAdmittedNone :
    strict Finite.Boundary.both Finite.Boundary.both Finite.Boundary.noneB
      [Finite.Boundary.right] = false := rfl
theorem noVacuousNoClauses :
    strict Finite.Boundary.both Finite.Boundary.both Finite.Boundary.allB
      [] = false := rfl
theorem noVacuousEmptyOutputs :
    strict Finite.Boundary.both [] Finite.Boundary.allB
      [Finite.Boundary.right] = false := rfl
theorem noVacuousOverlappingWrong :
    strict Finite.Boundary.both Finite.Boundary.both Finite.Boundary.allB
      [Finite.Boundary.yes, Finite.Boundary.no, Finite.Boundary.wrong] =
      false := rfl
theorem noVacuousPartition :
    strict Finite.Boundary.both Finite.Boundary.both Finite.Boundary.allB
      [Finite.Boundary.yes, Finite.Boundary.no] = true := rfl

end Choice
end D028

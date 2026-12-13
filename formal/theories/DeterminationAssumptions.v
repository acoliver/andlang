From Core0 Require Import Determination.

Definition proof_audit :=
  (@Bounded.output_pairs_iff, @Bounded.candidates_iff,
   @Bounded.candidate_ok_iff, @Bounded.search_sound,
   @Bounded.no_witness_iff_universal, @Bounded.no_witness_iff_none,
   @Bounded.strict_acceptance).
Print Assumptions proof_audit.

Definition controls :=
  (DebitControls.weakb_spec, DebitControls.exact_money_spec,
   DebitControls.fee_pair_pinned,
   DebitControls.fee_law_rejects_even_without_determination,
   DebitControls.forgetting_amount_hides_pair,
   DebitControls.positive_exact_contract, DebitControls.deterministic_but_wrong,
   ChoiceControl.intentional_choice, ChoiceControl.no_vacuous_acceptance).
Print Assumptions controls.

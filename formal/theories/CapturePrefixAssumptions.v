From Core0 Require Import CapturePrefix.
Definition audited :=
  (shape_eqb_spec, capture_prefix_spec, prefix_lengths, prefix_suffixes,
   forwarded_slots, passage_iff, mixed_suffixes, boundary_cases, later_mismatch).
Print Assumptions audited.

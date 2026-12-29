From Core0 Require Import CleanupRuns.
Definition audited := (wrong_excludes_certificate, read_first, write_first, write_first_uncertified,
  Loop.printed, Loop.entered, Loop.entered_uncertified, Loop.rejected).
Print Assumptions audited.

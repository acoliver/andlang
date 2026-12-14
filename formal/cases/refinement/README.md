# Reference transfer rules for #177 and #180

Run `andlang run formal/cases/refinement` or `andlang interp formal/cases/refinement`
from the root. The formal_cases integration test also runs the Rust bootstrap.
A successful run prints `refinements ok`.

The reusable Andlang module in src/transfer.and tracks a single resolved
place per state. Its inputs are edge observations supplied by the caller.
The sample uses three tags (Data 1, End 2, Retry 4), two origin bits and
a lower bound tied to the captured view. The example exhaustively checks
all 64 combinations of input and tested subsets against membership of each
concrete tag. Separate controls cover partial patterns, unknown external
constructors, exits, claims, changed versions and foreign backing storage.

This is an executable specification, outside compiler acceptance and
optimization. It does not certify how the caller derives evidence. The
caller must conservatively forget untracked subjects, assign fresh
versions on invalidation, and refuse domains that do not fit. A future
checker needs a checked mapping from the existing control-flow edges,
a proof of transfer and loop invariants and coverage of aliases, guards,
cleanup and reentry. Integrate into the existing checker once proved.

## Integration with gate 3

The ownership graph on main (8eb780d) has readiness trees in og_facts
and evidence rows in og_rows. Keep those rows and GraphApply.validate10
unchanged. A readiness bit means initialized, never nonempty or a known
constructor. Use a companion analysis keyed by the checked frame,
program point and resolved slot/path. Subject.place in this finite model
stands for that interned place within one frame. Do not put increasingly
precise path masks into ownership row equality. If analysis widens or a
callback is unsupported, keep the normal check. A new graph consumer
that needs stronger permission must extend the Rocq model first.

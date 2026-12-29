# Provider and window baselines

Run from the repository root with `cargo test --test formal_cases services:: -- --nocapture`.
The programs use existing Andlang features. The Rust integration harness
edits temporary copies only. It checks observable answers with stage0,
the self-hosted compiler and the Core interpreter. See
[#212](https://github.com/acoliver/andlang/issues/212),
[#213](https://github.com/acoliver/andlang/issues/213) and
[andlang-build#72](https://github.com/acoliver/andlang-build/issues/72).

## Which changes affect the answer?

[providers.and](providers.and) uses ordinary trait parameters. The clock
decides whether to read a file. One provider contains a fee and the other
reports it missing. All executions use the same path and cache directory
within the edit test. The harness checks the entire output after each edit.

| Revision | Fee | At deadline | After deadline |
|---|---:|---:|---:|
| Original | 3 | 97 | 97 |
| Private calculation adds two instead of one | 4 | 96 | 96 |
| Original calculation with fixture fee five | 6 | 94 | 94 |
| Reverted | 3 | 97 | 97 |

The early calls return 100 even with a missing file. The missing read at
the deadline propagates None. Independent arithmetic stays at 101.
These are expected values for a future selection test. The runner here
executes every variant and cannot establish cache eligibility.

A separate compile-only experiment keeps call sites fixed and varies
provider types. With the self-hosted C emitter at 0c9429d, one, two and
four distinct pairs yielded one, two and four debit bodies. The fee
helper depended only on the file provider and yielded one, two and two.
Report emitted C bytes for comparison within one toolchain. The counts
allow future sharing and reject duplication beyond the input combinations.
Revisit the definition matcher when changing C mangling or backend.

## What must still panic?

[window.and](window.and) follows the lexer's checked sum and byte loop.
Exercise exact fit, empty patterns, mismatches, a short range and the
largest representable sum. With executable contracts disabled, change
only the large starting index to force overflow or only the array index
to reach its exclusive endpoint. Each must still exit 101 with its own
panic reason. The tests establish behavior. Residual-check counts and
proof of the lowering remain separate work.

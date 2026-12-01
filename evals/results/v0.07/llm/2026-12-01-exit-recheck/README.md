# Exit-status repair recheck — 2026-12-01

In the [original smoke trial](../2026-12-01-repair-smoke-5/README.md), both
repairs compiled and printed the expected result but exited with status `0`
instead of `3`. This new first-round trial gives both arms the same public
requirement: after printing the computed result, exit with status `3`.
Preflight confirmed that the seeded source, compiler diagnostics, and
scoring oracle were unchanged, as were the other nine prompt pairs.

- Base revision: `2daa582`; the manifest change is recorded with this report.
- Compiler: Andlang stage0 0.0.1, SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each arm used a fresh LLxprt `architect` subagent (`gpt-sol-high`), with
  only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. Provider model
  revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | Candidate | `check` | Behavior |
|---|---|---|---|---|
| JSON | `3b1ccb42000d552b7333eed64906156dd350e527f91a02aa006dc7d242c43fb3` | [source](json.and) | Pass | Pass |
| Short text | `d374aa4d3f940117c11266ea30b5d652a54923e54e3b96213405d10afa326b45` | [source](short.and) | Pass | Pass |

Both candidates restored `std.process.exit(3)`. The JSON candidate also
removed an unreachable print statement. Both matched the expected stdout,
stderr, and exit status. This recheck is separate from the original
8/10-per-arm smoke totals and does not establish an advantage for either
format.

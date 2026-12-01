# Deferred `expect` interpolation recheck — 2026-12-01

The [original smoke trial](../2026-12-01-expect-interp-smoke/README.md)
compiled in both arms but printed `9 9` instead of `3 9`. This fresh
first-round trial gives both arms the same documented stage0 rule: plain
display expressions run before the receiver is tested, while expressions
requiring non-default formatting run only on failure. The seeded source,
diagnostics, scoring oracle, and other 22 prompt pairs were unchanged.

- Base revision: `f8bcd5e`; the manifest change accompanies this report.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | Candidate | `check` | Behavior |
|---|---|---|---|---|
| JSON | `c424347ada2eaaed84e4ec67fba43e3cfa1138f7fc07f8303f17823010ec3377` | [source](json.and) | Pass | Pass |
| Short text | `b720db37b48ba20e4f3ce4ed4f3bad6eafe7a7bab038bc8bc54fee075ff50827` | [source](short.and) | Pass | Pass |

The JSON candidate used `:>8`; the short-text candidate used `:2`.
Both kept the interpolation deferred and passed full scoring, printing
`3 9`. This revised-prompt recheck is separate from the original smoke
results and does not establish an advantage for either format.

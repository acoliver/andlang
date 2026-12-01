# Paired repair smoke trial, batch 2 — 2026-12-01

Two additional pilot cases received one attempt per diagnostic format.
This is a continuation of the [first smoke trial](../2026-12-01-repair-smoke/README.md),
not the planned ten-case, three-round comparison. Seven cases remain unrun.

- Corpus and prompt renderer revision: `dd980fae187cb45e4bd63ea1a9eccd09442d401c`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Case | Feedback | Prompt SHA-256 | Candidate | `check` | Behavior |
|---|---|---|---|---|---|
| Nonexhaustive range (`E0801`) | JSON | `e07101fbe2eaefee696386efaba8c025ec1cec7fb038fab5a24eec3e6ce3b190` | [source](nonexhaustive-range-match-json.and) | Pass | Pass |
| Nonexhaustive range (`E0801`) | Short | `c22385742b3e225f743e6c8d6ebb8e78aba96c639391090f4002adbb058a47d8` | [source](nonexhaustive-range-match-short.and) | Pass | Pass |
| Moved field (`E0505`) | JSON | `c59f21142c54cff639931e7ef69eae08b6b4a21cee3843aa45a1b54d8740cb4b` | [source](read-moved-field-without-refill-json.and) | Pass | Fail |
| Moved field (`E0505`) | Short | `14a5b98369f99150856447d9d31360dbd627a55e4cad8caba30855ecf796d965` | [source](read-moved-field-without-refill-short.and) | Pass | Fail |

Both range repairs restored the `255` upper bound. Both moved-field repairs
compiled but refilled the field with its old value (`1`) instead of the
expected new value (`3`), changing the final output from `whole 4 2` to
`whole 2 2`. The supplied source and diagnostics do not specify the deleted
assignment's literal value. For a future corpus revision, consider adding
an independent task requirement that makes the intended refill value
recoverable without exposing the hidden test output. Do not change the
recorded corpus for this run.

Across the three smoke cases so far, each format has **2/3 first-round
passes**. This describes the observed runs, not a format-effect estimate.
No retries were attempted in this batch.

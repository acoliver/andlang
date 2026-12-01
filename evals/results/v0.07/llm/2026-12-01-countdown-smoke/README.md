# Paired countdown-condition repair smoke trial — 2026-12-01

The `integer-countdown-condition` case (`E0440`) received one first-round
attempt per diagnostic format.

- Corpus and prompt renderer: `9f8f12f69aead2823630b57b724de73f199a2d63`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `20430bb18efcd0311be8c9279ed2dfd8344f248a2b24e489d5ddf107c4edfd84` | Pass | Pass |
| Short text | `4575310b9c6b93204f4b5cb41d0f53227f911afcbccfc8628e7b5950987e4ea1` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), restoring
`while n > 0`. The repaired countdown includes `1` but not `0`, and the
later divisibility count remains `3`. The candidate's SHA-256 is
`55c07f071e410178722cc05a3a004fce6a229119c743e37c0bd6b5ecbf21381e`.

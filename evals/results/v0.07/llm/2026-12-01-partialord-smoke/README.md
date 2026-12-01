# Paired comparison-bound repair smoke trial — 2026-12-01

The `missing-partialord-bound` case (`E0702`) received one first-round
attempt per diagnostic format.

- Corpus and prompt renderer: `5607f56bb2a66086a7ad8f5996ea2f1dbfb2e407`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `8eb1ad71a21c87e6e036f283493b0859d7492dda4a09023e5b26e562fbb68d2e` | Pass | Pass |
| Short text | `471d8adeee3d0ef6421a2540ccf563d40c6fc14c4f0a146d3388834b84d3e2fb` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), adding
`PartialOrd` while retaining `Display`. It passed full scoring in both
arms, preserving comparison and display behavior for all three types.
The candidate's SHA-256 is
`dc84a63c60f06e4b267f7a0af5474c68fc8500bab1e6bc93df57665425037a26`.

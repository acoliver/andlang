# Paired panic-message repair smoke trial — 2026-12-01

The `panic-message-payload-type` case (`E0401`) received one first-round
attempt per diagnostic format.

- Corpus and prompt renderer: `a5c6dc8520ea75eb76fa34bf2aacee4555d6639c`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `2cd8efb3c651654d33be8196358fe72bb00769c9965d7eb2ab2ba561d5dd56e2` | Pass | Pass |
| Short text | `8047fdc1c29fd3bc59237aab2c42d2bfec95aab81d50138405025ca293d8b34e` | Pass | Pass |

Both arms emitted the same [candidate](candidate.and), restoring the
formatted panic message and removing the unreachable print. It printed
`before`, emitted the required `panic: custom failure 42` stderr line,
and exited with status 101. The scorer did not require a fixed source
frame line number. The candidate's SHA-256 is
`f98df512d8dc8b1604801aeb24847001422e0506bc6767c25b7dc676c4e0bdc2`.

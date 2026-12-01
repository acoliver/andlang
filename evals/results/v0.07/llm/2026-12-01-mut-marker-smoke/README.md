# Paired mutable argument marker repair smoke trial — 2026-12-01

The `missing-mut-marker-for-array-field` case (`E0504`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `7e078714a9b1709ea1327fff001c1fae05c1eba5`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `927763a7a53fffeee1c85a4ae6a50d8cc561cd23a8c8eafcec3f81a1354a3f03` | Pass | Pass |
| Short text | `d65c102a794d1845f4f4a11c8cced0341743d1fe7827fcfd506a48a234c8e629` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), restoring
`first_mut(mut inv.items)`. The repair updated the original inventory's
first item and preserved the remaining behavior, including `total 15`.
The candidate's SHA-256 is
`ca057d7b10100d6c38519e16ef78684426cbd8ba0564bb7edaaced77d332b094`.

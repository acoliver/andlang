# Paired generic array-length repair smoke trial — 2026-12-01

The `wrong-explicit-generic-array-length` case (`E0401`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `a0db3ac3a3fa01e5a811c7d590cadd6520539bca`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `2c3a6c82f72181977280b1190e27481620c360945ce3de5f7b1a9ae94726dea9` | Pass | Pass |
| Short text | `c7b9f3f60c9645a12553ca88bb7ef410dc8d1b1776a6ef43c6df9015e9fa2f35` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and). It restored
`id[[i32; 2]](a)` and explicitly annotated `a` as `[i32; 2]`, without
padding or reordering the array. Both arms passed full scoring, preserving
`6` as the indexed value. The candidate's SHA-256 is
`8a6b484e7534369e9ce310af5c29a425d9649cbefd3a65603dfb3b405aff8e57`.

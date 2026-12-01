# Paired variant-pattern repair smoke trial — 2026-12-01

The `missing-field-in-variant-pattern` case (`E0813`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `6dc0743be6011f0d380f6f2dfd8c435946820b5e`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `bf1a7710d1a2643e2f1900ff3257e72b9472bd62ed11a2ba2478904e7219acf1` | Pass | Pass |
| Short text | `a401d5030a9bb8e4667061196bdc86bd49e70b0ee8d7d6a49cc47f70e1f72e68` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), adding `prec: _`
to the additive operator pattern. This accounts for the omitted field
without restricting which precedences match. Both arms passed full scoring.
The candidate's SHA-256 is
`98ec86735ca37154785613520a9f335e9707ba5a3430aa63058fe17f9502b14c`.

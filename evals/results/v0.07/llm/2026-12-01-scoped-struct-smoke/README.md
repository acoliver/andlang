# Paired scoped-struct repair smoke trial — 2026-12-01

The `missing-scoped-on-borrowing-struct` case (`E0611`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `0fb0aa40b7d9d9fbc343d234fab29ad90cf84c02`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `66f45b7a4d78f68584efdcd0f7bec4f7aabcaee1d08425697bb0c52f7e33d1e6` | Pass | Pass |
| Short text | `6ced0e5332ce51ee663d6cc4f2db745790060d623f1c025c53fecf110ae126ff` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), restoring
`scoped struct Token` and keeping `Token.text` borrowed from `first_word`.
Both passed full scoring and preserved `token hello at 0` in the output.
The candidate's SHA-256 is
`a8ec09332c6165e2d2e91ea71efb41e9354bf0bd0fbe06724e4ac3704a051393`.

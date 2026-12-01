# Paired loop-result repair smoke trial — 2026-12-01

The `missing-power-search-break-value` case (`E0703`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `e77fe3e3191c53cb28886902e5fe7be6f55f61e9`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `3bc0b91fb4018c7f61dc99163c29f96d87f78900e9f3c5f81ec9336be6da5131` | Pass | Pass |
| Short text | `b98450a18d9e8a8e5411b3214627711e36bfba0728bd76ff719737925f6fcd2a` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), restoring
`break p` so the loop returns the computed `1024` without hard-coding it.
Both passed the full behavior check, including the other loop examples.
The candidate's SHA-256 is
`7923f432b97360eddc86a30c86ba1ae99bc4e29137cd201cea308d977ee27837`.

# Paired range-bound repair smoke trial — 2026-12-01

The `immutable-range-bound-updated-in-loop` case (`E0503`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `2253b808aa0df9340a6a7c95303d0cdf2d0028cd`.
- Stage0 binary SHA-256: `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with only `read_file`
  enabled and a five-turn limit. Only the prompt path differed in the wrapper.
  Provider model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `a92e58cc9b9d67898f74da0ea5351f7e9921a97b44a515ddca92f530b2658700` | Pass | Pass |
| Short text | `4786530fa7289b65e88a40b17fdcdaf29c2c3dc910d9a2a3ca190dd0aefe0004` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), restoring
`var end = 3` while keeping `end = 100` inside the loop. The behavior check
confirmed `0 1 2 end 100`: the assignment changed the variable but not the
range selected before iteration. The candidate's SHA-256 is `42b6dc4c27eb491e44dcb1e11c45ca250c9aa0ed4e3dbd306a52c409c938ef5a`.

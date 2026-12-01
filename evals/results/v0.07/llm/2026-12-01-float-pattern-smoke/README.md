# Paired integer-pattern repair smoke trial — 2026-12-01

The `float-literal-in-integer-pattern` case (`E0811`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `2264c2eb8b9942cb44cdc673609d36f07a5521b6`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `039b22bb5ce8f775ff162e4974009580b9d735e38cf928617e0662bd967c6abb` | Pass | Pass |
| Short text | `1f9ed7f375964d6b86b5b9a5ca0a693b6de98df39f8aee9d68d50f14c22fae09` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), replacing `0.0`
with `0` and preserving the other match arms. Full behavior scoring
confirmed that zero matches and `-1` still falls through to `negative`.
The candidate's SHA-256 is
`bbb43130a368f222e2e3c434780c59b3db2ad68b6c6bb37a4e6c309d72c332ad`.

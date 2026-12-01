# Paired generic `cmp` repair smoke trial — 2026-12-01

The `insufficient-bound-for-generic-cmp` case (`E0403`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `e0f1114fc20759653943c4cedca041fd4afad192`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with `read_file`
  only and a five-turn limit including tool turns. The wrapper differed
  only by prompt path. Provider model revision and sampling settings
  were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `0d07969b504934b85d1204dd2a3a63326bbb369743eec6be81e49c707e30177b` | Pass | Pass |
| Short text | `fe4361e70fc640e1ba786392d68354ea4a6d9d41a79c900ce9da58257e14b814` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), restoring
`Ord` while keeping `smallest` generic and preserving its `cmp` call.
The behavior check confirmed that `None` sorts before `Some` and that
`smallest(Some(4), Some(2))` returns `Some(2)`. The candidate's SHA-256 is
`eebf658f8b4de1f7e995a80aad455ff2acc0e08956d926871bb08de9544c1d20`.

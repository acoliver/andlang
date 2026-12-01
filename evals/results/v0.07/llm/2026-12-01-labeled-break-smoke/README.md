# Paired labeled-break repair smoke trial — 2026-12-01

The `value-on-labeled-for-break` case (`E0441`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `71be7bfd15671aab55578c27d641cd63346ac42f`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `bd59adff78678a965b21ca7f9e26f29555d748e00643a382b853284a549b4cb8` | Pass | Pass |
| Short text | `a162868ba3e1b30b5a7654e5eb31cfaeb9ae7c94ff9a6be7657b020e04fc0711` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), removing the
invalid value while retaining `break outer`. The program printed only
`6 * 7 = 42` from the search and preserved the later loop examples.
The candidate's SHA-256 is
`e3c0bb4096014c03229959e6f86dd2802868377a0ef9a2096d0201d3345837bf`.

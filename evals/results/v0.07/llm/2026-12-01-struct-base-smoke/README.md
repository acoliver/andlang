# Paired struct-update base repair smoke trial — 2026-12-01

The `missing-field-in-struct-update-base` case (`E0511`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `67791b7e25c2baf6eaff99d76d4884469c032a7d`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `b387e3161e5afa1f4732662631cef38f89808364ca3c5dee7981f0ebfb3250e2` | Pass | Pass |
| Short text | `f7e887367c5553b37f884d2ed4dfb0982ed86ba94bee6c8f7f49fcc5d5ec0177` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), restoring
`third: 9` in the base literal without changing the field evaluation
order. The shared candidate passed compiler and behavior scoring in both
arms. Its SHA-256 is
`e36227c0320fa7b380fe699624acce753c3ae0957bb4391f9dbaca78da439644`.

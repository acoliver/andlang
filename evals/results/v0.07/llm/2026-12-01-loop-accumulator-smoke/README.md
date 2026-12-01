# Paired loop accumulator repair smoke trial — 2026-12-01

The `uninitialized-loop-accumulator` case (`E0510`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `666a897f6e25bbb467d9df5b2172e8c925996113`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `2a800db20035b13eb49cf2272851e4f036399d39c3de39215d364a5fbaa30dd8` | Pass | Pass |
| Short text | `a1784cbe7d20a4ea4567708fb35eaf527bfb629a811e1072b357080bc7174a04` | Pass | Pass |

Both formats produced the same [candidate](candidate.and), restoring the
initial sum of `10` before the loop. It passed full scoring for both arms,
printing `10 16` for the zero- and nonzero-iteration calls. The candidate's
SHA-256 is
`e4606fff46851adf6b07db19c7e0a5b78d9566043a5319c4c785cecba9f57ee0`.

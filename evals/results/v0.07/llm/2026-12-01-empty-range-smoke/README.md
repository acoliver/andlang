# Paired empty-range repair smoke trial — 2026-12-01

The `empty-inclusive-match-range` case (`E0812`) received one first-round
attempt per diagnostic format.

- Corpus and prompt renderer: `13b220b96e64e660536194b731b22a00a7d81a86`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `6b920d74b7214cb62d8ae43479c4e05380319fd87795aaf92eb94a6cab83367b` | Pass | Pass |
| Short text | `ec10c09b6226d3ab3ea18eec8adb737308fdcd426982bb4ed545db5870d6e4c6` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), restoring
`0..=9` and preserving the high range and fallback. The behavior check
passed, including at the inclusive upper bound `9`.
The candidate's SHA-256 is
`b7b2163c8e7b45983ff833ca145d7a38095017e2a10f516d7f554dcb5de81555`.

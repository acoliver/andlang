# Paired tuple-projection repair smoke trial — 2026-12-01

The `out-of-range-tuple-field` case (`E0403`) received one first-round
attempt per diagnostic format.

- Corpus and prompt renderer: `87ef3bb345c7315ab447606b4fc0acedef1bb22f`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with `read_file`
  only and a five-turn limit including tool turns. The wrapper differed
  only by prompt path. Provider model revision and sampling settings
  were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `ff4e64fabc9114e449c7bb59a1d826a78a434b77b4cf098c48aac93b8d2e1dbe` | Pass | Pass |
| Short text | `f1a32177f541c3b210606f039092556199227e9e1de70fcdb935dc021f49d4df` | Pass | Pass |

Both formats emitted the same [candidate](candidate.json), changing
`t.4` to `t.3`. The fourth printed value was `true`, and the remaining
output matched the oracle. The decoded `source` field preserves the
emitted whitespace-only header line. Its SHA-256 is
`2c500ee18ce4bf52e69b0300421e239d27b76b98908ca9c12a4d2912339f5dd0`.

# Paired leading-trim repair smoke trial — 2026-12-01

The `unknown-leading-trim-method` case (`E0403`) received one first-round
attempt per diagnostic format.

- Corpus and prompt renderer: `77765ed93b2a98ce0c18037d3dca1d2a650b6835`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `d7f459941efc4f1ec90ae687130d81e9ffdfb20ddfe9311c1e0f49d085fba6c3` | Pass | Pass |
| Short text | `b08fa0642732ae99f007e60507568a31c037890540115f2398524195864637a2` | Pass | Pass |

Both arms emitted the same [candidate](candidate.json), restoring
`trim_start()` and retaining the trailing whitespace. The scorer ran the
exact decoded `source` field, including the whitespace-only header line.
The source SHA-256 is
`ac2e357f4189655789697309ba7df1e1cd0b93e24f773e491661b02bb7d876f9`.

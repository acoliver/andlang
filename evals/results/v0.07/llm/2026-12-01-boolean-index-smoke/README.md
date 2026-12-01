# Paired boolean array-index repair smoke trial — 2026-12-01

The `boolean-last-array-index` case (`E0401`) received one first-round
attempt per diagnostic format.

- Corpus and prompt renderer: `dac4fc1e5deb81c0f35a391ef07f4b3c1ab5afe5`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with `read_file`
  only and a five-turn limit including tool turns. The wrapper differed
  only by prompt path. Provider model revision and sampling settings
  were not exposed.

| Feedback | Prompt SHA-256 | Candidate | `check` | Behavior |
|---|---|---|---|---|
| JSON | `0f3b7584fa7cb3a3380ef2b9a4e2e8f31f0a66d3d964dfa218e8c6c5d7b746ee` | [source](json-candidate.json) | Pass | Pass |
| Short text | `0fba2e5ae4e4a89ed56d843ae25d8e96493d02138d65cd561d326ad9dcb1f261` | [source](short.and) | Pass | Pass |

Both repairs replaced the boolean index with `a.len() - 1usize`,
preserving `len 8 first 3 last 6` and all subsequent output. The emitted
sources differ only in whitespace on the redacted header line. The JSON
candidate's `source` field preserves that whitespace exactly.

Candidate source SHA-256:

- JSON: `31d6dd2577c1e0c1fce5136c04df81bb8146bf1f31e519ce251e9defdbb3705b`
- Short text: `3983ffa7946bdae4059106d2113870346b476bca588d3ce9cd3bdb294dffc581`

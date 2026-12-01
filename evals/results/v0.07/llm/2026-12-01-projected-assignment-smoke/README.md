# Paired projected-assignment repair smoke trial — 2026-12-01

The `assignment-before-projected-view-use` case (`E0603`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `c8624d225cb4c06e628603e6e39c2c9b09a8c8b4`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | Candidate | `check` | Behavior |
|---|---|---|---|---|
| JSON | `28410361ee0f6d4b8c1595a82abbf780f110c1972aa0a97e544e0881d4daf21e` | [source](json.and) | Pass | Pass |
| Short text | `bf0f8abc30a249d7df893fabfee3119eae180adab9bda9125fa1655dfe8ef493` | [source](short.and) | Pass | Pass |

Both candidates moved the reassignment after the old length was added to
`sizes[1]`. The JSON candidate kept the view, while the short-text
candidate read the length directly from `text`. Both produced
`1 5 world!` and matched the expected stderr and exit status. This
single pair does not establish an advantage for either format.

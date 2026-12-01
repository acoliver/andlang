# Paired const-owner field borrow repair smoke trial — 2026-12-01

The `mutable-field-borrow-from-const-owner` case (`E0604`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `1a24ebecaff2ba6ef26f369697f4d50dd0cc0722`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `910d2a98e53640bb8a727f4f8645ae418012b41edaaa22f2de14119fa93b74a5` | Pass | Pass |
| Short text | `fe20a3d9dcdba8c9e0d273294072188ede688dab22e9a6295f88234a3bc2a69b` | Pass | Pass |

Both arms emitted the same [candidate](candidate.json), restoring `var c`
and preserving the scoped mutable reference. The scorer ran the decoded
`source` field, which preserves the emitted whitespace-only line. Its
SHA-256 is `55fa400fe4832a233dd37c5a2a0c4de04be7ac55f26af23a4cbfc315efff5a7e`.
Both updates affected the original counter, and the full program matched
expected stdout, stderr, and exit status.

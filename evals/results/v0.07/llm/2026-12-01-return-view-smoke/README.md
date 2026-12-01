# Paired borrowed-return repair smoke trial — 2026-12-01

The `return-view-of-local-copy` case (`E0613`) received one first-round
attempt per diagnostic format.

- Corpus and prompt renderer: `68b0712ba30462f4dd1ddd92d6c69854f81c85a0`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `66784f1f816a561901daaca59fcf7cefbabba7c4ffdfdc99d757e906b3f07407` | Pass | Pass |
| Short text | `69057f3ec5031ae9296f79aa44d68284131557e56784b046058eaa6e3be3e7be` | Pass | Pass |

Both arms emitted the same [candidate](candidate.and), returning a slice
of `self.data` bounded by `self.n` rather than borrowing a local copy.
The unedited shared source passed both check-only modes and full scoring.
Its SHA-256 is
`6f27684a823a266367a33f20d1a1ff854fdd2210497b08e1b7da94e3f4a55c04`.

Across the [previous fourteen original-prompt cases](../2026-12-01-match-result-smoke/README.md)
and this case, both arms passed `check` on **15/15** and behavior on **13/15**.
The clarified moved-field and exit-status rechecks remain separate.
These first-round smoke results do not establish a format advantage or
replace a comparison with pinned model and sampling settings.

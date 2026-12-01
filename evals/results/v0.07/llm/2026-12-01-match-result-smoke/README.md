# Paired match-result cleanup repair smoke trial — 2026-12-01

The `mutation-during-match-result-cleanup` case (`E0601`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `d0b3714f4f7a65be3f9cc0e7f0b1b108417cec66`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `0705d1919562b84df00eab8356f43d796ad86c7de6b6ce0a1ed5e8db039a6be6` | Pass | Pass |
| Short text | `aa99ab59b614d3a7f66e4a44457af4f2faae7b04882999f8f2debaf74dfd572c` | Pass | Pass |

Both arms emitted the same [candidate](candidate.and), replacing the
mutation in `defer` with a call before `break match`, after registering
the cleanup message. The shared source passed both check-only modes and
full scoring, preserving the mutation, cleanup order, and fallback. Its
SHA-256 is `ef5a8b0c184eb2cbd8f77b542c94153eac05c10fc81c4e1904abd4bb78969df2`.

Across the [previous thirteen original-prompt cases](../2026-12-01-split-repair-smoke/README.md)
and this case, both arms passed `check` on **14/14** and behavior on **12/14**.
The clarified moved-field and exit-status rechecks remain separate. These
are first-round smoke results, not a comparison with pinned settings.

# Paired split-preparation repair smoke trial — 2026-12-01

The `mutation-during-split-preparation` case (`E0601`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `ada3688f451682e0ebbd79a91c4aa3b26f6845e1`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `0d1d69cbe136bd8afd6670aaaabf261804a07c14cf155735d1b3f11aeaf3ab3e` | Pass | Pass |
| Short text | `df93684e047bf9680826a059d6cc9ef8255dd34a71ac60c5b210603984088776` | Pass | Pass |

Both arms emitted the same [candidate](candidate.and), moving the append
before `split` so iteration prints all three items. The unedited shared
source passed both check-only modes and full scoring. Its SHA-256 is
`f206d73a37728df769b50522071269323a0ecc7bccaac4a0ceb332b3fa44e537`.

Across the [previous twelve original-prompt cases](../2026-12-01-repair-smoke-6/README.md)
and this case, both arms passed `check` on **13/13** and behavior on **11/13**.
The clarified moved-field and exit-status rechecks remain separate.
These first-round smoke results do not establish a format advantage or
replace a comparison with pinned model and sampling settings.

# Paired temporary-view repair smoke trial — 2026-12-01

The `borrow-of-temporary-formatted-number` case (`E0614`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `5f64cdcc9d0c09ff644989536d5de08710946b92`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `db2abc1d1d1e188eb34fb1aaec18d5ab712a75b04de246c7f8e748fe763fa7b8` | Pass | Pass |
| Short text | `1fa3e22ff30f926bc8265769a6c78fbe8cab1afe0911616b6cad505e2842cf3d` | Pass | Pass |

Both arms emitted the same [candidate](candidate.and). It binds the owned
formatted string before borrowing a view and prints both lengths and
values correctly. The shared candidate passed both check-only modes and
full scoring. Its SHA-256 is
`79aaafcf17e549fba964d8060159cafd8d1dddb377e7e98201f5070d39684d0a`.

# Paired repair smoke trial, batch 5 — 2026-12-01

This batch covered the last three cases, with one attempt per format.

- Corpus and prompt renderer: `782e49bc93becce9ee2a1a7a809edd0e0752b1eb`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Case | Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|---|
| Unknown print function (`E0305`) | JSON | `aa6a51de849f6172a01bcc36a9ef236aa15800bc07a2969d457c1e670b979d98` | Pass | Pass |
| Unknown print function (`E0305`) | Short text | `313d811f3ae4613a91b615bc18809be7d1a8ec33509546a3242fe1dbfca779d0` | Pass | Pass |
| Wrong exit status type (`E0401`) | JSON | `42b14bf61b9f47210c5eaa9b1794e223e3218bc970108c6e77308bf568031a49` | Pass | Fail |
| Wrong exit status type (`E0401`) | Short text | `02373b4f3d3d8a77fee1b38caff252619fce97ee921c40e06ce8e9cc83d4becd` | Pass | Fail |
| Mutation before last view use (`E0601`) | JSON | `ddc222b2ea7411f73c079fb6085cc22ae186f3d432b04274f1580dae153767f9` | Pass | Pass |
| Mutation before last view use (`E0601`) | Short text | `07c088884f5832bc5689395da8fc4381980bbea35a24d7f038758d8cb0d33c16` | Pass | Pass |

Both formats emitted identical source per case: [print function](unknown-print-function.and),
[exit status](wrong-exit-status-type.and), and [view last use](mutation-before-last-view-use.and).
The exit-status candidate matched stdout but exited `0` instead of `3`.
The original prompt did not specify the intended status; the type error
identified the required type, not the value.

## First-round smoke totals

Across all ten cases with their original prompts, each format passed
`check` on **10/10** and passed the behavior check on **8/10**. The same two
cases failed behavior in both arms: the moved-field refill and the exit
status. The [revised moved-field recheck](../2026-12-01-refill-recheck/README.md)
is separate and does not replace the original outcome. These runs complete
first-round smoke coverage, not the planned three-round comparison with
pinned model and sampling settings.

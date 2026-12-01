# Paired repair smoke trial, batch 4 — 2026-12-01

Two more pilot cases received one attempt per format. The earlier
[moved-field recheck](../2026-12-01-refill-recheck/README.md) remains
separate because its prompt changed.

- Corpus and prompt renderer: `2da1c1c5849ae538d9df58c84fbfe3bb30bfa217`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Case | Feedback | Prompt SHA-256 | Candidate | `check` | Behavior |
|---|---|---|---|---|---|
| Wrong call argument type (`E0401`) | JSON | `b9c8be1dca33577b0f9283b0d3935a055e9bb38e9fa3e9e3ef8d314316b0698a` | [source](wrong-call-argument-type.and) | Pass | Pass |
| Wrong call argument type (`E0401`) | Short text | `2c71669c93f2512b4a4eca1284ec369f99f0e4c5a30c70dc0ba56feb897e16a8` | [source](wrong-call-argument-type.and) | Pass | Pass |
| Missing call parenthesis (`E0203`) | JSON | `a90f3d7193120a05bf37e56d65dfc2785d3edca80516f11af5a824ec26c63bdd` | [source](missing-call-parenthesis-json.and) | Pass | Pass |
| Missing call parenthesis (`E0203`) | Short text | `709ecc6553aeb4e94869edc3a38957c5f1d07546467b50c520707612b2428131` | [source](missing-call-parenthesis-short.json) | Pass | Pass |

Both call-argument repairs restored `3` in place of `true` and were
byte-identical. Both parenthesis repairs closed the call; the JSON arm
also removed optional semicolons. The short-text parenthesis response is
stored as a JSON string field `source` to preserve its whitespace-only
line; the scorer ran the decoded source, not the JSON record.

Across the seven distinct smoke cases with their original prompts, each
format has **6/7 first-round passes**. Three cases remain unrun. These are
smoke observations, not a format-effect estimate.

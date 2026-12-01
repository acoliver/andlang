# Paired repair smoke trial, batch 6 — 2026-12-01

The two new cases each received one first-round attempt per diagnostic format.

- Corpus and prompt renderer: `6957ff620cc23a9b1fe9b632b6287a3d2e0451e5`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Case | Feedback | Prompt SHA-256 | Candidate | `check` | Behavior |
|---|---|---|---|---|---|
| Missing `Result` propagation (`E0401`) | JSON | `7e99834d5c983e8f0a91945873b71d8d02337330d4719d22a87fbdd0c9f1ff19` | [source](missing-result-propagation.and) | Pass | Pass |
| Missing `Result` propagation (`E0401`) | Short text | `a041e97640e12a8d5ba895a9daf873e65619cc25dcce2862182f23527c787c9b` | [source](missing-result-propagation.and) | Pass | Pass |
| Extra closure parameter (`E0401`) | JSON | `e01be25de78d49978a0c11ce4d34bc7e1886e289e95e39f55631bab4aa43afc7` | [source](extra-closure-parameter-json.and) | Pass | Pass |
| Extra closure parameter (`E0401`) | Short text | `227ef8a739f2e788e9d5ddfef461c4f43838288bff2d3eaae1866e4e8703f4f5` | [source](extra-closure-parameter-short.and) | Pass | Pass |

Both `Result` repairs restored `?` and were byte-identical. Both closure
repairs removed the extra parameter; the short-text candidate retained
an explicit type annotation for the remaining parameter.

Combined with the [first ten original-prompt cases](../2026-12-01-repair-smoke-5/README.md),
both formats passed `check` on **12/12** and behavior on **10/12**.
The revised moved-field and exit-status rechecks remain separate. These
first-round smoke results do not establish a format advantage or replace
the planned comparison with pinned settings.

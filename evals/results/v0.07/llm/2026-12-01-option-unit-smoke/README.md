# Paired Option propagation repair smoke trial — 2026-12-01

The `option-propagation-in-unit-main` case (`E0450`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `c9e38dc0813267ba64505f1b7bf241aa5d7458e3`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | Candidate | `check` | Behavior |
|---|---|---|---|---|
| JSON | `347c05e4ce475a51d033f777e12de7ebdb160abb8da5c9f48287fe5bc4298f99` | [source](json.and) | Pass | Pass |
| Short text | `a10da9511ea3d114c97545c3f9dd4d707f397696a7bf8e36862d616ec2e4ce57` | [source](short.and) | Pass | Pass |

The JSON candidate handled both variants with `match`; the short-text
candidate used `unwrap_or("default")`. Both printed the fallback and
continued execution, matching expected stdout, stderr, and exit status.
This single pair does not establish an advantage for either format.

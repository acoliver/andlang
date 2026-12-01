# Paired repair smoke trial, batch 3 — 2026-12-01

Two more pilot cases received one attempt per format. The [moved-field
recheck](../2026-12-01-refill-recheck/README.md) remains separate because
its prompt changed. The two cases below were unchanged by that revision.

- Corpus and prompt renderer: `c30a0afd5c3a6ede6a338e05b67ec8bccfc92b18`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Case | Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|---|
| Immutable receiver (`E0503`) | JSON | `8bc67d16562e31346bb109e3a44a13580b8492af393235c2c8760598fcf080ba` | Pass | Pass |
| Immutable receiver (`E0503`) | Short text | `b04c2c657f7219c4a27c15c3fb984239fc5c37b65e07150238487af9220bb8bf` | Pass | Pass |
| Generic arity (`E0402`) | JSON | `8e4e40d47b452c303f02f7a28872419d3c5b62cae8f9a99ccd17b36b51abbfb3` | Pass | Pass |
| Generic arity (`E0402`) | Short text | `369e6151f846501c2d74be7fd42163a594849122b8b44e8f1b3b1f6fcf96b173` | Pass | Pass |

Both arms emitted the same source for each case, so one unedited candidate
per case is archived. The [receiver repair](immutable-string-mutation.and)
restored `var`; the [arity repair](extra-generic-argument.and) removed the
extra type argument. Both shared candidates passed full scoring.

Across the five distinct smoke cases with their original prompts, both
formats have **4/5 first-round passes**. Five cases remain unrun. This is
not the full paired comparison and does not establish a format advantage.

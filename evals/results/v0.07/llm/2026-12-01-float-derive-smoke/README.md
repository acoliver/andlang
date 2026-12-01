# Paired float-enum derive repair smoke trial — 2026-12-01

The `total-order-derive-on-float-enum` case (`E0715`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `84b057f62c88b25ce7aa045614fb5b53211de999`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with `read_file`
  only and a five-turn limit including tool turns. The wrapper differed
  only by prompt path. Provider model revision and sampling settings
  were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `be06e81172e355990c0c09f0b866762f3711bb2a422cae58248126d8f1a04c81` | Pass | Pass |
| Short text | `19a808131878142eca6880cb7d1d56554e2b8f42d4a738184bb80f3cf72551f9` | Pass | Pass |

Both formats emitted the same [candidate](candidate.json), removing `Ord`
from `Shape` while retaining `PartialOrd`, the `f64` payload, and the
other derives. Behavior scoring confirmed `Circle(1.5)` and the expected
comparison results. The decoded `source` field preserves the emitted
whitespace-only header line. Its SHA-256 is
`be7b8ba63cf07825fd99b6cae2e2ff9ddccb8ac72d0cf601c936cc55244a9a82`.

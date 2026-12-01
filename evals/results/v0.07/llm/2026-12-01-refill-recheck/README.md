# Moved-field repair recheck — 2026-12-01

In the [previous smoke trial](../2026-12-01-repair-smoke-2/README.md), both
moved-field repairs compiled but refilled the field with `1` instead of
`3`. This follow-up adds one public task requirement specifying the refill
value. The seeded source, compiler diagnostics, and behavior checks are
unchanged. This is a new first-round trial, not a retry in the original run.

- Corpus and prompt renderer: `07c5167eb9bcb4767847d64314dea43e592c6d32`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each arm used a fresh LLxprt `architect` subagent (`gpt-sol-high`), with
  only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `70e9f0edf0d8fbb41b60fa7a31b9421a03ced3335533540a58ae1b29ead15de1` | Pass | Pass |
| Short text | `da9929f698edeb530e0d35fd5aecadc9dd40b591ef6a10f385bf0e93d324ac08` | Pass | Pass |

Both arms emitted the same [candidate](candidate.and), which restored
`o.inner = Inner { v: 3 }`. The saved source is unchanged from the two
responses. Its SHA-256 is
`bbf74564b932928ae4533059503dc93e1d18cc0a48e4bc93880b011329635497`.
Both check-only invocations passed, and the shared candidate passed full
scoring. These results are not pooled with the original smoke counts and
do not establish an advantage for either diagnostic format.

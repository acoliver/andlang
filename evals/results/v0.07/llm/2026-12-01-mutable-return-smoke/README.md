# Paired mutable-return repair smoke trial — 2026-12-01

The `mutable-return-from-shared-parameter` case (`E0612`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `79b5f298dc5049f86be7ee424d62eca10e1ea5c5`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Each attempt used a fresh LLxprt `architect` subagent (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  Wrapper instructions differed only by prompt path. The exact provider
  model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `94f4543abdc12fedbdacf5f6e8c856978065b04889fc382dc0789a471434cf33` | Pass | Pass |
| Short text | `7ca87b008ef5b63b3e812d46de096d73558564a2cc45001998e3075bdebfec1e` | Pass | Pass |

Both arms emitted the same [candidate](candidate.and), returning `target`
instead of `fallback`. The shared candidate passed full scoring: mutation
through the returned reference updated `target` and left `fallback`
unchanged. Its SHA-256 is
`f8565bdd921a9518f62a0b702c33f88701462a2067936ea572d2e206fa2452a4`.

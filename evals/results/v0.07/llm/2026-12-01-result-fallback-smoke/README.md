# Paired Result fallback repair smoke trial — 2026-12-01

The `wrong-result-unwrap-or-fallback-type` case (`E0401`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `4b4489f375a216646f926e4ea8f009808015811f`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `9016b7e06797b1532433ff1ec6c1cb72f10026d59b547d30f9638aed5933d8f5` | Pass | Pass |
| Short text | `8410bc411414c49d994fc6a7baec12522b3755d2e38d1ae7bf938ffe0e57497c` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), restoring
`r.unwrap_or(item(4))`. The behavior check confirmed that `make 4` ran
before `drop 3`, and that the Option example and remaining output were
unchanged. The candidate's SHA-256 is
`5278d76683e02410780c3384eb00d2bff7e99479761a13a84cf368e19d49e5aa`.

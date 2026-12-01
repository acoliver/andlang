# Paired duplicate-field repair smoke trial — 2026-12-01

The `duplicate-field-in-struct-update` case (`E0412`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `64a33c8b25fe7c137aefbacaaa30c779c250ff2a`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with `read_file`
  only and a five-turn limit including tool turns. The wrapper differed
  only by prompt path. Provider model revision and sampling settings
  were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `5417e752c2f8a305b650b3f444c2037c18cd662a4e2adbdf9eff752b27142668` | Pass | Pass |
| Short text | `f8733abaee17d36686671166517b52473145362b039d5e3ae74bf8c7c0990b78` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), renaming the
second occurrence of `second` to `first` without moving either `note` call.
Both passed full scoring, including the output `b a c base | 2 1 3`.
The candidate's SHA-256 is
`e36227c0320fa7b380fe699624acce753c3ae0957bb4391f9dbaca78da439644`.

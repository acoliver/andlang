# Paired generic default repair smoke trial — 2026-12-01

The `wrong-type-for-generic-default` case (`E0401`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `144658d715c8af7347e483bff4c638f25d2db893`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with `read_file`
  only and a five-turn limit including tool turns. The wrapper differed
  only by prompt path. Provider model revision and sampling settings
  were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `5ea3e93763266e550b5c5fae92e731a8f35ce760f1b70f8feb9f3b3acc3fda14` | Pass | Pass |
| Short text | `d25f8103729d4087ce45ff25818d3d4f91d1fe1b59a7490d9e3d5e9e0eaa614c` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), replacing
`zero[i32]()` with `zero[Meters]()`. The behavior check confirmed that
`m.v` retained its custom default of `1.5` and the remaining output was
unchanged. The candidate's SHA-256 is
`34e1b14f10b3d9e5b424e2684ed2af53d3575dd804fec1ca9ad47e15bc9a60b1`.

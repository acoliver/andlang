# Paired Box constructor repair smoke trial — 2026-12-01

The `wrong-box-constructor-element-type` case (`E0401`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `c8be3d1f11f23c11cf4e8025e1b6d083414e646a`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with `read_file`
  only and a five-turn limit including tool turns. The wrapper differed
  only by prompt path. Provider model revision and sampling settings
  were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `2089be0e43fb9ee8287456834ec839fc0c678c5dc517d2b5d311ac0266bc0f75` | Pass | Pass |
| Short text | `f589474d20feee5c07c8ad3fa562cb512f1e31fea62773ed076a9cb798147b3c` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), removing the
`i64` suffix so the expected `Box[u8]` determines the literal's type. The
behavior check confirmed that adding `10` to `250` wrapped to `4` and
that the other examples were unchanged. The candidate's SHA-256 is
`cfabcbbf75f82804f4cb1ae25d6b5abf2387136fd8823eaa176ef71da4a095ea`.

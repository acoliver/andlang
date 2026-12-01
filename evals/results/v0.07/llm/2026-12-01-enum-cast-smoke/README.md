# Paired enum-tag cast repair smoke trial — 2026-12-01

The `lossy-enum-tag-cast` case (`E0420`) received one first-round attempt
per diagnostic format.

- Corpus and prompt renderer: `3dcc15cb13447b92bfd9c3206e2eae65951fd1c1`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | Candidate | `check` | Behavior |
|---|---|---|---|---|
| JSON | `9aef5c2f0a4705f99150dcfe6373431caae5bb8d653ad61294972fe85ce61df2` | [source](json.and) | Pass | Pass |
| Short text | `f49969ed7a5c0078bd13d3c6e5d4c03229d901f7f5e626a8c2a8276036777298` | [source](short.and) | Pass | Pass |

The JSON candidate restored `Small.B as! u8`. The short-text candidate
converted the enum to its `u16` tag first, then used `as! u8`. Both
preserved the full tag `300` in `t` and produced the wrapped value `44`
in `u`.

Candidate SHA-256:

- JSON: `b8d91751d3200a6a9fff8814622b9c608135ab41158950108bf158a11811b7e9`
- Short text: `063cb82cd086fc5ed1ca7bbdc57c003de8ebfd0a957079a27ac50e015e1a9481`

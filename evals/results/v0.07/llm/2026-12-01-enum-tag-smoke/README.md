# Paired enum-tag repair smoke trial — 2026-12-01

The `duplicate-enum-discriminant` case (`E0413`) received one first-round
attempt per diagnostic format.

- Corpus and prompt renderer: `7dcec337d7b9ee87377a3e586755ed37d7ac91b4`.
- Stage0 binary SHA-256: `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with only `read_file`
  enabled and a five-turn limit. Only the prompt path differed in the wrapper.
  Provider model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `307c49b2148c623577f4e9ab5fbb4833bd655f19567e8cbbbda831c2214bf3f4` | Pass | Pass |
| Short text | `9e41a680ecff7cdbcb0ca85a063924e773b982be77576febd719a646dcad5443` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), restoring
`High = 10`. The behavior check confirmed that `Max` remains `11` and
`Level.from_tag` preserves the original mapping, including unrecognized tags.
The candidate's SHA-256 is `5298b609addec3c0771e2036f28c7b0c7e871d11315f0509821c100dd95b019d`.

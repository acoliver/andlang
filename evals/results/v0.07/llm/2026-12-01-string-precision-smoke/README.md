# Paired string-precision repair smoke trial — 2026-12-01

The `hex-format-on-string-prefix` case (`E0703`) received one first-round
attempt per diagnostic format.

- Corpus and prompt renderer: `43846e1f67d7cb559b90dd86b74693c0b875fa1a`.
- Stage0 binary SHA-256: `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with only `read_file`
  enabled and a five-turn limit. Only the prompt path differed in the wrapper.
  Provider model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `cb095d4cf458be0912cef98abfa0db7af540c16ab68f971628076ed99b40a6ff` | Pass | Pass |
| Short text | `7cd3ba356e7bc83c7fda1cf3c0fff540078612a14f2bcd7729aac6f2413e684b` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), removing the
hexadecimal format type while preserving `.2` precision. The behavior check
confirmed `[he]` and the rest of the expected output. The candidate's SHA-256
is `d4277217accc74fd1ce2247a94a591223015c7f010c2ff5dba1ba0d52e318fe9`.

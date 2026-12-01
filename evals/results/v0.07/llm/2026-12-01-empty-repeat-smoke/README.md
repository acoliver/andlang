# Paired zero-length repeat repair smoke trial — 2026-12-01

The `nonempty-repeat-of-local-borrow` case (`E0401`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `a432ef43b96fbff2afaa9a622c5a425535632a7e`.
- Stage0 binary SHA-256: `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with only `read_file`
  enabled and a five-turn limit. Only the prompt path differed in the wrapper.
  Provider model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `4f9eff352d603f6f29c49a4358982cb387b951052f7289dfbbc67c9bec34bc0e` | Pass | Pass |
| Short text | `44221673121a8686055efb24826e36c69ed6f2d5b555bcda01836b50bb8f9fab` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), restoring a
repeat count of zero while preserving evaluation of the element expression.
The repaired program printed `local` once, then the empty array length `0`.
The candidate's SHA-256 is `e0b7720dd2a2e19d21cfeb3e590935202dfe8de7a5a36e6e8f066736a108930a`.

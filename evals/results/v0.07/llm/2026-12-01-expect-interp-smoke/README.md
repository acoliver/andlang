# Paired deferred `expect` interpolation repair smoke trial — 2026-12-01

The `invalid-format-in-deferred-expect-message` case (`E0203`) received
one first-round attempt per diagnostic format.

- Corpus and prompt renderer: `60399a89f1a73f490ce6350110b56995f085c42e`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents (`gpt-sol-high`),
  with only `read_file` enabled and a five-turn limit including tool turns.
  The wrapper differed only by prompt path. Provider model revision and
  sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `5a78ac065137c9f81b9d7925190c2141679910bda9f31cc13b02895f2c24227c` | Pass | Fail |
| Short text | `0db78000fdd00d976c011d76df0a4841d2221cc144a1cb302b9b576905e62a68` | Pass | Fail |

Both arms emitted the same [candidate](candidate.and), removing the
invalid format specifier. It compiled but printed `9 9` instead of `3 9`.
Stage0's `expect_message` lowering evaluates an unformatted `FmtPart::Value`
before the receiver is matched, so the interpolation returns even on
success. Restoring `:02` preserves the original fixture's behavior. This
is a lowering distinction to investigate separately, not a difference
between the diagnostic formats. No retries were attempted.

The archived candidate's SHA-256 is
`c2949b35c16b11b8407f2a7316b092f34de10b88662b4cbf2b9a3139378ca9ae`.

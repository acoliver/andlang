# Paired partial-move repair smoke trial — 2026-12-01

The `partial-move-from-struct-with-drop` case (`E0532`) received one
first-round attempt per diagnostic format.

- Corpus and prompt renderer: `29294cc7aaa809faa30b3c66a109b170bf3b2cac`.
- Stage0 binary SHA-256: `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with only `read_file`
  enabled and a five-turn limit. Only the prompt path differed in the wrapper.
  Provider model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | `check` | Behavior |
|---|---|---|---|
| JSON | `6f9fe3017562f48db212a40815104801eb06a86d24bf8202bad76d41d846858f` | Pass | Pass |
| Short text | `c6db5cf90820376b9c1a1f27ac00fc5d5a2ba4f1fb93ad5db2c57b191b6c8ec1` | Pass | Pass |

Both formats emitted the same [candidate](candidate.and), restoring `Plain`
in the partial-move example and keeping the move of `p.b`. Behavior scoring
confirmed `drop 4` before `drop 3` and preserved the separate `Pair`
destructor output. The candidate's SHA-256 is `5009c30c37cc9e67790f625e42e98631424804fa2e04e2251de6903ccfd2f1b4`.

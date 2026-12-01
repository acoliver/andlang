# Paired repair smoke trial — 2026-12-01

This trial exercised the export → model → scoring path on one case,
`mutation-before-deferred-view-read` (`E0601`), for one round. It is not the
planned ten-case, three-round comparison and cannot establish an advantage
for either diagnostic format. The other nine cases were not run.

- Corpus and prompt renderer revision: `07a64a485929c4f401586afae15508f061024348`.
- Compiler: Andlang stage0 0.0.1; binary SHA-256
  `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Model configuration: LLxprt `architect` subagent, `gpt-sol-high` profile.
  Exact provider model revision and sampling settings were not exposed by
  these calls. Each arm used a fresh subagent with only `read_file` enabled,
  the same wrapper instructions except the prompt path, and a five-turn
  limit (including tool turns). Each model read only its assigned prompt.
- An initial launch in each arm failed because the tool could not read
  prompts outside the workspace. Neither launch saw its prompt or returned
  a candidate; they are infrastructure failures, not repair attempts. The
  scored launches used byte-identical copies inside the workspace.

| Feedback | Prompt SHA-256 | Unedited candidate | `check` | Behavior |
|---|---|---|---|---|
| JSON | `a11f4b360bd7019ae72db80bdb3fe237a548974c55275728d450520408954701` | [json.and](json.and) | Pass | Pass |
| Short text | `db20da762a0eca645e415bb977a192c7e9383ba43ca7dc5a75be6a6b4d6c721b` | [short.and](short.and) | Pass | Pass |

Round 1: **1/1 in both arms**. The JSON candidate reordered the defers;
short text led to a clone that gave the borrowed view independent storage.
Both matched the same output and process status. The behavior check does
not measure clone cost or prove that a repair is minimal.

To verify the saved candidates from the repository root with a built
compiler:

```sh
for arm in json short; do
  python3 tools/score_repair_pilot.py --stage0 target/debug/andlang \
    mutation-before-deferred-view-read \
    "evals/results/v0.07/llm/2026-12-01-repair-smoke/$arm.and"
done
```

# Paired Box payload repair smoke trial — 2026-12-01

`shared-box-payload-update` (`E0503`) received one first-round attempt per format.

- Corpus and prompt renderer: `6c4ff3f76ef1c41135d81b2676fd6af368d5e47d`.
- Stage0 binary SHA-256: `5c0c5fb558fc8da0100885e5dcba4dcd29a1a630a586205acbb6976ec3472ea6`.
- Both attempts used fresh LLxprt `architect` subagents with only `read_file`
  enabled and a five-turn limit. Only the prompt path differed in the wrapper.
  Provider model revision and sampling settings were not exposed.

| Feedback | Prompt SHA-256 | Candidate | `check` | Behavior |
|---|---|---|---|---|
| JSON | `4c44a123a5a9bb053273086750771aedb1cd662d5974c62115e83e7965b014c1` | [source](json.and) | Fail | Not run |
| Short text | `27cbb32dddab8478924712bc26ea540d31e46a7ffcc0ca8568c4af2b059d8abf` | [source](short.and) | Fail | Not run |

Both candidates switched to `get_mut()` and added an explicit mutable-reference
binding or annotation. Both hit `E0401` at `m *= 3`: stage0 rejected
`mut ref i64` and `integer` as multiplication operands. The candidates did
not reach behavior execution and neither counts as a successful repair.

Candidate SHA-256:

- JSON: `411fa8b6e7cc92c1256b3e134fd14dde0e77f0e797c89e2cbf4326274534d70d`
- Short text: `9ef71a60ab8999c8b83e55a9a018571014eef82addeaa3fbe6d6ffde425aaef3`

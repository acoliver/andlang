# Proof maintenance after an edit

Proposal for [#203](https://github.com/acoliver/andlang/issues/203).
Add a v0.3 pilot to the [edit loop](../design/formal-verification.md#63-incrementality-operating-cost-and-coverage).
Keep the throughput work in [#104](https://github.com/acoliver/andlang/issues/104)
and the ten Dafny and SPARK cases in [#105](https://github.com/acoliver/andlang/issues/105).
A fast verifier can still be expensive if a compiler change forces an
author to repair every proof. Measure both costs.

## Cases

Start with the [lexer pilot](../../formal/pilot/BytesAt.md). Use a
two-package caller when its summary is available. Each row starts from
the same clean, passing revision. Change one input at a time.

| Edit | Expected response |
|---|---|
| Rebuild unchanged inputs in another worktree | Reuse matching evidence after checking identity and premises. Record search, replay, bytes read and actual cache misses. |
| Rename an ordinary local or insert an unrelated declaration | Replay with zero edits to handwritten proofs. Record any artifact or diagnostic span changes. |
| Permute temporary slots and block numbers consistently | Remap uses, entry, successors and arguments. Regenerate and replay the same proof. Reject a missing or ambiguous binding. |
| Change only a private helper body, preserving its summary | Discharge the new helper. Reuse caller search results. The composed claim stays conditional until the replacement provider checks. |
| Strengthen a precondition that one caller cannot establish | Recheck readers of that precondition. Identify the failing call. An unrelated caller of a different helper stays reusable. |
| Accept an index equal to the slice length | Refute the write when the neighboring word is allocated but outside the view. Record which claim failed and replay the witness. |
| Weaken the lexer postcondition to one implication | The body can still pass. Report the two permitted results for the same matching input under the adequacy judgment. |

## Measurements and comparison

1. Record the source and tool revisions, host, target, proof assumptions,
   scope and cache state. Retain the exact edit and compare generated
   changes separately from handwritten ones. Start the edited run with
   handwritten proofs unchanged.
2. Record which obligations changed and why, which were searched again
   and which were replayed. Measure first failure, time to repair, changed
   proof lines, agent attempts and final replay separately. Record zero
   repairs only after unchanged handwritten proofs actually replay.
   If a feature is absent, record it as unavailable and keep the row.
3. Repeat cold and warm runs under fixed budgets. Publish sample counts,
   p50 and p95 wall time, peak memory and proof bytes following D023.
   Include failed runs. Save per-case JSON with the existing evaluation
   results and summarize regressions by edit in the release report.
4. Run a clean acceptance replay independently. A stale proof, a silently
   dropped goal or a missed negative control invalidates the result even
   if the warm run was fast. Ordinary builds never launch a proof worker.

For a comparison with [Zean](../design/contract-research.md#h-proof-maintenance),
translate the guarded write and helper chain as separate Andlang cases.
Align the view extent, permitted failure outcomes and frame guarantees
before comparing obligations. Zean’s warm-import timing measures fresh
elaboration of a selected proof. Compare it with the corresponding phase
only. Report unmatched assumptions and unsupported features separately.
The v0.3 pilot is a measurement proposal with no additional release gate.

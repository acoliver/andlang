# Ownership evidence tables in Andlang

Proposal for [v0.2 decision (a)6](../roadmap/v0.2-plan.md). The
[executable prototype](../../tools/ownership_evidence.and) models the
in-memory arguments of [GraphForward.validate3](../../formal/theories/GraphForward.v).
It has no dependency on the compiler, no file format and no authority to
admit a program. Keep it local to an analysis of one immutable graph.
Revisit the types as the proved validator grows. The candidate's layout
follows `validate10` instead; see the
[migration decisions](ownership-migration.md#decisions-for-the-candidate-2026-12-14).

## Who supplies what

The graph builder assigns PCs and retains a map from each PC to the
function, elaborated check site and source span for diagnostics. Different
steps at one source span can have different PCs. The validator takes the
graph and the requested entry and result independently of the proposed
rows. A producer must never get to select an easier entry, graph or result.

| Rocq input | Andlang value | Meaning |
|---|---|---|
| `functions g` | Descriptors in graph order | Keep every listed function, including those with no incoming call. |
| `entry_facts d` and entry PC | `Request.entries[i]` | Derive from descriptor and PC at index i. This is a projection for tests. Recompute it from the graph in production. |
| `pc, F0` | `Request.start` | The required top-level entry row. |
| `t0, G0` | `Request.result, Request.after` | Result shape and exact final slot facts for a normal return. |
| `evidence` | `Evidence.functions[i]` for each i | A table per descriptor, in the same order. Never index the outer list by PC. |
| `main_rows` | `Evidence.main_rows` | A separate table for the top-level body. |

A [row](../../formal/theories/GraphCheck.v) contains a natural-number
PC and a list of [fact trees](../../formal/theories/Syntax.v) in slot
order. Use checked conversion to `usize` and stop on overflow. Each
`Tree[bool]` leaf distinguishes integer from unit and carries its own
readiness bit. A binary record retains both ordered subtrees. Result
shapes use `Tree[()]` so no readiness bits can enter the result type.
Keep the descriptor's parameter slots followed by local slots as in
[entry_facts](../../formal/theories/Core2Typing.v). Borrowed parameters
can have false bits while access through a grant is legal.

## Table operations and limits

Insert an exact new (PC, facts) pair once. Two paths reaching PC 7 with
different fields initialized must remain separate. Taking the union of
their ready fields would allow reading both on either path. The reference
implementation uses linear search. A production index can bucket by PC
and compare exact trees within the bucket. Never drop alternatives to
meet a resource limit. Report incomplete analysis if the limit is reached.

`has_entries` checks table count and entry membership only. For example,
the forwarding control has entries 4, 5 and 8. Removing PC 6 leaves all
three entries present but loses the successor of PC 5. Even complete
tables can describe an illegal call when the graph changes which grants
it forwards. Run the proved validator on the actual graph and check every
row, including the main result against `t0, G0`. Check source lowering
separately. A table cannot expose an operation omitted from the graph.

Run the representation tests from the repository root with a self-hosted
compiler. They include the input layout from `GraphForward.Controls.check`
and deliberate changes to function order, entries, field paths and bits.

```sh
./andlang test tools/ownership_evidence.and
```

Nested calls, view returns and cleanup may require richer state. If the
validator needs such data, extend this mapping before using that fragment.
An absent field cannot stand for an empty loan set. Keep the model and
its replay authoritative for which inputs can be certified.

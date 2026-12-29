# Explicit temporary storage and lifetime checks

Design for [#170](https://github.com/acoliver/andlang/issues/170).
Review the lifetime rules during 0.2. Consider implementation in 0.5
after ownership soundness and cleanup lowering. The existing typed
[arena](../spec/full/11-memory.md) and the 0.2 gate stay unchanged.

[Albite](https://albite-lang.com/) by Spinning Cat Studios demonstrates
[temporary storage](https://github.com/albite-lang/albite/blob/01d1024/albite_runtime/src/alloc/region.rs)
and [copying results out](https://github.com/albite-lang/albite/tree/01d1024/albite_codegen/src/codegen/data/region_copy).
The useful part for Andlang is grouping temporary allocations with different
types. Automatic promotion would hide the cost of returning a large tree.

## Example and representation

A compiler pass needs token and node buffers until it returns a summary.
In the proposed statement `region scratch { ... }` the name denotes a
scoped allocation capability. Only explicit operations such as
`List<Token>.new_in(scratch)` use it. Ordinary constructors continue
to use their usual allocator. A collection owns its elements and uses
region backing storage. It can grow by requesting another range. Growth
must preserve the existing rules for invalidating views and handling
failure. No implicit fallback to the global allocator on exhaustion of
caller-supplied storage. Track alignment, checked size arithmetic and
partial initialization. A fixed-capacity variant must expose failure.

The compiler tracks a fresh origin for each activation, including loop
iterations. A name, address or reusable arena index cannot stand in for
this identity. A new origin is local evidence, never part of the public
ABI or a generic specialization key. Limit the initial scope to safe,
single-threaded code. No raw exports or sharing with foreign code.

## Where the ownership checker needs evidence

1. Attach a set of backing origins to each live value or view, including
   fields, slice results, captured environments and aggregate payloads.
   Moves transfer the set. Reborrows narrow permissions and retain the
   backing origin. A copy of a handle retains any constraint needed to
   dereference it. Do not change the meaning of ordinary `Arena<T>` IDs.
2. In a call, use the checked return-origin and retention summary.
   A shorter borrow may enter a non-retaining call. Reject an unknown
   retention path. Join possible origins by union at branches and loop
   headers. A first version may conservatively reject escaping storage
   into longer-lived slots. A later relaxation needs a last-use proof.
3. At each normal or early exit first evaluate the result into a transfer
   slot. Reject any surviving path to the retiring origin, including a
   closure or callee-retained alias. A caller-owned scalar or explicit
   deep copy is valid if it has no remaining borrowed fields. A shallow
   copy of a slice descriptor still carries its origin.
4. Execute the existing ordered cleanup edges, including deferred reads
   and reverse drops of initialized, still-owned values. Nested regions
   retire inside out. Prohibit cleanup from publishing a retiring view.
   Recheck outgoing state after cleanup, end loans, then release storage
   once. Region release never discharges a must-settle duty. An abort
   carries no cleanup guarantee. A no-leak claim must rule out aborts.

Extend [the existing graph model](../../formal/theories/GraphRegion.v)
before enabling the checker. Its lexical scopes alone do not prove
allocator safety. Model a live region store and disjoint initialized
ranges. Prove preservation of backing origins on every edge, exclusive
access, no read after retirement, exactly-once cleanup on covered exits
and safe reuse of the same addresses on a later activation. Check the
Core interpreter and generated program against the same ordered traces.

## Paired acceptance cases

| Accept | Refuse or detect |
|---|---|
| Return an owned summary of two temporary collections | Return a node with an embedded token view |
| Borrow a parent buffer inside a child | Retain a child view in a parent object |
| Invoke a nonescaping closure before release | Save that closure in an outer list |
| Join two branches returning owned results | One branch returns a view into retiring storage |
| Drop an initialized prefix on early failure | Double drop a moved element or read uninitialized bytes |
| Read a live buffer from deferred cleanup | Publish the buffer from a deferred call |
| End an iteration through `continue`, `break` or `?` | Reuse a previous iteration's view at the same address |
| Fit aligned allocations in supplied storage | Wrap a size, overrun capacity or silently allocate elsewhere |

[Executable controls](../../formal/cases/regions/README.md) exercise the
existing arena analogue. Add these future pairs with the allocator model.
Measure parser time, allocation count, bytes copied, peak live storage,
drop counts and edit latency against explicit typed arenas. Require zero
region bookkeeping in code without regions. Retain the simpler library
approach if the measured cases do not justify compiler support.

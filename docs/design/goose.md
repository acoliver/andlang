# Collection identity, storage and performance requirements

Proposed for [#135](https://github.com/acoliver/andlang/issues/135).
The [milestone table](../roadmap/goose.md) separates decisions from
experiments. The same [cost rule](goals.md) applies to the
[Futhark array proposal](https://github.com/acoliver/andlang/pull/129).
These proposals can land independently.

## Which Goose ideas transfer?

The references below pin aardappel/goose at a8de9df3. They describe the
inspiration. Andlang retains ordinary ownership, borrowing, deterministic
destruction, general allocation and shared-memory concurrency.

| Goose source | Andlang choice |
|---|---|
| [Indices, bounds and the graph example](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/docs/design/index_types.md) | Distinguish the issuing collection, an element position and a range endpoint. Start with ordinary runtime handles. |
| [Roots and lifetimes](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/docs/reference.md#L2133), [growth](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/docs/reference.md#L2297) | Carry owner identity across moves and growth. A valid ID is weaker than a live reference. |
| [Checks remaining after compilation](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/docs/goose_spec.md#L3813) | Allow an explicit requirement to fail when code still checks a bound. Never suppress a check to satisfy the requirement. |
| [Result placement](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/docs/goose_spec.md#L2907) | Specify when a callee can initialize the caller's final slot. Retain a safe fallback for observable cases. |
| [Data stacks](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/docs/reference.md#L612) and [stack invariant](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/docs/goose_spec.md#L90) | Try scoped scratch storage and stable append storage as separate library types. No global stack assignment pass. |
| [Variable records](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/docs/reference.md#L1342), [enums](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/docs/reference.md#L1509) | Compare packed, immutable sequences with ordinary AST layouts. Keep ordinary arrays fixed-stride. |
| [Relative references](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/docs/reference.md#L1898), [serialization](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/docs/reference.md#L4476) | Validate offsets into an immutable image once. Keep code pointers, native IDs and resource owners out of the image. |

## 1. Handles, bounds and borrows

**v0.2.** A position and a type alone cannot distinguish two arenas of
the same type. Reusing the existing generation as an issuer token works
while arenas only append. The [implementation PR](https://github.com/acoliver/andlang/pull/136)
is one candidate. Require non-reuse while a handle could exist, including
after destruction. Moving the owner preserves its identity. Never derive
identity from a relocatable buffer address. Report exhaustion explicitly.
A new runtime or a loaded image cannot import this identity by copying bits.

**Sizing decision.** Positions track the target's native collection length
(`usize`). Generation width is the greater of 64 bits and the target
position width. Space bounds and creation rates differ. Even at 1,000
new arenas per second with few live arenas, a 32-bit non-recycling
issuer runs out in about 50 days. A typed phantom parameter
([#169](https://github.com/acoliver/andlang/pull/169)) removes the null
pointer previously used to mark T. Two 64-bit words still fit the old
16-byte handle on x86-64. Check size, alignment, counter support and
creation throughput separately on each port.

A future 128-bit address-space port must widen both fields, handle
hashing, casts, checked byte offsets, atomic or serialized issuance,
guest arithmetic and the proof model together. The current conversion
rules assume at most 64-bit pointers. A 128-bit scalar on an ordinary
64-bit target changes neither position width nor addressable memory.

Keep these statements separate in the model:

1. An arena has a logical issuer. A transition that creates an arena
   allocates a fresh issuer or takes a defined failure path. Assignment
   by move transfers that issuer. No two live owners share it.
2. A valid element handle has that issuer and a position strictly below
   the current length. Adding a value preserves every older handle.
   Destruction retires the issuer even if another allocation immediately
   reuses the same address. A future removal API needs an additional
   stale-slot strategy before reuse.
3. Resolving an ID still borrows through the current owner. An ID carries
   no loan, grants no write access and cannot keep a buffer alive.
   Resizing may invalidate a pointer even when it preserves an index.
   Two distinct IDs grant no exemption from [own.excl]. Concurrent
   writers still need the atomic group open and close proposed in #129.

For the reference semantics use a partial map from issuer to live
sequence plus a fresh-name supply. Show creation, move, append and
retirement preserve the invariant. Failed access does not read or
modify an element. Native token freshness and checked conversion of the
position are explicit implementation obligations. Distinguish the
interpreter's guest supply from the compiler's own allocations. A
passing runtime example supplies regression evidence only. Keep this
outside the current Core2 proof until actual storage is modeled.

**v0.3.** Start with scoped, validated positions on a stable descriptor.
An element index satisfies 0 ≤ i < n. An endpoint permits i = n. Both
require a particular owner and view origin, including base offset and
extent. Two equal-length views of different data are not interchangeable.
Validate the integer width before narrowing. Empty input admits exactly
one endpoint and no element. Arithmetic returns a plain number. A raw
cast or deserialized integer cannot create evidence.

Propose checked constructors returning an optional value for dynamic
input. Preserve the existing panicking indexing operation. Use ordinary
types and [own.ref] first. If two views cannot be distinguished statically,
keep a runtime comparison or limit the witness to a non-escaping callback.
No generic parameter per collection, dimension, call site or runtime ID.
A plain ID may be copied and stored. A scoped witness may not escape its
origin. Growth preserves established lower bounds for the same append-only
owner. Reacquire its descriptor before access. Shrink, view replacement,
unknown mutation or incompatible control-flow joins kill unsupported facts.
Never infer content stability from unchanged length.

**Optional dense positions.** In the v0.3 experiment compare checked
u16 and u32 positions with native IDs on AST and graph workloads.
A narrower field beside a u64 issuer can lose its entire saving to
padding. Prefer an owner-bound edge table carrying one validated
issuer and many compact offsets when that layout actually saves space.
Reject an index that does not fit before insertion. Check endpoints
separately, including the full u16 table whose length 65,536 cannot fit
in u16. No unchecked narrowing, per-arena instantiation or reduction in
the issuer width. A detached position must be revalidated. Expose a
public width parameter only if measurements justify its API and code
cost under the [feature rule](goals.md).

For a graph traversal, validate an imported edge table against its target
node table once. Tie the validation to both tables and their relevant
versions. Changing an edge can invalidate the claim even if neither length
changes. The checked traversal remains the reference implementation.
Compare it with a candidate that reuses facts at indirect loads.

## 2. Performance requirements and evidence

Candidate spellings use the existing attribute grammar. These names
are examples for review. They remain unknown attributes until separately
implemented. Start with reporting before accepting annotations.

| Candidate | What the request would guarantee | What defeats it |
|---|---|---|
| `@checkfree(bounds)` | No residual element or slice bounds check in the requested emitted scope for this profile | One surviving site, unknown callee or unchecked implementation substituted to hide the check |
| `@checkfree(overflow)` ([#213 proposal](lexer-checks.md)) | No residual arithmetic overflow checks in the requested scope | A retained entry check, unaccounted helper or unproved replacement |
| `@noalloc` | No dynamic allocation, reallocation or allocator acquisition in the declared scope, including implicit temporaries, callbacks, formatting, drops and error paths | An allocating branch, implicit growth or missing provider summary |
| `@no_panic` | D023's existing no_panic judgment under explicit entry assumptions, with coverage of intentional panic and contract evaluation | A reachable modeled panic, uncovered site or unproved premise outside policy |

Additional experiments only. `@no_copy` would have to name the value
and the forbidden materialization, with a lowering boundary. Ordinary
moves may copy bytes. Do not promise zero machine moves. `@no_block`
requires a model for locks, channel waits, suspension, foreign calls
and allocator behavior. It implies neither termination nor a latency
bound. Defer both until the event sets can be specified and measured.

**Scope.** Track the selected target, build profile, contract mode and
panic policy. Include all reachable calls inside the declared boundary,
including generic instances, indirect targets, inlined copies and
compiler-inserted operations. Require a matching summary for each
separately built provider. At an open boundary report incomplete
coverage. A wrapper can check a length once and call a checked inner
kernel. The wrapper does not inherit a check-free claim. A source-level
assertion, an unsafe indexing replacement or a disabled contract is no
proof that a formerly required test was redundant.

**Three costs.**

- Compute cheap structural effects for requested functions locally.
  For recursion propagate a finite set of possible effects to a fixed
  point over the local call graph. Imported code contributes only
  declared and validated summaries. Dynamic dispatch without a closed
  target set or a suitable trait guarantee stays unknown. A missing
  summary never means zero effects.
- For code generation keep a site ledger with source spans, check kind,
  call path and disposition. Examine the actual Andlang lowering handed
  to LLVM. Require coverage after cloning and specialization. A later
  LLVM optimization cannot satisfy an earlier boundary claim. This
  says nothing about final instruction count. Print the first residual
  site and the call path that brought it in.
- For logical discharge use a separate D023 action. For example a
  replayed invariant might show i < len at a particular access.
  Showing safety, proving that removing the test preserves observations,
  and checking that the emitted artifact lacks it are three different
  obligations. A proof of the first does not discharge the other two.
  Keep the check when the transformation lacks evidence. Fail a
  requested strict audit if it needs absent evidence. Never launch
  proof search or replay from the ordinary build.

An explicit performance requirement is part of a package's contract.
An ordinary build with no verification request reports which obligations
it checked. An unrun audit stays `not-requested`. It never earns a
verified badge. A release that requires the claim must schedule the
audit and apply the existing strict policy. Performance checks never
weaken safety in any mode.

### Contracts and change propagation

Keep D028's separate questions and its existing status vocabulary.

- **I.** Does this implementation honor the declared effects and
  observable result, including panics, cleanup and foreign calls?
  For bounds elimination check the matching S, E, V and L obligations
  at their respective boundaries. A runtime helper remains an explicit
  premise until discharged under F.
- **A.** Is the specification meaningful without inspecting the body?
  Require a feasible domain, correct observer, result and allowed exits.
  A function which always aborts can trivially avoid allocating. Such
  an implementation cannot satisfy a requirement for a normally
  returning traversal. A summary that ignores an allocating callback
  is too weak for a transitive claim.
- **R.** Protect an independent client requirement. For example, after
  validation, a graph query must return the reference node sequence
  for every valid edge list and allocate nothing during traversal.
  Separately check a construction which rejects malformed input.
  Moving validation outside the measured region must not remove its
  cost from the end-to-end report.

Record declared effects and observation scope in the contract projection
of `.andi`, representation and calling convention in ABI, and origins
and ownership modes in semantic dependencies. Put actual site evidence,
provider binding, profile, verifier and pass versions in the audit or
proof key. Do not publish inferred private effects as public promises.
A body-only edit rechecks its provider. Reuse the client summary proof
if the same contract is re-established. Rebind provider evidence before
accepting the linked artifact. Inlining and actual body imports follow
D022's recorded reads. A weaker claim, changed observer or added premise
must appear in the merge-base claim diff even if ABI is unchanged.

## 3. Placement and storage

**Result placement.** For a fresh, disjoint destination, pass the final
storage into a constructor. Publish success exactly once after initialization.
Track which subobjects exist, preserve source evaluation order, postconditions,
snapshot values, cleanup order and the destruction of the replaced value.
Do not reserve a list early when that could invalidate an input, change
allocation failure order or expose a partially initialized element. For
a fallible append the new element must be invisible on failure. Follow
D010 on abort. Use the ordinary result slot when any condition is
unestablished. For an explicit placement requirement, diagnose that
fallback. Test nested calls, aliasing, a failed second field, an early
return and a hook that observes order.

**Two library experiments.** A scoped scratch arena can reclaim bytes
at a checkpoint once all nested borrows end and registered destructors
run in order. Start with values needing no destructor. A separate
append-only segmented container can keep addresses stable without
reserving huge virtual ranges. Its chunks do not form one contiguous
slice. Retain [own.excl] even when addresses are stable. Giving append
permission while references live requires a separate rule and proof.
Test repeated growth, reset refusal with live borrowers, allocation
failure, empty and zero-sized values, and release of every chunk.

**Packed images.** Use a separate encoding for immutable records and
variable-sized enum entries. Store a tag, checked length and optional
offset table for random access. A validated image owns or borrows its
backing for the entire view lifetime. Validate version, endianness, tags,
alignment, checked size arithmetic, boundaries and typed target offsets
before exposing any view. Define whether cycles are permitted and bound
validation work. Reject truncation, middle-of-element links and incorrect
target types. Mutation invalidates validation. Exclude destructors, native
pointers, arena credentials and process-local resources. A validated
offset grants no mutable authority. Publish an image format only after
the ABI review. No change to normal enum layout, Rust or C interchange.

## 4. Experiments that can change the decision

Use the [runtime suite](../evals/performance.md) and
[build suite](../evals/compile-speed.md) unchanged. Record machine,
compiler revisions, target, inputs, contract level, output checks,
raw samples and dispersion. Keep comparable representations for parity
tests. Report layout experiments separately. Goose's own
[measurements](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/docs/design/index_types.md#L680) distinguish a
memory-bound traversal from a gather kernel, and its
[benchmark caveats](https://github.com/aardappel/goose/blob/a8de9df3d36157418a26f452685d1fafa400ff59/bench/results.md#L1011) explain the noise.
Those figures do not establish an Andlang speedup.

| Pair | What to record or reject |
|---|---|
| Same-type arenas, 1 and 500 instances | Same handle size, shared adapter count, construction cost, read/write and iteration throughput, peak bytes. Reject a live foreign or retired ID even with contracts off. |
| Compiler lexer, AST and graph walk | Wall time, peak memory, allocation counts, bounds sites, validation time and per-query time. Check identical tokens and graph output. Include short and repeated traversals. |
| Lazy and eager map/filter, hand loop | Count allocations and callback order, compare debug and release. Repeat 1, 8 and 32 stages at 100 sites. Separate callback symbols from duplicated adapter bodies. |
| Fresh result vs temporary, append with spare capacity vs growth | Allocation and materialization counts, drops, text size, failure order. Do not hide a copy in the caller. |
| Scratch vs ordinary collections, packed vs ordinary AST | Include teardown, peak committed and reserved memory, side indexes, construction, validation, iteration and random access. |
| Two packages, cold and warm, 20 worktrees | Change a private body, a declared effect, a proof only, then an ABI. Log action keys, bytes, check time and rebuilt clients. Reject downstream churn on an unobserved private change. |
| Verification off vs requested | Report search, replay and audit time and cache bytes separately. Fail the experiment if ordinary builds invoke proof tools. Remove one summary and require an unresolved diagnostic rather than success. |

A proposal that misses a gate stays experimental or is revised. A
specialization needs a reproducible benefit on its intended workload
beyond run-to-run noise, including a comparison with the shared body.
Count cold, edit and cache costs as well as runtime. Keep the shared
implementation if evidence is inconclusive.

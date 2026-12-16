# Scoped slice partitions and array pipelines

Proposal for [#128](https://github.com/acoliver/andlang/issues/128).
The compiler lead can adopt the sequential parts independently. The
[roadmap](../roadmap/post-0.1.md) gives the proposed order. No new v0.2
exit criterion, language edition or backend.

## What to bring over

Start with stable Rust's [slice operations](https://doc.rust-lang.org/std/primitive.slice.html)
and [lazy adapters](https://doc.rust-lang.org/std/iter/trait.Iterator.html).
A parser can fill two halves of a buffer without copying. A comparison
can stop at the first differing byte without building a list of pairs.
Both should work in a single-threaded program.

Use Futhark's [array combinators](https://futhark-lang.org/docs/prelude/doc/prelude/soacs.html)
to distinguish equal shapes, independent maps, ordered folds and parallel
reductions. Its [fusion rules](https://futhark-book.readthedocs.io/en/latest/fusion.html)
motivate a performance test. Andlang callbacks can have observable effects,
so some transformations valid in Futhark would change an Andlang program.

| Precedent | Andlang decision | First target |
|---|---|---|
| Rust slice split, chunks, windows, disjoint mutable selection | Shared views first. Give a callback simultaneous access to two adjacent exclusive parts. Derive more selectors from the same rule. | v0.2 design review, v0.3 library |
| Rust iterators | Lazy adapters on iterators. Preserve the eager list and slice methods. | v0.3 |
| Futhark map2, [Rayon zip_eq](https://docs.rs/rayon/latest/rayon/iter/trait.IndexedParallelIterator.html#method.zip_eq) | Compare lengths once on sized slices. Offer explicit mismatch and shortest policies. | v0.3 alongside zip |
| Futhark fusion | One traversal without intermediate buffers, with sequential behavior. | v0.4 |
| Futhark size parameters | Carry validated equalities as facts about live descriptors. No dependent-type syntax or specialization per length. | v0.5 |
| Rayon, Futhark parallel operators | Explicit opt-in library on scoped workers, with separate algebra and concurrency obligations. | v0.6 experiment |
| [ndarray](https://docs.rs/ndarray/latest/ndarray/struct.ArrayBase.html), Futhark shapes | Try read-only multidimensional views in a package. | v0.7 experiment |
| GPU lowering, [experimental Rust autodiff](https://doc.rust-lang.org/unstable-book/compiler-flags/autodiff.html) | Revisit kernels under [hw.kernels]. Evaluate differentiation separately after the LLVM boundary is stable. | After 0.9, research only |

## 1. A split is a scoped reborrow

Proposed operation in the slice library, shown in the repository's
current grammar. The declaration follows D026 when the parser changes.

The placeholder body lets the example exercise both the declaration
and the call grammar. It does not implement the partition.

```andlang
fn with_split_mut[T](mut xs: [T], mid: usize, visit: fn(mut [T], mut [T])) -> bool { ... }
fn main() {
    var buf: [u8; 2] = [0, 0]
    const ok = with_split_mut(mut buf[..], 1, (mut left, mut right) => {
        left[0] = 1
        right[0] = 2
    })
    assert(ok)
}
```

On an out-of-range cut it returns false before calling the visitor. Otherwise
it calls once, even at 0 and len, and returns true if the visitor
returns. An empty side has no elements. The visitor may update either
side and separately authorized captures. It cannot resize the backing,
move out an indexed value or let either loan escape. No allocation,
copy of the elements, tuple of escaping mutable references or user
assertion of disjointness is needed.

[own.excl] still treats general indexing as borrowing the whole
collection. Keep this rule until the graph supports an atomic split
and a group close. A scoped callback limits lifetime, but two ordinary
borrows cannot express the split. In [CallGraph](../../formal/theories/CallGraph.v),
`Borrow` installs one grant and `end_child` ends the innermost one.
The current grants have neither an interval nor a sibling group identity.
Within a partition, ordinary indexing would still borrow the whole child.

### Model change and proof order

Use the captured backing in [executable Core](executable-core.md), not
the address of the view variable. The following is a proposed transition
for [own.partition], independent of the eventual instruction encoding.

1. Evaluate the view, cut and visitor once in source order, applying the
   ordinary call rules to captures and receiver activation. Require a
   live exclusive parent with initialized elements. Identify it by
   allocation incarnation, compatible projection path and absolute
   half-open element interval `[b,e)`. Keep the origin chain, layout,
   extent and enclosing restrictions. Two aliases of a backing share its
   identity. Distinct descriptor names give no separation evidence.
2. For `m > e-b`, return false with no grant or visitor effect. Otherwise
   form `k=b+m` using checked arithmetic. Derive `[b,k)` and `[k,e)` from
   that parent alone. Check representability of target offsets separately.
   Empty views require no dereference or null-pointer arithmetic. For
   zero-size layouts track logical element identity even at equal addresses.
3. In one atomic transition validate disjointness, suspend parent access
   and install both noncopyable grants with the same fresh group identity.
   Recompute the intervals from the evaluated parent and cut. Reject
   mismatched roots, bounds, modes, generations or duplicate names before
   changing permissions. Retain ancestor exclusions and block access via
   aliases, reentry, moves, resize, drop and queued parent actions.
   A validated split inside a child subdivides only its own interval.
4. Finish all descendant borrows and child cleanup. Refuse a live
   dependent result, retained capture or pending child job. One group
   close retires both siblings together before restoring the exact saved
   parent permissions once. Writes persist. D010 abort has no resumption or
   synthetic drops. A future caught unwind needs its own checked cleanup
   path before a grant can be resumed. No rollback promise.

**What exists.** [Index](../../formal/theories/Index.v) and
[ReviewIndex](../../formal/theories/ReviewIndex.v) motivate the
collection-wide baseline. [ChildLast](../../formal/theories/ChildLast.v)
exercises one fresh grant with restricted cleanup.
[CallbackLink](../../formal/theories/CallbackLink.v) exercises callback
transfer. The [proof inventory](../../formal/README.md) describes their
actual scopes. None licenses two simultaneous slice writers. In
particular two independent pops that each restore an outer snapshot
could re-enable a parent while the other child is live.

**Before exposing the safe operation**, replay a Rocq extension proving
containment, disjointness, exact coverage, preservation of initialization
and unrelated permissions, noninterference of sibling element writes,
and exact restoration on every modeled return. Include the callback
invocation and continuation in the simulation. Show rejected forged
witnesses cannot give access. Connect the typed source call to the
validated graph and interpreter, including abort and evaluation order.
Keep any layout or primitive assumptions explicit. A proved integer
inequality alone does not justify raw pointer construction. If the
bridge is missing, ship the shared operations alone and report the gap.
Do not use an unchecked library implementation to bypass this gate.

Build `with_chunks_mut` by visiting successive non-overlapping chunks
with one live chunk per call. Later generalize to two arbitrary disjoint
ranges by validating both bounds and ordering the intervals internally,
restoring argument order for the visitor. Reject nonempty overlap or
out-of-range input before invocation. Require separate evidence before
returning a scoped mutable pair or an iterator retaining multiple
writers. Overlapping windows stay shared.

## 2. Sequential semantics first

[std.array_ops] describes the operations. Preserve the eager allocation
and callback order of [the list and slice library](../../stage0/std/list.and). For example,
eager map followed by filter runs every map before the first predicate.
An iterator map followed by filter interleaves them on demand. The
compiler must never silently substitute one trace for the other.

Start lazy map and filter with function items and copy elements. A
borrowed closure can be carried only when the checker represents its
environment as a scoped origin and proves it outlives every use. Otherwise
use a terminal call with a non-escaping callback. Never extend a temporary
to make a returned adapter type-check. For non-copy elements preserve
the distinction between borrowed, mutable and consuming iteration,
including exactly-once destruction of buffered and unconsumed owners.
Avoid a separate instantiation for every callback body ([abi.closure]).

### Executable reference client

This v0.2 program specifies the result of comparing two byte slices.
The future implementation can use strict zip and a fold. The original
loop remains a differential oracle for future implementations. A common-prefix
comparison alone would silently accept unequal lengths.

```andlang
pure fn same(xs: [u8], ys: [u8]) -> bool {
    if xs.len() != ys.len() { return false }
    for i in 0..xs.len() {
        if xs[i] != ys[i] { return false }
    }
    true
}

fn compare(xs: [u8], ys: [u8]) -> bool?
    ensures match result {
        None => xs.len() != ys.len(),
        Some(b) => xs.len() == ys.len() && b == same(xs, ys),
    }
{
    if xs.len() != ys.len() { return None }
    var equal = true
    for i in 0..xs.len() {
        equal = equal && xs[i] == ys[i]
    }
    Some(equal)
}

fn main() {
    const a: [u8; 3] = [1, 2, 3]
    const b: [u8; 3] = [1, 2, 4]
    assert(compare(a[..0], b[..0]) is Some(true))
    assert(compare(a[..2], b[..2]) is Some(true))
    assert(compare(a[..], b[..]) is Some(false))
    assert(compare(a[..2], b[..]) is None)
    assert(compare(a[..], b[..2]) is None)
}
```

For a Rust port keep zip truncating. For record and numeric code use
try_zip_eq when a mismatch is data, or zip_eq when it is a bug. These
operations need known sizes upfront, so they accept slices first.
Both compare lengths before yielding the first pair or calling user code.
On mismatch `zip_eq` panics and `try_zip_eq` returns `None`.

The postcondition checks the returned value. It cannot show termination,
absence of panic, or that a strict zip visited every pair exactly once.
Observe those separately. A foreign or effectful comparison requires a
different summary.

## 3. Contracts, proof and incremental builds

Follow [D028](../roadmap/formal-plan.md) and the
[D023 ledger](formal-verification.md). Start after the approved lexer and
byte-slice work in [#103](https://github.com/acoliver/andlang/issues/103).
Use the comparison as a candidate client of the existing bounded sequence
module. Keep the closed 0.9 corpus and the first-order logic of §6.

| Question | Evidence to replay |
|---|---|
| S, can a visitor access both sides safely? | Grant invariant above, negative graphs and source diagnostics. Keep S independent of optional user proofs. |
| E, did the frontend preserve the call? | Bind evaluation count, order, sites, bounds branch, visitor arguments, cleanup and return to the exact typed Core. |
| I (V), does compare meet its contract? | At position i, equal iff all pairs below i match. Bound i by both lengths. Decrease n−i. Prove indexing, increment, predicate and contract evaluation safe and the loop terminating. |
| A, does the contract determine the outcome? | Without the body, prove coverage, feasibility and unique permitted observations on unequal, empty, equal and differing inputs. Include required normal completion and unchanged inputs in the goal. |
| R, does the client requirement follow? | Protect an independent requirement that a byte record is accepted iff lengths and all indexed bytes agree. Compose compare with a client accepting only Some(true). Bind the meaning of same independently to pointwise equality. |
| L, what did optimization preserve? | For supported constructs relate the exact pre-optimization IR handed to pinned LLVM to Core. Any Andlang fusion before that boundary owes the same observations. LLVM optimizations remain in D023's assumptions. |

For A, weaken the Some branch to equal lengths only. On inputs (7) and
(8), both booleans satisfy it. Replay that concrete pair of outcomes
as a weakness witness. A precondition requiring equal lengths instead
loses the mismatch domain. An impossible precondition is vacuous. A
wrong implementation under a strong contract fails I. Keep the three
diagnoses separate.

For split, a boolean result alone permits a skipped callback. For a
concrete byte visitor, record a bounded invocation counter and the two
lengths in caller-owned state. Require count zero on failure and one on
success, correct order and lengths, the specified writes and equality
of every untouched byte. Model the fixed visitor with first-order
sequences and bounded indices. Authority comes from ownership. A
generic higher-order callback theorem is outside this pilot. Record
unsupported obligations, or conditional ones with named premises,
using D028 §2.7. Never infer a theorem from passing the example.

Keep clauses, later loop invariants and bounded quantification in the
existing Andlang grammar and proof modules. Length facts come from a
checked branch, valid construction or replayed proof. Key them to the
captured views and dominating path. Drop them after rebinding, invalidation
or an incompatible join. A write that preserves lengths can still
invalidate content facts. No proof is needed to execute the checked path.

In D022 interfaces put parameter modes, origins and escape restrictions
in semantic dependencies, layout/calling convention in ABI, behavior
and observer definitions in the contract projection, and theorem,
premise and provider identities in proof dependencies. Include the
transitive meaning of helpers such as same in protected claims.
Changing only a private body rechecks its implementation and rebinds
provider evidence. A client using only an unchanged validated summary
can reuse its proof. Inline consumers depend on the body. A switch to
truncation must invalidate affected claims even if the ABI is identical.
Test both edits in two packages and reject stale evidence. Ordinary
builds need neither a solver nor separate length-specific objects.

## 4. Optimizations and optional packages

**Fusion.** First lower an iterator pipeline to a sequential loop.
Preserve demand, effects, intermediate checks, drop order, divergence,
panic site and prefix of observable writes. Even a [contract.pure]
function may allocate, panic or diverge. Require independent evidence
before duplicating, reordering, skipping or speculating calls. Decline
the rewrite when that evidence is unavailable. A release optimization
must not be required to avoid intermediate collections in lazy code.

**Shapes.** A runtime matrix view in a package can check rows × columns
against the flat slice length with checked multiplication. Carry the
two dimensions as values. For a transpose, permute shape and strides.
Bound the reachable offsets using checked arithmetic, handling zero
extents before subtracting one. For example a 2 × 3 contiguous view has
strides (3,1), and its 3 × 2 transpose has strides (1,3). Reshape
without copying only when layout permits it. A shared broadcast may
repeat an address. Do not admit mutable strides without injectivity and
separation evidence. No new ABI for [types.slice].

**Parallelism.** Begin with separate input and output, independent
integer elements and scoped joins ([conc.array_ops]). Keep fold ordered.
For a parallel reduction require an identity and associativity over the
actual machine operation, including intermediate overflow. Keep input
order unless commutativity is also established. A sequential scan can
carry arbitrary state. A parallel inclusive prefix scan requires the
same associative law as reduction. Floating-point addition and checked
signed addition are poor defaults. For i8, (127 + 1) + (−1) traps under
checked arithmetic while 127 + (1 + (−1)) succeeds. Test both groupings.
The first prototype uses bitwise OR with zero and a sequential fallback.

**Kernels.** Reuse [hw.kernels] only for the eligible pure, total subset.
Compare byte-for-byte integer outputs with the sequential oracle and
measure transfers, launch, device time and end-to-end latency separately.
A foreign runtime, GPU execution or derivative rule needs its own model
and premises. Keep it outside the sequential assurance claim.

## 5. Review and acceptance

* The [ownership review](https://github.com/acoliver/andlang/pull/129#issuecomment-7675059910)
  requires an atomic split and a single group close. Check that a
  failed split leaves the parent unchanged and that ending just one
  child can never restore parent access.
* For every operation, pin positive run and negative diagnostic fixtures
  to the relevant spec labels. Compare compiled and interpreted results,
  writes and diagnostics in all three contract modes for the supported
  sequential subset. Run invalid cases with contracts disabled too.
* Exercise cuts 0, n, n+1 when representable, maximum usize, empty
  backing, nested nonzero offsets, left and right updates, and resumed
  parent use. Reject outer alias capture, reallocation, overlapping
  writers, escaped child, duplicated release and premature resumption.
  Cover cleanup reading a still-live child and a visitor that panics.
* For adapters observe callback logs and drop counters for empty input,
  mismatched lengths in both directions, early stop, a short last chunk,
  width zero and a panic after a visible effect. Include an effectful
  case that would distinguish eager from lazy execution.
* For cost and scaling use the [evaluation recipe](../evals/performance.md).
  No kernel or parallel experiment gates the ownership checker.

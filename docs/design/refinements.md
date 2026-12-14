# What a branch establishes

Proposal for [#177](https://github.com/acoliver/andlang/issues/177).
D022, D023, D025 and D028 keep their existing authority. The first
deliverable is an executable model. No new keyword, type constructor,
implicit unwrapping, ABI promise or v0.2 release condition.

## One example across the compiler

A parser receives two views and returns a named Reply with Data, End
and Retry variants. It returns immediately for End. The continuation can
only see Data or Retry. A Data payload borrows its bytes from the input.
A validator establishes a nonempty window and equal lengths for two
views. Reading the first byte now has a bounds argument. Matching Data
alone never supplies the length, the right to mutate, or evidence that
the parser selected the correct response.

| Question | Record and producer | Consumer and limit |
|---|---|---|
| Which constructors are possible? | Type checker, closed variant IDs plus an unknown case where required | Exhaustiveness and diagnostics, no implicit projection or move |
| Which storage may back this value? | Ownership graph, candidate origins on a result path | Keep every possible owner live. Only proved graph rules can end a loan |
| Which positions are valid? | Successful check on a specific captured descriptor and version | A lower bound or length equality only. A position is below length, an endpoint may equal it |
| What can change? | Validated operation footprint, including callbacks, cleanup and reentry | Kill affected observations. Preserve unrelated lengths on value-only writes |
| What did the caller require? | Published conditions, outcomes and independent requirements | Verification of implementation, adequacy and requirements remains separate |

Use one description of the subject and edge, with a transfer rule per
domain. The type checker owns match coverage. The ownership checker owns
permissions. The verifier consumes checked facts and owes its own
judgments. No global mutable database, second CFG or solver in ordinary
builds. The existing facts command remains a tooling projection.

## Transfer and trust

1. Identify a subject by its resolved place, projection, version and
   backing origin where relevant. On an IR edge use the same program
   point and exit identity as the executable Core and ownership graph.
   A new binding, reassignment or fresh allocation at the same address
   gets a new identity. Do not key a fact by spelling or address.
2. Start from declared possibilities and no extra guarantees. A full
   constructor test intersects the true edge and subtracts on the false
   edge. A failed payload test or guard does not exclude its constructor.
   For short-circuit conjunction the false edge joins the failed left
   and failed right paths. Only a diverging edge leaves the continuation.
   Keep a foreign non-exhaustive alternative until a catch-all covers it.
3. At a join, union possible tags and possible origins. Retain only
   guarantees true on every incoming live edge, taking the weaker common
   length bound. A missing fact means unknown. Recompute loops to a
   conservative fixed point, widening to the declared domain when needed.
   If precision runs out, require the explicit arm or retain the check.
   Never silently infer impossible control flow from missing information.
4. Invalidate descendants on overwrite, move, relocation or retirement.
   Invalidate potentially overlapping paths on unknown calls and reentry.
   Preserve a descriptor fact only if the operation cannot invalidate it.
   A failed guard must leave the original ownership and cleanup intact.
   Defer and drop are observable operations. No narrowing transfers ownership.
5. Derive ordinary facts only from mandatory checked rules and executed
   tests on dominating edges. A claim, disabled assertion, unchecked
   foreign summary or optional lemma cannot justify ordinary acceptance,
   an unchecked read or elision of a check. A future certified transform
   must bind independent replay to the exact input, target and lowering.
   Every contract mode must remain safe without that transform.
6. Apply the [zero runtime cost rule](formal-verification.md#runtime-cost-of-verification).
   Keep masks, versions and origin sets in the compiler or offline evidence.
   A successful branch can supply a fact for free. Never add a branch,
   tag or runtime history solely to establish that fact for verification.

## Where these rules belong

- [Ownership migration](ownership-migration.md) and [Core](executable-core.md)
  supply control flow and cleanup. Prove by edge simulation in Rocq that
  the concrete tag and backing origin remain among the candidates and
  each retained guarantee holds. Prove initial state, transfer, joins
  and loop invariants before using facts to relax a rule. Compare native
  and interpreted behavior and reject changed-edge evidence.
- [Array pipelines](array-pipelines.md), [positions](goose.md) and
  [regions](scoped-regions.md) use the same identity discipline. A checked
  nonempty slice has a private constructor and shared origin. Successful
  map on the complete collection and reverse preserve nonemptiness.
  Filter, take-zero and an exhausted iterator can lose it. No specialization
  per length, arena, path, predicate or proof. Keep the original
  bounds checks until lowering can justify their removal.
- [Build interfaces](build-architecture.md) export declared semantics,
  origins and effects separately from representation, bodies, contracts
  and proof dependencies. Local masks die with the function. Changing
  strict zip to truncation changes a relied-on guarantee even when the
  ABI stays fixed. A private non-inline implementation edit preserving
  summaries must leave downstream objects and client proofs reusable.
- [Rust adapters](rust-interop.md) preserve the original Rust type,
  invariance, lifetimes, auto traits, retention and destruction. Keep
  Rust exhaustiveness rules and unknown cases. Classify a returned loan
  by its result path. Validate at the boundary whenever the Rust signature
  cannot promise a required fact. Equal byte counts do not establish ABI
  identity. Thin adapters may differ by calling convention and ownership.
- [Formal plan](../roadmap/formal-plan.md) keeps errors, must-settle
  duties and protocol outcomes distinct. Returning Err says nothing
  about the absence of a debit. Check the frame and the independently
  specified refusal behavior even when every match is exhaustive.

## Scope and acceptance

Keep Option and Result nominal. None and Some(None) remain distinct,
as do Ok and Err with identical payload types. Keep multiple bounds
and function-local inference. Show the declared type, remaining cases
and invalidating operation in diagnostics. Borrow identities need no
new user syntax. No general union distribution, inferred public types,
class covariance, mandatory runtime descriptors or new trait-object ABI.
Revisit anonymous unions or first-class intersections only with a
workload that existing enums and bounds cannot serve economically.

Compare the compiler, parser, strict zip and GPUI callback cases with
today's explicit matches. Include a large enum, nested guards, 500
equal-layout callers with distinct facts, a private edit and a changed
public summary. Record check time, peak memory, instance count, emitted
checks, object bytes, cache invalidations and verification costs separately.
Use the existing [cost rule](goals.md). Reject hidden allocation, copies,
proof-triggered specialization and new downstream rebuilds for local facts.

## Prior art

[Ceylon enumerated types](https://www.saylong.org/documentation/1.3/tour/types/)
and [Iterable](https://web.mit.edu/ceylon_v1.3.3/ceylon-1.3.3/repo/ceylon/language/1.3.3/module-doc/api/Iterable.ceylon.html)
motivate remaining cases and preservation through map but not filter.
[Goose](https://github.com/aardappel/goose/blob/master/docs/reference.md)
motivates invalidation and [Futhark](https://futhark-lang.org/examples/size-parameters.html)
shape relationships. [SPARK contract cases](https://docs.adacore.com/spark2014-docs/html/ug/en/source/subprogram_contracts.html)
motivate input coverage. Review [Albite](https://github.com/albite-lang/albite)
proof ideas under [#170](https://github.com/acoliver/andlang/issues/170)
independently of the ordinary checker.

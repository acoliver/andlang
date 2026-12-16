# Proofs and predictable builds

Proposal [#170](https://github.com/acoliver/andlang/issues/170). The compiler lead
can adopt or decline each row independently. D022, D023, D028 and the
[formal plan](../roadmap/formal-plan.md) still determine release claims.
Syntax under review lives in the [full grammar](../spec/full/02-grammar.md).
No bootstrap extension or new 0.2 gate is implied.

## What each milestone buys

| Earliest | Change | Evidence before enabling |
|---|---|---|
| 0.2 | Count the lexer pilot's judgments, premises and gaps. Measure replay time and artifact bytes on demand. Offer JSON and JUnit test reports. Specify region escapes. | Reconcile the count with the pilot ledger. A missing replay stays unmeasured. Preserve test verdicts and default output. Review escapes against cleanup edges. |
| 0.3 | Compare claims and proof costs across edits. Add constant assertions over today's constant expressions. | Identify changed premises even with the same signatures. Fail a false, overflowing or nonconstant assertion at its source. |
| 0.4 | Try restricted pure constant calls and const parameters ahead of the full 0.6 surface. Check direct tail recursion. | Compare interpreter and compiled values. Measure instance counts and reject an ineligible annotated call with its reason. |
| 0.5 | Explicit scoped regions, structural descent inference for proofs, first verified integer and slice lemmas. | Reject escaping views. Replay descent and arithmetic side conditions for target widths, including maximum indices. |
| 0.6 | Erased lemma declarations, bounded tactics, explicit witnesses. | Replay every result independently. Reject an unsolved goal, an ill-typed witness and an observable use of proof state. |
| 0.7 | Checked predicates, restricted indices, proof composition across interfaces. Optional standalone playground. | Invalidate facts on mutation. Change a provider and rerun its evidence while preserving unaffected clients. Keep browser tooling out of native installations. |
| 0.8 | Enforce per-package verification budgets and regression reporting. | Exercise edits under 20 worktrees, eviction, changed tool versions and a cold acceptance replay. |
| 0.9 | Publish the measured cost and coverage matrix. | Identify excluded cases and all remaining assumptions. Keep D028's first-order, bounded subset and the stated LLVM boundary. |

## How a proof survives an edit

Consider a buffer append under `used <= capacity` and `count <= capacity - used`.
The proof of `used + count <= capacity` owes definedness of subtraction
and addition at the target width. A polynomial identity over mathematical
integers alone discharges neither. Also require a separate postcondition
on the bytes written. A correctly bounded append can still write the wrong
bytes. Report implementation, adequacy and independent requirement goals
separately.

1. Ordinary checking resolves declarations and verifies runtime safety without
   proof search, solver processes, certificate loads or kernel replay. Parse
   proof bodies cheaply and retain source ranges for on-demand checking.
   Enforce the separation of runtime and proof state even without a verifier.
   Preserve all checks required by the selected contract mode. Reject an
   operation whose safety would otherwise require believing an unproved fact.
2. In `verify`, try direct computation of total, effect-free terms within
   a fuel limit. Infer descent only on strict structural subcomponents.
   Otherwise require a checked measure or keep the definition opaque.
   Allow recursion in ordinary programs independently. Make finite sums,
   products and slice bounds the first reusable lemmas.
3. `exact` supplies evidence, `apply` creates premise goals, `rewrite` uses
   equality, `cases` splits alternatives and `induction` requires a checked
   well-founded relation. `witness` supplies a value for an existing bounded
   existential. `compute` uses the admitted semantics. `simp` uses a finite
   lemma list and step limit, `ring` normalizes polynomial identities and
   `omega` addresses linear integer goals. Never transfer a mathematical
   identity to machine operations without proving every side condition.
   Report remaining goals with spans and a suggested next command.
4. A tactic produces a candidate. Only independent Rocq replay of the
   exact judgment, proposition and premises earns proof credit. Exhaustion
   is `unknown`. Unsupported logic stays unsupported. No user-loaded tactics,
   unchecked assumptions or second kernel. Ghost values cannot select
   runtime branches, affect drops, extend loans or change layouts.
5. Use separate D022 proof and executable projections. Key evidence on the
   resolved claim, actual dependencies, target, profile, provider and checker
   inputs. Keep proof artifacts under their own cap. Changing a tactic alone
   rebuilds zero executable objects. A new private implementation must renew
   its own evidence before a composed result is current. A changed predicate
   invalidates its actual readers. Rebuild executable consumers only where
   runtime inputs changed. Keep full clean acceptance replay.

## Limit the ordinary build cost

- Evaluate only explicit constant contexts with the reference interpreter's
  target semantics, a deterministic step and memory budget, no ambient I/O
  and cache keys that include referenced definitions and arguments. Exhaustion
  here is a compile diagnostic. A changed exposed body with the same computed
  value stops invalidation at that value. Keep unrestricted reflection and
  user derives on the existing schedule.
- Use existing const parameters when a dimension determines layout. Express
  runtime relationships by clauses on slices. Construct refined values by
  a checked constant or explicit validator. Keep proof-only predicates out
  of layout, dispatch and specialization keys. End their validity when a
  supporting permission expires or an interfering write occurs. No implicit
  coercions, arbitrary evaluation during type equality or automatic boxing.
- For `@tailrec`, initially admit direct self calls only. Evaluate arguments
  exactly once in order, transfer to fresh temporaries, preserve all checks,
  drop order and borrow lifetimes, then branch to the loop header. Reject if
  any path needs work after the call, including a deferred cleanup or result
  check that cannot be preserved. Compare Core traces and inspect emitted
  backedges. No whole-program recursion search or general stack bound follows.
- Provide allocation, escape, termination and tail-call explanations on
  demand using recorded decisions. Benchmark the disabled path too.

## Acceptance experiments

Use the [build](../evals/compile-speed.md) and [runtime](../evals/performance.md)
suites on fixed machines and matched profiles. Publish cold, no-op and
private-edit p50/p95, peak memory, cache bytes, generated instances,
downstream check/emit counts and executable size. Compare against the
unchanged toolchain. Report 10,000 unused proof declarations separately
from the zero-use case to expose parsing overhead. Exercise 500 predicates
over one representation and require no predicate-only instances. Compare
normalized code, layout and behavior with erased proofs removed, including
panic and cleanup paths. Run ordinary builds without verifier tools.

Measure search and replay separately, including proof bytes, assumptions,
coverage and invalidations. Compare a proof edit, a changed requirement
and a provider edit. A faster run that lost goals fails. Neither an
unverified cache hit nor an incomplete report may satisfy strict policy.

## Prior work

Credit to [Albite](https://albite-lang.com/) by Spinning Cat Studios,
2.0 beta 3. Design references, pinned to the reviewed revision:

- [Proof census and size](https://github.com/albite-lang/albite/tree/01d1024/bootstrap/src/doctor/checks),
  [kernel boundary](https://github.com/albite-lang/albite/tree/01d1024/bootstrap/src/elaborate/kernel)
  and [test reports](https://github.com/albite-lang/albite/blob/01d1024/CHANGELOG.md).
- [Constructive witnesses](https://github.com/albite-lang/albite/blob/01d1024/src/compiler/test_tactic_exists.tg),
  [polynomial](https://github.com/albite-lang/albite/blob/01d1024/src/compiler/test_tactic_ring.tg)
  and [linear arithmetic](https://github.com/albite-lang/albite/blob/01d1024/src/compiler/test_tactic_omega.tg).
- [Structural descent](https://github.com/albite-lang/albite/tree/01d1024/albite_core/src/terms/termination),
  [region copy-out](https://github.com/albite-lang/albite/tree/01d1024/albite_codegen/src/codegen/data/region_copy)
  and [tail-call reporting](https://github.com/albite-lang/albite/tree/01d1024/albite_codegen/src/codegen).
  Andlang would require explicit promotion and preserve deterministic destruction.

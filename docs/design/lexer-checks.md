# Which checks can disappear from the lexer?

Proposal [#213](https://github.com/acoliver/andlang/issues/213).
[Blood](https://blood-lang.org/) advertises removal of redundant checks.
Use [D023](formal-verification.md) to ask two questions independently.
Which operations can we prove safe? Which checks actually remain in the
artifact handed to LLVM? A safe loop can still be slow.

## First case and exact premises

Use the real [lexer](../../compiler/src/lexer.and) and
[BytesAt pilot](../../formal/pilot/BytesAt.md). Let M be the maximum
target usize, n the captured source byte length and m the pattern byte
length. Hold both views live and unchanged. At an arbitrary entry,
computing i + m can overflow. Keep the checked addition. Its success
establishes an exact mathematical sum. Passing the window guard then gives
i + m ≤ n ≤ M. In the body, 0 ≤ k < m gives the following facts.

| Site | Why the failure edge is unreachable |
|---|---|
| i + k | i + k < i + m ≤ M, including when i + m equals M |
| Source byte | i + k < n for the same source descriptor |
| Pattern byte | k < m for the same pattern descriptor |
| Exclusive loop step | k + 1 ≤ m ≤ M, if lowering emits a checked step |

An empty pattern never enters the body. A byte index establishes no
character boundary. Keep the initial guard, the false return and short
circuit behavior. Replacing the sum with a subtraction guard that returns
false on entry overflow changes D008 behavior. A disabled requires clause
supplies no assumption. Removing the entry check would require independent
coverage of every possible caller or an enforcing wrapper.

## Three independent decisions

1. **Ordinary optimization.** Reuse [#177 facts](refinements.md) tied to
   descriptor, version and dominating edge. Intersect guarantees at joins.
   Invalidate on relevant writes, unknown callbacks and reentry. Preserve
   source evaluation count, order, panic reason and location, and cleanup
   on remaining exits. Unknown keeps the check. A guaranteed failure can
   still follow observable output. Preserve that behavior. No solver,
   evidence reads or replay on this path. Validate the pass separately
   for the assurance profile.
2. **Optional verified transformation.** Export a D030 site goal over the
   checked Core and its reachable states. Replay the implication and a
   preservation argument independently. Bind every occurrence through
   lowering, including clones and generated helpers, to the exact input,
   output, target, contract mode, panic policy, provider closure, proof
   dependencies and pass versions. Compare before publication and when
   composing providers. Missing, stale or conditional evidence cannot
   authorize removal. Fall back to checked code in ordinary builds and
   fail a requested assurance claim. Never turn source annotations into
   unchecked LLVM assumptions. No runtime proof data or instrumentation.
3. **Performance audit.** Extend [#135](goose.md) with the candidate
   `@checkfree(overflow)`. Track arithmetic overflow sites separately
   from bounds, zero divisors, invalid shifts and contract evaluation.
   Explicit wrapping has different semantics and cannot discharge a prior
   checked operation. Reconcile each source site and every generated
   occurrence with actual pre-optimization IR. Record retained, removed
   with justification, or unresolved, plus the shortest call path. A
   residual check or incomplete coverage fails the requested audit.
   A remaining entry sum fails a whole-function overflow audit even if
   the loop passes. Report loop counts separately. Never infer a
   whole-function guarantee from the loop.

## Evidence before promotion

| Earliest | Experiment | Reject or retain |
|---|---|---|
| 0.3 | Capture site identities, profile and consumed facts. Compare compiled and interpreted results with all contract modes | Changed provider, width, descriptor, or missing source edge invalidates dependent evidence. Unrelated private edits preserve independent goals |
| 0.4 | Lower the guarded loop, report entry and loop counts per kind, and trial a separately requested replayed rewrite on the supported fragment | Require zero residual loop checks for the demonstrated kinds before claiming success. Reject a missing clone, checked byte helper hidden behind a call, stale proof or wrong artifact digest |
| 0.5 | Repeat on a second byte operation under #202, with checked SIMD tail handling where available | Fail a strict goal on unknown inputs. Publish unsupported cases. Keep code generation checked if correspondence is incomplete |

Use runtime inputs to avoid folding the workload. Exercise exact fit, one
byte short, empty at the endpoint, first and last mismatch, non-ASCII
bytes, M plus one and a wrapped index mutant. Test a side-effecting index
that must run once before a panic. Check failure locations with the
interpreter. Compare unmodified and optimized builds for output, panic,
exit and cleanup. Time a representative tokenization corpus on a pinned
target. Publish compile time, proof time, object bytes, throughput and
post-LLVM branch counts separately from the pre-LLVM ledger. Current
pilot premises include a reflected 64-bit model. Re-establish them and
source correspondence before any broader claim under #211.

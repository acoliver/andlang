# RFC — Review informal intent when the implementation changes

Proposed in [#223](https://github.com/acoliver/andlang/issues/223). An optional
extension to [D028](../roadmap/formal-plan.md#26-protected-intent), for review
after 0.2. No syntax, policy or verification status changes in this RFC.

## Motivating edit

A maintainer records “Call subscribers only after releasing the registry lock”.
An agent moves notification into a loop under the lock. The public API and
postcondition stay identical. Which reviewer should revisit that sentence,
and what changed since they last read it?

Keith Ballinger described this use of fingerprinted comments and links to
Lean or TLA+ files in his LinkedIn announcement of **Eidic**. That account is
the inspiration. The dependency rules and review policy below are Andlang
proposals. No behavior was inferred from an Eidic implementation.

## Smallest experiment

Start with an opt-in package record, outside the executable grammar. This
illustrative record names a function and one explicitly watched helper.

```toml
[[intent]]
id = "notify-unlocked"
subject = "registry.notify"
text = "Call subscribers only after releasing the registry lock."
watch = ["registry.dispatch"]
artifacts = ["spec/Notify.tla"]
```

Resolve names in the compiler for the selected package and configuration.
Key records by package identity and stable ID. Report ambiguous names, duplicate
IDs, missing subjects or artifacts and paths outside the package as unresolved.
Resolve paths under the package root after following links. Never run an
artifact or fetch a URL. An artifact is optional. A link alone says nothing
about whether a model agrees with the implementation.

## Two comparisons

1. Reuse D028's resolved public claim identities for changes in **what** must
   hold, including referenced predicates, premises and policy. D028 still
   sees a weakening even if a reviewer accepts the comment.
2. For **what to reread**, fingerprint the text, resolved subject identity
   and typed body, watched bodies, target and feature choices, and sorted
   artifact identities and content digests. Use a versioned, length-delimited
   encoding. Preserve order of operations, call resolution, effects and
   cleanup. Omit spans and trivia. A changed proof of a fixed claim needs no
   D028 approval, though a watched proof file can still request a reread.

Show the exact dependency list. A change inside an unlisted callee with the
same resolved interface can escape this local comparison. Surface that
limit. Measure noise before offering any transitive mode. A fingerprint
schema change or missing comparison data requires review.

## Ownership and policy

The compiler emits facts. The build driver compares them against the protected
merge base or approved manifest and reports added, stale, removed, unresolved
and unchanged records. Show reasons per dependency, including scope changes.
For example, a machine-readable row could be

```json
{"id":"notify-unlocked","subject":"registry.notify","state":"stale","reasons":[{"kind":"body","declaration":"registry.dispatch"}]}
```

Local review is advisory by default. A protected policy can require review for
specific records in CI. Approval binds the old and new digests, configuration
and policy outside the proposed patch. Changing the record, its ID, baseline
or reviewer list in the same patch cannot silently approve it. A missing
baseline or unresolved required dependency must block such a protected check.
Keep review output out of the verification ledger, public ABI and runtime.
No proof search or generated application code is needed.

## Acceptance experiment

| Edit | Expected outcome |
| --- | --- |
| Reformat or move a declaration without changing its identity | Unchanged |
| Move dispatch across lock release or rebind a call | Stale with body reason |
| Change a watched helper or the bytes of the linked TLA+ model | Stale with the changed input |
| Edit an unrelated function | Unchanged |
| Remove an intent and add a differently named one | Removed and added |
| Drop a watch or change the sentence and regenerate local metadata | Stale, still requires independent review under protected policy |
| Replace a watched file with an escaping symlink | Unresolved |
| Reapprove an incorrect explanation | Reviewed, no proof credit |
| Replace a helper in a protected predicate with true | D028 reports a changed claim independently |

When a requirement becomes expressible, link its declaration and prove the
appropriate property. For the lock example, test a rule that the held-lock
set at every dispatch excludes this registry's lock, including indirect calls.
Keep the prose as rationale or explicitly retire it. Neither a current
fingerprint nor an approval proves that rule.

Before adopting syntax, run the lock example and one real compiler invariant.
Measure false alarms, missed changes and incremental cost. Decide whether
explicit watches suffice, and whether existing build metadata can own the
records. The compiler and build leads may amend, defer or reject this proposal.

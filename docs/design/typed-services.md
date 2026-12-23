# Typed service requirements and scoped test providers

Proposal [#212](https://github.com/acoliver/andlang/issues/212).
[Blood's filesystem example](https://blood-lang.org/bgrep) motivates
the experiment. Today an explicit trait parameter can select a fixed
clock. The question is whether the compiler can carry that dependency
through helpers, reject an undeclared host read and keep D022 sharing.

## Candidate syntax for review

This grammar is inactive. Read `Clock` and `Files` as ordinary traits
with methods `now(self) -> i64` and `read(self, path: str) -> Result<String, Error>`
respectively, subject to normal lifetime and return-origin rules.
For a first prototype restrict service methods to shared, synchronous
borrows. A file reader can return owned bytes where a view cannot escape.

```text
requirements = "needs" trait_path { "," trait_path }
binding      = "provide" trait_path "=" expression block
```

Place requirements after the return type, before contracts. Resolve
paths to trait identities. In this experiment `Clock.now()` denotes a
call on the required receiver. Reject ambiguous static or receiver calls.
Treat needs and provide as contextual only in the new positions. Check
parsing against existing identifiers before proposing activation.

```text
pub fn expired(deadline: i64) -> bool needs Clock {
    Clock.now() >= deadline
}

pub fn refresh(path: str, deadline: i64) -> Result<bool, Error>
    needs Clock, Files
{
    if !expired(deadline) { return Ok(false) }
    const data = Files.read(path)?
    Ok(!data.is_empty())
}

@test
fn refresh_at_deadline() {
    provide Clock = fixed_clock(1000) {
        provide Files = fixture_files() {
            assert(refresh("note", 1000).unwrap())
        }
    }
}
```

Use the existing Result and question-mark propagation rules. Prototype
with explicit trait arguments first. A proposal to activate syntax must
update both parsers, formatter, grammar corpus and diagnostics together.

## Two questions for the same call

* **What must be supplied?** Infer a set of required trait identities
  inside a checked component. At a public boundary declare an upper
  bound for participating APIs. A binding discharges its own requirement
  only inside its block. Reject missing services at a closed root and
  duplicate requirements after alias resolution. A smaller private
  requirement set leaves the published bound intact.
* **What can actually happen?** Track observable reads and writes,
  host operations, allocation, panic and blocking separately. Supplying
  a clock discharges a requirement but the real clock still reads time.
  A fake that also opens a socket still has that effect. Reject the
  socket in a closed test declaring only fixture access. A bound mutable
  global or foreign function cannot acquire purity through a wrapper.

Use the [effect analysis proposed for #135](goose.md) for both projections.
It is not implemented. Today the compiler checks only `unsafe` and `pure`
declarations at calls. Computing the transitive summaries comes first: the
closed-test guarantee and test reuse below depend on them.
Include argument and provider construction, all reachable trait targets,
callbacks, `?`, defer, drop and enabled executable contract expressions.
Propagate unions to a fixed point in recursive groups. A missing summary,
open call or unmodeled host edge contributes unknown. Legacy APIs remain
callable in ordinary code. Unknown defeats a closed effect guarantee and
test reuse. Report the shortest offending path, including generated edges.
Map [host operations](../roadmap/sparquic-platform.md) and
[allocation](../roadmap/sparquic-allocation.md) into that same record.

## Lowering, ownership and evidence

Evaluate the provider expression once in the enclosing environment. Bind
its value to an ordinary local and pass a scoped borrow to consuming
calls. The nearest explicit binding wins. Restore the outer binding on
every normal exit and on error propagation, with ordinary cleanup order.
Retain existing abort semantics. Forbid escaping provider-dependent views
and closures in the prototype. Diagnose a binding that would need itself
to construct its own provider. No global registry, thread-local override,
hidden heap object or runtime proof check.

Check each implementation against the trait's parameter modes, result
origins and declared effect ceiling. D023 verification must show every
admitted trait input is accepted and guarantees hold for each modeled
outcome, including writes and cleanup. Unknown or unproved obligations
remain visible. A test with fixed time provides no proof of the host
clock. Rebind D028 claims to the provider selected at link or load.
Keep ordinary compilation independent of proof search and replay.

## Schedule and rejection cases

| Earliest | Deliverable | Acceptance case |
|---|---|---|
| 0.3 | Separate signature requirements, ABI, effects and proof dependencies in D022 | A new public requirement invalidates readers. A private change preserving published bounds leaves unaffected clients intact. A hidden host call invalidates the provider's closed claim |
| 0.4 | Compare explicit, scoped and nested bindings on clock and filesystem paths across two packages | Test before, at and after a deadline, missing files, short reads, an early error and outer binding restoration. Reject escaping borrows, a hidden allocating drop, an unresolved callback and an invalid provider contract |
| 0.5 | Review syntax against measured costs and the [test runner proposal](https://github.com/acoliver/andlang-build/pull/73) | Swap only fixture bytes and then only the provider body. Rerun affected tests with unchanged callers. Require fresh execution for a live clock |
| 0.6+ | Review task capture and foreign adapters separately | Keep task propagation unavailable until lifetime, cancellation and cross-thread behavior are specified |

Compare one, two and 500 same-layout providers and repeated callers,
including two independent services. Count bodies, indirect calls, heap
allocations, object bytes, downstream rebuilds and cold/warm wall time.
Only specialize on the bindings a body actually consumes. Preserve D022
layout sharing in development and permit direct calls for known targets.
Reject a product of unrelated bindings, extra allocations, or a new
public Rust/C ABI parameter without explicit adapter review. If passing a
witness costs more than the explicit baseline, report it before promotion.

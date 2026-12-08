# Contract adequacy, resource obligations and whole-program requirements

**Adopted as D028, with the amendments in [the formal plan](../roadmap/formal-plan.md) section 2** (one grammar and no `.andf` files, replayed witnesses, duties as must-settle values, the delivery order of its section 3). **Extension to [D023](formal-verification.md).** [Issue 11](https://github.com/acoliver/andlang/issues/11) records the requirements. This document proposes implementation choices. Examples use mathematical notation and pseudocode. No new syntax, release matrix or compiler capability is implied. See the [annotated research corpus](contract-research.md) for sources A1–G8. The companion [protocol and refinement design](protocols.md) defines the common state model, interface, approval and conflict rules used below. Run the [19 contract queries](contract-examples.smt2) and [18 protocol queries](protocol-examples.smt2) separately.

## The guarantee we want

A maintainer should be able to ask which written requirements hold for a specific artifact, what the proof relied on, where the contract is inadequate, and what remains unknown. This applies to ordinary applications, the compiler itself and demanding mathematical or concurrent software. Authors may supply arbitrary checked lemmas when automation runs out. Support a complete argument across cooperating components, including failure and cleanup paths. Hard obligations must remain visible even when a backend cannot express or solve them.

Today §19 provides executable contracts, with implementation limits. §10 uses Result, Option and aborting panics. Ignoring Result currently warns. The Rocq ownership models prove properties of restricted languages. D023 already plans modular verification, exact replay, basic vacuity diagnostics, effects, containment and source-to-pre-optimization LLVM IR evidence. Its initial assurance profile is sequential. Extend the same semantics and artifact ledger. Preserve ordinary compilation speed and the existing gate. Track wider concurrent, progress, relational and artifact claims explicitly as outstanding work until proved.

### Three independent judgments

1. **Implementation correctness.** Does each body refine its published behavior on every admitted execution? Use D023 verification conditions and replay.
2. **Contract adequacy.** Does that behavior cover the required domain, distinguish required outcomes, constrain observable changes and expose outstanding responsibilities? Check the contract independently of one convenient body.
3. **Requirements satisfaction.** Do the contracts, their checked composition and the environment imply the independently stated system laws? Where summaries are too weak, show the gap even if the current body happens to work.

Report all three. A method may pass the first and fail the others. Distinguish missing evidence, a permissive specification and an actual executable violation. A negative model of a summary can be spurious for the body.

## 1. Define the question independently of the answer (A1–A6)

Keep a versioned requirement set outside the implementation, written using the same typed proof language. Each entry names its ID, prose intent, formal predicate or protocol, admissible domain, environmental assumptions, observable state/effects, required exits and progress, roots and artifact boundary. Include negative requirements and laws spanning calls. Trace prose without a formal predicate as unformalized. Bind proof goals to the resolved meanings of predicates and observers, including helpers and imported assumptions.

For example, Ledger.R1 requires no debit or fee on refusal. R2 requires one debit, one recipient credit and one fee credit for a successful transaction ID, with specified amounts and no duplicate posting after retry. R3 fixes the fee schedule separately. Prove these over the abstract ledger history using only published operations. Conservation alone allows crediting the wrong account. Test a charge-twice schedule that remains deterministic and conserves funds but violates R3.

The checker independently enumerates required goals from the reviewed requirements, types, control flow and profile. Changing a domain, abstraction, equality, failure policy, assumption, model body, reachable root or requested goal can change the theorem. Diff those changes against the protected base, even when the function signature is identical. New public roots need explicit classification. Reject dropped goals, changed proof scope and unapproved waivers in strict CI. A developer can edit requirements, but the same unreviewed patch cannot establish its own approval. Use an external branch policy or signed baseline and a pinned checker. Replay against the actual candidate sources and resolved dependencies. No untrusted tactic, cache entry, generated goal list or solver answer can approve itself.

A proof of true cannot discharge a different goal. A proof of a tautological requirement can be valid and inadequate. If every independent statement omits the intended property, no verifier can recover that intent in general.

## 2. Direct adequacy obligations (A2–A6, B1–B3)

Let D(i) describe the independently required inputs and legal initial states. P is the advertised precondition. S(i,o) relates entry to an observable outcome including tag, payload, final abstract state, resource transfers and relevant trace. Model environment choices explicitly and enforce who controls them. Fix the observation projection and equivalence in the requirement. Prevent a proof from replacing account equality with always-true equality.

| Check | Obligation or counterexample query |
|---|---|
| Inhabited, meaningful domain | Exhibit legal inputs, including required trigger classes. Prove D implies P. Check callers establish P. Check broader advertised P separately. |
| Defined expressions | Prove guards, executable predicates and snapshots safe where evaluated, with target widths and short circuit order. Reject circular or inconsistent assumptions. Proving general consistency may be out of reach. Expose residual axioms. |
| Cases | For each admitted input prove some guard holds. For partitions prove pairwise exclusion. For intentional overlap define conjunction or allowed choice and prove feasibility. Flag dead cases. |
| Feasible relation | For every admitted input some permitted outcome exists. A constructive witness suffices. A terminating verified implementation may supply existence, but cannot establish uniqueness by itself. |
| Deterministic result | Seek two outcomes satisfying S for the same input that differ under required observation. A checked impossibility proof establishes uniqueness. Return both models if feasible. |
| Permitted nondeterminism | Prove every allowed outcome meets the independent envelope. Require any mandatory availability or diversity separately. Distinguish environmental choice, implementation choice, scheduling and randomness. |
| Effects | Bound reads, writes, escapes, callbacks, transfers, waits and exceptional effects. Prove preservation outside the frame. A field restored on return may still have leaked through a callback or trace. |
| Termination and service | Prove descent, progress or a stated bound when required. Prove each required capability can succeed under its stated conditions. An always-error implementation must fail such a requirement. |
| Change compatibility | Old pre implies new pre. On the old domain every new behavior must satisfy the old guarantee, including effects, progress, errors and obligations. Compare abstract models through a checked mapping. Flag stronger assumptions. |

Existence per input is insufficient for reactive systems. A response cannot depend on a future request. Require a causal strategy or an implementation refinement proof against every allowed environment history. For randomized algorithms, a set of possible outputs says nothing about probabilities.

### Example with a recoverable error

A withdrawal takes unsigned balance B, amount W and fee F. The domain admits every representable triple. Write guards in mathematical integers. The executable implementation checks W > B before comparing F to B − W. This avoids overflow of the naive sum.

| Guard | Required result | Ledger effect of this operation |
|---|---|---|
| W = 0 | InvalidAmount | None |
| W > 0 and W + F > B | NSF | None |
| W > 0 and W + F ≤ B | Ok(B − W − F) | Exact postings specified by R2 when committed |

Distinguish the pure decision from committing under isolation. Verify snapshot provenance, currency, schedule and transaction identity at the adapter. A concurrent refusal promises no posting by this operation. Other withdrawals may still change the account. Never infer rollback from an Err tag.

A proposed diagnostic for a weakened success clause follows.

```
Ledger.withdraw    body proved    contract inadequate    R2 open
Input             balance 100, amount 20, fee 3
Required          Ok(77)
Permitted         Ok(0) and Ok(1)
Source            successful case constrains only the range
Scope             abstract contract witnesses, no execution claimed
```

For stateful APIs apply these checks to enabled events, reachable histories and composed machines. A public method bound to a transition inherits its cases, authority and frame. Compare claims under the same observers and distinguish infeasible intersections from disjoint branches and intentional choice. The [protocol rules](protocols.md) define the generated obligations and conflict triage.

## 3. Proof coverage and inadequacy diagnostics (B1–B3)

Tag assumptions, entry paths, operations, ghost/model definitions and goals with stable source IDs before lowering. Track dependencies of checked evidence back to those IDs. Solver cores can suggest gaps. Validate any claimed semantic defect independently. Keep runtime-safety coverage distinct from functional coverage. A fee read used to prove bounds can still be absent from the business law.

* Detect contradictory premises, dead antecedents, absent success cases, unused assumptions, tautologies, unobserved effects and unconstrained return components. Check branch feasibility independently of the implication being proved. Ask whether an outcome predicate excludes any otherwise allowed behavior.
* For required input influence, compare two legal inputs differing only in that field and ask whether the specified observations can or must change under the stated conditions. Use a requirement-specific relation for nondeterminism. An irrelevant parameter can be intentional.
* Report internal statements absent from relevant proofs. One sufficient proof may skip redundant facts or valid optimizations. Do not require every temporary to occur in the contract. Require a frame, protocol or trace for observable intermediate events such as writes, ownership changes and publication.
* A clause equivalent to fee > 0 over mathematical integers says nothing about a returned balance. The executable unsigned subtraction also needs a definedness proof. Highlight the missing link from input to observable output.
* For every requirement report evidence status, exact failed implication, source and call chain, counterexample or unresolved premise, assumptions, boundary, cache identity and suggested repair location. Separate proved, refuted, underconstrained, uncovered, vacuous, conditional, unknown, unsupported and tool failure. Show intentionally excluded goals. Never call timeout a defect or a pass. Fail strict CI on missing required evidence. Report advisory dependency gaps separately from demonstrated violations.

## 4. Calls, errors and outstanding duties (C1–C4)

At each call establish the callee precondition, import its checked summary, split on reachable exits and carry post-state and duties into the caller. Preserve D023 framing, cleanup order and alias rules. A foreign summary without proof introduces a named premise visible to every dependent result. Validate provider identity on linking. Never assume unspecified effects empty.

Each reachable case needs one of the following dispositions.

* Handle locally and prove the enclosing guarantee.
* Propagate via Result, Option or a modeled exceptional exit with its effects and outstanding duties.
* Translate to a coarser public outcome and prove the mapping preserves every required distinction and state predicate.
* Prove the case unreachable, including the failing edge of unwrap.
* Deliberately ignore a value only after proving no required effect, recovery or duty is lost.

This is stronger than catch-or-declare. A catch that swallows an unknown commit fails a no-debit-on-error requirement. A library may hide private driver errors after restoring its published invariant. Ordinary Result errors are normal returns. Keep contained panic, abort, cancellation, divergence and process failure separate. Current abort skips destructors. A no-leak claim spanning abort needs proof abort cannot occur or a separately proved recovery protocol.

### Worked example with one lease identity

Represent each successful acquisition by a fresh identity (pool, slot, generation) and a linear duty to settle that lease. Link the ghost identity to the actual driver handle, slot and generation through a representation invariant. Only verified transition rules mint or consume a duty. A borrow never duplicates it. Moves transfer it through fields, containers, closures and package boundaries. Joins retain path-dependent owners. No forgetting, arbitrary ghost deletion, silent escape, stale generation or duplicate release.

```text
process(request) promises no outstanding lease on every covered return
  acquire
    Timeout / Unavailable   prove no lease acquired, return mapped error
    Ok(h)                   receive duty d(h)
  query(h)
    Ok(value)               settle h before returning value
    Err(e)                  settle h before returning mapped error
  settle(h)
    reset confirmed         restore reusable slot, consume d(h)
    reset failed            retire and prove disposal and capacity policy
    disposal uncertain      transfer to verified recovery owner if allowed
                            otherwise the no-outstanding-duty proof fails
```

A returned lease transfers exactly the same identity and duty into the result summary. A caller promising zero escapes must now settle it. A destructor counts only if its actual invocation, effects, failure paths and postcondition are proved. Propagating an error with ? runs the modeled normal cleanup path. A missing release on that path leaves a concrete proof goal at the return. Check partial acquisition failure inside the provider too.

Prove by induction over transitions that each outstanding identity has exactly one accountable owner until verified settlement. At a closed root require the outstanding set for this operation to be empty on all covered exits. This excludes lost and double-returned leases there. A transfer to a recovery queue proves accountability only. Separately prove eventual drain, bounded pool capacity and physical disposal if required. A pool can intentionally keep sockets open. Returning lease capacity and closing a socket are different claims.

Lost commit acknowledgement is independent of connection disposal. Preserve an UnknownCommit(transaction_id) outcome or resolve using a proved reconciliation protocol. Test that a blind retry cannot double-post. Include poisoning, nested failures, cancellation during cleanup and timeout after partial acquisition.

## 4a. Calling C and exposing the limit of a proof (F1–F2)

Declare the foreign contract once on the binding or in an adjacent reviewed specification for third-party headers. Keep the existing [§12 ABI and unsafe rules](../spec/full/12-unsafe-ffi.md). A normal call can read `const value = unsafe { c_call() }`. The unsafe marker authorizes the operation under language rules. It supplies zero proof evidence. The same verification discipline applies to @safe declarations, imported headers, function pointers, callbacks, assembly, system calls and Rust adapters.

Use per-symbol, per-property records. Here is an illustrative interface description, independent of final syntax.

```text
foreign libX.c_call(out)
  caller proves       aligned writable exclusive out slot, correct ABI and lifetime
  provider promises   initializes out on specified exits, no retained alias
  allowed writes      out and named driver state
  outcomes            status, initialized fields, ownership and cleanup per case
  interference        callbacks, locks, waits, threads and reentry
  extraordinary exits blocking, abort, unwind or nonlocal transfer policy
  evidence            property -> checked theorem or named external premise
  binding             target, ABI, configuration, symbol and resolved provider identity
```

Give ordinary callers a typed wrapper. Validate representable facts such as lengths and integer tags before constructing restricted Andlang values. A post-call pointer check cannot establish provenance, absence of prior corruption, future non-retention or thread safety. Check ABI representations before any potentially invalid typed load. Track effects even when the return value is discarded. Prove callback obligations in the reverse direction, including handle lifetime, thread affinity and panic containment.

For each imported property choose one route.

1. **Prove.** Connect independent C evidence to the same pre/post, memory and concurrency models through a checked bridge. Bind the theorem to the exact provider at the claimed artifact boundary. A source proof alone leaves its compiler and loader path explicit.
2. **Assume explicitly.** Record premise ID, reason, scope and provider/version. A project may permit a conditional build. Every dependent theorem retains its transitive premise list even behind a safe wrapper. Approval changes policy, never the evidence classification.
3. **Establish locally or isolate.** Reject invalid outputs before use. For arbitrary in-process corruption, cross a separately enforced isolation boundary and model its protocol, failures and authority. Record remaining OS or sandbox assumptions.
4. **Leave open.** Missing effects cannot default to purity, termination, no callbacks, no leaks or memory preservation. Without even a credible memory boundary a reachable in-process call can invalidate the whole subsequent argument. Fail any stronger required claim. Independent modules and proved unreachable calls can retain their results.

Publish separate outcomes for caller safety, adapter correctness and provider implementation. For example, a strict report might say `wrapper handles every declared outcome: proved under SQLite.Open and SQLite.Close`, `driver memory safety: assumed`, `deadlock freedom: unsupported, driver waits unknown`. Show the shortest dependency path to each premise. Recheck provider compatibility after link and at load or explicitly trust the loader. Reject silent symbol substitution, stale evidence, unbounded function pointer targets and undocumented nonlocal exits for affected guarantees.

**SQLite acceptance case.** A failed sqlite3_open can leave a live non-null handle. The adapter owns a close duty whenever a handle is returned, even if it immediately maps the status to Err. It can copy diagnostic information while the handle lives, then settle or explicitly transfer responsibility. A null output carries no handle duty. On success pass the duty in an owning wrapper. Track children such as statements, BLOBs and backups. SQLITE_BUSY from sqlite3_close leaves responsibility with the caller. Successful sqlite3_close_v2 can defer physical destruction. Require a separate argument for final child cleanup. Reject a wrapper returning Err before settling a partial handle, losing the pointer on busy, or declaring immediate destruction after deferred close. Also accept a wrapper proving these paths impossible from stronger checked invariants.

## 5. Caller-driven mathematical obligations (E1–E5)

Suppose a consumer requires Prime(p). A provider promises only 10 ≤ p ≤ 20. At the call the verifier must establish, for every output permitted by the imported summary,

```text
caller path facts AND provider guarantee  implies  Prime(p)
```

10 refutes the implication. Report the consumer requirement, the provider line and the permitted composite. This establishes inadequate evidence even if the current provider happens to always return 13. Strengthen the provider with checked evidence, verify a validator on the success path, require a value carrying a checked witness, or propagate failure. A private proof using the body must track that body dependency and cannot silently generalize to interchangeable providers.

Tie a certificate to the exact value and prove the checker sound. A probabilistic probable-prime test needs a probability claim unless the admitted domain and algorithm justify certainty. A loop that retries until success owes a separate termination or distributional argument. A constant 11 passes primality. It fails a separately specified distribution requirement. If the consumer drops Prime, the independent requirement or protected regression check must catch it. If nobody ever specified primality, say exactly which weaker property was proved.

### General capability for full proofs

Support complete proofs of selected real algorithms and their applications. Permit mathematical models, induction, recursive lemmas, algebraic libraries, representation refinement, relational claims over multiple executions, traces, quantified environments, probabilistic semantics and explicit quantitative assumptions. Connect the actual implementation, errors and resource behavior to those models. Provide typed interfaces for external evidence. Translate or reconstruct exact statements and replay under D023. A citation, unchecked bridge, mismatched parameter or externally asserted theorem remains conditional. Keep a proof path available when SMT automation is incomplete. Report missing expressiveness as a product gap.

Elliptic-curve encryption is one example. Standard curves usually fix their field parameters. Random private scalars generally do not require primality. The example above concerns a consumer that genuinely requires a prime.

For any selected encryption example distinguish algorithm conformance, valid-input recovery, malformed-input behavior, entropy failure, key/nonce lifecycle, buffer safety, cleanup and secret-dependent observations. Prove the requested security statement against an explicit adversary and randomness distribution with named hardness assumptions and bounds. Correct round trips also hold for an identity transform. A deterministic test vector establishes neither secrecy nor random sampling. A functional proof can preserve results while a compiler changes timing or removes a wipe. For such claims carry the leakage or erasure argument through the actual optimized artifact and named machine model, or mark the stronger claim open. No scheme is prescribed.

Apply the same facilities to non-cryptographic examples such as a randomized sampler, parser equivalence, ledger conservation and scheduling. Complete means every requested obligation on the declared domain and artifact has matching evidence. Publish what remains assumed or excluded. A narrower theorem cannot satisfy a broader request by changing the label.

## 6. Data races, protocol races and deadlocks (D1–D5)

Extend the semantics with a stated memory model, interleavings, synchronization, blocking and observable histories. Carry permissions, invariant ownership, ordering, effects and progress assumptions across interfaces. Cover callbacks, destructors, cancellation, async suspension, FFI and externally acquired locks when reachable. Exclude or report unsupported constructs explicitly. Prove correspondence to the relevant backend concurrency semantics. The sequential D023 theorem alone cannot discharge this.

| Required capability | Proposed sufficient proof | Distinguishing failure |
|---|---|---|
| Data-race freedom | Every conflicting access is excluded by permissions or ordered by the modeled synchronization rules. Verify safe wrappers, aliasing, publication and atomic orders. | Unsynchronized shared write or unproved foreign alias. |
| Logical race freedom for a stated property | Prove a history invariant or linearizability against the required atomic transition under all admitted interleavings. Include identities, retries, ABA and failure. | Two workers observe free under separate locks, then both grant the same generation. |
| Deadlock freedom for ordered blocking locks | Track held locks and possible acquisitions transitively. Require strict rank increase for every potentially blocking acquisition relative to **all** held locks. Include dynamic identities and reject possible same-lock reentry for nonrecursive locks. | A→B plus B→A defeats this certificate. It does not alone prove a reachable deadlock. |
| Mixed waits where supported | Track who owes progress and impose a well-founded wait relation for blocking sends, receives, joins, condition signals and finite-capacity pools. Include release/reacquire and full queues. | Parent holds a lock needed by a child it joins. Two workers each hold one of two leases while waiting for another. |
| Liveness when requested | Prove eventual discharge or service with explicit scheduler fairness, finite work, environmental response and crash/recovery premises. | A thread spins forever with no lock cycle. |

For the lock theorem, a circular wait would imply r₁ < r₂ < … < r₁, impossible in a strict order. This covers cycles entirely represented by the proved edges. Infer constraints and show the smallest useful conflicting path with call sites. Support alternate proofs for try-lock, all-at-once protocols and mutually exclusive paths. Distinguish an unorderable abstraction from a feasible execution witness. An unmodeled DB lock invalidates a whole-system guarantee. Bounded schedule exploration can aid diagnosis. Record its bound.

For the lease pool, prove acquisition behaves as one atomic removal from the free set, creates one duty for a fresh generation, and publishes initialized state. Prove cancellation before that transition creates no duty and cancellation afterwards runs settlement or transfers recovery. Then prove distinct successful outstanding acquisitions cannot own the same slot. Check conflicting worker claims independently of memory safety. Deadlock freedom alone implies neither fairness nor bounded latency.

## 7. Implementation, cost and acceptance

Publish abstract protocols and contract statements through the existing .andi projections. Resolve evidence separately for the selected provider. Follow the [authorship and approval rules](protocols.md) for inline contracts or separate modules of ghost items (D028: one grammar, no `.andf` file type). Keep a single authoritative declaration for each promise.

Reuse D023 typed clauses before runtime lowering, the checked core, verification condition generator, independent replay, interface projections and artifact binding. Extend the logical IR with guarded outcomes, observations, traces, duties, history and relational goals. Keep these separate from executable contracts. Preserve source IDs through elaboration and generated cleanup. Add a requirement manifest to the build graph with explicit roots, claims and protected policy. Export checked summaries and proof dependencies through package interfaces. Avoid global inlining. A caller using an unchanged summary may reuse its proof once the replacement provider establishes that same summary.

Run verification explicitly after successful build, at the end of an agent task or as a CI gate. A project can require full evidence to merge while edit builds run no solver. Keep mandatory type and safety checks on. Separate scheduling for discovery, replay and artifact certification. No mutation testing or per-mutant rebuilds. No requirement to run expensive searches on every edit.

| Cached work | Invalidate on relevant change |
|---|---|
| Domain, cases, uniqueness, semantic differences | Requirement, observations, logical models, contract, target semantics or comparison baseline |
| Body, effects, protocol, cleanup | Body, generated control flow, used summaries, resolved dependencies including negative lookups |
| Coverage | Exact proof dependencies and source mapping |
| Composition | Changed assumptions, linked providers, histories, interference, call/wait dependencies or roots |
| Artifact and approval | Actual resolved program, lowering, target, exact artifact and protected policy |

Bind every cache entry to its judgment, semantics and checker versions. Include witness dependencies when feasibility uses an implementation. Check cycles as a group with justified induction. Budget search separately from replay. Share checked objects across worktrees. Unknown remains open after budget exhaustion. A failed build can skip downstream jobs but cannot produce a passing verification status. Reject stale evidence, deleted goals and changes to the checker or trusted base without approval. Publish machine-readable findings for agents and short source-linked explanations for people.

### Proposed delivery order

1. Before freezing proof IR and interfaces, specify outcome algebra, abstract observations, origin IDs, duties, assumption boundaries, cross-call histories and protected requirement identities. Keep current bootstrap and ownership work moving.
2. Alongside D023 verification previews, implement case checks, adequacy diagnostics, replayable witnesses, refinement and proof dependencies. Exercise real lexer and buffer contracts. Check permits-empty-pattern, bounds, returned truth value, unchanged bytes and progress separately. A lexer always returning false must fail a positive match law.
3. Demonstrate cross-package requirements, error translation, checked cleanup and the lease protocol. Require an actual adapter proof or explicit external assumptions. Exercise the self-hosted compiler and standard library. Publish coverage alongside D023 gates.
4. Deliver compositional concurrent safety, ordered deadlock proofs, then richer wait and progress reasoning. Exercise a shared pool or job queue with adversarial histories. In parallel extend mathematical and relational support through a whole application with a substantive independent theorem. No mandatory ECC target.
5. Publish a milestone and target matrix for review. These capabilities are requirements. Timing, syntax, backend and breadth per release remain decisions. Do not silently defer an unsupported claim by dropping its obligation.

### Acceptance evidence

Run positives and deliberate negative fixtures for every row above. Include a forged proof of true, a swapped certificate, a changed ghost observer, a newly trusted foreign summary, an excluded domain case, a discarded error, a stale lease, a cleanup failure, a hidden wait, a starvation trace and an implementation whose returns are correct while its observable trace violates policy. Distinguish actual execution, abstract witness, unsupported model and timeout in assertions. Assert CI fails for each missing required proof. Also accept intentional nondeterminism, equivalent representation changes, safe abstraction of errors and a different valid proof with different dependency coverage.

Measure cold, warm, no-op, three-line private edit, contract edit, changed provider, missed invalidation and 20-worktree runs under the existing build gates. Report ordinary build impact separately, wall time, p50/p95/worst verification latency, CPU, peak memory, storage, cache reuse, replay cost and unknown rate. Compare coverage on/off. Reuse unchanged independent goals. A cached success for changed semantics is a correctness failure. Set budgets from measurements under #2–4 and #18, and show which expensive obligations dominate.

### Running the small examples

Run `z3 docs/design/contract-examples.smt2`. Each query states the expected result. The file uses mathematical integers, explicit machine bounds and small abstract transitions. It demonstrates failures and sufficient conditions, including the difference between a witness of inadequacy and order constraints that cannot be satisfied. It does not implement Andlang verification, independently replay proofs, establish real driver behavior or prove general concurrent safety.

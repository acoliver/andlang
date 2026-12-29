# Protocols, refinement and contract ownership

**Adopted as D028, with the amendments in [the formal plan](../roadmap/formal-plan.md) section 2: the formal modules of section 4 are ordinary `.and` modules of ghost items, not a second file type.** Design for [#11](https://github.com/acoliver/andlang/issues/11). This defines the stateful part of [contract adequacy](contract-adequacy.md) using [D023](formal-verification.md) and the existing [package projections](build-architecture.md). The capability is required. Spelling, file suffixes and staging are proposed. Examples are design notation. The compiler does not implement them today.

## What belongs in the language

Provide one typed logic with two convenient ways to write a specification. A local function can use §19 clauses. A family of operations sharing state can define a symbolic transition system, called a protocol here. A single operation denotes a relation between entry and observable outcomes. A protocol constrains whole histories, including interference and progress. Lower both to the same checked definitions. Do not generate a second, independently editable copy of each transition as a method contract.

| Term | Meaning | Example |
|---|---|---|
| Requirement | An independently chosen property the software must deliver | Two clients never simultaneously hold a valid lease on one slot |
| Contract | The assumptions, permitted effects, outcomes and obligations visible at a boundary | A successful acquisition returns sole authority over a fresh lease |
| Protocol | Initial states, permitted transitions, observations and laws across operations | Acquire, use, release, retire, recover |
| Refinement | A more concrete system implements the behavior allowed by a more abstract one, preserving the requested service and progress | A locked free list implements the lease protocol |
| Proof obligation | A precise proposition the checker derives and requires evidence for | Removing a free slot preserves uniqueness |
| Proof | Checkable evidence for that exact proposition under named premises | Induction using the free-list representation invariant and the lock rule |
| Proof hint | An aid to finding evidence, itself subject to checking | A loop invariant, witness or intermediate assertion |

A contract can be the goal of one proof and a premise of another. A caller may reason conditionally from the declared interface during parallel development. A closed build needs matching provider evidence for every relied-on guarantee. Keep the difference visible even when runtime checks pass.

## Research decisions

See [G1–G8 in the corpus](contract-research.md). Use Event-B style generated obligations for initialization, feasibility, preservation and refinement. Add explicit availability checks because safety refinement alone can remove useful behavior. Use SPARK's distinction between abstract package state and its private representation. Keep proofs behind exported statements as in Dafny's modular reasoning. Use IronFleet's separation of system, protocol and implementation. Use IronSync and Verus to distribute ownership of a shared abstract machine across callers. Apply interface compatibility at composition and check temporal claims separately. None of these sources mandates a file extension.

A plain enum cannot express an unbounded set of outstanding IDs or the obligations held by different threads. A whole-program state graph does not scale to general software. Work symbolically over parameters and collections, with induction over reachable histories. Enumerate finite states only as an optimization or explicitly bounded diagnostic. A transition need not correspond one-to-one with a function or a line of code.

## 1. Semantic core

A protocol has typed parameters, instance identity, abstract state, initial predicate, inputs controlled by callers, environmental observations, outputs, transition relation, frame, invariants, terminal conditions and optional progress laws. Distinguish forbidden calls, legal refusals and blocking. Distinguish stable public states from internal steps. State who chooses each alternative. Every transition describes its event, guard, emitted outcome, changes, permissions consumed or created, outstanding duties and waits. Require explicit unchanged state or a checked frame. A missing edge never means arbitrary behavior.

Use mathematical types for models. Prove the relation to fixed-width values, including exhaustion and wraparound. Provide refined value predicates such as Prime or ValidIndex with checked construction, preservation under mutation and witnesses for inhabited types where needed. Avoid treating a predicate on mutable data as permanent across an interfering call. Inferred facts can be shortened when their supporting permission ends. Separate executable validators from proof-only predicates. Erase ghost evidence only after establishing noninterference with runtime behavior.

Support state predicates, labeled old states, case splits, calculation chains, induction and checked recursive lemmas. Support histories, temporal properties such as always, eventually and response, and coinductive reasoning about ongoing services where needed. Define timeouts against an explicit clock. A limit on proof search establishes no runtime bound.

### Example. One reusable slot

This minimal public machine describes an already initialized local slot. Acquisition is nonblocking and deterministic. It has no hidden driver failure. A real driver needs the extra states below. Mathematical generation numbers require an implementation argument against reuse.

```text
protocol Slot(id)
  state generation g in Nat, owner in None | Client
  initial g = 0 and owner = None
  invariant outstanding(id) = {} if owner = None
            else outstanding(id) = {(g, owner)}

  try_acquire(c)                         allowed for every client
    owner = None -> Ok(Lease(id,g+1)), set g := g+1, owner := c
                    issue duty and exclusive use permission to c for (id,g+1)
    owner != None -> Busy, unchanged

  release(c, lease)                      requires matching live authority
    -> Done, consume permission and settle duty, clear owner, preserve g

  law exclusive                          at most one usable lease per slot
  law available                          free at atomic decision implies grant
```

All right-hand sides use pre-state values. The issue and settle actions update the outstanding set. Other unmentioned fields are explicitly framed by this example’s convention. Only the verifier's checked transitions may issue or consume authority. A lease is tied to the instance, generation and current holder. Possessing the integer pair conveys no authority. This example has no transfer operation, so the holder cannot change implicitly. A transferable version adds a checked handoff that moves the same duty and revokes the old holder. If a public API accepts arbitrary IDs, replace the restricted release precondition with exhaustive invalid/stale outcomes. Do not hide hostile input behind a precondition.

An implementation might store a generation counter, free-list membership and a mutex. Prove that the concrete free list corresponds to available abstract slots, that every live handle maps to its unique authority, and that a successful grant removes the slot and issues the matching handle in one abstract step. Prove that a stale release cannot free a later generation. If the concrete counter can wrap, change the representation, prove a bound, or specify and handle exhaustion in the public machine. Silently returning Busy on wrap violates availability.

### Composition with a driver

Keep slot capacity, native handle lifetime and transaction outcome as separate interacting machines. A single enum combining every possibility is both unwieldy and easy to get wrong. Map synchronized events and identities between machines, hide only unobservable internal actions and prove the resulting product respects each assumption.

| Driver observation | Outstanding responsibility | Consequence for refinement |
|---|---|---|
| Open fails with a live handle | Dispose or transfer to a verified recovery owner | Public error promising no residual duty requires settlement first or an explicit internal owner consistent with that promise |
| Commit acknowledgement lost | Reconcile by transaction ID | Closing the handle cannot settle the posting outcome |
| Close returns busy | Handle remains live | Keep duty and authority for cleanup. Do not mark the slot reusable without proving the restoration rule |
| Deferred destruction accepted | Child handles still control reclamation | Require eventual child cleanup for physical release |

The simple Slot cannot honestly implement all these outcomes on its own. Either prove the driver is hidden behind a service meeting Slot, or enrich the public contract. The composition checker must reject a provider that can emit UnknownCommit when the consumer assumes every error means no debit.

## 2. Check the machine independently of the code

Generate source-located goals for the following. Replay evidence under D023. Report the smallest useful set of related clauses and a witness trace when available. Include both declaration sites across packages.

| Question | Check and diagnosis |
|---|---|
| Can the protocol start? | Exhibit legal initial states for required parameters and prove initialization implies invariants. Reject contradictory initialization. |
| Does it cover required calls? | On the independent domain prove each required input has enabled behavior, justified blocking or a specified refusal. Check reachable state/input pairs. A missing Busy branch is a hole. |
| Is each enabled case feasible? | Exhibit a successor satisfying all simultaneous promises, frames and invariants. An enabled branch requiring both ownership transfer and preservation of the old owner can be impossible. |
| Are overlapping rules compatible? | For a partition require exclusion. For simultaneous guarantees require a common successor. For permitted alternatives require explicit choice and controller. Never silently apply first-match priority. |
| Are outcomes adequately constrained? | Seek two observably unequal permitted successors of the same state and input under fixed relevant choices. For intentional nondeterminism prove every alternative respects the envelope and separately prove required service. Check trace properties even when final states agree. |
| Are invariants and duties preserved? | Prove every step preserves the invariant and conserves identified rights and duties modulo checked creation, settlement and transfer. A write outside the frame is a conflict. |
| Is success vacuous? | Check triggers, reachable success and required examples. Distinguish unreachable code from a state merely admitted by an overapproximate invariant. A missing reachability proof is unknown. |
| Can a required service stop making progress? | Detect nonterminal stuck states, blocking cycles and closed regions without required progress under declared fairness. A permitted idle state is different from an outstanding request that can never finish. |
| Can the components coexist? | Check every reachable emission is accepted or handled by the peer, shared invariants agree, requirements are jointly realizable and no actor must predict a future environment choice. Analyze circular assumptions together. |

### What a conflicting proof means

Two sound proofs cannot derive P and its negation under the same satisfiable premises and interpretation. Normalize subject, entry and exit states, quantification, reachability, assumptions, target and artifact before comparing. Equal names do not guarantee equal propositions. Export separate theorem IDs for safety, adequacy, refinement and progress so a proof of one cannot be substituted for another. Two valid proofs with different strategies are harmless. Distinct branches can legitimately establish opposite facts.

1. For simultaneous obligations seek a reachable overlap of contexts and check whether their consequences can jointly hold. For cross-revision comparison check substitution in the right direction. For protocols include allowed inputs, observable histories, waits and progress.
2. If the overlap is impossible, distinguish intentional disjointness from vacuity. If required predicates conflict, show a witness input and incompatible clauses. If an invariant admits the input but reachability is open, label it an abstract candidate. Do not elevate an unsat core or a failed induction attempt into a concrete bug.
3. If two accepted derivations really contradict each other, quarantine the dependent claims and replay from clean inputs. Audit assumptions, imported axioms, model translations, artifact identities and the checker. If satisfiability and contradiction both replay in the same logic, treat this as a soundness incident and fail closed.
4. Report missing required evidence separately from refutation. General reachability, logical consistency and semantic equivalence cannot always be decided. Bound search, expose unknowns and permit stronger evidence.

Example diagnostics for different faulty versions of Slot:

```text
HOLE         Slot.try_acquire, reachable Held after acquire(A). No outcome for B.
CONFLICT     Free at g=0, acquire(A). Rule 1 requires owner'=A, frame requires owner'=None.
WEAK         Success admits both g'=1 and g'=2. Neither uniqueness nor exact increment follows.
REFUTED      Old handle 1 clears current lease 2 after release and reacquire. Trace attached.
CONDITIONAL  No physical leak relies on foreign close and eventual child cleanup.
UNKNOWN      Wait cycle admitted by abstraction. Reachability in linked driver unresolved.
```

## 3. Prove the implementation refines the model

Define a simulation relation R(concrete, abstract) with a representation invariant. Check initial correspondence. For every admitted concrete execution step preserve R through matching abstract events, or an invisible internal step. Preserve observations including returns, callbacks, transient publications, errors, cleanup and any requested leakage trace. Support a sequence of abstract events where the operation exposes intermediate effects. A private sequence can implement an atomic operation only with an argument that observers see an allowed history.

For concurrency, connect verified permissions to the actual synchronization and memory model. Split model authority into checked proof tokens for disjoint participants. Require the relevant fragments for each update, enforce agreement when combining and prevent fabrication, duplication of exclusive rights and silent loss of mandatory duties. A read permission may be shareable. Prove the ghost bookkeeping agrees with concrete ownership. Produce ordinary call pre/post and frame obligations from the declared transition. Expose evidence at an atomic update or a proved history relation. Allow auxiliary history, backward reasoning or justified prophecy where forward simulation is insufficient. No proof-only choice may control execution.

Check service separately. Internal steps that leave the abstract state unchanged are called stuttering. An infinite internal retry can preserve every safety invariant while violating availability. Require convergence, a ranking argument or temporal progress under named fairness when demanded. For concurrent acquisition, define availability at the atomic decision. Fair service across repeated requests needs a separate law. Match only the specified observations. A hidden debit visible to a callback cannot be dismissed as stuttering.

Keep three links independently inspectable. System requirements follow from the composed protocol, concrete code refines that protocol, and lowering preserves the claimed observations through the chosen artifact boundary. Also recheck each public protocol against its prior approved version. Use the same logic for an ordinary pure contract without requiring a machine declaration.

## 4. One source of truth, several audiences

Public contracts are part of the package interface. Authorship, visibility, trust and evidence are separate decisions. The following layout keeps the existing rule that a .and file declares a runtime module.

| Location | Author and contents | Who reads it |
|---|---|---|
| `src/pool.and` | Implementation. Small inline contracts, local invariants, proof hints and a binding to a named protocol operation when useful | Developers, agents and compiler |
| `spec/pool.and` | Optional authored formal module (ghost items only). Public protocol, abstract types, contract cases, laws and permitted assumptions | Reviewers, compiler and verifier |
| `proof/pool.and` | Optional separate formal module (ghost items only). Private representation relation, derived lemmas, history and refinement arguments | Implementers and verifier |
| Generated `.andi` | Canonical exported semantic, ABI, code and proof projections with independently hashed dependencies | Tools and downstream packages |
| Evidence store | Content-addressed proofs, assumption manifests, replay results, diagnostics and traces bound to statement, provider and artifact | Verifier, CI and auditors |

Both formal roles are ordinary modules of `ghost` and `proof` items in the one grammar and type system (D028: there is no separate `.andf` file type; a module of only such items generates no code). The directories are conventions. Support entirely inline use for small packages. A source contract can be protected inline too. Separate files make a read-only agent workspace and targeted review easier. A single declaration owns each clause. Extra implementation assertions generate goals and cannot override public cases, narrow the domain or silently become caller premises. Check any extra published promise for compatibility. Invariant obligations on internal loops can change without editing the required behavior.

### Example attachment, illustrative syntax

```text
spec/pool.and
  public protocol Slot ...                         // definition above
  public contract Acquire = Slot.try_acquire

src/pool.and
  import contract self.spec.pool.Acquire
  pub fn try_acquire(mut self, c: Client) -> Result[Lease, Busy]
      implements Acquire(self.id, c)
  { ... }

proof/pool.and
  refine self.pool.try_acquire implements self.spec.pool.Acquire
      via represents_slot
  ... private invariant, correspondence proof and lemmas ...
```

The implementation attachment binds the public signature. The refinement declaration supplies evidence for that binding. Reject detached, ambiguous, stale or multiply authoritative bindings. Resolve both against stable declaration identities and checked type arguments. Runtime clauses retain §19 semantics regardless of file location. Importing a proof-only law must never add a runtime branch. Conversely, moving an executable check to a separate source file must never erase it. Check public runtime clauses in the ordinary frontend. Proof-only bodies can be loaded on demand. Type or ownership facts needed for ordinary code must have a sound mandatory check, a runtime validation preserving safety or remain unavailable until checked. Ordinary unchecked contracts cannot authorize unsafe optimizations.

Use explicit typed imports and a driver-supplied file set, consistent with §9 and D022. This provides the useful part of includes with lexical scope, names, visibility and source locations. No textual splicing, implicit directory scan or duplicate priority rules. Define separate formal namespaces. Resolve declared formal roots from the package manifest or explicit attachments and reject unbound required roots even when a candidate removes its import. Track conditional compilation, negative lookups, generated inputs and re-exports. Reject unauthorized import cycles. Justify mutually recursive proof groups with checked induction or guarded coinduction.

### Precisely what a consumer gets

Export a typed abstract view: constrained types, required predicates, externally meaningful states, transitions, guards, outcomes, observations, effects, transfer and wait summaries, progress premises, public laws and stable identities. Include the logical definitions or checked opaque elimination rules clients actually need. Report insufficient public facts at the call site. Never export private fields just to complete a client proof. If a client deliberately relies on a revealed body, record that dependency.

Store the statement and assumption identities in the proof projection. Resolve provider evidence through a separate binding record keyed by statement, provider implementation, dependencies, target, profile and exact claimed boundary. A consumer can inspect declared, proved, conditional, stale or open status and drill into the transitive premises. A bare interface bit cannot certify a provider. Final verification must validate every binding, including dynamically loaded providers or an explicit loader premise. Changing proof tactics alone should not churn public hashes. A new implementation owing the same theorem needs fresh provider evidence. Clients that used only that theorem can reuse their derivations after the binding is checked.

Add a human-readable interface view and targeted machine-readable queries by operation or requirement. Show the effective contract, reachable public states, outstanding duties, assumptions, proof status, failed implications and links to exact definitions. An agent can load just that slice instead of the whole package or replay bundle. Include stable IDs and both sides of conflicts. Diagrams are derived views and have no authority.

## 5. Protect intent across agent edits

Support a separate approval policy without requiring a second copy of the specification.

1. Derive the required root set from a protected base or signed manifest outside the candidate's authority. Bind approvals to the resolved claim, scope, provider policy and target. Changes to intent require separately authorized review. Never trust a candidate-supplied lockfile, approval script, checker or status report by itself.
2. Give implementation agents read-only access to protected files when the host permits. For a hard write boundary use isolated credentials or a read-only mount enforced outside the agent. An editable checkout and file mode alone cannot prevent rewriting. Protected CI still checks the merge result. Path ownership can route review, but cannot protect an inline clause or an imported predicate by itself.
3. Resolve and compare the entire semantic dependency closure. Include domain, observations, equivalence, state definitions, units, transition guards, failure and fairness assumptions, model helpers, dependencies, feature selection, generated sources, foreign evidence and proof policy. Reject symlink/path substitution and ambiguous resolution. Detect replacing Prime with true in an unlocked helper or changing the observation to hide failed transfers.
4. Allow unrestricted changes to implementations and derivations subject to replay. Reprove helper lemmas. Do not allow new axioms, unchecked reveals, weakened refinement relations, partial proofs or changed judgment kinds to gain credit. A changed private simulation is fine when it still proves the fixed external observations.
5. A source lock may require exact content. A semantic policy can ignore formatting and allow independently checked equivalent rewrites or compatible strengthening if explicitly authorized. Compare against the old required domain and service. Stronger caller obligations and weaker provider duties require review. Unknown comparison remains open. Proof of compatibility cannot authorize an unrelated policy change.
6. For legitimate requirement changes show old and new laws, counterexamples, affected callers, altered trust and lost guarantees. Require separate approval of that exact change under the protected policy. Preserve old evidence for audit. Without an independent approval channel report that protection is self-asserted.

An agent can propose a better contract as a distinct change. No extra approval is required simply for finding a different proof. No system can detect intent omitted from every independent requirement.

## 6. Execution plan and acceptance

Keep ordinary compilation independent of solver work. Resolve required executable contracts and ordinary semantic facts in the existing frontend. Put protocol adequacy, refinement, replay, composition and policy comparison into independently schedulable verification actions. Cache symbolic goals by resolved read sets. Keep model consistency reusable across body changes where witnesses permit. Recheck interference and joint assumptions on composition. Do not count tests, bounded exploration or solver success as checked proof. Avoid a global Cartesian product of all component states. Summarize rely/guarantee interfaces and compose only interacting components, discharging circular dependencies jointly.

Start with single-threaded Slot, one abstract type, checked step relations and two packages. Add checked token rules, interference and atomic refinement before admitting concurrent claims. Extend progress and richer simulations with explicit supported fragments. Keep unresolved capabilities on the coverage ledger. No change to the current 1.0 boundary by implication.

| Regression | Expected result |
|---|---|
| Same protocol inline and separately imported with identical meaning | Identical effective goals and runtime behavior |
| Private free list replaced by bitmap | New representation proof, unchanged abstract contract and reusable caller proof |
| Proof rewritten, assumptions identical | Replay changed evidence, no ordinary downstream rebuild |
| Delete required import, shadow model predicate, edit equality, disable root by configuration or forge provider binding | Strict gate fails even with unchanged protected file |
| Add unreachable success, contradictory simultaneous guarantees, unhandled refusal, missing frame or overlapping partition | Distinct adequacy diagnostics with source and evidence class |
| Opposite guarantees on disjoint valid guards | Accepted, with no false conflict |
| Explicit nondeterministic choice within the envelope | Accepted unless a required availability or distribution law fails |
| Retry forever, omit recovery, leak through callback or expose forbidden intermediate publication | Fail the corresponding progress, discharge or observation claim |
| Compose two locally valid but mutually blocking components | Fail joint progress or report unproved, never infer global progress from both local results |
| Link provider with the same signature and weaker guarantees | Reject dependent proof binding |
| Contradictory replay on an identical inhabited context | Quarantine evidence and fail the trust check |

Reproduce small symbolic cases with `z3 docs/design/protocol-examples.smt2`. They isolate obligations and include expected outcomes. They do not verify a real pool, implement approval or provide kernel replay. See the companion acceptance plan for 20-worktree performance measurements.

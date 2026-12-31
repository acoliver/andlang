# Formal plan: from checked ownership to checked intent

Status: **adopted** as D028 on 2026-12-08 by the compiler lead (Andrew
delegated the decision). It extends D023 and the approved
[v0.2 plan](v0.2-plan.md); it does not move the 1.0 proof boundary.
It answers the requirements Andrew added to
[#11](https://github.com/acoliver/andlang/issues/11) on 2026-12-08 and
adopts, with the amendments in section 2, the designs merged from #36:
[contract adequacy](../design/contract-adequacy.md),
[protocols and refinement](../design/protocols.md) and their
[research corpus](../design/contract-research.md).

**Current v0.2 status.** [Run contracts on your own code](../verification.md)
and check whether a particular call admits an unintended result.
The [ownership model](../../formal/README.md) passed gate 1. The
[replacement checker](../design/ownership-migration.md) is still being
integrated under gate 3. The [lexer pilot](../../formal/pilot/Report.md)
met gate 4 for three functions under its published assumptions.
General static verification of application code remains planned.
The [standard library proof requirement](#standard-library-proofs-before-10)
covers all of `std` and must be met before 1.0.

**Proposal [#170](https://github.com/acoliver/andlang/issues/170).**
The [Albite comparison and milestone deltas](../design/albite.md) keep
0.2 limited to independent tooling and region design. They leave the
approved gates and ordering intact. Earlier constant evaluation and
const parameters are experiments pending cost measurements.

## Why this matters more with agents

An agent can produce a body, its tests and its contract in one patch. If
all three come from the same misunderstanding they agree with each other
and prove nothing. Three things make formal evidence worth more than
tests in that setting, and the plan is organised around them:

1. **The question is fixed before the answer.** What must hold is
   written where the patch that implements it cannot quietly change it
   (section 2.6).
2. **A pass says what it covered.** "Proved" names the judgment, the
   premises and the artifact; a contract that permits too much is
   reported even when the body is correct (2.1, 2.7).
3. **Nothing is trusted because a tool said so.** A proof counts when
   replayed; a counterexample counts when run (2.3).

## 1. Where we are (measured 2026-12-09)

| Piece | State |
|---|---|
| Ownership model | Core0, Core1 and Core2, the rule fragments and the composed graph machine replay in Rocq ([proofs](../../formal/README.md)). `Modular.link` links per-function graph proofs; the loop example uses a header invariant. Separate drop-flag proofs cover moving a hooked record on one or both paths. The graph has checked last use for local owners and can pass a nonescaping callback. These are not yet one checker for source programs. The remaining obligations are in [gate 1](v0.2-plan.md) and [#38](https://github.com/acoliver/andlang/issues/38). For view origins, a boolean validator accepts exactly the certificates and a search finds the least one. |
| Reference interpreter | 580 of the 586 applicable run fixtures give the same output, status and panic text interpreted as compiled; none differs. All 6 `andlang test` fixtures match `test --interp`. All 6 default refusals name a foreign function. One additional fixture matches under the explicit `libc.abs.i32` premise (tested, not proved). A refusal is by function, when a run reaches it; interpreted, the compiler's own `lex` prints what the compiled one prints. All 26 of the runtime's functions are run as host bindings (2.5). Contracts are interpreted at every checking level. |
| Contracts in our own code | `compiler/src` has its first four clause lines, in `lexer.and`: `byte_is` and `bytes_at` state what they return, `bytes_at` through a definition without its loop and under the precondition that keeps its sum from overflowing. They are checked on every source file of the repository in the bootstrap tests, and a wrong body fails them there. `std` has one clause (`requires(safety)` in `ffi.and`). The run fixtures have 31 clause lines in 9 files. |
| Static verification | Manual Rocq replay of generated Core for `Lexer.byte_is`, `same_bytes`, and the [`Lexer.bytes_at` implementation and adequacy (I and A)](../../formal/pilot/BytesAt.md); there is no `verify` command. |
| Borrow checker | The self-hosted live-borrow pass rejects all 22 marked conflicts in the [ownership pairs](../../formal/cases/ownership/README.md) and accepts their legal neighbors. This is regression coverage, not a proof or the replacement checker. Stage0 retains 15 known gaps. The broader issues remain open: [#15](https://github.com/acoliver/andlang/issues/15), [#16](https://github.com/acoliver/andlang/issues/16), [#35](https://github.com/acoliver/andlang/issues/35) and [#99](https://github.com/acoliver/andlang/issues/99). |
| #36's examples | 19 contract queries and 18 protocol queries; Z3 4.14.0 gives every annotated result here, none unknown. They isolate obligations; they verify no Andlang code. |

The ownership calculi, the differential interpreter tests, and the
[generated-Core pilot](../../formal/pilot/README.md) establish different
results. The pilot assumes the dump, ABI and fragment semantics faithfully
represent the executable Core. It is not a proof of compiler translation.

## 2. Design decisions (D028)

### 2.1 Three judgments, never merged

Every report row carries exactly one of:

- **I, implementation:** the body refines its contract on every admitted
  execution (D023's `V`).
- **A, adequacy:** the contract itself covers the required domain,
  determines the outcomes it must, constrains every observable change
  and leaves no duty unaccounted for. Checked without looking at the
  body.
- **R, requirements:** the contracts, composed, imply a requirement
  stated independently of any one function.

A proof of one is never accepted for another: each goal's identity
includes its judgment, and the replay checker compares identities, not
names. `A` and `R` join D023's ledger beside `S`, `E`, `V`, `L` and `X`;
later rows add `P` (a protocol is refined), `F` (a foreign premise is
discharged) and `C` (a concurrency claim), each with its own statement.

### 2.2 One logic, one grammar

Contracts, requirements, protocols and proofs are written in Andlang
source, type-checked by the one frontend, in ordinary `.and` modules.
**There is no `.andf` file type.** Proof-only items are marked with the
reserved `ghost` and `proof` keywords ([contract.ghost]) and erased; a
module of only such items generates no code. `spec/` and `proof/`
directories are a convention a package may use.

Reasons: a second grammar would need its own parser, formatter, LSP,
tree-sitter grammar and corpus, and agents would have to learn two
languages that differ slightly; the driver already supplies the file
set (D022); and protection (2.6) is keyed by declaration identity, not
by path, so a separate suffix buys nothing that a module boundary does
not. The formal modules in the adopted designs are such modules
(#36 proposed an `.andf` suffix for them; b10983b3 removed it).

### 2.3 What counts as evidence

- **Proved** only by independent replay in Rocq (D023, unchanged). A
  solver's `unsat` is a hint.
- **Refuted** or **weak** only by a witness that has been run. If the
  clauses involved are executable, `andlang interp` runs the witness
  and must observe the claimed outcome: the contract failure, the
  panic, or, for a weak contract, two different results that each
  satisfy the `ensures` it evaluates ([sem.interp], [contract.check]).
  If a clause is proof-only, the witness is evaluated in the Rocq
  model. A solver's `sat` that has not been replayed is a
  **candidate**, never a defect.
- **Added for application verification** by the #267 amendment to
  [D028](../design/decisions.md#d028-checked-intent-adequacy-protocols-and-protected-claims-11).
  A requirement's law for one postcondition is **weak** when one permitted
  result, at an entry that the requirement covers and the contract admits,
  satisfies the requirement's earlier postconditions and falsifies that one. A
  clause is **refuted** as undefined by a replayed trap where it is evaluated.
  A precondition runs at entry after the earlier ones held. An `old` operand
  is captured at entry, and no postcondition guards it. The rest of a
  postcondition runs after the earlier postconditions held: a public one on
  any possible result at an admitted entry, a requirement's only on results
  the public contract permits at an entry it covers. A contract's feasibility
  is **refuted** by an admitted entry that has been run and a Rocq proof that
  every possible result there makes some postcondition false. That judges the
  postconditions together, not any one of them. An undefined clause does not
  count as false. These judge the contract, never the body.
  [§19.10](../spec/full/19-contracts.md#negative-evidence) has the full rules.

This is why the interpreter is on the formal critical path and not only
gate (b)2 of v0.2: it is the checker of counterexamples. It is also why
it must never guess: a refusal or a stop at undefined behaviour is a
correct answer, a different result is not.

### 2.4 Outcomes, identities and duties are in the core

> **Proposed for 0.9** · [Sparquic #149](sparquic-bounds.md). Tie resource duties to finite pool capacity, stack and per-event work bounds.

Three things are fixed in the executable core before the `.andi`
formats freeze in v0.3, because proofs, coverage and interfaces all
refer to them:

- **Outcomes.** A call ends in exactly one of: return, panic, contract
  failure, exit, divergence; later, contained unwind (#10). The core's
  terminators already distinguish the first four. A summary states what
  holds for each; an unlisted outcome is not "impossible", it is
  unconstrained.
- **Identities.** Every clause, call site and check site has a stable
  identity that survives lowering (today a site is a file, a span and a
  rule; the clause identity is added). Coverage is computed from the
  replayed proof's dependencies on these, not from solver cores.
- **Duties.** A resource obligation is a value of a **must-settle**
  type: it cannot be dropped implicitly, forgotten or left in a moved
  aggregate, only passed to a function that takes it. The ownership
  checker enforces this on every exit of its one control-flow graph
  with cleanup edges, so "no outstanding duty on any covered return" is
  a type-checking result, with no solver. `abort` settles nothing: a
  no-leak claim across abort needs a proof that abort cannot happen.
  The surface form is decided with the v0.6 language; the checker
  architecture of v0.2 (a)6 must make every drop point explicit so the
  rule can be added without a redesign.

### 2.5 Foreign code: bindings, models and premises

> **Proposed for 0.9** · [Sparquic #145](sparquic-platform.md). Distinguish verified Andlang OS adapters from the external host operations they invoke.

A call the compiler cannot see into is one of three things, and reports
say which:

1. **A host binding.** The runtime primitives `std` is built on (24
   `and_rt_*` functions today; the interpreter binds 26, two of which
   `std` does not declare). The interpreter is itself an Andlang
   program linked with the same runtime, so most bindings call the
   very function the compiled program calls. Trust in those is the
   runtime's row of the trusted base, stated once. The interpreter
   answers `and_rt_arg_count`, `and_rt_arg`, `and_rt_arena_generation`
   and `and_rt_cstr_len` itself, because they read the interpreted
   program's own arguments or memory. That these agree with the runtime
   is a separate premise, tested by examples.
2. **A declared model.** An `extern` function with an Andlang model of
   what it is assumed to do. The interpreter runs the model; the
   verifier reasons from it; every result that depends on it is
   **conditional** on that premise by name, through any number of safe
   wrappers. The differential test (compiled against the real function,
   interpreted against the model) is evidence about the premise and is
   reported as *tested*, never *proved*.
3. **Neither.** The interpreter refuses, and no claim that reaches the
   call is better than **unsupported**. `unsafe`, `@safe`, a header or
   a passing run give no credit.

The first [executable model](../design/executable-core.md) is selected by
`--model=libc.abs.i32` for `interp` and `core` only. It grants no native
access and is never implicit. Model-dependent runs do not supply pilot
observations or unconditional fixture matches.

A premise is discharged (`F`) only by a checked bridge to independent
evidence about the provider actually linked.

### 2.6 Protected intent

What must hold is the **claim set** of a package: its public contracts,
requirements, protocols, the observers and helper predicates they
resolve to, its named premises and its verification policy, each
identified by declaration and by a hash of its resolved meaning.

- The compiler prints the claim set (`andlang claims`, machine
  readable). It needs no solver and can ship with the `.andi`
  projections in v0.3, long before `verify`.
- A change is judged against the claim set at the **merge base**, which
  the candidate cannot edit: removed, weakened or re-scoped claims, new
  premises, and changed observers are listed, whichever file they are
  in. Replacing `Prime` by `true` in an unprotected helper changes the
  hash of every claim that resolves to it.
- Whether a changed claim is acceptable is a review decision held
  outside the candidate's authority (branch protection or a signed
  baseline). The build driver enforces it; the compiler only reports.
- A different proof of the same claims needs no approval. A proved
  compatible strengthening can be allowed by policy; "compatible" not
  proved is reported as changed.

No tool recovers intent that was never written down. The report says
which requirements exist, so their absence is visible.

### 2.7 One report vocabulary

Every row has one status from this closed set, in a stable
machine-readable form with the identities of 2.4:

`proved` · `refuted` · `weak` (the contract permits outcomes the
requirement forbids, or two results where a policy requires one) ·
`vacuous` · `uncovered` · `conditional` (names its premises) ·
`candidate` · `unknown` (budget exhausted or theory missing) ·
`unsupported` · `tool-error` · `not-requested`.

Strict mode fails on anything but `proved`, and `conditional` where policy
admits the named premises. A proof search or check that times out is
`unknown`. A proposed witness that a timeout left unchecked stays a
`candidate`. Neither is a defect or a pass. The lexer pilot fixes its
machine-readable spelling in the [report
format](../../formal/pilot/Report.md).

### 2.8 Mutants are for our tests, not for users' proofs

#11 rules out mutation testing as a verification mechanism, and nothing
here uses it: weakness is shown by a replayed witness (2.3), not by a
surviving mutant, and strength by a uniqueness goal (the harness half
of DafnyCert, B3 in the corpus, without its mutant search). We keep mutating our own compiler's rules to measure
our *tests* (374 mutants of the interpreter's rules so far); that is
evidence about the toolchain's test suite and is labelled so.

## 3. Coverage matrix for #11

> **Proposed for 0.9** · [Sparquic #152](sparquic-secrets.md). Review a 0.9 exception for secret-dependent leakage and erasure in the application.

One row per requirement Andrew added. "First evidence" is the earliest
milestone at which a real artifact, not an example query, shows the
capability; "Stable" is where it is part of the shipped `verify`.

| # | Requirement | Mechanism | First evidence | Stable | Today |
|---|---|---|---|---|---|
| 1 | Diagnose inadequate proofs and specifications | Judgments I, A, R (2.1); statuses (2.7) | v0.2: lexer pilot, one function, I and A | v0.7 | lexer pilot emits conditional I and A rows and an observed weak row; no general static diagnostic |
| 2 | Domains and outcomes checked directly | Case coverage, feasibility and uniqueness goals over the outcome algebra (2.4) | v0.6 | v0.7 | [finite Rocq reference cases](../../formal/cases/adequacy/README.md#when-must-two-permitted-results-agree) check domain, feasibility, law and optional agreement under an observer; no general verifier |
| 3 | Proof coverage | Clause and site identities (2.4); dependencies of the replayed proof | v0.5 with `verify --aorte` | v0.7 | pilot ledger accounts for in-scope Core sites and clauses, with joint function-level evidence; no general proof coverage is claimed |
| 4 | Composition across calls and revisions | Contract projections in `.andi`; summaries; claim sets (2.6); requirement modules | v0.3: claim set and its diff | v0.7 | contracts are in the interface by spec only |
| 5 | Errors and resources | Outcome dispositions; must-settle duties in the ownership checker (2.4) | v0.6 | v0.7: lease example | ignoring a `Result` is a warning |
| 6 | Foreign proof boundaries | Bindings, models, premises (2.5); foreign records in `.andi` | v0.2: interpreter runs bindings and models | v0.8: SQLite case | all 26 runtime functions bound; one opt-in model (`libc.abs.i32`); no provider proof |
| 7 | End-to-end proofs of demanding code | `proof` blocks and lemmas; goals exported for manual Rocq proof | v0.2: pilot goals are replayed by hand-off to Rocq | after 0.9 for relational and probabilistic claims | `byte_is`, `same_bytes`, and `bytes_at` (I and A for `bytes_at`): fresh Core exports and kernel replay |
| 8 | Concurrency | Data-race freedom from `Send`/`Sync` in the ownership model; lock-order ranks; then histories | v0.6 with threads | lock order v0.8; the rest after 0.9 | sequential only |
| 9 | Separate, incremental, schedulable | Search, replay and certification as driver actions with their own cache keys (D022, D023 §6.3) | v0.3: actions and keys specified | v0.5 | ordinary builds run no solver |
| 10 | Symbolic protocols | Protocol declarations lowered to the same logic as clauses (2.2) | v0.7: single-threaded `Slot`, two packages | v0.8 | design only |
| 11 | Protocol consistency, service, refinement | Generated goals for initialisation, coverage, feasibility, preservation, progress; simulation relation | v0.7 | after 0.9 for concurrent refinement | design only |
| 12 | Conflicts across states, packages, revisions | Normalised goal identities; fail closed on contradictory replay | v0.7 | v0.8 | lexer report rejects an observed witness conflicting with fresh determination evidence; general reconciliation is design only |
| 13 | Contracts and evidence in interfaces | `.andi` proof projection; provider binding records | v0.3 | v0.5 | D022 format not frozen |
| 14 | Protected intent | Claim set at the merge base (2.6); policy in the driver | v0.3: without a solver | v0.6: semantic compatibility | nothing |

What this does to the release gates:

- **0.9** ships `verify` with rows 1 to 6, 9, 13 and 14 stable in the
  sequential profile, and publishes this matrix with a status per row.
- **Before 1.0**, complete the [proofs of all of `std`](#standard-library-proofs-before-10)
  and prove or validate the compiler phases in the [trust table](#trust-is-temporary).
- **1.0** requires D023's composed `E+S+V+L` argument, reports `A` and `R`
  for the reference artifact, and publishes the status of every row in
  this matrix. A general verification capability can remain open with a
  reason. An open obligation for a shipped library operation blocks 1.0.
- **Not credible for 1.0 as a composed claim, and said so now:**
  logical race freedom, linearizability, liveness under fairness, and
  probabilistic or relational security statements (parts of rows 7, 8
  and 11). They stay on the ledger as open rows; they are not dropped
  and not implied.

## 4. Changes to v0.2

v0.2's definition and gate list stand. Four things change inside them:

1. **#35 is a mandatory rejection** with #15 and #16 ((a)7, gate 3): a
   pattern binding that borrows a place keeps the place loaned.
2. **Gate 4, the pilot, gains adequacy.** The contracts are written in
   the real `compiler/src/lexer.and` (the first in the compiler) and
   run in the bootstrap tests. For `bytes_at`, beside absence of
   run-time errors: the result is determined by the contract (`A`), and
   a weakened contract (result implies a match) is reported `weak` with
   a witness the interpreter replays. One function; the point is the
   whole path from clause to replayed evidence, once. The bootstrap
   tests run the lexer contracts and check that a wrong body fails.
   The core dump names the checked clauses and the sites that can
   panic. For the scalar withdrawal example, the interpreter observes
   a call returning 68 and replays its own postcondition with 70: the
   weak clause accepts it and the exact fee clause rejects it. This
   is evidence about one call, not a proof of determination. The
   `byte_is` body and its linked predicate now have a fresh export and
   Rocq replay. The separate [`same_bytes` proof](../../formal/pilot/SameBytes.md)
   establishes safety up to the first self-call, and precondition preservation
   and decrease at that edge. Its full recursive Core proof also establishes
   the suffix comparison result and a sufficient fuel bound. The
   [`bytes_at` proof](../../formal/pilot/BytesAt.md) establishes I and A on
   generated Core, with its loop invariant stated in Rocq (a source gap).
   The weakened clause refutes the generated A goal in Rocq, and the
   interpreter observes a weak record for it on a real lexer call
   ([observed calls](../design/observed-calls.md)). The
   [report](../../formal/pilot/Report.md) binds these results to the ledger
   and records the source gap. The real package has 20 `conditional` rows,
   including both inline requires sites; the rejection proofs cover entries
   violating the preconditions. The weakened package has one `weak` row
   and nine `not-requested` rows for `bytes_at`, whose Core differs from
   the checked artifact. A panic in a clause is specified and pinned by
   run fixtures as that panic. See the
   [pilot design](../design/contract-pilot.md) for the remaining steps.
3. **Gate 2, the interpreter, runs host bindings and models** (2.5), so
   a fixture that calls a foreign function is either run through the
   runtime or refused for a named missing model (see the current counts
   above), and the interpreter is usable as the witness checker of 2.3.
4. **Gate 1 closed on 2026-12-13.** `validated10_certified` proves that
   validation implies certification for the supplied graph. Gate 3
   still requires the compiler to lower source faithfully and enforce
   the rules on real programs. See the [gate definitions](v0.2-plan.md).

Not added to v0.2: `verify`, protocols, duties, the claim set. They
depend on formats v0.3 freezes.

## 5. Who does what next

> **Proposed for 0.9** · [Sparquic #155](sparquic-scheduling.md). Decide whether 0.9 can support conditional service proofs for a restricted task profile.

| Work | Owner |
|---|---|
| Interpreter: host bindings for the runtime primitives, then declared models; remaining refusals | compiler lead |
| Maintain the gate 4 lexer contracts and replay the pilot when Core changes | compiler lead |
| Extend source correspondence and validate the evidence emitted by the checker | formal track ([#38](https://github.com/acoliver/andlang/issues/38)) |
| Outcome, identity and claim-set records for the v0.3 `.andi` design | compiler lead, reviewed with the build agent |
| Verification as separate driver actions; the claim-set diff and its policy | build agent, in andlang-build ([#37](https://github.com/acoliver/andlang/issues/37)) |

This plan is reviewed when v0.2's gates close and before each later
milestone starts; a row that slips is moved in the open, with its
reason.

## Proposed check elimination evidence (#213)

The [lexer experiment](../design/lexer-checks.md) uses the same site
and caller identities as D030. In 0.3 record premise dependencies.
In 0.4 compare checked lowering with any independently justified rewrite.
Report proof status and residual checks separately. Extend to a second
component in 0.5 if the source and artifact correspondence is established.
This leaves D023 and the approved pilot gates unchanged.

## Proposed array evidence

[The proposal for #128](../design/array-pipelines.md) applies this plan
without adding a judgment or changing §6. Keep the lexer pilot and
the first #103 unit first.

| When | What must be distinguished |
|---|---|
| v0.2 review | Existing indexed exclusion and single-child restoration versus a proposed atomic sibling group. No new theorem claimed. |
| Before mutable exposure | Replay S preservation and progress for the scoped split, visitor transfer and retirement. Check source correspondence for the admitted form. Reject forged parent, overlapping children, premature restore and stale capabilities. |
| v0.3 interfaces | Diff a changed strict-zip outcome against the merge base. Recheck a private body edit without invalidating unchanged client summary proofs. Include observer dependencies and named assumptions. |
| v0.4–0.5 | Compare the reference loop and candidate lowering, retaining panic sites and callback order. Distinguish differential runs and bounded checks from E, V and L replay. |
| v0.6–0.8 | Keep worker claims under C and foreign premises under F. A sequential proof discharges neither. |
| By 0.9 if selected | Replay I, A and R for the byte client. Include a weak result witness, a lost mismatch case and a wrong-body failure. Publish assumptions, scope and replay cost. |

Only issue proof statuses for exact supported goals. In particular a
passing invocation log is a test, and a replayed pointer-free interval
lemma covers only its mathematical statement.

## 6. The v0.9 specification subset

> **Proposed for 0.9** · [Sparquic #147](sparquic-frames.md). Use a QUIC byte codec for the proposed cross-package buffer preservation test.

Decided 2026-12-11 on [#102](https://github.com/acoliver/andlang/issues/102).
None of it starts ahead of v0.2's gates 1 to 3.

1. **The logic.** First-order, over the fixed-width integers,
   mathematical integers, sequences and maps, with bounded
   quantification, in the one expression grammar of 2.2. Dafny is the
   precedent for this vocabulary. It is not the precedent for ownership
   or for evidence: Dafny reasons about a heap of objects with `reads`
   and `modifies` frames, and in safe Andlang the ownership checker
   already establishes what a call may touch (2.4), so clauses need no
   frames. A solver result stays a hint (2.3).
2. **The acceptance corpus** is a closed set of modules in this
   repository: the proved lexer and one more compiler component (row 7),
   and a bounded sequence or buffer module with a client. A downstream
   port may supply that module's requirements; no port gates a release
   ([v0.2 plan](v0.2-plan.md), (c)).
3. **Floats** are outside the proved subset at 0.9.
4. **Quantifiers are bounded** at 0.9, so a clause that uses one can
   still be evaluated by the interpreter and by run-time checks.

Measured when decided: loop `invariant` and `decreases` are rejected
(E0200) by both compilers and the interpreter; `forall` in a clause does
not parse; `ghost` and `proof` are reserved without a design. The order
is loop clauses first, since they close the source gap the pilot reports
for `bytes_at`, then bounded `forall`, then a design for `ghost`.

The [standard library plan](#standard-library-proofs-before-10) starts
with the slice and byte operations the lexer pilot calls. Set the
[verifier performance gate](https://github.com/acoliver/andlang/issues/104)
once proof search can discharge a goal. Until then, publish replay
time per release. The comparison with Dafny and SPARK artifacts
([#105](https://github.com/acoliver/andlang/issues/105)) begins as ten
hand-translated fixtures with a row per obligation.

## Standard library proofs before 1.0

**Andlang cannot release 1.0 until the entire shipped standard library
has machine-checked proofs.** Application authors must be able to rely
on a library contract without taking its implementation on trust.
This is a separate requirement from D023's source-to-LLVM proof for
the approved program profile.

### Delivery and evidence

| Deadline | Required evidence |
|---|---|
| First unit | Prove the slice and byte operations the lexer uses. Measure proof production, review and replay as described in [#103](https://github.com/acoliver/andlang/issues/103). |
| Before 0.9 | Check ownership for every `std` body. Replace temporary stand-ins with summaries backed by validated evidence for the actual definitions. |
| By 0.9 | Prove the contracts of the library modules used by the reference programs, including their transitive dependencies. Run `--check-ub` and bounded model checking across all `std` packages. Publish the remaining coverage gaps. |
| Before 1.0 | Independently replay the proofs for every shipped module and implementation. Leave no unresolved library obligation. |

Rocq is the proof system for [#211](https://github.com/acoliver/andlang/issues/211).
The [Lean pilot](https://github.com/acoliver/andlang/pull/231#issuecomment-7721475260)
is a research comparison. A solver can suggest evidence. The Rocq kernel
must check the proof against the actual goal.

### What must be proved

Use the three judgments in section 2.1. State the required behavior
independently of the code. Show that each public contract admits the
required inputs, rules out forbidden outcomes and, together with other
contracts, implies the relevant requirements. Prove the actual bodies
meet those contracts, including their safety obligations.

For example, a successful `List.push` must preserve every earlier element
in order and append the supplied value exactly once. A length increase
alone would also allow the implementation to overwrite the first element.
The proof must cover growth and reuse of capacity, ownership of the
elements, and the specified behavior if allocation fails.

Include private helpers, generated implementations, generic code,
target-specific paths and `unsafe` internals. A proof for a helper may
be part of its caller's proof. A generic proof may cover many instances
if its hypotheses hold for each one. Account for all permitted exits,
including errors, panics, cleanup and any promised progress. Prove that
safe interfaces preserve their representation and ownership invariants.
This includes proving that `unsafe` types are safely encapsulated as the
Rocq model expands to origins, closures and threads.

When a library operation calls a host service, state the service contract
explicitly. Prove that the wrapper meets its obligations for every
response the contract permits, including failures. List the real
provider's remaining assumptions separately under section 2.5. A model
of the operating system cannot discharge a missing proof of library code.

### Release check

1. Enumerate the shipped library from the release sources and supported
   configurations. Match every implementation to its requirements,
   contracts, dependencies and proof evidence. Include code the reference
   programs never call.
2. Compare the claims and premises with the protected baseline in section
   2.6. Review any weakening, removed requirement or new assumption.
3. Replay from clean inputs against that exact revision. Publish coverage
   and outstanding assumptions by module. Check that omitting a body,
   changing a dependency or substituting a stale proof fails the check.

Any missing, admitted, stale or unresolved library proof blocks 1.0.
A conditional result relying on an unproved `std` function is still open,
even if an application would allow that premise in its own CI. Tests,
runtime checks and solver verdicts alone provide no proof credit.

## Gate 3: scoped values after the stop rule (2026-12-19)

The migration's stop rule fired at batch 36 (a8f90ddb). That batch's
targets each moved on to a scoped-value refusal: `Option[ref V]`,
`Option[[T]]`, or a view that borrows a temporary. The restricted model
extension the stop rule names mostly exists already. Stage 2a provides it:
`Returns.Scoped`, an owned tree whose view parts are placeholders with
shared loans on the declared origins; `Hand`; `BindScoped` into a vacant
whole local under a child grant; and `EndChild`, which ends the grant and
retires the local by name. All of this is proved by
`GraphHandoff.validated11_certified`. The refusals sit in the builder and
the descriptor code. So slices 1 to 3 below need no new theorem, only a
`GraphHandoff.Controls` example for named bindings.

At 6036a994 the census counted 59 compiler functions refused for scoped
values. Fixing them would decide up to 124 more, counting only functions
whose whole blocking set is in the family. Views returned from
temporaries and other returned views add up to 159 more. The payoffs are
upper bounds from first refusals. Each slice states its predicted and
measured gain, and the ranking is redone if a slice measures under half
its prediction.

1. **Named scoped binding.** A scoped local gets `scoped_shape` as its
   slot. It is set only by `BindScoped`, including `const x = f(..)` and
   the hidden result of an `is` on the left of `&&`, and ended by
   `EndChild` at its last use. Predicted +50 (`borrows_first`,
   `is_expect_fn`, `RowIndex.present`).
2. **Payloads through any origin.** A copy part is read through the grant.
   A view part is a name under the binding's hold, never a slot.
   Predicted +36 (`instance`, `pointer_id`).
3. **Scoped tuples, view arrays and bare view values.** `(str, str)` and
   `[str; N]` destructure into names under the grant. Predicted +38.
4. **Temporary owners for returned views.** A hidden owner lives until
   its full expression ends; this is builder work in the existing View
   model. Predicted +82 (`qualified`).
5. **`validate12`, only if the census asks for it.** It covers forwarding,
   where a callee hands a scoped value it got from a scoped call (1
   function today). It needs `validated12_certified` and
   `validate12_conservative`.

**Measured (2026-12-19, batches 37–46).** Decided counts are compiler
functions whose every frame is valid, read from each batch's own census
run. The run went 2,428 (b36) → 2,467 → 2,538 → 2,591 → 2,626 → 2,642 →
2,653 → 2,686 → 2,693 → 2,706 → 2,729 (b46).

- **Slices 1, 2 and 4 are met by their named targets.** Slice 1 is
  `borrows_first`, `is_expect_fn` and `RowIndex.present`, via scoped tests
  in conditions (12ad618a) and scoped `ref` bindings in `if &&` and
  `const ... else` (4d497438). Slice 2 is `instance` and `pointer_id`,
  via non-leaf grant aliases (12ad618a); both are valid but still reach
  undecided functions. Slice 4 is `qualified`, via returned views of
  still `ref` slots (890fe3dd) and indexed forwarded refs (b28c46f4).
- **Slice 3 has not been started.** These families are still refused:
  `(str, str)` (7 functions), `[(str, Option[Span]); 4]`, `[String]`,
  `[Arg]` and `Option[[Arg]]`.
- **The predictions were not compared slice by slice**, because the work
  moved to picking the top of the blocker report each time.
- **b45's held-argument `view_part` rule was unsound.** Oracle
  `og_copy_view_bad` became an unsafe verdict, and the rule was reverted
  (see #233).

**Measured (2026-12-19, batches 47–53).** The run went 2,729 (b46) →
2,745 (b47–b48) → 2,751 → 2,896 → 2,897 → 2,918 (2d6c0903), about 74% of
the compiler's 3,950 functions. Each step is one rule with its predicted
and measured gain in the commit. The largest was a `const` view of an
`if` over still storage (99f22d7d, +145, predicted 138). `Map.get` came
from handing a variant literal of origin views (2d6c0903, +21,
predicted 18).

- **Two unsound certifications were found by review and fixed first,
  each alone.** A scoped call on a temporary (`mm().get(1) is Some(v)`)
  was certified on main; e5125294 refuses a temporary at an origin. A
  view of a copy-typed parameter, which a caller lends as a copy while
  the call is passed its address, is refused by the `Map.get` rule
  itself.
- **The top blockers are now scoped values**: `[(str, Option[Span]);
  4]`, `Option[[Arg]]` and `[String]`, which is slice 3. Next is a
  generic instance (`Parser.unexpected`, 13 functions), which the census
  does not check yet. Slice 3 is the next step, not more `Hand` cases.

**Decision (2026-12-19): names through grants replace hold shapes.**
A read-only triage of the 22 rejected and 16 budget frames (#233) found:
- **No memory-safety bug in `compiler/`.** One frame broke E0601,
  harmlessly; the source was fixed.
- **The budget frames:** all 16 had one lowering cause, condition
  temporaries; fixed.
- **The rejected frames:** 20 of the 22 had one cause. Shared view
  holds (`ref` locals, match scrutinees, `&&` chains and `for` over
  parts of `mut` parameters) end by syntactic shape (`early_arms`,
  `arms_mode`, `selection_end`, `end_views`, `release_dead`,
  `viewed_later`, `chain_holds`), not by liveness.

That is the stop rule's "shape planners" signal. Moving `Release` by
liveness cannot fix it inside the region stack, because a dead hold can
sit under a live grant or block (`EndChild` ends only the innermost
region). Ending a grant that is not innermost would reopen the whole
region layer. Instead, a name (`Watch`), which liveness already ends and
whose pending lock already guards every access, gets anchored through any
access:
- a `WatchAt n a fs` job, alongside `Watch`;
- a `TouchAt n` job that checks the selected place is still ready
  instead of reading an integer leaf, and fails after the name's `Last`.

Done in S0 without a new validator. The symbolic name rows hold a
source (`Loc` or `Par`, GraphNames `sorigin`) instead of a local place,
the name relation carries the validity of every name lock, and `jobs8`
gains the two cases. Every graph it accepted before it still accepts, so
`validate11` and `validated11_certified` cover the new jobs.
`graph_safety` is unchanged. GraphWatch's `Controls` show a name on a
`mut` parameter's part: a disjoint write under it is accepted, a write
to the named part, or a `TouchAt` after `Last`, is rejected, and the
machine goes wrong. This is the same core that name-ended scoped
values need, so slices 2 and 3 build on it. It also turns the
caller premise below ("read only through the grant") into a checked
`TouchAt`. A name's lock is on the place its access reaches, so S1 puts
the viewed part in the access, not in the suffix.

The order is as follows. Each step keeps the oracles and pairs, reaches
LOST 0, and states its predicted and measured gain.
- **S0** (formal, done): `WatchAt`, `TouchAt` and a `Controls` pair.
  The census does not move.
- **S1:** `ref` locals of a `mut` parameter's part become names. The
  `end_views`/`release_dead`/`viewed_later` branches for them are
  deleted.
- **S2:** match scrutinees become names. Delete `early_arms`,
  `arms_mode`, the `finish_arms` loan, and `Leave`/`Join` for parameter
  scrutinees.
- **S3:** `&&` chains become names. Delete `chain_holds`/`release_chain`.
- **S4:** `for` over a parameter's list becomes an iterator name.
- **S5:** name-ended scoped values (`BindNamed`), which is slice 3.
Holds for call arguments and temporaries stay regions, because their
lifetimes really are nested. Exclusive views (`mut ref`) stay out.

The caller premise is that view parts are read only through the grant and
never stored. It is enforced in one place, and it stays a named premise in
the rows below until a proof replaces it. Loan-carrying view leaves are
not added to `Tree`; type-name special cases and shape planners are out.

**Measured (2026-12-20, 76920859 to 22b139f6).**
Closed counts are distinct compiler function identities, each commit's
census run on that commit's own source: 3,210 (76920859) → 3,267
(b8953032) → 3,272 (fa589439) → 3,274 (22b139f6). Of the 64 added, 38 are
pre-existing functions and all 38 came from the first series; the rest
are new helpers net of deletions. 26 of the 38 came from one rule (S5j),
and 25 of the 38 are callers that were already valid.

- **Landed:** fixed scoped values keep the effects that produce them;
  pure scalar built-ins; `ref(static) str` fields; `for` over `mut`
  elements; S5 for a returned view bound to a local (the whole
  argument, 7.6.2, ended by liveness); S5b static scoped values; S5c a
  view used in place keeps its argument holds; S5f owned parts of a
  call's result; S5j declarations under a returned view; S5k copies
  bound by a guard's later operands.
- **S5 is not done.** An `is Some(x)` arm on a scoped scrutinee keeps
  its child region to the end of the arm, so the shared-result rule is
  not yet uniform across syntax.
- **Held:** optional slice parameters as fixed values (b73, b73b), which
  three of four reviews implicated; the three suspended rules (fixed
  call results, carried views, fixed scoped consts); and the restore of
  seven functions b68 rewrote, whose original bodies every build in the
  series rejects.

**Defects found in this pass, and what found each.**

| Defect | Found by |
|---|---|
| A fixed value skipped evaluating arguments, moved borrowed parts, lost a callee dependency and read state before its reset | four independent reviews |
| A copy-type argument a `ref` result may view was lent as a copy (true on a program reading freed storage) | the formal oracle `OgCopyViewBad`, once S5c stopped refusing the call |
| A copy-type argument the result cannot view, read through its address after a later argument freed its owner (true on the pushed head b8953032) | programs two interrupted review runs had left on disk |
| The first fix refused every loop variable | the full verify, on pinned legal row `b9_m_loop` |
| Per-step census figures measured against the wrong source tree | the full verify's own census |

Rules adopted from these:
- A commit's census is run from a worktree checked out at that commit.
- Before every push, the kept program corpus is swept with the previous
  head and the candidate. No program a checker rejects, or whose compiled
  run differs from the interpreter, may be true. The corpus holds 684
  programs today. The two checkers agree on 681 of them: both reject
  172, and 128 more run differently compiled and interpreted.
- A reviewer keeps its programs, and about a third of them should be
  accepted by both checkers and misbehave when run. Programs from a
  review run that failed are still swept.

**Arguments read by address.** A function whose result may borrow
receives every borrowed argument by address
(`emit_types.param_by_pointer`), so the call itself reads a copy-type
argument's place. An argument the result may view is lent where it is.
One it cannot view is copied, and the call is refused when another
argument could move, free or change the place first (`oc_lent.exposed`).
Refusing is a stopgap:
- The rule that fits is a shared hold of the place until the call ends.
  Tried, it lost 61 valid frames, because a returned view cannot yet be
  bound while argument holds are open. This is the first requirement of
  the shared call builder.
- By 7.5, borrow and take are observably the same for copy types, so
  such an argument should be passed by value (#217). If code generation
  does that, `exposed` has nothing left to refuse.

**Blockers at fa589439.** 53 compiler functions are refused and 4 are
generic templates the census does not check. 556 valid functions still
reach one of them, as does one instance of a generic. `oc-census
--blockers` lists at most three blockers per caller, so 209 of the 556
are ranked below and 347 are not.

| Blocker set | Callers closed when the whole set is decided |
|---|---:|
| `Lower.glue` + `Lower.intrinsic` | 75 |
| `em_closure_signature` + `em_int_intrinsic` + `Strings.name` | 56 |
| `expr_hint_inner` (`Option[[Arg]]`) | 10 |
| `json_borrow` (`[(str, Option[Span]); 4]`) | 8 |
| `oc_unwritten.parents` (a library iterator item pattern) | 6 |
| `fn_c_parts` (`[String]`) | 6 |

Those nine functions account for 167 of the 209 ranked callers.
`Parser.array_len`, a first target in #246, is decided.

The order from here, each step with its predicted and measured gain:
1. **`Lower.glue`:** an element of a list a call returns, read from a
   fresh temporary. Predicted +3 (itself and the two callers it alone
   blocks).
2. **`Lower.intrinsic`:** a match of an element of a slice local.
   Predicted +76, the 75 callers above and itself. Lowering a refused
   body can expose a further refusal, so this is an upper bound. If it
   measures under half, the ranking is redone before step 3.
3. **The shared call builder**, starting with the hold above. It
   replaces the per-syntax fixed-value walkers. b73, b73b and the seven
   restores are retried on it.
4. **Scoped values** (slice 3): the second set above is `Option[[String]]`
   and two scoped call results, and `expr_hint_inner` and `json_borrow`
   are the same family. Predicted +74 for those five functions' callers.

**Measured (2026-12-21, steps 1 and 2).** Closed went 3,274 (22b139f6)
→ 3,279 (e308c545) → 3,355 (da478a42), with nothing lost.

| Step | Rule | Predicted | Measured |
|---|---|---:|---:|
| 1 | an element of a list a call returns (e308c545) | +3 | +3 |
| 2 | an element of a slice local, matched where every binding is a copy (da478a42) | at most +76 | +76 |

Step 1 was measured before its prediction was written down, so only
step 2 tests the ranking. Both commits passed the full verify, a sweep
of the kept corpus and a review that kept its programs. The sweep for
da478a42 covered 931 programs: the checkers agree on 928, and the pilot
answers true on none of the 373 that both reject or that run
differently compiled and interpreted.

At da478a42, 51 compiler functions are refused and 479 valid functions
still reach one. 134 of the 479 are ranked:

| Blocker set | Callers closed when the whole set is decided |
|---|---:|
| `em_closure_signature` + `em_int_intrinsic` + `Strings.name` | 56 |
| `expr_hint_inner` (`Option[[Arg]]`) | 10 |
| `json_borrow` (`[(str, Option[Span]); 4]`) | 8 |
| `oc_unwritten.parents` (a library iterator item pattern) | 6 |
| `fn_c_parts` (`[String]`) | 6 |

The order stands, so the shared call builder is next. Two of the three
functions in the first set are refused for a scoped call result. The
rules tried for call results on 2026-12-20 were suspended as unsound
until calls are built in one place, so that set waits for the builder.

Step 2 left two things open. A binding that is not a copy, taken from
an element of a slice local, is still refused. And the checkers accept
a guard that changes the list between two tests of such an element,
which the pilot rejects (#217).

**Design (2026-12-21): the shared call builder.** At bcb428d0 sixteen
functions build a call value. They fall into five groups:

| Group | Where | Arguments |
|---|---|---|
| A call the source writes, of a graph or trusted function | `oc_build.call_of` (also reached from `view_call` and `oc_bind.bind_scrutinee`), `oc_still.build_into`, `oc_leaf.forwarded` | `oc_args.arguments` |
| A formatting method of a value in a format string | `oc_format.method_call` | holds the value itself |
| A built-in or operator, through a stand-in | `oc_build.operation` | `oc_args.arguments` |
| A stand-in the lowering invents for a read, a copy or a loop step | eleven functions in `oc_build`, `oc_leaf`, `oc_index`, `oc_flow`, `oc_view`, `oc_elem`, `oc_each` and `oc_bind` | built by hand, one or two operands |
| No call value at all | `oc_closure.call`, which lowers the closure's body in place after copying each argument; `oc_fixlocal.fixed_init`, which evaluates the arguments and emits nothing | their own |

The builder covers the first two groups and `fixed_init`. Built-ins
already share `arguments`. The invented stand-ins are not calls of the
program and stay where they are. Closure calls stay in place too.

Argument holds open in `oc_args.flush` and `hold_operand`. They close
in three different places: `oc_build.finish`, `oc_named.bound_result`
and `oc_bind.unbind`. A caller that binds the view a call returns
refuses when a hold is still open (`oc_view.returned`, `give_call`).
That refusal is what made holding by-address reads cost 61 frames. The
callee dependency is read off the emitted calls, so `fixed_init`, which
emits none, records it by hand.

The builder is one function those sites call. It evaluates
the arguments in order, opens what must stay borrowed, records the
callee, checks the descriptor, emits the call and returns the result
with a record of what is still open. Result adaptation (owned, a bound
view, a scoped scrutinee, a fixed local) then happens in one place and
may not skip any of those steps. The stages, each with LOST 0, a corpus
sweep and a review:

1. **Route every site through one entry point**, with no change in
   behaviour. The census and every corpus verdict stay identical.
2. **By-address reads protected by a name.** A name watches the place
   from the argument's evaluation and is used after the call, so
   liveness ends it. A name does not sit in the region stack, so a
   returned view can still be bound. This replaces `oc_lent.exposed`.
   Predicted census gain 0: `exposed` refuses no compiler function
   today. It refuses 36 corpus programs, which should become true or
   false.
3. **A bound view over open argument holds**, kept beneath the binding
   as `oc_bind` already keeps them beneath a scoped binding. b73, b73b
   and the seven restores are retried here.
4. **A scoped result consumed whole by a taking call.** Four of the five
   functions refused for a scoped call result pass it straight to
   `unwrap` or `unwrap_or` (`Strings.name`, `em_int_intrinsic`,
   `dump_fn_sites`, `publish_evidence`); the fifth binds it to a
   `const` (`observed_ensures`). Predicted at most +6 for `Strings.name`
   and `em_int_intrinsic` and the 4 callers the first alone blocks. The
   other 56 also need `em_closure_signature`, a scoped value.

Stop rule: if stage 1 cannot be done without changing a verdict, the
sites differ in more than their argument handling, and the differences
are listed here before any stage goes on.

**Correction (2026-12-21): the ranking was cut short, and the order
changes.** `oc-census --blockers` prints `*` for a caller with more than
three blockers, so the tables above ranked 134 of the 479 open callers.
It also stops at a refused function: nothing is recorded of what a
refused function calls, so a blocker behind one is not listed. The sets
below are the report with its cap lifted, joined with the source call
graph at e40cce82. That graph has direct calls and calls of generic
instances. Calls through function values (14 sites) are not followed,
so a set may still be short.

| Blockers per caller | Callers |
|---|---:|
| 1 | 47 |
| 2 or 3 | 12 |
| 4 to 9 | 145 |
| 10 to 16 | 2 |
| exactly the same 17 | 253 |
| those 17 and more | 20 |

Deciding exactly those 17 functions closes at most 262 of the 479. One
strongly connected component of the call graph has 236 functions: 223
open callers and 13 of the 17. The other four (`is_two_pow_64`,
`parse_float`, `parse_f32`, `field_denial`) are called from it. So no
member closes until all 17 are decided. The 17, by what refuses them:

| Refusal | Functions |
|---|---|
| a value of type `[Arg]` | `skip_args`, `variant_expr`, `prelude_ctor`, `enum_path_expr` |
| a scoped value | `expr_hint_inner` (`Option[[Arg]]`); `interp_parts` and `fmt_part` (`Option[str]`); `protocol_for`, `protocol_iter` and `std_generic_call` (`(str, str)`) |
| a value of type `str` | `str_call` |
| a call of a function outside the graph | `parse_float`, `parse_f32` |
| a value with a destructor (`ListIntoIter[Stmt]`) | `assign` |
| an integer literal above the largest `i64` | `is_two_pow_64` |
| a pattern or `ref` alias used as its own storage | `field_type` |
| a scoped result's `str` field | `field_denial` |

Two smaller groups follow. 56 callers share `em_closure_signature`,
`em_int_intrinsic`, `fn_c_parts` and `Strings.name`. 55 share
`Parser.jump`, `Parser.member` and the parser's four generic
definitions.

The first version of this entry (dc535c3d) gave 15 functions and 235
callers. It used the report alone, which missed `fmt_part` and
`protocol_iter` behind refused functions.

So "the order stands" above was wrong. The call builder's remaining
stages predict 0 and at most +6, against at most +262 here. The new
order:

1. **The 17.** Each rule is measured by how many of the 17 remain. Three
   close callers alone: `field_denial` 4, `is_two_pow_64` 2,
   `parse_float` 1. The rest arrive with the last one. A function
   decided here may then be refused for something else, so 262 is an
   upper bound.
2. **The call builder's stages 2 to 4**, as designed above. Stage 1's
   first slice is in (e40cce82). The refusal that stands in for stage 2
   is safe meanwhile.

`--blockers` now prints full sets and follows the calls of a refused
function (ae7380c0), so the ranking no longer depends on a scratch
build. Two edges are still not followed from a refused function: a call
through a function value, and a destructor run at the end of a scope.
The figures at ae7380c0 replace the table above. Rows are census rows,
and an instance is a row of its own.

| Blockers of a row that is valid with something open | Rows |
|---|---:|
| 1 | 51 |
| 2 or 3 | 67 |
| 4 to 9 | 97 |
| exactly the same 15 | 264 |
| those 15 and more | 22 |

Blockers are counted as distinct functions. Counted by function and not
by row, the first line is 45: seven of its rows are instances of
`parser.drain`.

The 15 are the 17 less `field_denial` and `is_two_pow_64`. Thirteen of
them wait on all 15. `parse_float` and `parse_f32` wait only on
themselves. Deciding exactly the 15 closes at most 282 rows: the 15, the
264, and 3 rows that wait only on the two parsers.

**Measured (2026-12-21, the 17).** Fifteen remain.

| Function | Rule | Predicted | Measured |
|---|---|---:|---:|
| `field_denial` | a handed `str` field may be chosen among text literals (4a4ff81f) | +5 | +5 |
| `is_two_pow_64` | an integer part above the largest `i64` keeps its bits (6589a1a5) | at most +3 | +3 |

Closed went 3,355 → 3,360 → 3,364 with nothing lost. Each commit passed
the full verify and a sweep of the kept corpus. The sweep for 6589a1a5
covered 1,478 programs: the checkers agree on 1,475, and the pilot
answers true on none of the 590 that both reject or that run
differently compiled and interpreted.

Reviews. 4a4ff81f was pushed before any review of it had finished: two
review runs reached their limit and returned no report. I checked the
267 programs they left, with no finding, and a third run then finished
with a report and no failure on 120 programs of its own. 6589a1a5 was
reviewed before its push (101 programs, no failure). That review
pointed out that handed literals change too, which the commit now
states and pins.

Two harness faults turned up and are fixed. The run comparison looked
at the first output line only; it now compares all output and the exit
status. And it ran the interpreter in a mode that refuses any program
with a checker warning, so such a program showed as a differing run.
One corpus program has a warning. Neither fault hid an unsafe
acceptance in the programs re-swept since.

**Decision (2026-12-21): calls of foreign functions.** In the pilot
(`og_trust.foreign_fns`). `parse_float` and `parse_f32` were refused
because they call C's `atof` and `strtof`. Two more compiler functions
were refused for the same reason: the path resolver in `packages.and`
(`realpath`, `free`) and `write_evidence` in `interp_evidence.and`
(`link`). The pilot decided a foreign call only when the callee was a
runtime host binding (`og_trust.host_binding`).

Measured on the compiler: six functions are now valid under foreign
premises and none joins the closed total. They are the two parsers, the
three functions that waited only on them, and `write_evidence`. The path
resolver (`packages.canonical`) is still refused, now for a pointer
cast.

What a verdict at such a call covers. It covers the caller's own
operations as the graph has them: the arguments' moves, loans,
reservations and temporaries, in order, as for any call. That the graph
has them right is the lowering's row under "Trust is temporary", tested
and not proved. The verdict covers nothing the C function does. A raw
pointer is a copy scalar in the graph, and what it points to is not
followed ([own.excl]). Both type checkers accept a program that passes
the address of a list element to `free` and then reads the list. They
also accept one that takes a `mut` pointer to a `String`, then borrows
the `String`, then passes the pointer to C while the borrow is live. A
pointer result is a scalar too: it grants nothing and may point into an
argument.

The rule:

1. **Which calls.** A direct call of a foreign function that is not a
   host binding, whose parameters are declared without a mode and whose
   parameter and result types are each an integer, a float, `bool`,
   `char` or a raw pointer. The result may also be `()`. Everything else
   stays refused. That includes four things the type checker's FFI rule
   (E0910) allows: a `@repr(C)` struct, which can have a destructor, a C
   function pointer, a `take` parameter and a result of `Never`.
2. **How.** The call goes through the ordinary call builder, with a
   stand-in built from the signature. Argument evaluation, moves, loans,
   reservations and the ends of temporaries are those of any call. Only
   the choice of target changes. This is in the ownership MIR only. The
   older lowering keeps its refusal, so the new class stays out of
   `og_trust.trusted_fns`, which both lowerings read.
3. **Where.** Only in an executable, and only when no source of the
   compilation defines an `extern "C"` function with a body. The sources
   are the program, its packages, the library and generated code, used
   or not. The compiler allows `@export` on such functions only, so
   exports need no separate test. Every `--lib` build is excluded,
   because a library's roots are its exports. This removes the declared
   ways for C to call Andlang code. It does not show there are no
   others: the generated C `main` is one, and linked C code is not
   scanned.
4. **Reporting.** Each call of this kind is recorded when the call is
   built: the calling function, the call site and the declaration, which
   gives the C symbol and whether it is `@safe`. Only the symbols are
   printed. The record cannot be read back from the graph. Stand-ins
   are shared by descriptor (`oc_build.stand`), so a foreign function
   would be one callee with any host binding or library function of the
   same shape. The symbols a function reaches are the union over its
   calls: through wrappers, recursion and instances, and after census
   shards are merged. They are printed on a line of their own for every
   function that reaches one, whatever its fate. The list of a function
   that reaches a refused function may be short, since nothing is known
   of what a refused function calls. Such a function is open in any
   case. A function's fate does not change: rejected stays rejected and
   open stays open. A function that would be closed and reaches such a
   call is reported as admitted under foreign premises.
   Its census row carries a detail of its own in place of the empty
   detail of a closed function, so the tools that count closed rows
   (`tools/oc_verify.py`, the sharded merge) do not count it. `oc`'s
   verdict for a program stays true or false, with a note of the
   symbols, and the sweep treats that true as any other.

The premises, named by C symbol. They are the ones the verdict depends
on. Everything else `unsafe` code owes ([ffi.extern], Appendix A) still
holds and is not restated. Each is the obligation of the `unsafe` block
at the call site, or of `@safe` on the declaration, which asserts them
for every argument value, a null or dangling pointer included. The
compiler checks neither.

- The declaration matches the linked function's prototype and ABI
  ([ub.ffi]), and its results are valid values of their types
  ([ub.invalid]).
- Each call returns to its caller at most once, in the ordinary way. It
  does not return twice, jump past an Andlang frame or unwind into one.
  A jump past a frame skips its drops and `defer`s. A call may end the
  process instead, and nothing is then claimed about drops.
- It leaves the state the checker tracks as the graph has it, during the
  call and afterwards, by any route: a pointer it was given, one it
  kept, a thread or a handler it started. It frees, moves and
  reallocates nothing the program still owns, and it does nothing a live
  borrow forbids ([ub.alias]). Memory it hands out or takes back itself,
  as `realpath` and `free` do, is outside the graph.
- It runs no code of the program, during the call or later, on this
  thread or another, including code that then aborts. Rule 3 removes the
  declared ways only.
- A raw pointer passed to it points into storage that is still live, for
  as long as the function uses it. The graph and the core do not record
  which local a raw pointer came from. `span` in
  `compiler/src/interp_host.and` returns a pointer into its argument's
  text, and nothing checks that its callers keep that text until the
  call. `oc-drops` compares what each owned local holds at every such
  call (`HELD`), so the two sides must agree on what is live there. It
  does not say which of those locals the pointer needs.

Status. By 2.5 such a call is neither a binding nor a model, so every
claim that reaches it is unsupported, and the verdict is the checker's
admission only. A declared model, when selected, makes the claims it
covers conditional on it by name and discharges nothing. A checked
bridge to the function actually linked discharges what it covers of
these premises (`F`). What the caller owes at each site is separate. A
runtime binding in its place moves the provider's premises to the
runtime's row. The premises are listed under "Trust is temporary" below.

Limit on evidence. The interpreter refuses a function that contains a
call of a foreign function without a model, even on a branch that is
not taken. Compiled and interpreted runs therefore cannot be compared
for this rule, and the sweep reports such a program as not interpreted,
neither agreeing nor differing. Only a function that is never called
escapes the refusal. The rule rests on the argument above, on pinned
rows and on review.

The host-binding test was tightened first. A program's own declaration
of a runtime symbol used to count as the binding by name and arity. Its
types were not compared: `and_rt_cstr_len` declared as `(x: i32) -> i32`
was valid, with no mark. A declaration now counts as the binding only
with the parameter and result types the library declares the symbol
with, which the host table records (`core.HostFn.signature`). A call of
any other declaration of a runtime symbol is refused, and the reason
names the symbol. A compilation whose library declares one with other
types than the table gets no verdict at all. The library no longer
declares two runtime functions, `and_rt_command_run` and
`and_rt_command_spawn`. They have no entry, so a program's declaration
of either is refused. The interpreter is stricter still. It runs a
binding only from the library's declaration, or from generated code for
the two argument functions.

These are pinned (`stage0/tests/ownership_foreign.rs`). Each row asserts
the reason for its refusal or the mark it expects, because a refusal
for some other reason does not exercise the rule. No program that
breaks a C function's contract is run natively.

- Which calls: the same body with `atof` and with a host binding, the
  shapes of both parsers, a `@safe` call, each allowed type as a
  parameter and as a result, and a wrong declaration of a runtime
  symbol.
- The caller's operations: an argument that conflicts with a live loan
  is still rejected (both type checkers report E0601), and an argument
  that moves still moves when the result is unused (E0505 on a later
  use).
- The refusals: a `@repr(C)` struct, a C function pointer, a `take`
  parameter, a result of `Never`, an `extern "C"` body in an unused
  function of a package, a `--lib` build and the older lowering.
- The report: two foreign functions with one signature, and a foreign
  and a library function of one shape, keep their own symbols through a
  wrapper, a recursive pair and an instance. A rejected function and an
  open function that reach a foreign call keep their fates. The sharded
  census equals the serial one.

Effect on the count. At e40cce82 the type checker's recursive component
had 236 functions and called both parsers. Those functions and their
callers will carry the mark when they are decided. They are reported in
their own column and do not join the closed total.

Declined: runtime bindings for `atof` and `strtof`, one each. They would
move the two parsers under the runtime's row with no mark, by adding to
the runtime for the pilot's sake
([#246](https://github.com/acoliver/andlang/issues/246)), and every
other call of C would stay refused. At the cutover a program the old
checker accepted and the enforced one rejects is a real bug or is listed
with a justification (v0.2 plan, (b)3).

**Measured (2026-12-22, the 17 are decided).** `interp_parts` was the
last (b34aa484). Rows are census rows, as above.

| Functions | Rule | Commit |
|---|---|---|
| `parse_float`, `parse_f32` | foreign calls under named premises | 05810cc7 |
| `field_type` | copies bound from the view a call returns | 2a21adb4 |
| `assign` | a consuming loop over a computed list | b7051379 |
| `skip_args`, `variant_expr`, `prelude_ctor`, `enum_path_expr` | optional view parameters are fixed values | f161ca78 |
| `str_call` | static text tuples chosen by a match on text | 67ef609d |
| `protocol_iter` | a scoped tuple a call returns, taken apart | 55e8b97f |
| `protocol_for` | a guard may bind a part of a place | 27e3e124 |
| `std_generic_call` | a tuple of views of one place, taken apart | 6fa8474e |
| `expr_hint_inner`, `fmt_part` | options of views of a shared parameter | e620b212 |
| `interp_parts` | a `const` option of fixed views | b34aa484 |

With the last one, 276 rows that were valid with something open became
valid under foreign premises, and so did `interp_parts` itself. The
blocker report at e620b212 listed exactly these 277 as waiting on
`interp_parts` alone. They are 277 distinct functions too. The first
estimate was at most 262 callers.

None of the 277 joins the closed total, because the component calls the
two parsers and so reaches `atof` and `strtof`. Closed went 3,599 →
3,606 rows, all seven from new helpers, with nothing lost. Counted as
the earlier entries count it, by distinct function and without the
library, that is 3,470 → 3,477. In all, 283 rows are now valid under
foreign premises (6 before), 233 are valid with something open (509
before) and 36 are refused (37 before).

The sweep for b34aa484 covered 2,872 programs. The pilot answers true on
none of the 663 that both checkers reject or the 346 that run
differently compiled and interpreted. 18 runs hit the time limit; probed
again, each gave the row it had in the sweep before. Reviews and probes
found two unsafe versions of this rule before it was pushed. The commit
message describes both.

**Order from here (2026-12-22).** What deciding each group would free, by
the report at b34aa484. A function decided here may be refused next for
something else, so each figure is an upper bound.

| Group | Rows freed | Refused for |
|---|---:|---|
| `Parser.jump`, `Parser.cfg_pred`, `Parser.member`, `parser.drain` | 79 | a borrow bound on the right of `&&` (the first two); a view of a `mut` parameter; a generic definition that holds a `T` |
| `em_closure_signature`, `em_int_intrinsic`, `Strings.name` | 63 | an `Option[[String]]` of a local's list; a scoped call result (the other two) |
| the same three and `em_thunk` | 66 | `Option[[String]]` again |
| `json_borrow` | 11 | an array of scoped tuples |

The parser group comes first. Without `drain` its other three free 4, so
it needs a check of generic definitions as written, for every type. An
instance at a copy type cannot stand in for one: `dup[T]`, which returns
its argument twice, is valid at `i64` and wrong for a `String`. The emit group is
second. Two of its three functions are stage 4 of the call builder, so
that stage moves ahead of stages 2 and 3, whose predicted gain is 0 or
not stated.

**Measured (2026-12-22, the parser group).** All four are decided.

| Function | Rule | Predicted | Measured |
|---|---|---:|---:|
| `parser.drain` | a generic definition is checked by its instance at `String` (882c0914) | +8 | +8 |
| `Parser.jump`, `Parser.cfg_pred`, `Parser.member` | the three rules below | at most +71 | +77 |

The prediction for the second row was wrong by a slip in counting. It
subtracted the seven instances of `drain` from the 79, which counts
`drain` once. The report before the change lists 77 rows blocked only
by these three, themselves included, and those 77 are the ones that
closed. Closed went 3,619 → 3,708 rows: the 77 and 12 more from new
helper functions. Refused went 36 → 33, open 226 → 152, and the 283
rows under foreign premises did not change. Nothing was lost.

`drain` did not need a new check of definitions as written. A type
parameter is never a copy type in generic code, and `String` is an owned
type of one opaque leaf, so its instance stands for the definition. A
definition without such an instance is still refused.

The three rules:

1. An `if` whose condition joins `is` tests with `&&` may bind parts of
   a view a call returned. The view ends at the start of the `else`, and
   in the other arm after the last use of a binding.
2. A path that only returns ends the view at its start if it names
   neither the view nor anything seen through it. What follows in order
   still holds the view.
3. A name for text in a part of such a view is a shared reborrow of that
   part, held while the name is used.

Known refusals of legal programs: a returning path that reads the view
first and writes its source afterwards, and the same shapes inside a
closure or beside a `defer`.

Checks. The commit passed the full verify and a sweep of the 3,244 kept
programs. 42 programs became true, and the compiled and interpreted runs
agree on each. The pilot answers true on no program that both checkers
reject and on none whose runs differ. One program that only stage0
rejects is true, as it was before the change. Twelve programs timed out
in the sweep; probed again, each gave the result it had on main. An
independent review wrote 92 programs and found no unsafe acceptance. It
did not reach a true answer for text names (rule 3) and did not read the
validator. 26 further programs for text names and loops over them gave
true on the 6 legal ones and false on the other 20. Both checkers accept
two of those 20, wrongly by 7.6.2 and 7.6.3: one reads a pattern binding
after its source is replaced (#35), and one writes a field of `self`
while a view derived from `self` is in use.

**Measured (2026-12-22, from the emit group to call builder stage 3).**
Each row is a group of commits. "Callers" are functions that were valid
with something open and no longer are.

| Group | Predicted valid | Measured | Predicted callers | Measured |
|---|---:|---:|---:|---:|
| the emit group (27ab04e7) | 4 | 5 | at most 62 | 64 |
| `json_borrow` (0a4bf38f) | 1 | 1 | at most 15 | 15 |
| loops over lines and split pieces (489472a5) | at most 6 | 4 | at most 17 | 16 |
| casts between raw pointers (12a1805f) | at most 2 | 2 | at most 6 | 5 |
| scoped results holding part of a parameter (673055eb) | at most 3 | 3 | at most 5 | 2 |
| map loops, slices of a returned `ref` (1ff83a46, ed0b2d8d) | at most 4 | 2 | at most 31 | 1 |
| views named again, elements lent (c0e9bba3, 894c626b) | 3 | 3 | at most 27 | 27 |
| a static text fallback (ee195f80) | 2 | 1 | at most 2 | 0 |
| a `const` naming a scoped call result (4a1e852a) | 1 | 1 | 2 | 2 |

The emit prediction missed `dump_fn_sites`, which was refused for the
same rule, and the two callers that waited only on it. The 31 for the
sixth row assumed four functions. Two of them, `collect` and
`check_derive`, needed the rules in the seventh row. The fallback row's
second function, `observed_ensures`, is the one stage 3 decided.

Totals in census rows, from the stored census of each verified commit:

| | Parser group | Emit group | Before stage 3 | After stage 3 |
|---|---:|---:|---:|---:|
| closed | 3,708 | 3,784 | 3,847 | 3,859 |
| valid under foreign premises | 283 | 283 | 318 | 318 |
| valid with something open | 152 | 88 | 23 | 21 |
| refused | 33 | 28 | 12 | 11 |

Nothing was lost. Of the 12 rows stage 3 closed, three existed before
and nine are new helpers.

One rule was unsafe as first written. Text loops (489472a5) made a hole
in the plan of `var` views reachable: a loop's item stored in an outer
`var` kept no hold on the text, and the pilot answered true for four
programs that read it after the text was replaced. An independent review
found them. f8b44330 refuses such a `var`. The same hole was open before
text loops for a `var` set in a loop over a `const` array of text. There
the pilot answered true for programs both checkers reject (E0614). The
text is static, so nothing dangled. Those are refused now too, and so are
two legal programs in the kept corpus that were true before.

The sweep after stage 3 covered 4,294 programs with no timeout. The
pilot answers true on none whose runs differ, and on one that a checker
rejects, the unit-function tail in #249. Three earlier sweeps of these
groups had 68 timeouts between them. The last sweep settled all of them.

Stage 3 is not finished. The loan of a name for a scoped result can end
later than the name does, so three legal programs are pinned as pending.
Bound views over open argument holds are still refused.

**Measured (2026-12-23, the interpreter group).** Before any code the
prediction was five functions newly valid, at most 22 callers no longer
open and none lost. Measured: six functions, 17 callers, none lost. The
sixth is the library's `fs.read`, refused for the same rule as
`interp_host.read_bytes`. Later parts had predictions of their own.

| Part | Predicted valid | Measured | Predicted callers | Measured |
|---|---:|---:|---:|---:|
| alternatives that move, arms that never return (068b789c) | none recorded | 2 | none recorded | 2 |
| elements of a slice a call returns (c7649410) | at most 1 | 1 | close to 0 | 0 |
| scalar reads through a raw pointer (db48f41b) | at most 2 | 2 | at most 4 | 2 |
| `strip_prefix` bound by a test or a name (914d9d91) | at most 1 | 1 | at most 18 | 14 |

The parts add up to 18 callers because `interp.destroy_parts` counts
twice: it became valid in the first part and stopped being open in the
last.

| Census rows | Before | After |
|---|---:|---:|
| closed | 3,859 | 3,878 |
| valid under foreign premises | 318 | 334 |
| valid with something open | 21 | 4 |
| refused | 11 | 5 |

Of the 19 rows that joined the closed total, seven existed before and
twelve are new helpers. Of the six functions, three are closed and three
are valid under foreign premises.

The five still refused are `main`, `driver.fnv1a`,
`driver.build_executable`, `driver.build_units` and `Lower.lifted`. The
four rows still open wait on them.

**Raw pointers are a named premise (421ad2b0).** The pilot admits a
scalar read through a raw pointer, `add`, `offset` and `std.mem.free`. It
does not follow what the pointer reaches. A function that uses one is
valid under the premise `raw-pointer`: every such access is defined
([ub.deref], [ub.bounds], [ub.free]). `oc` prints the premise, and
`oc-census` lists it with the C symbols and leaves the function and its
callers out of the closed total. In the compiler 18 rows carry it. The
pilot answers true, under that premise, for programs that read freed
memory, read through null or read past an allocation. Both checkers
accept those programs too. Reads of other types and writes through a raw
pointer were refused then.

**Copies through a raw pointer.** The pilot also admits any copy value read
or written through a raw pointer, by a place such as `(*p).a` or `(*p)[i]`
or by `std.ptr.read`, `write`, `copy_overlapping` and `copy_nonoverlapping`,
and `std.mem.realloc`. The pointer, the indices and the value stored are
checked as operands. The premise `raw-pointer` then also covers writes: no
live borrow of the place is broken ([ub.alias]) and the place is not in an
immutable `static` ([ub.immutable]). Owned values read or written through a
pointer, and borrows of what one reaches, are refused. Refusals in `tests/`
and `std/` drop from 101 to 97.

**Found by review (152 programs, fixed in cf225aae and 0f5e5aaa).** The
pilot answered true for a program that reads freed text:
`if some(id(mk().as_str())) is Some(t)`, where `mk` returns a `String` and
`id` and `some` pass a view on. The rule against borrowing a temporary
looked only at arguments lent directly, and here the argument is the view
a nested call returned. The hole was on main before this group, and
binding `strip_prefix` results opened a second way to it. Both checkers
accept the program above ([#217](https://github.com/acoliver/andlang/issues/217#issuecomment-7980720753)).
The rule now follows such an argument to what the nested call was lent. It
also declines two legal `match` forms, which are pinned as pending.

The review also found that a function whose only use of a raw pointer is a
place, such as a write to `*p`, was listed without the premise. Every such
function is refused, so no verdict was wrong. The census now lists it.

A second review, of the group with those fixes, ran 159 programs. It
found no program that the group newly certifies and that uses freed, moved
or overwritten storage, outside the raw-pointer premise. About 14 of the
programs had errors of their own and tested nothing. None of its
`strip_prefix` programs was certified, so that part rests on the pinned
rows. It found three other things:

- `std.ptr.read`, `std.ptr.write`, the two copies and `std.mem.realloc`
  were listed without the premise. The pilot refuses all of them. Fixed in
  f459e6f9.
- The pilot answers false for a legal program in which a call that never
  returns takes a `mut` parameter while a view of it is live on the other
  path. The statement form was already false. It is pinned as pending.
- The premise of a destructor does not reach the functions that run it. In
  the programs tried, those functions were refused or open. This is not
  fixed.

It also found a `Display` implementation with the wrong signature that both
checkers and the pilot accept and that traps when run. The cause is in the
type checker and was there before
([#219](https://github.com/acoliver/andlang/issues/219#issuecomment-7983585354)).

**Final checks at f459e6f9.** The full verify passed with no function lost
and no unsafe oracle. A sweep of 5,039 programs against the build the
second review read changed no verdict and had no timeouts. The pilot
certifies eight programs whose compiled run differs from the interpreter.
Five rest on the raw-pointer premise and three have the wrong `Display`
signature. The last commit was not reviewed separately. It adds names to
the premise listing and two sets of test rows.

## Trust is temporary

Tracked in [#211](https://github.com/acoliver/andlang/issues/211).
"Trusted" names a premise that has not yet been retired. It is not an
exemption, and it applies to `std` and to the compiler as much as to
foreign code (2.5). Each release states which of these rows are still
premises. No report presents an unretired row as proved.

| Trusted at 0.2 | Retired by | Target |
|---|---|---|
| `std` bodies the Gate 3 candidate skips (`og_trust` stand-ins). Only the prelude files count as library here (`Globals.is_std`). The imported modules (`std.io`, `std.process`, `std.fs`, …) are checked as graph functions, and a `std` instance that calls program code is too (d9047d7d). Widening trust to them was declined on 2026-12-18. | The candidate decides every `std` function. A stand-in remains only as a checked summary of a function whose own table validates. | before 0.9 |
| Views returned by trusted `std` functions, shared (`Arena.get`, `List.get`) or `mut` (`Arena.get_mut`), lie in the arguments their signatures name and a `mut` one aliases nothing else live (`oc_elem.library_view`, `oc_leaf.forwarded`). This includes the items of the prelude iterators (`ArenaIter`, `MapIter`, `Keys`, `Values`). Under the first row and the scoped-results row, those items lie in the shared source of their `iter`, `keys` or `values`. `oc_proto` therefore reads them as views of that source without emitting the iterator, and only when both functions are `og_trust` stand-ins. | The same: the candidate decides the `std` body, whose own table then shows where its view comes from | before 0.9 |
| Consuming iteration over a trusted prelude collection (`for x in take xs`, `ListIntoIter`; d697a4a8, `oc_each.owned_elements`). The source moves into a hidden holder, so it counts as moved and any live borrow of it conflicts. Each turn a stand-in hands out a fresh owned item of the binding's shape, which aliases nothing live, and the holder's remaining elements are dropped by the trusted destructor at scope end. This extends the prelude-iterator premise of the row above from shared to consuming iteration. | The same: the candidate decides the `std` `into_iter`/`next` bodies and their destructor | before 0.9 |
| Scoped results (`GraphHandoff`): a scoped value's views come from the callee's declared origins, and the caller reads them only through the binding's grant | Per-function translation validation of the ownership lowering (row below) shows both on the emitted graphs | before 1.0 |
| `std` contracts beyond ownership signatures | [Standard library proofs](#standard-library-proofs-before-10) covering implementation, adequacy and requirements | Reference modules by 0.9, all of `std` before 1.0 |
| The ownership lowering (source to `CallGraph`) | Per-function translation validation or a proved lowering from the typed IR, so ownership is "checker proved", not "checker tested" | before 1.0 |
| The rest of the compiler: elaboration, move and initialisation checks, code generation | Proved or translation-validated against the Core semantics, phase by phase | before 1.0 |
| Runtime host bindings (`and_rt_*`) | The trusted base of 2.5, with declared models where results depend on them | named premise at 0.9, minimised before 1.0 |
| Foreign functions that are not host bindings (decided 2026-12-21). A direct call of one with a signature of scalars and raw pointers is a stand-in, only in an executable with no `extern "C"` function body. The premises, named by C symbol, are in the decision above: the declaration matches the linked function; each call returns at most once, in the ordinary way; the state the checker tracks is left as the graph has it, then and later; no code of the program is run. A function that reaches such a call is reported as admitted under foreign premises and counted apart. | A checked bridge to the function actually linked (2.5, `F`), for what it covers. A declared model makes the claims conditional and does not retire the row. A host binding in its place moves the provider's premises to the row above. | named by symbol in every report from 0.2; the compiler's own (`atof`, `strtof`, `realpath`, `free`, `mkdtemp`, `link`) bridged or bound before 1.0 |

## 7. Evidence to collect beyond the lexer

> **Proposed for 0.9** · [Sparquic #153](sparquic-protocols.md). Extend the two-package protocol exercise to independently specified application outcomes.

These experiments track [#97](https://github.com/acoliver/andlang/issues/97),
gaps 3 and 4. They do not change the release gates.

- **v0.4: first non-lexer proof.** For a function in `compiler/src` outside
  the lexer, record the time spent writing the proof separately from
  machine time to produce evidence and independently replay it. Identify
  the function, revision, tool versions and host. Publish cold and warm
  p50 and p95 for production and replay with sample counts, following
  [formal verification §6.3](../design/formal-verification.md#63-incrementality-operating-cost-and-coverage).
  If a step is manual or unavailable, say so rather than reporting zero.
  The lexer pilot did not record proof authoring time.
- **v0.7: first protocol.** For the two-package, single-threaded
  [reusable slot](../design/protocols.md#example-one-reusable-slot),
  export a ledger of well-definedness, initialization, guard coverage,
  feasibility, invariant preservation, simulation and convergence goals.
  Check the ledger against compiler identities and freshly generated
  goals. Replay the evidence independently. Change a transition or
  provider in a test copy and require the old evidence to fail the
  freshness check. Report costs as above. The illustrative SMT queries
  are not evidence about an Andlang implementation.

### Proposal for #202 — reuse proof rules outside the lexer

The experiment below extends [#103](https://github.com/acoliver/andlang/issues/103)
and the v0.4 measurement above. It uses the existing Core semantics and
Rocq replay. No syntax, runtime work or v0.2 gate is added.

**v0.3. Start with a guarded write and a client.** Use the
[logical slice case](https://github.com/acoliver/andlang/issues/200).
For a view starting at element 1 with length 2 in a four-element buffer,
index 1 changes only the third element. Index 2 must be rejected even
though the fourth element exists. Check a zero-length view too. Generalize
to a valid subview and arbitrary index. Record the premises that establish
liveness, write permission, extent and representable address arithmetic.

Build small lemmas for the guard, checked offset and preservation of
elements outside the write. Reuse ownership facts only where the checker
provides the corresponding evidence. Give the client a helper contract
and hide the helper body while replaying the caller, following
[Zean’s call example](https://github.com/okcontract/zean/tree/786dc6bf87afe55f49877adf85d7b6c834c107a0/examples/calls).
A helper that always refuses satisfies a weak safety claim. Require success
for every in-range index and unchanged contents on rejection. Change
`<` to `<=` and require the in-allocation counterexample above.

**v0.4. Try the same rules on a compiler function outside the lexer.**
Select a real bounded read, write or helper call. Name the rule reused
unchanged, any extra premises and each manual proof step. Record generation
and replay costs under section 7. If the case needs bespoke reasoning,
report why. Any automation must emit evidence checked against the same
semantics. A proof on a hand-built model alone cannot cover compiler code.

**Later controls, as the relevant operations enter the model**

| Case | Required observation |
|---|---|
| Overlapping move in each direction | Compare against the source before the move. Prove that the surrounding words remain unchanged. |
| Partially initialized storage | Preserve initialization on raw copies. Reject a typed read of an unwritten element. |
| Recoverable allocation failure | Inject failure at each acquisition, including the first. Dispose of the acquired prefix exactly once and preserve caller storage. A simulated early return tests cleanup only. |
| Loop or recursion | Separate safety of finite execution prefixes, the result on return and termination under a stated measure. |
| v0.6 threads experiment | Follow [Zean’s publication example](https://github.com/okcontract/zean/tree/786dc6bf87afe55f49877adf85d7b6c834c107a0/examples/atomic_publication). One writer initializes two slots before a release store. A reader observing that store via acquire must see initialized slots. Move publication before the second write or weaken either ordering and demand a counterexample under the stated model. Leave eventual visibility and machine-code preservation open. |

Keep the sequential and concurrent results separate. Where the admitted
fragment lacks an operation, record the missing rule and keep the
executable regression. Give proof credit only to the replayed claim.

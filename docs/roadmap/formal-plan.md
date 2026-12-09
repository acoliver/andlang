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
| Ownership model | Core0, Core1 and Core2 proved in Rocq with no axioms and nothing admitted, replayed in CI ([`formal/`](../../formal/README.md)). Eight fragments are proved beside it, separately ([#38](https://github.com/acoliver/andlang/issues/38)): indexed loans, early exits, reached defers, destruction order, borrowed closures, panics, view origins (the shapes of #15, #16 and #35) and the form of a checker's evidence. Two compositions are proved. `Composed.v` is Core0 with early exits, reached defers and terminal panic in one machine. `CallGraph.v` with `Effects.v` is a second machine beside Core2 that reuses its permission rules and soundness lemmas: a graph with an explicit call stack that has, together, calls, returned views, the two-phase receiver, early exits, reached defers, terminal panic, shared views that end at a checked last use, declared locals and destruction order, indexed views over a fixed collection, and a closure called where it is made. Its safety theorem is for a whole program under one invariant: there is no judgment for one function against its signature, every certificate in the tree is built by unrolling, the destruction theorem cannot yet be applied to a program that moves a value with a destructor, exclusive views are still lexical, and nothing translates Core2 or the surface language into the graph. Core2 itself is unchanged. For view origins there is a boolean validator of a checker's evidence, proved to accept exactly the certificates, and a search that finds the least one; environments are kept in one order, so equal ones are one row. Nothing connects the surface language or a checker to the rules; 19 paired programs in `formal/cases/ownership` are the checker's acceptance list, run by the compiler's test suite, and both compilers reject 7 of the 19 illegal ones today. |
| Reference interpreter | 539 of the 553 applicable run fixtures give the same output, status and panic text interpreted as compiled; none differs. 9 are refused, 5 of them at a C function the fixture declares itself, which has no model yet. A refusal is by function, when a run reaches it; interpreted, the compiler's own `lex` prints what the compiled one prints. All 23 of the runtime's functions are run as host bindings (2.5). Contracts are interpreted at every checking level. |
| Contracts in our own code | `compiler/src` has its first four clause lines, in `lexer.and`: `byte_is` and `bytes_at` state what they return, `bytes_at` through a definition without its loop and under the precondition that keeps its sum from overflowing. They are checked on every source file of the repository in the bootstrap tests, and a wrong body fails them there. `stage0/std` has one clause (`requires(safety)` in `ffi.and`). The run fixtures have 31 clause lines in 9 files. |
| Static verification | None. There is no `verify` command. |
| Borrow checker | Stage0's, with three known accepted use-after-free families: [#15](https://github.com/acoliver/andlang/issues/15), [#16](https://github.com/acoliver/andlang/issues/16) and [#35](https://github.com/acoliver/andlang/issues/35). |
| #36's examples | 19 contract queries and 18 protocol queries; Z3 4.14.0 gives every annotated result here, none unknown. They isolate obligations; they verify no Andlang code. |

So the formal work so far establishes properties of three small
calculi and of one interpreter by differential testing. No user
program and no line of the compiler is verified. The plan below is
ordered to change that with the smallest real artifacts first.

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

This is why the interpreter is on the formal critical path and not only
gate (b)2 of v0.2: it is the checker of counterexamples. It is also why
it must never guess: a refusal or a stop at undefined behaviour is a
correct answer, a different result is not.

### 2.4 Outcomes, identities and duties are in the core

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

A call the compiler cannot see into is one of three things, and reports
say which:

1. **A host binding.** The runtime primitives `std` is built on (23
   `and_rt_*` functions today). The interpreter is itself an Andlang
   program linked with the same runtime, so a binding is a call to the
   very function the compiled program calls. Trust in it is the
   runtime's row of the trusted base, stated once.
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
requirement forbids) · `vacuous` · `uncovered` · `conditional` (names
its premises) · `candidate` · `unknown` (budget exhausted or theory
missing) · `unsupported` · `tool-error` · `not-requested`.

Strict mode fails on anything but `proved`, and `conditional` where
policy admits the named premises. A timeout is `unknown`, never a
defect and never a pass.

### 2.8 Mutants are for our tests, not for users' proofs

#11 rules out mutation testing as a verification mechanism, and nothing
here uses it: weakness is shown by a replayed witness (2.3), not by a
surviving mutant, and strength by a uniqueness goal (the harness half
of DafnyCert, B3 in the corpus, without its mutant search). We keep mutating our own compiler's rules to measure
our *tests* (374 mutants of the interpreter's rules so far); that is
evidence about the toolchain's test suite and is labelled so.

## 3. Coverage matrix for #11

One row per requirement Andrew added. "First evidence" is the earliest
milestone at which a real artifact, not an example query, shows the
capability; "Stable" is where it is part of the shipped `verify`.

| # | Requirement | Mechanism | First evidence | Stable | Today |
|---|---|---|---|---|---|
| 1 | Diagnose inadequate proofs and specifications | Judgments I, A, R (2.1); statuses (2.7) | v0.2: lexer pilot, one function, I and A | v0.7 | the pilot's contracts are written and checked at run time; nothing is proved or diagnosed statically |
| 2 | Domains and outcomes checked directly | Case coverage, feasibility and uniqueness goals over the outcome algebra (2.4) | v0.6 | v0.7 | outcomes exist in the core |
| 3 | Proof coverage | Clause and site identities (2.4); dependencies of the replayed proof | v0.5 with `verify --aorte` | v0.7 | clauses have identities in the core; sites carry file, span, rule |
| 4 | Composition across calls and revisions | Contract projections in `.andi`; summaries; claim sets (2.6); requirement modules | v0.3: claim set and its diff | v0.7 | contracts are in the interface by spec only |
| 5 | Errors and resources | Outcome dispositions; must-settle duties in the ownership checker (2.4) | v0.6 | v0.7: lease example | ignoring a `Result` is a warning |
| 6 | Foreign proof boundaries | Bindings, models, premises (2.5); foreign records in `.andi` | v0.2: interpreter runs bindings and models | v0.8: SQLite case | all 23 runtime functions bound; no models; 5 fixtures stop at a foreign call |
| 7 | End-to-end proofs of demanding code | `proof` blocks and lemmas; goals exported for manual Rocq proof | v0.2: pilot goals are replayed by hand-off to Rocq | after 0.9 for relational and probabilistic claims | pilot: contracts written; goals and replay not started |
| 8 | Concurrency | Data-race freedom from `Send`/`Sync` in the ownership model; lock-order ranks; then histories | v0.6 with threads | lock order v0.8; the rest after 0.9 | sequential only |
| 9 | Separate, incremental, schedulable | Search, replay and certification as driver actions with their own cache keys (D022, D023 §6.3) | v0.3: actions and keys specified | v0.5 | ordinary builds run no solver |
| 10 | Symbolic protocols | Protocol declarations lowered to the same logic as clauses (2.2) | v0.7: single-threaded `Slot`, two packages | v0.8 | design only |
| 11 | Protocol consistency, service, refinement | Generated goals for initialisation, coverage, feasibility, preservation, progress; simulation relation | v0.7 | after 0.9 for concurrent refinement | design only |
| 12 | Conflicts across states, packages, revisions | Normalised goal identities; fail closed on contradictory replay | v0.7 | v0.8 | design only |
| 13 | Contracts and evidence in interfaces | `.andi` proof projection; provider binding records | v0.3 | v0.5 | D022 format not frozen |
| 14 | Protected intent | Claim set at the merge base (2.6); policy in the driver | v0.3: without a solver | v0.6: semantic compatibility | nothing |

What this does to the release gates:

- **0.9** ships `verify` with rows 1 to 6, 9, 13 and 14 stable in the
  sequential profile, and publishes this matrix with a status per row.
- **1.0** keeps D023's composed `E+S+V+L` gate and adds: `A` and `R`
  reported for the reference artifact, and every row of this matrix
  either stable or listed as open with its reason.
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
   whole path from clause to replayed evidence, once. Done so far: the
   contracts, run on every source with all contracts checked, and a
   test that a wrong body fails them. Not done: goals, Rocq replay, the
   weak-contract witness. Their design is
   [`contract-pilot.md`](../design/contract-pilot.md) (D030). Its first
   step is done: interpreted, the compiler's `lex` prints what the
   compiled one prints, which a test compares on three sources. Of its
   second, clauses have identities in the core; check sites do not yet.
3. **Gate 2, the interpreter, runs host bindings and models** (2.5), so
   a fixture that calls a foreign function is either run through the
   runtime or refused for a named missing model (5 are refused so
   today), and the interpreter is
   usable as the witness checker of 2.3.
4. **Gate 1's remaining model work is tracked as its own item:** index
   paths, early exits, `defer`, closures, drop order and panics. The
   checker still waits for it.

Not added to v0.2: `verify`, protocols, duties, the claim set. They
depend on formats v0.3 freezes.

## 5. Who does what next

| Work | Owner |
|---|---|
| Interpreter: host bindings for the runtime primitives, then declared models; remaining refusals | compiler lead |
| Lexer contracts and the pilot of gate 4 | compiler lead |
| Rocq model: a judgment per function with a composition theorem; moved values with destructors; loops by invariant; exclusive views by last use; closures as arguments; then a translation into the graph | formal track ([#38](https://github.com/acoliver/andlang/issues/38)) |
| Outcome, identity and claim-set records for the v0.3 `.andi` design | compiler lead, reviewed with the build agent |
| Verification as separate driver actions; the claim-set diff and its policy | build agent, in andlang-build ([#37](https://github.com/acoliver/andlang/issues/37)) |

This plan is reviewed when v0.2's gates close and before each later
milestone starts; a row that slips is moved in the open, with its
reason.

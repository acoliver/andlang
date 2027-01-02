# Design documents: which one answers which question

Start with [Verifying your programs](../verification.md) to run a
contract check and see how it differs from proving a requirement. The
[architecture](architecture.md) connects that workflow to the compiler.
This index points to the detailed designs and their evidence.

For the proposed library extension in #128 see
[Scoped slice partitions and array pipelines](array-pipelines.md).
Its proof obligations are proposals, separate from the adopted ledger.

See also the [informal intent RFC](informal-intents.md) for a proposed review
workflow alongside D028.

## Reading order

1. [`goals.md`](goals.md): what Andlang is trying to be, and what it is not.
2. The [decision log](decisions.md) records who adopted each policy and
   when. See D017 for formal methods, D022 for separate compilation,
   D023 for formal verification, D028 for checked intent, D030 for
   the gate 4 pilot and D031 for the standard library. When documents disagree about a deliverable,
   follow the decision log and the plan it references.
3. [`formal-verification.md`](formal-verification.md): the theorem ledger and
   the verification architecture. §1.3 is the ledger of what is claimed;
   §6.2 is the milestone table (what each version must prove); §6.3 is
   incrementality and operating cost.
4. [`../roadmap/formal-plan.md`](../roadmap/formal-plan.md): D028. The plan
   that extends D023: the three judgments (I/A/R), the evidence rules, the
   coverage matrix for #11, and what changes inside v0.2.
5. [`formal/README.md`](../../formal/README.md): what is actually proved
   today, per theory, with the exact theorems and the replay instructions.
6. [`../roadmap/v0.2-plan.md`](../roadmap/v0.2-plan.md): the v0.2 gates and
   the seven approved decisions, including the rule that the proof precedes
   the checker.

## Question to document

| Question | Document |
|---|---|
| What are we trying to prove? | Theorem ledger, `formal-verification.md` §1.3; coverage matrix, `formal-plan.md` §3 |
| What can be proved, and when? | The First evidence / Stable columns of the coverage matrix; the claims ruled out for 1.0 in `formal-plan.md` §3 |
| What must be proved about `std` before 1.0? | [Library coverage, proof obligations and release check](../roadmap/formal-plan.md#standard-library-proofs-before-10) |
| What is proved today? | `formal/README.md` (per theory, with exact theorems); `formal/pilot/Report.md` (the lexer pilot's rows) |
| How could the compiler represent ownership tables? | [Andlang evidence prototype](ownership-evidence.md) |
| What is the evidence rule? | D028 §2.3 in `formal-plan.md`: proved only by independent replay; refuted/weak only by a run witness |
| What is the report vocabulary? | D028 §2.7 in `formal-plan.md`; the pilot fixes its machine-readable spelling in `formal/pilot/Report.md` |
| What precedes exist for each property? | [`contract-research.md`](contract-research.md), and the survey table below |
| How do contracts, protocols and proofs fit together? | [`contract-adequacy.md`](contract-adequacy.md), [`protocols.md`](protocols.md), [`contract-pilot.md`](contract-pilot.md) |
| What is the interpreter's role? | [`executable-core.md`](executable-core.md) (gate b2); D028 §2.3 makes it the checker of counterexamples |
| What are the approved decisions? | `decisions.md`, D001 onward |
| What is deferred, and why? | `formal-plan.md` §3 (not credible for 1.0 as composed claims) and §4 (changes to v0.2) |
| What will the specification logic be at 0.9? | `formal-plan.md` §6 |
| Which illegal programs must the v0.2 checker reject? | [`formal/cases/ownership`](../../formal/cases/ownership/README.md): paired illegal and legal programs, with the ones still accepted named |
| Where should the replacement ownership checker run? | [Proposed integration and cutover](ownership-migration.md) |
| How do I choose and test the next checker change? | [Gate 3 development loop](ownership-workflow.md) |

## The survey: the precedent for each target property

`contract-research.md` is organised as evaluation tasks: each entry states the
question a source informs and the experiment that tests its limits. That is the
right shape for the work. This table is the cross-cutting view: per Andlang
target property, the published work the corpus cites for it and what the
corpus takes from that work. The third column paraphrases the corpus entry;
it is not the source's theorem statement, and for a source's exact claim the
source itself is the reference. One row has no corpus entry yet and says so.

| Andlang target property | Precedent | What the corpus takes from it | Corpus ID |
|---|---|---|---|
| Ownership soundness (no use after free, no double free) | RustBelt (Jung et al.) | Safe clients proved against abstraction invariants, including libraries with unsafe implementations and a specified memory model. The corpus files it under concurrency; Andlang's own ownership proofs are in [`formal/README.md`](../../formal/README.md) | D1 |
| Absence of run-time errors (AoRTE) | SPARK/GNATprove | No corpus entry yet. The corpus cites SPARK for subprogram and package contracts (A6, G7), not for its run-time error conditions; an entry with a source and a limit to test is owed before this row is relied on | none |
| Contract refinement (implementation meets specification) | SPARK, ACSL and JML contracts; Dafny | Contract cases, complete and disjoint behaviours and exceptional exits compared, with explicit coverage across all selected exits (A6); module refinement with private definitions and explicit reveals (G8) | A6, G8 |
| Contract adequacy (spec covers the domain) | Specifying Reusable Components (Polikarpova/Furia/Meyer); completeness checking (Heitmeyer et al.) | An abstraction and observational equivalence defined before uniqueness is asked; tabular requirements checked for gaps and conflicts against a separately defined domain | A2, A3 |
| Protocol refinement (state machine) | Event-B; IronFleet; Verus transition systems | Distinct well-definedness, initialization, feasibility, invariant, guard, simulation and convergence goals; system laws separated from protocol and implementation; tracked permissions derived from transitions | G1, G4, G6 |
| Resource leaks / must-settle duties | Lightweight modular resource leak verification (Kellogg et al.); Checker Framework | Responsibility for mandatory calls tracked through ownership transfers, extended from calling close to proving its post-state | C2 |
| Race freedom / concurrency | RustBelt; Iris linearizability; Deadlock-free Channels and Locks | Safe clients against abstraction invariants; linearizability under separation logic; order constraints combined with communication obligations, with a lock/channel cycle as a negative case | D1, D2, D3 |
| Foreign trust boundaries | Verified Software Toolchain (VST); SQLite's documented contracts | How a C specification, memory ownership and implementation theorem could connect to the compiled artifact (F1). SQLite is documentation, not a proof: a real counterexample to "error implies no resource", supplying premises until discharged (F2) | F1, F2 |
| Mathematical artifact boundaries | Fiat-Crypto; HACL*/EverCrypt; s2n-bignum | Mathematical operations connected to word representations and implementations; machine-code proof boundaries and ISA assumptions audited against a pre-optimization IR boundary | E2, E5 |
| Constant-time / leakage | Verifying Constant-Time Implementations; The Last Mile | Pairs of executions compared under a stated leakage model; the claimed artifact verified, not just functional equivalence | E3 |
| Vacuity / "proof tells us too little" | Vacuity detection in temporal model checking (Beer et al.); Dafny proof dependencies; static coverage (Tomb/Joshi) | A conditional guarantee can succeed because its trigger never occurs; solver evidence mapped to assumptions, statements and goals; unused facts separated from semantic omissions | B1, B2 |
| Uniqueness / underconstraint | DafnyCert (Silva et al.) | A uniqueness harness; relational underconstraint witnessed by two validated permitted abstract outcomes | B3 |

The rule from the corpus applies to every row: a paper, third-party verifier
success, bounded exploration or benchmark is evidence about feasibility. Only
D023-compatible replay earns an unconditional checked label within the declared
model. A citation supplies precedent, never proof credit.

## Proposals for review

[Collection identity, storage and performance requirements](goose.md)
maps the relevant Goose sources to Andlang's ownership model, build
policy and verification obligations. See the
[proposed schedule](../roadmap/goose.md) for feature-level gates.

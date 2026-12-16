# Research corpus for contract adequacy and end-to-end verification

Companion to the [design](contract-adequacy.md) and [issue 11](https://github.com/acoliver/andlang/issues/11). These are annotated primary sources, standards and implementation references. The questions below are Andlang evaluation tasks. A citation supplies precedent, never proof credit. The labels are stable references for follow-up work. Read A3, B2, C2, D2 and D3 first.

## A. Requirements, completeness and refinement

| ID | Source | Result to use and limit to test |
|---|---|---|
| A1 | Dijkstra, [Guarded commands and a calculus for program derivation](https://www.cs.utexas.edu/~EWD/transcriptions/EWD04xx/EWD418.html) | Work backwards from each exit guarantee. Test that a divergent implementation cannot satisfy a termination requirement. |
| A2 | Heitmeyer, Jeffords and Labaw, [Automated consistency checking of requirements specifications](https://doi.org/10.1145/234426.234431) (1996) | Check tabular requirements for gaps and conflicts against a separately defined domain. A consistent table may still encode the wrong policy. |
| A3 | Polikarpova, Furia and Meyer, [Specifying Reusable Components](https://arxiv.org/abs/1003.5777) (2010) | Define an abstraction and observational equivalence before asking for uniqueness. Two maps with different bucket layouts should compare equal. Two materially different balances should not. |
| A4 | Naumchev and Meyer, [Complete contracts through specification drivers](https://se.inf.ethz.ch/~meyer/publications/methodology/drivers_TASE.pdf) (2016) | State laws spanning multiple calls as separately verified clients. Try a debit, fee credit and recipient credit where each routine meets a local but insufficient contract. |
| A5 | Liskov and Wing, [A Behavioral Notion of Subtyping](https://doi.org/10.1145/197320.197383) (1994) | Use behavioral substitution for interface changes, including history constraints. Test domain narrowing, wider writes and newly possible failure despite an unchanged type signature. |
| A6 | [SPARK subprogram contracts](https://docs.adacore.com/spark2014-docs/html/ug/en/source/subprogram_contracts.html), [ACSL language reference](https://www.frama-c.com/download/acsl-implementation-26.1-Iron.pdf), [JML reference](https://www.openjml.org/documentation/JML_Reference_Manual.pdf) | Compare contract cases, complete/disjoint behaviors, exceptional cases and write footprints. SPARK contract cases and exit cases have different completeness rules. Require explicit coverage across all selected exits. |

## B. When a successful proof tells us too little

| ID | Source | Result to use and limit to test |
|---|---|---|
| B1 | Beer et al., [Efficient detection of vacuity in temporal model checking](https://research.ibm.com/publications/efficient-detection-of-vacuity-in-temporal-model-checking) | A conditional guarantee can succeed because its trigger never occurs. Check that successful acquisition is possible under the required environment. Temporal vacuity has several definitions. Report the exact check. |
| B2 | Tomb and Joshi, [Static Coverage in Deductive Software Verification](https://repositum.tuwien.at/bitstream/20.500.12708/219562/1/Tomb%20Aaron%20-%202025%20-%20Static%20Coverage%20in%20Deductive%20Software%20Verification.pdf) (FMCAD 2025), and [Dafny proof dependencies](https://dafny.org/blog/2023/10/27/proof-dependencies/) | Map solver evidence to assumptions, statements and goals. Separate unused facts from semantic omissions. In Fig. 5 median overhead was roughly −4% to 6% across projects, aggregate overhead roughly 20% to over 73%. Measure tails and retries. A different sufficient proof may use different facts. |
| B3 | Silva et al., [DafnyCert](https://arxiv.org/abs/2611.15548) (November 2026 preprint) | Check a uniqueness harness. Their automatic strong cases had median 2.6 s per method. Their weak certificate route uses mutants and witnesses, median 35 s on automatically certified weak cases. Exclude that route. Seek two validated permitted abstract outcomes instead. This witnesses relational underconstraint, a weaker claim than two executable implementations. Their timings cannot predict Andlang latency. |

## C. Obligations, state and failure

| ID | Source | Result to use and limit to test |
|---|---|---|
| C1 | Strom and Yemini, [Typestate](https://www.cs.cmu.edu/~aldrich/papers/classic/tse12-typestate.pdf) (1986) | Index legal operations by resource state. Reject a query after release or reuse of an uncertain transaction. Legal operations alone permit indefinite retention. |
| C2 | Kellogg, Shadab, Sridharan and Ernst, [Lightweight and Modular Resource Leak Verification](https://doi.org/10.1145/3468264.3468576) (2021), [Checker Framework resource leak checker](https://checkerframework.org/manual/) | Track responsibility for mandatory calls through ownership transfers. Extend the criterion from calling close to proving its post-state, including close failure. Test aliases, wrappers and early errors. |
| C3 | O’Hearn, [Separation Logic](https://discovery.ucl.ac.uk/id/eprint/10075346/1/O%27Hearn_AAM_sl-cacm-cameraready.pdf) | Frame unrelated state across calls. Use consumable ownership and a representation invariant to link ghost lease IDs to real handles. A logic allowing arbitrary resource disposal needs an additional obligation discipline. |
| C4 | Taft et al., [CockroachDB, SIGMOD 2020](https://www.cockroachlabs.com/pdf/cockroachdb-the-resilient-geo-distributed-sql-database-sigmod-2020.pdf) | Database case study. Specify transaction visibility and recovery at the adapter. Exercise lost acknowledgement, rollback failure and retry. The library contract must justify the particular backend guarantees used. |

## D. Concurrency and progress

| ID | Source | Result to use and limit to test |
|---|---|---|
| D1 | Jung et al., [RustBelt](https://doi.org/10.1145/3158154), [RustBelt meets Relaxed Memory](https://doi.org/10.1145/3371102) | Prove safe clients against synchronization abstraction invariants, including unsafe implementations and a specified memory model. Recheck publication with insufficient ordering. |
| D2 | [Proof Automation for Linearizability in Separation Logic](https://iris-project.org/pdfs/2023-oopsla-diaframe2-final.pdf) (OOPSLA 2023) | Use logically atomic specifications to connect concurrent histories to sequential operations. Two separately locked calls can still double-grant a job. Test the compound operation. |
| D3 | Leino, Müller and Smans, [Deadlock-free Channels and Locks](https://pm.inf.ethz.ch/publications/LeinoMuellerSmans10.pdf) | Combine order constraints with communication obligations. Start with blocking mutex acquisition. Include a lock/channel cycle as a negative case before admitting mixed waits. |
| D4 | Reinhard and Jacobs, [Ghost Signals](https://arxiv.org/abs/2010.11762), D’Osualdo et al., [TaDA Live](https://www.cs.toronto.edu/~azadeh/resources/papers/tada-live.pdf) | Prove selected progress properties under explicit fairness and environmental obligations. Test a live loop retaining a lease despite correct accounting on all returns. |
| D5 | [TLA+ tools](https://github.com/tlaplus/tlaplus) | Explore bounded protocol histories and counterexamples as a diagnostic option. A finite exploration only covers its stated model. A source correspondence proof is still needed. |

## E. Demanding mathematical examples and artifact boundaries

These examples exercise general proof facilities. No particular algorithm, library, curve, or cryptographic suite is a language requirement.

| ID | Source | Result to use and limit to test |
|---|---|---|
| E1 | [CoqPrime](https://github.com/thery/coqprime) | Separate expensive certificate discovery from checking primality for the exact value. A range predicate cannot replace this result. |
| E2 | [Fiat-Crypto](https://github.com/mit-plv/fiat-crypto), [HACL*/EverCrypt](https://hacl-star.github.io/HaclValeEverCrypt.html) | Connect mathematical operations to word representations and implementations. Audit which properties survive each extraction and backend step. |
| E3 | Almeida et al., [Verifying Constant-Time Implementations](https://files.usenix.org/s3fs-public/cdn/sec16_paper_almeida.pdf), [The Last Mile](https://arxiv.org/abs/1904.04606) | Compare pairs of executions under a stated leakage model. Verify the claimed artifact. Functional equivalence alone allows transformations that change information leakage. |
| E4 | [RFC 9180](https://www.rfc-editor.org/rfc/rfc9180.html), Alwen et al., [Analysing the HPKE Standard](https://bblanche.gitlabpages.inria.fr/publications/AlwenetalEurocrypt21.pdf), Blanchet et al., [CV2EC](https://bblanche.gitlabpages.inria.fr/publications/BlanchetBoutryetalCSF24.html) | A protocol example where probabilities, adversary capabilities and exact version matter. The 2021 analysis addresses a particular draft mode and setting. Require a checked correspondence to the selected implementation and security game. |
| E5 | [s2n-bignum soundness notes](https://github.com/awslabs/s2n-bignum/blob/main/SOUNDNESS.md) | Compare machine-code proof boundaries, ISA assumptions and proof audit procedures with D023’s pre-optimization IR boundary. |

## F. Foreign trust boundaries

| ID | Source | Result to use and limit to test |
|---|---|---|
| F1 | [Verified Software Toolchain](https://vst.cs.princeton.edu/), [Verifiable C](https://vst.cs.princeton.edu/veric/) | Evaluate how a C specification, memory ownership and implementation theorem could connect to Andlang. Require agreement on concrete layout, calls, external effects and the compiled artifact. VST is a precedent, no mandatory backend change. |
| F2 | SQLite [opening](https://www.sqlite.org/c3ref/open.html) and [closing](https://www.sqlite.org/c3ref/close.html) contracts | Real counterexample to error implying no resource. Distinguish null, failed open with handle, close busy and deferred reclamation. Documentation supplies premises until independently discharged. |

## G. Symbolic protocols and modular refinement

The [protocol design](protocols.md) combines these techniques. The [18 protocol queries](protocol-examples.smt2) isolate selected obligations. File placement and review policy are Andlang engineering decisions.

| ID | Source | Mechanism adopted and test of its limits |
|---|---|---|
| G1 | [Event-B proof obligations, appendix B](https://wiki.event-b.org/images/SM%26D-KAR.pdf), [Rodin handbook](https://www.csa.iisc.ac.in/~deepakd/fmse-2024/refinement/rodin-doc.pdf) | Generate distinct well-definedness, initialization, feasibility, invariant, guard, simulation and convergence goals. Test a refined guard disabling a required service. Add explicit input availability. |
| G2 | Abadi and Lamport, [The Existence of Refinement Mappings](https://www.microsoft.com/en-us/research/publication/the-existence-of-refinement-mappings/), Lamport, [Specifying Systems](https://lamport.azurewebsites.net/tla/science.pdf) | Model invisible steps, histories and temporal behavior. A simple forward mapping may be insufficient. Check divergence and observable events independently. |
| G3 | de Alfaro and Henzinger, [Interface Automata](https://web.cs.wpi.edu/~heineman/html/teaching_/CS562/p109-de_alfaro.pdf) | Distinguish environment inputs from provider outputs. Name the admissible environment. Compatibility with some environment is too weak for claims over every required deployment. |
| G4 | Hawblitzel et al., [IronFleet](https://www.microsoft.com/en-us/research/wp-content/uploads/2015/10/ironfleet.pdf) (SOSP 2015) | Separate system laws, protocol and implementation. Check the refinement links and liveness assumptions. Reject a locally correct implementation that never serves a pending request. |
| G5 | Hance et al., [Sharding the State Machine](https://www.usenix.org/conference/osdi23/presentation/hance) (OSDI 2023) | Localize global state ownership. Exercise a cross-worker exclusive grant and prove that a locally authorized action preserves the global invariant. |
| G6 | [Verus transition systems](https://verus-lang.github.io/verus/state_machines/), [generated token API](https://verus-lang.github.io/verus/state_machines/examples/counting-to-2.html) | Derive tracked permissions from transitions. Add a separate non-discardable duty where eventual disposal is required. Test token duplication, stale use and a live loop retaining authority. |
| G7 | [SPARK package contracts](https://docs.adacore.com/spark2014-docs/html/ug/en/source/package_contracts.html) | Publish abstract state, initialization and dependencies. Keep the representation relation local and checked. Replace a free list without invalidating consumers of the abstract state. |
| G8 | [Dafny reference](https://dafny.org/dafny/DafnyRef/DafnyRef), [module exports](https://dafny.org/latest/OnlineTutorial/Modules) | Support predicate-constrained values, structured calculations, module refinement, private definitions and explicit reveals. Test a caller that can prove its goal only by depending on a private implementation detail. |

## H. Proof maintenance

[Zean 0.2.2](https://github.com/okcontract/zean/tree/786dc6bf87afe55f49877adf85d7b6c834c107a0)
is an implementation reference for the proposed
[edit comparison](../evals/proof-maintenance.md). Replay Andlang evidence in Rocq.

| ID | Source | Question and negative control |
|---|---|---|
| H1 | [Checked bindings](https://github.com/okcontract/zean/blob/786dc6bf87afe55f49877adf85d7b6c834c107a0/docs/verification.md#checked-local-bindings) | Does an unchanged proof survive renumbering and reject an ambiguous match? |
| H2 | [Correspondence](https://github.com/okcontract/zean/blob/786dc6bf87afe55f49877adf85d7b6c834c107a0/docs/architecture.md) | Can a fresh export with swapped successors pass? State which capture and source facts remain trusted. |
| H3 | [Proof cost](https://github.com/okcontract/zean/blob/786dc6bf87afe55f49877adf85d7b6c834c107a0/docs/automation-measurements.md) | Hold the contract and model fixed when comparing automation. Confirm that each variant still rejects a bad write. |

## Evaluation practice

For each adopted technique record the exact source version, theorem used, applicability conditions, independent replay route, unsupported constructs, negative fixture and cost on real Andlang code. A paper, third-party verifier success, bounded exploration or benchmark is evidence about feasibility. Only D023-compatible replay earns an unconditional checked label within the declared model. See the [solver examples](contract-examples.smt2) for small discriminating queries.

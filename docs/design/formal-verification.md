# Formal verification for Andlang

Andlang's verification design covers the programs developers write,
the tools that build them and the connection between the two.
[Verifying your programs](../verification.md) shows what you can run
today. The [v0.2 gates](../roadmap/v0.2-plan.md) record implementation
progress and the limits of the current proofs.

**Adopted design.** D023 sets the assurance boundary. D028 extends it
with [contract adequacy and whole-program requirements](contract-adequacy.md)
and [protocols, refinement and package interfaces](protocols.md).
The [formal plan](../roadmap/formal-plan.md) records the amendments,
coverage matrix for [#11](https://github.com/acoliver/andlang/issues/11)
and delivery order. See also the [research corpus](contract-research.md),
[contract examples](contract-examples.smt2) and [protocol examples](protocol-examples.smt2).

## Executive summary

Give every shipped language feature a formal meaning. Use it to prove
that implementations meet their contracts, that contracts cover the
required cases and that the contracts together imply independently
stated application requirements. Apply these checks to the self-hosted
compiler, verifier and standard library as well.

Start with ownership soundness and a checked absence-of-runtime-errors
(AoRTE) proof on real lexer code. Ship useful static verification
**before 0.9**. The composed assurance theorem is a **1.0 release gate**.
A reproducible bootstrap provides regression evidence. A correctness
claim also needs an independent check of the properties being claimed.

Keep Rocq as the independent foundation. Give the self-hosted compiler and solver workers the job of
finding evidence; give independently checked rules the job of accepting it. Start with a verified VC
generator (VCG) on a small verification IR and a verified connection back to the core. Use direct
SMT-LIB for search and replay evidence against the exact goals in Rocq. Apply the same workflow to
ordinary program contracts and the compiler's implementation invariants, and prove phase refinement
against independent specs where it matters.

For 1.0, the **source-to-LLVM-IR assurance profile** starts at source
bytes and resolved inputs and ends at the exact pre-optimization module
submitted to a pinned LLVM. Prove source properties and their preservation
through that point. Trust the pinned LLVM continuation, linker, loader
and named runtime and platform assumptions for delivery. A machine-code
theorem would require separate evidence.

## Decision (D023, approved 2026-12-06)

- Prove the ownership core in Rocq before enforcing v0.2 exclusivity; keep the executable core
  interpreter. Use the same semantics for verified VCG, self-verification and compilation
  correctness (D017).
- Ship `andlang verify` before 0.9: modular AoRTE first, then useful functional contracts.
  Proof search, replay and certification are separate, bounded, incremental actions. Unknown,
  assumed and tested are never synonyms for proved.
- Replace D019's mandatory certification route and proposed 0.9 claim (approved). By 1.0 require source-bound, proof-backed compilation through a pinned LLVM IR
  boundary for a published profile; document every downstream trust assumption. CompCert is
  not a supported prerequisite.
- Keep D022's direct LLVM path for ordinary dev/release. No solver or proof replay in normal
  builds; no implicit optimization assumptions from contracts.
- Verify meaningful parts of the compiler and `std` starting at v0.2, with a named claim and
  artifact for each. Containment, unsafe and foreign interfaces get explicit effects and trust
  boundaries, not implied coverage.

The [standard library release requirement](../roadmap/formal-plan.md#standard-library-proofs-before-10)
extends the initial examples to all of `std` before 1.0. Library-wide
proofs and the composed D023 argument for a particular program have
different scopes. Both are required.

### Runtime cost of verification

Run verification during an explicitly requested build or offline against
saved artifacts bound to the exact build. Keep proof search, replay,
certificates and ghost state outside the shipped program. A missing proof
leaves the claim open or fails a build that requires it. Never substitute
runtime monitoring for an unresolved obligation.

Reuse type information and tests the program already performs only at
zero incremental runtime cost. For example, an existing successful
nonempty test establishes a length bound. Verification must introduce
no second test, saved length, witness field, allocation or extra copy.
Even a single extra comparison costs something.

Select executable assertions and [contract modes][spec-contract] independently.
Ordinary bounds checks and validation of external inputs retain their own
semantics. Requesting verification never enables additional checks.
For a fixed target, profile and contract mode, compare emitted code and
data layouts with verification off and on. Require identical executable
output after removing build identifiers and debug information, unless a
separately validated optimization removes work. Offline replay leaves
the submitted artifact unchanged.

## 1. Baseline and semantics

### 1.1 Baseline at the original audit

This section records the 2026-12-05 audit at `b3b8d31d`. For current
coverage see the [ownership model](../../formal/README.md), the
[lexer pilot](../../formal/pilot/Report.md) and the
[interpreter](executable-core.md).

- [Contracts §19][spec-contract] specifies ordered `requires`/`ensures`, `requires(safety)`,
  `old`, `result`, invariants and final-program `all` / `safety` / `none` checking. Release
  defaults to `safety`; these switches don't turn off D008 arithmetic traps. They do not
  license optimizer assumptions.
- `stage0/src/check/contracts.rs` checks function preconditions at callee entry; `old` is
  captured before the body under the `all` guard (currently int, float and bool only). When
  needed, a one-pass loop turns early returns into breaks to a common normal-return check.
  Trait clauses are inherited; E1104's source-text restriction and the parameter-name
  restriction are not proofs of behavioral subtyping. `invariants.rs` uses hidden pure methods
  for non-generic structs, with visible-method entry, `mut self` exit and constructor-result
  checks, skipping pure methods to avoid recursion. This is not a general invariant theorem
  over all ways to expose values.
- `ContractsOn(level)` and `ContractFail(side, text, function)` in stage0 IR represent a
  runtime guard and a `Never`-typed diagnostic-panic path; the C emitter uses `AND_CONTRACTS`
  and records caller context for preconditions. The Andlang port has corresponding nodes and
  contract/purity checks in `compiler/src/{check_contracts,check_purity,ir}.and`. Don't infer
  axioms by reverse-engineering these runtime branches. Retain typed clauses, runtime mode,
  source origins and blame IDs separately before inserting checks.
- `pure fn` is executable, not logic. E1101 restricts parameter modes, effects and calls, but
  a pure function may allocate, panic or diverge. Stage0 and the port exempt `std` pure bodies
  from normal purity enforcement; those bodies need proof or named summaries. Audit implicit
  effects (`Drop`, `defer`, builtins and resolved trait calls) independently, not just
  explicit calls.
- `ghost` and `proof` are reserved, not implemented or specified constructs. Loop
  specifications appear in the full spec; stage0's `loop_specs` rejects them. Compare spec and
  runtime behavior on a clause that itself traps, especially `old`, before claiming uniform
  contract blame. Fix mismatches by conformance decision, not by giving a second meaning to
  the same source.

### 1.2 Semantic artifacts and assurance profile

Use a versioned, deterministic elaboration relation on source bytes, an explicit package graph and an
explicit target/profile. Specify lexical Unicode and newline rules, grammar/disambiguation,
resolution/coherence, inference or checking witnesses, constants and desugaring. Define dynamic
meaning via elaboration to a small core, as in [§20][spec-sem]. Do not use the production elaborator
or its IR dump as the definition of `Elaborates`. Pin the source inventory and all imported interface
facts. Completeness of inference and error recovery is separate from soundness of successful
elaboration.

Define a typed core configuration with live places and projection paths, initialized/moved bits,
owning roots, loans/permissions and allowed derived origins, stack frames, pending cleanup and a
store of abstract allocations. Fix sequencing including argument evaluation, two-phase activation,
match and short-circuiting; map drop/overwrite, moved fields, scope exits and `defer` to explicit
cleanup events. Immutable statics and static borrows may be shared; `static mut` is unsafe and not
part of the safe frame theorem. Specify unbounded traces and divergence using a labeled small-step
relation; prove an executable fuelled interpreter agrees on completed runs and finite prefixes. Out
of interpreter fuel is not an observed program panic or a proof of divergence. Use the oracle for
`comptime` and differential testing; only covered constant evaluations used in assurance get replayed
or validated.

Events/outcomes distinguish return with value and observable store, modeled external calls/I/O,
defined panic with blame, process abort, optional unwind and caught panic after cleanup, divergence,
resource limits, and stuck/UB. Project away administrative steps, private addresses and
non-observable allocation identity, not source-visible effects, trap reasons or promised cleanup
order. Relate memory states across representations via live objects, provenance, alignment,
initialized bytes, tags and layout; don't identify an abstract reference with an arbitrary integer
address. `Result.Err` is a normal return. Define resource assumptions (stack, allocation, external
progress) explicitly; they are not encoded by inserting `assume false`.

Publish a machine-readable feature matrix with separate columns for **ownership**, **deductive
proof**, **LLVM refinement**, and **native artifact**. The initial targets are Linux x86-64, Linux AArch64 and macOS arm64,
subject to the [target reviews](../roadmap/v0.2-plan.md). The proposed 1.0 LLVM profile
is a closed graph of safe, sequential modules with static Andlang package selection,
`panic=abort`, one pinned data layout/ABI per target and no discretionary LLVM IR passes for its
first configuration. It covers fixed-width integers, bool, char, unit, arrays/slices/UTF-8 views,
records/tuples, enums/Option/Result, matching, structured control, direct calls/recursion,
`ref`/`mut`/`take`, default derived returns including scoped aggregates, and deterministic supported
`Drop`/`defer`. Begin with concrete types; admit statically resolved generic instances only when
checked against the source template and the concrete witnesses/layouts. Provide at least one checked
bounded-buffer/sequence abstraction used by the reference corpus; allocation or its trusted wrapper
must be explicit. No silent coverage for all library collections, floats/SIMD, arbitrary dynamic
dispatch, explicit-origin extensions, mutable derived returns in the VCG, concurrency/interior
mutability, `unsafe`, FFI bodies, unwind, WASM, ThinLTO/PGO or dynamic replacement. Frontend/source
feature support is broader than the profile; some core ownership rules can be proved independently of
codegen. Admission is fail-closed on reachable code, generated glue, imports and ABI features. A
partial component result has an explicit open-world boundary.

### 1.3 Theorem ledger

`B` = source bytes and exact resolved imports; `C` = canonical typed core; `L` = decoded pre-opt LLVM
module; `A` = typed interface/primitive assumptions; `T` = target/layout/contract/panic
configuration. `Obs` includes finite outcomes and infinite behaviors on related states, with the
projection defined above. A non-trace property (such as a frame over observable roots) transfers only
via the explicit related-state relation at its observation points, not from trace inclusion alone.
The following are **required statements**, not claims of existing proofs:

```text
S (ownership):  SafeCore_T(C) ∧ CheckCore_T(C, A) = accept ∧ Env(A)
                ⇒ every reachable state preserves typing/ownership and can step
                   or has a defined outcome; no stuck/UB (defined panic allowed).
E (source):     CheckElab_T(B, witness, C) = accept
                ⇒ Elaborates_T(B, C) with the source meaning, including contracts.
V (logic):      CheckCore_T(C,A) = accept ∧ VCG_T(C,A,G) = Ok(goals)
                ∧ Replay(goals, π) = accept
                ⇒ for every related entry satisfying requires and Env(A), all
                   executions satisfy requested safety/frame/exit goals G;
                   total goals also imply termination for terminating externs
                   under specified resource assumptions.
L (lowering):   LinkCore_T(C,A) ∧ CheckLower_T(C, actual_module, witness) = accept
                ⇒ WF_T(L) ∧ no new LLVM UB on related defined executions
                   ∧ ObsLLVM_T(L) ⊆ ObsCore_T(C), modulo the stated projection
                   and only the explicit resource/environment policy.
X (deployment): L and V (and E for source claims), plus LLVM/ABI/runtime/link/
                load/environment fidelity ⇒ G transfers to delivered runs in
                scope. The downstream fidelity premise is not proved by L.
```

For `L`, quantify over all modeled environments satisfying `A`, all target behaviors and their
related source initial states. Preserve failing enabled contracts as defined behavior even when no
`V` permission to assume or erase them is available. Require matching termination and panic
classifications, and a progress/non-stuttering argument so the IR cannot introduce divergence on a
terminating source run. Model resource failure explicitly; a weaker resource-extended theorem
transfers safety only on covered prefixes and does not by itself transfer completion. An IR syntax
verifier proves neither `L` nor the source mapping. Re-checking arbitrary core proves `S`, not `E`: a
mistyped constant or wrong call can still type-check.

### 1.4 Neutral root of trust and artifact binding

Mechanize the core judgments, ownership metatheory, ghost erasure, a Hoare/wp calculus and its
soundness in Rocq. Prove that VC reconstruction refines this calculus and that each accepted
certificate proves the **exact** reconstructed formula. Begin with independently regenerated goals;
preserve that option as the Andlang VCG becomes the fast producer. It can also emit cutpoints,
normalization and simulation witnesses, but the checker must locally justify every rule, premise,
successor and obligation, and reject incomplete graphs or implicit axioms. A perfect proof of the
wrong SMT query is not assurance.

For `E`, use a small Rocq lexer/parser specification executable in logic over exact bytes, plus
certificate-checked resolution, checking, constant evaluation and desugaring. A proposed production
parse tree is a witness, not an input axiom. Check AST/token completeness, EOF, binding identities
and selected imports; compare canonical structural core, not only a pretty dump. While `E` is
incomplete, publish **core-only** reports. For the exact LLVM endpoint, validate the emitted
restricted SSA representation and bind it to codegen input: use a canonical textual IR realization
for assurance initially (including all semantic attributes, globals and data layout); check decoded
bytes against its formal AST, pass those very bytes to the pinned LLVM reader/worker, and explicitly
trust that reader and subsequent LLVM. Ordinary C API builds may dump IR for diagnosis but a checked
dump does not certify a separately generated in-memory module. A future C API assurance handoff
requires a checked readback and an explicit trust statement about its faithful view of the actual
module.

| Boundary | Proved or replayed | Still trusted / assumed |
| --- | --- | --- |
| Logic | Rocq checks proof terms; metatheory and the VCG/certificate theorems | Rocq kernel implementation, declared logical axioms and audited evaluation primitives, host execution; specification adequacy |
| User source/core | `S`, `E` where enabled, `V` with explicit contracts | Accuracy of user requirements, external specs until discharged, resource and input hypotheses; unresolved elaboration is TCB only for a conditional source reading, not a source-proof label |
| Checked LLVM artifact | `L` against the pinned, explicitly supported IR semantics | Faithfulness of the modeled IR subset to pinned LLVM; LLVM importer/API, optimization, codegen, object writer, later link/load/runtime and hardware |
| Delivery | Hash/manifest binding, compatible symbols/ABI and reproducible invocation | Build/install integrity after checking, OS, platform/SDK, foreign code satisfying assumptions, CPU/ISA, toolchain binaries; no promise against a compromised replay host |

At first use kernel-checked computation/proof terms for release replay, with independent Rocq
validation (including `rocqchk` and a transitive assumptions report). No admitted lemmas, permissive
oracles, unchecked `native` shortcuts or solver-derived axioms in the release dependency closure.
Where a standalone extracted checker is used for speed, distinguish its TCB (extraction, OCaml
compiler/runtime, wrappers and I/O where applicable) from independent in-Rocq replay, which is the
release authority. Root source bytes can be represented by checked literals; manifest digests provide
identity/provenance, not a theorem that a file or executable was read correctly. Retain enough inputs
for a clean replay that doesn't load a compiler-produced trusted theorem library.

Self-hosted stages may optimize proof search, and can prove that their VCG meets its spec, but they
cannot issue the verdict for their own soundness. The checker and its proof of soundness pre-exist in
a different implementation and logic; check a new implementation's outputs against that root before
accepting any claim about the new implementation. Bootstrap fixed points and diverse
double-compilation address provenance, not semantic equivalence. Diagnose threats including stale
`.andi`, forged VCs, unsound solver rules, omitted CFG edges and module swaps. Solver and certificate
parsers are untrusted inputs; resource-bound and isolate workers. A corrupt kernel or platform is
outside this model. Audit theorem statements as well as proof scripts.

## 2. User formalism and modular verification

### 2.1 Clauses, logic and effects

- Keep executable `requires`/`ensures` source semantics, evaluation order, `result` on normal
  return, and `old` at entry. Introduce a distinct **proof-only clause modifier** (syntax RFC;
  examples use `ensures ghost ...`) for unbounded quantification and immutable logical
  snapshots, never silently skip existing runtime clauses. Forbid an executable clause from
  depending on ghost values. `old` in the logical fragment denotes an entry projection of
  mathematical values, not a shallow pointer alias or an executable clone. For executable
  `old`, model snapshot work, evaluation order and traps.
- A predicate must be well-defined in the states in which it's evaluated. Prove non-panicking
  termination and effect freedom before lifting an executable `pure fn` into logic;
  alternatively use a separately specified logical model with a checked correspondence lemma.
  Partial expressions generate definedness VCs under their guards. `i < a.len() && a[i] == v`
  doesn't read out of bounds when the guard is false; the reverse may trap. A proof-only `int`
  is mathematical; an executable expression on `usize` retains target-width behavior even when
  it appears inside a contract.
- Logical expressions: bools, math integers, fixed-width words, immutable sequences/finite
  maps, total algebraic models, equality and `forall`/`exists` with typed binders. Prefer
  bounded forms (`forall i in 0..len => P(i)`), encoded as guarded quantification, not
  enumeration or loop unrolling. Existential witnesses, explicit lemma application and
  eventually triggers guide search; no effect on truth. Expose opaque definitions by default;
  reveal selected equations with checked lemmas. Recursive logical functions need well-founded
  definitions. Unsupported theory rules remain unproved.
- A `ghost` binding snapshots a logic value; a `proof` block may introduce witnesses, split
  cases, apply lemmas and check assertions. No writes to executable state, I/O, drops of live
  runtime values, moves/borrow extensions observable by runtime code, trusted arbitrary
  `assume`, or runtime control dependent on proof state. Prove erasure preserves core behavior
  and ghost recursion cannot manufacture facts by divergence. Example of rejection: a ghost
  length choosing the index of an executable store. Keep executable `assert`/`debug_assert`
  behavior distinct from proof assertions.
- Type invariants are established at construction and proved at observable boundaries,
  including callbacks/escapes and public results, not just one syntactic return. A module may
  temporarily open an invariant while it has exclusive access; no reentry/export of the
  invalid representation. State restoration or disposal on panic separately. Trait/witness
  substitutability: trait pre implies implementation pre; implementation guarantee implies
  trait post/frame/panic and termination guarantees under the trait pre.

Infer a conservative `reads`/`modifies`/effect summary from modes, places and callee summaries. An
ordinary borrow reads its reachable modeled footprint; `mut` can write the borrowed root, `take`
transfers ownership (don't frame or resurrect the moved value), fresh allocations are private until
exported. Prove that the write footprint is disjoint from framed initialized places, including
implicit drop/effects and slice paths. Disjoint fields can have disjoint regions; index loans
conservatively borrow the collection per [own.excl]. Exclusive access by itself does not prove
precise field-level framing or semantic noninterference across `unsafe`, callbacks or interior
mutation. Export narrower optional `reads`/`modifies` clauses only after checking their refinement;
track I/O/allocation/termination/panic independently from writes. `pure` has no caller-visible writes
or IO in this fragment, not an unconditional `no_panic`.

Start with heaps represented as disjoint value roots, lens-like paths and immutable models of slices;
use explicit regions where aliasing matters rather than globally havocing memory. Shared derived
results carry their verified origin set. Initially exclude contracts across live returned exclusive
loans; when admitted, close the frame when the loan ends (possibly a pledge/prophecy), not at the
callee's return. Type soundness of scoped containers doesn't make that proof automatic. Use
Iris-style permissions for selected unsafe library abstractions only when necessary; don't impose a
separation-logic UI on most users. Resolve effects by declaration IDs, never by names like `len`.

### 2.2 VCG and an example

Normalize typed core to a single CFG with explicit source-mapped checks, call summaries, loan/cleanup
events and normal/panic edges. Define forward reachability and a backward wp over cutpoint-free
pieces; choose SSA/block parameters to avoid exponential duplication at joins. Prove normalization
and cutpoint completeness, including `continue`, early exits and cleanup. Check actual entry
assertions, not just an isolated implication detached from execution. Loop cutpoints prove
initialization, guard definedness, preservation on each backedge after cleanup, and exit/break facts;
havoc only the proved or conservatively inferred modification set. Supplying an invariant never
assumes it at entry. Partial correctness permits divergence but requires AoRTE on all finite
prefixes. `decreases` proves well-founded descent (nat or lexicographic ranks, with nonnegativity) on
each iteration or recursive call within an SCC; for total correctness require the same of calls and
modeled cleanup. Proof search fuel is not a program termination argument.

At a call, evaluate arguments in source order, prove the callee's precondition and
separation/initialization requirements, havoc its write roots, and assume its proved or explicitly
imported post on normal return only. Use its panic summary on exceptional edges; unresolved extern
effects must not default to empty. Check mutually recursive partial summaries with an induction on
finite execution prefixes; for total summaries require a decreasing SCC measure. Never discharge an
SCC by assuming the universal theorem being established.

Illustrative (logic syntax not yet committed):

```andlang-fragment
fn find_byte(xs: [u8], key: u8) -> usize?
    ensures ghost match result {
        Some(j) => j < xs.len() && xs[j] == key,
        None => forall j in 0..xs.len() => xs[j] != key,
    }
{
    var i: usize = 0
    while i < xs.len()
        invariant i <= xs.len()
        invariant ghost forall j in 0..i => xs[j] != key
        decreases math(xs.len()) - math(i)
    {
        if xs[i] == key { return Some(i) }
        i += 1
    }
    None
}
```

The guard proves both bounds and representability of `i + 1`; the partial prefix invariant
establishes the `None` result, not merely absence of a trap. Do not use arbitrary logical integers to
justify a signed division result without matching the spec's truncation and remainder rules.

| Site | Obligations (in addition to ownership and initialization) |
| --- | --- |
| Arithmetic | D008 range for `+ - *` and negate; nonzero divisor and exclude signed `MIN / -1` **and** `MIN % -1`; valid shift count; per-operation cast semantics; plain wrapping/saturating ops retain their specified results |
| Array/slice/string | Index bounds, checked length/range arithmetic, and UTF-8 endpoint validity where required, before access; allocation bounds separately modeled |
| Option/Result | `.unwrap()`/`.expect()` require the success tag; an explicit `Err`/`None` or propagation is not a panic; prove any argument evaluation too |
| Contract/assertion | Caller requires, enabled assert/contract definedness and truth, invariant on publication and callee normal ensures; safety requires at unsafe interfaces only as an explicit boundary obligation |
| Calls and cleanup | Frame, preconditions, required resources, normal/exceptional outcomes; explicit `panic` and unknown faults distinct from the requested AoRTE set |

Default `--aorte` includes all enumerated language checks in the admitted profile and reports
beyond-scope causes (OS abort, OOM, stack exhaustion and external faults). An intentional `panic` is
reported separately and defeats `no_panic`; `no_panic` means no modeled panic at all under entry
assumptions, not no hardware faults. Report reachable dependencies with missing summaries rather than
claim caller coverage. `--contracts` adds functional post/invariant goals; `--total` adds checked
termination goals. No flag promotes open assumptions.

### 2.3 Panic and foreign boundaries (#10)

Preserve D010 abort by default. Before v0.4 fixes the ABI, adopt a dual-exit source semantics for
opt-in containment, not general-purpose exceptions. Model `Raise(k,s)`, the ordered cleanup
transitions, `Caught(k,s')` and `Abort`; no code resumes in the panicking frame. Start with genuinely
read-only or owned-state boundaries: the callable has no borrowed captures or hidden capability to
mutate host-reachable state; transfer owned state and dispose of it on failure. On catch, prove the
host footprint unchanged except named allowed effects; resources in scope are dropped exactly once
unless explicitly forgotten or otherwise accounted for. Prove cleanup itself cannot panic for
boundaries promising to return on a panic. Nested panic during cleanup or failure to restore the
required invariant aborts, never exposes invalid state.

For a renderer that cannot transfer ownership, prefer staging with a checked commit on success, or
`no_panic` for the mutation. Add proof-only `ensures_on_panic(kind, state)` (illustrative syntax) for
exclusive mutation only after the VCG knows cleanup edges: on every modeled recoverable panic, prove
the caller-visible post-cleanup invariant plus the exceptional frame. Prove staged rollback as an
explicit operation, not as a consequence of exclusivity. No postcondition on process abort, and no
promise of rollback of IO. An open proof is not permission to reuse torn state: fall back to
owned-state isolation, discard/quarantine with a specified protocol, or abort.

Define FFI interface records for representation, ownership/escape, aliasing, callback/reentry, input
validity, side effects, panic and thread affinity. Record symbolic specification separately from its
implementation digest and which conditions are discharged. `@safe`, `@safety_doc_only`, a signature,
`requires(safety)` and `pure` on a trusted builtin are not proofs of foreign behavior. Catch
supported Andlang panics **inside** an export wrapper before returning an ABI status; no unwinding
through incompatible frames. Check C ABI and runtime stubs separately. Unsupported unsafe code
becomes an explicit assumption at a reviewed wrapper or excludes the graph from the closed profile.
Never turn `unsafe` UB into a catchable event. No in-process promise for OOM/stack overflow/native
corruption or untrusted plugins; use process or suitable WASM isolation. Shared memory/atomics need a
memory model and a concurrent proof rule, not a copy of the sequential frame rule.

### 2.4 Proof search, acceptance and developer experience

**Choose direct [SMT-LIB][smtlib] from a small typed logical AST**, not an Andlang-to-WhyML
transformation in the trusted path. Why3 is the best comparison tool: WhyML's VC generation,
transformation library, session management, prover drivers and interactive handoff could get broad
proofs running sooner. But trusting its transformations and drivers, on top of ours, would enlarge
the core assurance claim; making them proof-producing is not free. Allow a Why3 export for
experiments/manual search or as a fallback producer if it produces evidence replayable against the
original core goal. Its official distribution describes the core as LGPL 2.1; upstream license also
identifies a linking exception and separately licensed GUI icon sets, including possibly
noncommercial ones. Do not repackage the GUI unreviewed.

Use **cvc5** as the first proof-producing worker; use **Z3** independently for diagnosis,
quantitative comparison and difficult search. Accept neither plain `unsat` nor agreement between two
solvers. At v0.2 generate QF goals with linear integer comparisons/ranges, Booleans and selected
finite word operations; replay with proof-producing Rocq arithmetic and small checked word lemmas,
not an unrestricted SMT translator. Next enable a pinned cvc5 Alethe subset (start with
resolution/congruence and linear arithmetic; add word rules under tests). Import steps by
reconstruction in Rocq against the in-logic formula; neither SMT serialization nor the proof reader
can supply axioms. [Carcara][carcara] can elaborate coarse steps and triage solver output; it is an
independent implementation, not the metatheory of those steps. SMTCoq is a certified-checker
precedent; its published solver support is not a promise of coverage for a particular cvc5 release or
all array and quantifier rules. Missing rules, skipped steps and proof holes are open; fall back to
verified reflection or explicit lemmas on the same goal, not blanket acceptance.

Keep **Rocq**: D017/D019 continuity, kernel-checked inductive/coinductive models, Vellvm and
Iris/RustBelt ecosystem, and proof terms for reflection/replay. **HOL4** (LCF-style) gives direct
composition with CakeML/Pancake and verified Dafny artifacts; use it for a native experiment, not a
second unconditional foundation for the primary claim. A theorem in one assistant doesn't establish
the interpretation of an AST imported into the other. The [Lean 4 comparison](https://github.com/acoliver/andlang/pull/231)
explores an alternative proof environment. The [proof-system decision](https://github.com/acoliver/andlang/issues/225#issuecomment-7721479785)
retains Rocq for v0.2 and all obligations in #211. A port with separate
semantics needs a checked correspondence before it can contribute to
that argument.

| Precedent | Specific lesson for Andlang |
| --- | --- |
| [SPARK/GNATprove][spark] | Separate flow checks from Silver-style AoRTE and functional guarantees; report kinds of failed obligations and non-covered code, not one score. Don't import all Ada proof levels or count a justified suppression as a proof. |
| [Dafny][dafny-ref] | Use explicit loop cutpoints and ranks, opaque local models, proof split points and resource counts. Keep user-facing verification responsive without requiring it in compile. Its normal solver/compiler pipeline isn't the HOL4 research pipeline. |
| [Verus][verus] | Distinct exec/spec/proof modes, erased witnesses, small solver contexts. Linear ghost permissions are useful at raw boundaries, not needed for every ordinary borrow. |
| [Creusot][creusot] | Use ownership for value-model framing and abstract library views; study prophecy only for contracts about state after a returned exclusive loan. Why3 is a credible search prototype. |
| [Prusti][prusti] | Extract permissions from the compiler's move/loan facts, and check them rather than infer an unconstrained heap. Viper-style permission encoding is a fallback for more expressive borrowing; don't depend on a Rust compiler frontend. |

Reports give per-goal and per-function statuses: `proved` (exact checked property and premises),
`conditional` (list unresolved external assumptions), `counterexample` (validated concrete execution
where possible), `unproved:model` (abstract candidate, possibly spurious), `unknown` with reason
(`timeout`, memory or search budget, missing proof/replay rule), `unsupported` (feature/span) and
`tool-error` (crash, invalid certificate, corrupt input). Display deliberately unrequested goals
separately. Strict verification fails on all incomplete required goals, missing dependencies or
unapproved assumptions; labels do not affect ordinary build success. Counterexamples show blame,
path, relevant inputs and model assumptions; replay feasible ones in the reference interpreter. Check
for vacuous success: report unreachable entries/call sites and inconsistent assumption sets where
established, require witness fixtures for release corpus entries, and do not treat an unknown
satisfiability query as a satisfiable precondition.

**Check elision is a separate verified transformation.** Default: keep every check required by the
chosen mode. Ordinary sound range/flow analysis can eliminate redundant tests (for formal mode, prove
or validate that pass). For proof-directed elision, verify a site-specific implication from reachable
states, with exact artifact/profile, assertion identity, contract and provider proofs; preserve
operand evaluation effects and ordering. Removing an entire runtime predicate/snapshot additionally
needs termination and no observable failure/effect (including resource effects as modeled). A callee
precondition cannot be elided at unchecked entry points on the strength of a callee body proof;
retain an entry wrapper or prove all callers in the particular graph. Unsigned arithmetic also
traps on overflow unless an explicit operation selects another behavior. Never use an unchecked contract to justify `llvm.assume`,
alias attributes or UB; `@assume_contracts` is outside the closed profile. Enable elision only by
explicit artifact/flag in a distinct build action after a preservation proof; no solver launch or
proof replay occurs on the default path.

## 3. Self-verification: what each phase owes

The production compiler is the first demanding client, not the first TCB. Keep tests for Rust stage0
parity and stage2/stage3 convergence; neither counts towards the following properties. Verify source
algorithms in the same language-facing tool; independently define phase relations and accept only
results whose proof or per-artifact certificate composes with the root.

| Component | Local claim to start with | Additional correctness claim / evidence |
| --- | --- | --- |
| `lexer.and`, `lex_strings.and` | Cursor bounds/UTF-8 boundaries, fallback consumes input, spans ordered and within input; AoRTE and progress | On successful lexing token/trivia sequence and logical spans are exactly the lexical relation on bytes, including EOF. Table/keyword resolution agrees with independent spec. |
| `parse_*.and`, `parser.and` | Cursor respects EOF, AST IDs valid, reading or bounded recovery progresses | Accepted trees (not recovery placeholders) consume all tokens and match grammar, precedence and disambiguation; span/grammar validation connects to source. Don't promise diagnostics completeness. |
| `check_*.and`, `sigs.and`, `types.and` | Resolved ID/type table invariants, substitution coherence, bounded or decreasing worklists | Acceptance witness checks resolution, typing, effects, methods and `copy`/`scoped` propagation against independent declarative rules. A well-typed but wrong overload breaks `E`. |
| `flow*.and`, `cfg.and`, `check_borrow.and`, `check_excl.and` | Valid edges, monotone join, termination and over-approximate initialized/moved and loan-live states | Prove transfer and conservative joins simulate reachable states; witness includes drops, loops/backedges, partial moves, reborrows, origins and two-phase activation. Acceptance implies `S`; false rejections are a separate quality metric. |
| IR arenas/AIR | In-range handles with right sorts, dominance, init/drop flags and complete CFG exits | Typed core → AIR, including drop insertion, contract lowering, match and generic dispatch, refines semantics. A valid SSA graph can compute the wrong answer. |
| LLVM lowering | Representation and well-formedness, ABI checks and deterministic emission | Per-pass simulation and validation of actual IR (`L`); link lemma checks symbol/witness compatibility and assumptions across separately checked modules. |
| Andlang VCG/proof tooling | Correct dominators/cutpoints and substitution, exact obligations/read sets; parser bounds | Output checker relates all generated obligations to the independent calculus; reject missing, swapped or fabricated goals. Proof-search tooling never defines its own soundness. |
| `std` | Sequence/UTF-8 models, container capacity/content, initialized prefix and allocation failure; panic/frame summaries | Prove selected slice/byte ops and bounded containers first; for a selected unsafe-backed wrapper discharge representation, aliasing and ownership obligations in the low-level model before certifying safe clients without that assumption. |

Use a functional reference implementation or checked witnesses instead of rewriting a whole phase in
the proof assistant if checks can be small. Split pure algorithms from filesystem, diagnostics
presentation, platform interop, complex generics and unsafe allocation; pass typed inputs and verify
the core algorithms with narrow contracts. Keep a reviewed inventory of paths not in the fragment,
and test rejected/assumed edges. Safe callers of unproved libraries get conditional results, not a
blanket `std` exemption. Prove checker soundness over all admitted inputs, not just the compiler
corpus; prove specific compiler modules against real invariants, not just a mirror AST that never
runs. A fully verified compiler executable is not the proposed 1.0 claim; per-output certificates
remove compiler mistakes as a logical premise for that profile, not the need to bound build integrity
and delivery.

## 4. External options: evidence, licenses and maturity

License/status review as of 2026-12-05. Assess **specific repositories, revisions and modes**, not
the word “verified” in a project title. MIT/BSD permits commercial source/binary redistribution with
notices (and BSD-3's non-endorsement); copyleft permits commercial distribution **subject to its
terms** (source, notices, and library replacement/relinking as applicable). A paper's Creative
Commons license is not a code or binary license. No unverified dependency is approved for bundling: a
pinned source + binary SBOM, runtime linkage/embedded code inspection, file-level notices, platform
SDK rights and review of copyleft compatibility are release criteria. Until then use separately
installed tools, not unreviewed images or vendor models. No local performance benchmarks of these
candidates were run.

### 4.1 Verified VCG and Verified Compiler for Dafny (CPP 2026)

[Paper][verified-dafny], §§2–6; [pinned artifact][dafny-artifact]. Closest match for the
architecture, not a reusable Andlang frontend. The HOL4 artifact connects a fuelled imperative
semantics, a relational wp calculus, and an executable, proved VCG. `vc_ok` plus valid VCs implies
successful source execution and specified results. It supports mutable locals, arrays including
nested (not true multidimensional) arrays, while loops, and mutually recursive methods. Values
include mathematical integers, booleans, strings and arrays; arrays are default-initialized in the
model, not arbitrary as in full Dafny. It doesn't supply Andlang ownership, fixed-width checked
arithmetic, manual lifetime/destruction, or native ABI/FFI semantics. Object support is not in that
subset. Array framing via variable names is not arbitrary element framing.

The extended **untrusted** Dafny frontend emits S-expressions consumed by the formal backend. It
freshens names, removes assertions and lowers to CakeML AST, erasing annotations. Successful
compilation and a source evaluation ending in `Rcont` imply a related, successful CakeML evaluation
(with adjusted fuel); this is not a general panic/divergence theorem. The formal VCG plus proved
assertion truth makes the successful-execution antecedent useful; an arbitrary `forall` expression
isn't necessarily executable. The paper reports 18 examples compiled and run as machine code. The
displayed composed `91` functional result is an `AppReturns` theorem about the **CakeML closure**;
there is a downstream verified CakeML compiler to modeled ISAs, not a theorem in §5 about a specific
installed executable. `Swap`'s VC is also proved; the paper says SMT integration and less manual
composition are future work. The pinned scripts and [merged compiler PR][dafny-pr] are evidence of a
working research artifact, not full Dafny feature coverage or proof throughput.

Code at the paper's revision inherits [CakeML BSD-3][dafny-artifact-license]; the paper is CC BY 4.0
per [arXiv record][dafny-record]. The [known related frontend fork][dafny-fork] has an MIT root
notice; upstream Dafny's MIT grant excludes separately noticed Coco code. The [Coco generator
notice][coco] is GPL-2.0-or-later with an exception for generated output as specified there. The
standard tool uses MIT [Boogie] and [Z3] and a .NET toolchain. This proof doesn't require trusting
their usual verification results. Exact frontend revision and redistribution closure of its
.NET/NuGet packaging for the paper are **not verified here**; no need to ship it. HOL4/Poly/ML terms
are below. Learn from the theorem layering and checked assert erasure; do not inherit an unbound
source-to-AST handoff.

### 4.2 Verified native compiler projects

**CakeML.** [Backend proof][cake-paper], [space theorem][cake-space],
[repository/targets][cake-backend], [releases][cake-releases]. Significant strict ML subset; verified
parsing/inference and in-logic bootstrapping, a verified GC and bignums, exceptions and an external
FFI model. Backend encodes actual bytes. Repository target families are x86-64, ARMv7 (`arm7`; the
backend paper used ARMv6 terminology), ARMv8/AArch64, RISC-V, MIPS and Silver/`ag32`; verify the
exact configuration/theorem and release binary rather than equate target directories with turnkey
platform support. Default theorem admits resource-limit exits; the space theorem supplies a separate
premise for preserving liveness. Check initial machine state, installed code/data and FFI behavior;
OS and bootstrap/install glue are not universally proved. Active releases are evidence of maintained
tooling, not proof that its GC-managed representation would be suitable for Andlang layout,
borrowing, Drop, platform ABI, or latency. Best as a precedent or for small proof tools, not as a
general translation of Andlang memory to ML references.

**Pancake.** [Driver paper][pancake], [source and proof tree][pancake-code], [NEWS][pancake-news].
Low-level imperative words/shaped structs, explicit memory, loops/calls/FFI and modeled shared memory
events; no automatic GC or Andlang type/memory discipline. Reuses CakeML below WordLang. Main-entry
refinement down to encoded machine code in the cited paper is conditional on source definedness,
model/installation premises and enough resources; a proved stack bound is available for the
restricted recursion fragment. Do not infer reentry, linker, arbitrary concurrent device semantics or
fully verified user proofs from that result. [2026 follow-up][pancake-viper] verifies driver
properties using Viper/Silicon, but identifies the transpiler as trusted. Master NEWS documents
standalone native builds for x64, ARM8 and RISC-V and targets x64, arm8, mips, riscv, arm7, with
`ag32` removed; current export or exception syntax is not evidence that the cited theorem covers
those features. Driver performance evidence is application-specific; measure our own code. Best
native candidate for small static-memory Andlang kernels with explicit traps, one entry point, no
unwind and limited/no non-tail recursion.

**CakeML/Pancake redistribution.** [CakeML's BSD-3 grant][cake-license] covers the compiler/proof
source including Pancake subject to file notices; verify which runtime/stub source is embedded in
distributed outputs. [Build instructions][cake-build] use [HOL4][hol-license] (BSD-3 terms, explicit
third-party files), [Poly/ML][poly-license] (LGPL 2.1 text) and GMP for that build. The [GMP
library][GMP] offers LGPLv3 or GPLv2 (or later, per grant). Honor GMP and Poly/ML source/linkage
terms if distributing them; no need to ship proof-build tools or bundled OS/driver code with user
output. The [Pancake arXiv record][pancake-record] says CC BY-SA 4.0 for the preprint. Viper, LionsOS
and seL4 are demonstration dependencies, not compiler requirements; [Silicon][silicon] is MPL 2.0 and
[seL4][sel4-license] publishes component-specific terms (kernel GPLv2). We did not clear the complete
driver artifact or every HOL4 example/ISA dependency for redistribution. Pilot using pinned
generic/backend code only, audit the selected HOL model and runtime closure before shipping. Avoid
any optional proprietary ASL data.

**Jasmin.** [Repo][jasmin], [release][jasmin-changes], [installation][jasmin-install]. Low-level
word/array/register/stack programs aimed at high-assurance crypto; Rocq compilation theorem for the
modeled assembly (with safety/setup conditions), separate safety checks and EasyCrypt extraction for
functional and leakage proofs. It is not a general systems runtime, linker or package compiler, or an
automatic proof that every binary is constant-time. x86-64, ARMv7, experimental RV32IM (release
notes), and v2026.09.0 adds ARMv8-A/AArch64 with lowering/correctness proofs. Verify per-target
ISA/feature coverage. Recent releases and opam packages show integration maturity for kernels, not
compatibility with Andlang's scoped borrows, drops or containment. A selective kernel path is
possible; not the native profile recommendation.

Jasmin's [root license][jasmin-license] is MIT, docs CC BY 4.0 per repo; the [release source
package][jasmin-pkg] identifies LGPL linking-exception files, extracted Coq stdlib (LGPL 2.1),
MathComp (Cécill-B) and coqword (MIT). [Source manifest][jasmin-deps] includes Rocq, those proof
libraries and Interaction Trees/Paco; the executable also has OCaml libs including [Zarith] and
[APRON]. Inspect actual [PPL] linkage/version: PPL 1.2 is GPLv3 or later ([1.2 source][ppl12]), the
separately announced 2.0 uses AGPLv3-only terms; no evidence that Jasmin uses/is compatible with 2.0.
[EasyCrypt] is MIT and documents its Why3/solver dependencies; it is optional for compilation,
necessary on the EasyCrypt proof route. Commercial use is not prohibited by the default MIT code, but
the full linked compiler/package is not cleared as MIT-only or for proprietary redistribution. Do not
bundle without a pinned license audit.

### 4.3 LLVM models and validators

**Vellvm.** [Project][vellvm], [release history][vellvm-releases], [FAQ][vellvm-faq]. Rocq
semantics/differential interpreter and research proof infrastructure for sequential LLVM IR, not a
native compiler (no ISA coverage). Use a small whitelist with integer and aggregate SSA, memory, and
modeled calls. Parsing an instruction isn't evidence of semantic support. The 3.0.20260707 release
changes memory/provenance machinery, removes `undef`, extends exceptions, and explicitly says
metatheory was temporarily unplugged. The FAQ describes a broader/partly older model including
`undef`, as in the [ICFP 2024 memory paper][vellvm-memory]; do not combine claims from different
versions. Timebox the **scope**, not by a time estimate: check the exact revision for the minimal
lowering obligations on stack storage, calls and a bounds trap; require theorem replay without
axioms. If missing, build a narrowly defined Rocq LLVM subset with a published LangRef correspondence
and explicit model risk; don't claim all LLVM IR.

The [3.0 license][vellvm-license] is MIT with file-level notices; older releases were
GPL-3.0-or-later. [Issue #379][vellvm-license-issue] documents the historical Cécill-B/MathComp
redistribution concern and its closure after removal of the direct dependency and relicensing. The
[pinned manifest][vellvm-deps] uses [OCaml] (LGPL 2.1 core with linking exception), [Dune] (MIT),
Menhir (generator; check generated-code linkage, [MenhirLib] is LGPL 2.0 with linking exception),
Rocq/stdlib, [ExtLib] (BSD-2), [Paco] (BSD-3 terms), [Interaction Trees][itree] (MIT), and [Flocq]
(LGPL-3.0-or-later). Main adds Equations in its manifest; don't infer a release closure from main.
Proof sources with their notices are a credible free dependency; linked/extracted binaries still
require checking the chosen toolchain, generated files and copyleft terms. We have not verified a
redistributable full binary build.

**Alive2.** [PLDI study][alive-paper] and [repository][alive]. MIT source; checks target-to-source
refinement of LLVM IR transformations with symbolic execution/SMT, covering bounded cases (e.g. only
up to the loop bound); repo warns against interprocedural transforms. No ISA/assembly theorem.
Current README targets LLVM main; pin a compatible commit and compare supported features/bounds for
the D022 release LLVM instead of assuming plugin ABI or semantics compatibility. Use off the build
path to catch bad flags, trap rewrites and supporting optimizations. Trust encoding/solver for these
experimental results; agree neither to full optimization coverage nor to “certification” by Alive2
alone. [License][alive-license] plus [LLVM license], [Z3], public-domain [re2c], optional BSD-3
[hiredis]; skip the optional cache helper at first. Inspect the LLVM build and host C++ runtime
closure before redistributing a plugin. Source can be commercial with applicable notices.

**ARM-TV.** [OOPSLA 2025 paper][arm-paper], [branch][arm-tv], [artifact][arm-artifact]. AArch64
user-mode LLVM→assembly→lifted IR refinement, with ABI checks (such as callee-saved registers) and
hand-written or optionally ASLp-generated ISA semantics. Includes ordinary FP/memory and Neon per
paper, not unbounded loops, general EH, privileged instructions, TLS, variadics or arbitrary calling
conventions. The authors report 45 miscompilations and 39 upstream fixes in the paper; empirical
evidence for validation, not proof coverage of our source or binary. The branch and reproducer are
research tools; validate the pinned LLVM match, and count the exact cases accepted/skipped.
Assembly-validation success is not object/relocation/link/load validation. The [seL4
binary-validation paper][sel4-tv] demonstrates a stronger but tightly scoped end-to-end composition
on a particular old GCC/ARM configuration; not a plug-in for all Andlang profiles. No packaging
commitment to that tool.

The [ARM-TV branch license][arm-license] is MIT. Start with its documented [no-ASLp
build][arm-no-aslp] and the same LLVM/Z3/tool deps, inside a separate verification worker. Optional
[ASLp] is BSD-3 for tool code, and [ANTLR4] is BSD-3; however the shipped [Arm MRA-derived
`arch.asl`][arm-data] contains a proprietary notice prohibiting reproduction without permission. Do
**not** bundle or declare the ASLp data/derived artifact freely redistributable. No later grant
covering that exact model or full artifact image was verified. [Sail's separately licensed Arm
models][sail-arm] are a possible alternative (BSD-3-Clause-Clear for specified generated models per
upstream); not the same data, not automatically recognized by ARM-TV, and not a transplantable proof.

**CompCert and solver packaging.** [CompCert's license][compcert] reserves commercial use of the full
compiler to the AbsInt agreement; selectively LGPL-dual-licensed files and BSD runtime do not clear
the backend. Drop the mandatory dependency; don't categorically describe all its contents as
non-free. [Z3's MIT core][Z3] has platform redistributables to inventory. [cvc5's
COPYING][cvc5-license] identifies BSD-3 core and GPLv3 optional libraries (CLN/GLPK/CoCoA/Normaliz);
configure `--no-gpl`, audit dynamic GMP and MPFR LGPL obligations and the host C++ runtime, retain
notices for MIT CaDiCaL, bundled MiniSat and dual-licensed [SymFPU] (choose BSD-3). [Rocq's LGPL 2.1
license][rocq-license], [Lean's Apache-2.0 license][lean-license] and the HOL4 terms above allow free
proof tooling; not an approval of every plugin or binary distribution. For all candidates publish
unresolved license items in the manifest and make unchecked packaging a failing gate.

## 5. Backend decision and the D022 boundary

| Route | Claim and cost | Decision |
| --- | --- | --- |
| A. Verified core → pre-opt LLVM IR | One lowering with checked output, semantics-preserving drop and check insertion and an explicit trusted LLVM continuation. Compatible with D022; a restricted IR/ABI profile and source witness are real proof work. | **1.0 baseline**, subject to explicit approval. Keep ordinary C API builds; assurance uses the same AIR/lowering rules with checked artifact handoff. |
| B. LLVM translation validation | Alive2 for selected IR transforms, ARM-TV for eligible AArch64 functions. Per-artifact results with bounds and unsupported cases; validator/lifter/solver TCB and no proof of packaging. Can test default or optimized builds off-path. | **Add in CI** and on demand; use negative fixtures, track validated pass/function pairs, replay actual compatible outputs, don't count LLVM calls not checked. |
| C. Independently verified native | Prove an Andlang-core → Pancake AST simulation, compose with the pinned HOL4 native theorem, bind loaded code/data and initial state. Separate opt-in work; different ABI, interoperability and performance envelope. | **Prototype on AArch64**, one closed, statically allocated entry point. Expand only on evidence, not as a replacement dev/release backend. |

For A, use per-function simulation plus a checked module/link-interface lemma; check whole reachable
packages and initializers. Preserve D008 using explicit overflow tests, guarded division and
bounds/variant branches; model designated panic calls and their behavior, not UB or `unreachable` as
the trap itself. Validate layout, import signatures, GEP offsets, initialization and return ABI.
Whitelist attributes/intrinsics and reject `undef`, unsound `inbounds`, `nsw`, `nuw`, `noalias`,
`nounwind`, pointer-int round trips and poison-producing use unless the exact semantics and side
conditions are covered ([LangRef], [LLVM UB]). Prefer no incidental attributes at first. For the
native experiment, prove the same observational semantics in HOL4 via a checked bridge for one
versioned portable core subset; mere serialized terms or duplicated paper definitions do not equate
Rocq and HOL4 theorems. Either check a formal bridge or state the independently audited common-model
assumption and label the claim conditional. Compose to specific bytes installed in the modeled state;
a trusted loader is still a boundary unless relocations/layout and final image bytes are validated.

D022 remains the baseline: C bootstrap/unusual-target fallback, direct LLVM cheap dev/CI and
optimized release, normal layout sharing and optional LTO. None automatically inherits the assurance
label. Initial assurance uses the pinned no-discretionary-passes worker, concrete instances, static
graph and no DSO replacement; a mapped release binary must carry the exact continuation, profile,
dependency and image digests. Expand to more targets and optimization profiles only with a checked
input handoff and appropriate boundary declaration. **Not credible as an unconditional 1.0
commitment:** proof of every ordinary optimized executable, including cross-module optimization,
unwind, hot reload, FFI and threads. Alive2/ARM-TV don't cover those cases; Vellvm doesn't prove
codegen; native routes lack a bridge and required model/ABI coverage. Even A is gated on early
source/IR witness and replay evidence, not guaranteed.

## 6. Delivery, caching and release gates

### 6.1 First experiment

The [lexer report](../../formal/pilot/Report.md) records 20 conditional
results on three functions. The original experiment below also describes
extensions beyond the completed gate 4 pilot.

Take `compiler/src/lexer.and::Lexer.bytes_at` and `byte_is` from the actual compiler. For `bytes_at`,
prove for `i <= usize::MAX - p.len()` and valid borrowed UTF-8 values: no D008 overflow or byte index
failure, and (next) result iff the byte sequence `p` is a prefix at `i` within bounds, with no
caller-visible writes. In the original example `i + p.len()` is evaluated **before** its range test: prove its
premise at call sites or, in a future implementation, change the guard to subtract only after `i <=
len`. Do not silently bake representability into `str`'s length model. `byte_is` needs no
character-boundary premise. Model `len`/`byte_at` as resolved string primitives and name any trusted
implementation. Run against the existing lexer call path in `lex_strings.and`, not only a test
harness. Next extend to `decode`/`cont`: `i < len` requires an actual UTF-8 start boundary; then
prove access widths, word reconstruction and `char.from_u32(...).unwrap()` safety. At EOF/outside
according to its guard, it returns `None`. Use mutated fixtures for overflow, off-by-one and invalid
tag; omit a CFG edge, edit a provider summary and swap a proof to verify rejection. Have one checked
real loop invariant; if the `for` elaboration is not proved, bind to explicit core and report the
source gap. The pilot ends with Rocq replay of goals generated from that core, not a solver
assertion, a hand-written Rust clone, or an executable theorem.

### Proposed v0.3 experiment for #201 — check the model against the capture

A fresh export can still put the wrong operand in a theorem. Try a second
decoder on the [existing byte_is pilot](../../formal/pilot/README.md),
following [Zean’s correspondence check](https://github.com/okcontract/zean/blob/786dc6bf87afe55f49877adf85d7b6c834c107a0/docs/architecture.md).
Keep the approved ledger below unchanged. This experiment tests one link
in the evidence chain before expanding the set of supported operations.

1. Retain the original Core capture and identify the parent, linked
   predicate, clause, check sites and selected target. Record which ABI
   and receiver facts the dump omits. Keep them as explicit premises.
2. Give Rocq the captured records before the exporter resolves operands
   or translates instructions. Decode the two bodies independently of
   the exporter. If a reader first lifts bytes to records, identify that
   reader in the trusted base. Do not feed the generated block terms
   back into the second decoder as its input.
3. Check that decoding yields exactly the parent and helper used in the
   theorem, including branch polarity, call arguments and failure edges.
   Check the clause and site mapping separately where the executable terms
   omit it. Reject missing, extra, duplicate or unsupported records in the
   selected bodies. Retain the original freshness and assumption audits.
4. Hold the capture fixed. In separate exports, swap branch successors,
   change a byte index, omit a guard and redirect the predicate call.
   Recompute file digests. Each mismatch must fail correspondence even
   when the altered output is well formed. Also reject a changed capture
   paired with the old model. Record which check caught each change.

Report capture identity, correspondence and the contract theorem as
separate results. For each audited theorem include its transitive
assumptions and imported proof identities in the replay report. A changed
import must invalidate that report. Unknown or disallowed assumptions
cannot support a closed claim. Success here leaves source elaboration
(`E`), ownership (`S`) and backend preservation (`L`) to their own
checks. In particular, a defect shared by the capture and the exporter
can still survive this experiment.

### 6.2 Milestone ledger (each row has a required theorem and evidence)

| Gate | Deliverable and exact proof obligation | Acceptance, dependencies and failure signal |
| --- | --- | --- |
| v0.2 | Ownership model and executable core. For every well-typed initial safe modeled state under the core rules, each step preserves type/init/loan invariants and no reachable state is stuck or UB (`S` declarative part). Include scoped propagation/default derived returns, moves, reborrows, disjoint fields/index conservatism and correct cleanup scope. Pilot: accepted replay for concrete lexer core implies AoRTE under named byte-view premises. | Kernel replay before implementing exclusivity; interpreter finite-prefix agreement and interpreter/C differential observations; retained negative overlap/use-after-move/escaping-origin fixtures, hex/UTF-8 boundaries as admitted. Local pilot may progress on an explicit subfragment in parallel; a hole in ownership blocks enforcement, not a reason to bless stage0. |
| v0.3 | `.andi` proof projections and cache; source-level #10 boundary model: for owned/read-only boundaries with restricted capabilities and successful total cleanup, a caught modeled panic changes no framed host place and transfers/drops each owned resource according to the rules. For a linked checked call fragment, matching validated summaries imply caller proof transport when a provider is replaced by another proof of the same summary. | Replay a two-package example, reject stale/forged providers and confirm invalidation/edit matrix including 20 worktrees. Containment RFC and clean success/catch/nested-abort fixtures before v0.4 ABI. No proof of the native unwinder. |
| v0.4 | LLVM boundary prototype: accepted lowering of concrete checked integer operations, branches, a defined trap, stack and one direct call implies `L` for that slice (including trap classification). First source-witness vertical slice establishes `E` for its exact inputs. | Independently replay on pinned Linux target, including deliberately corrupt IR, checks and source mapping; run interpreter/LLVM comparisons for each proposed target. Check Vellvm revision/model viability and measure proof production/replay; if stalled, bring restricted target-model or profile alternatives to Andrew now. |
| v0.5 | Ship usable restricted `verify --aorte` in preview, with `V` for fixed-width scalars, arrays/slices, `Option`/`Result`, annotated loops and direct calls in the admitted CFG: all reachable required check sites safe, given declared summaries. | Cover every check class with good/bad cases and real lexer evidence; use cvc5 replay/verified fallback within bounded budgets. D017 tier 2 `--bmc`/fuzz separate: CBMC claim only for the emitted C model and unwinding policy/bounds, not `V` or `L`. FFI/SIMD work need not be admitted. |
| v0.6 | Extend accepted-core checker to agreed core constructs incl. enum/match, drops and default scoped borrows. Prove simulation of move/loan facts into actual states and erasure of ghost/proof constructs. Add `V` for functional postconditions/invariants and ranks in the admitted sequential fragment. | Replay functional UTF-8/sequence example and move/borrow join cases; reject illicit ghost flow, missing decreases and inconsistent trait witnesses. Publish extended models separately for experimental full-profile features; raw pointers need explicit validity assumptions, not `S` for arbitrary unsafe. |
| v0.7 | Stable pre-0.9 `verify`: `V` for a real checked compiler traversal (selected lexer/parser routines) and a `std` buffer API (`push`/index preserves length/content and frame under its bounds). Add a scoped total parser termination claim: admitted valid token-stream work monotonically decreases a well-founded rank on recursion/recovery within the verified routine. | Publish exact routines and coverage denominators; model/replay allocator boundary or choose bounded storage. Require at least one quantified functional property and honest diagnostics; measure self-hosted/compiler corpora, optionally #12 ports without release dependency. Native spike may compare a single closed kernel; WASM not claimed. |
| v0.8 | Source and backend joins: accepted elaboration of designated closed source corpus yields its typed core (`E`); accepted drop/lowering witnesses plus validated imports imply `L` for the staged slice incl. aggregates, drop paths and selected static generic instances. Dual-exit verification: modeled recoverable panic under restricted cleanup satisfies the checked exceptional postcondition; no LLVM EH refinement claimed. | Prove two-package import/instance composition; reject changed match/tag/cleanup/witness; audit FFI summaries and containment tests on actual platform wrappers. Report remaining feature gaps against §1.2 and binary-bridge feasibility, not Windows/async certification. |
| Before 0.9 | Every `std` function has validated ownership evidence. | Retire the stand-ins for unverified library bodies, returned views and consuming iteration ([trust table](../roadmap/formal-plan.md#trust-is-temporary)). |
| v0.9 | First public release D016: useful `S` and `V` in documented scopes, and a kernel-replayed `E+S+V+L` reference artifact for a closed slice including one real compiler component; not a general 0.9 certified machine-code mode. | Prove the contracts for the library modules used by the reference programs and their dependencies. Publish the coverage matrix, replay bundle and exact profile. Complete the required reference gates, ordinary build gates and early 1.0 go/no-go review. D023 supersedes D019. |
| Before 1.0 | [Prove all of `std`](../roadmap/formal-plan.md#standard-library-proofs-before-10). Prove or validate each compiler phase through LLVM input. | Replay against the release inventory. Missing library proofs and unresolved compiler obligations in [#211](https://github.com/acoliver/andlang/issues/211) block 1.0. |
| 1.0 | For every accepted artifact in the approved profile on each admitted target, `E+S+V+L` compose: the exact pre-opt module implements the checked source, and requested proved properties hold at that boundary under the published premises. `X` is explicitly conditional. For optional native label require a separate theorem over exact modeled loaded bytes. | Replay independent of production compiler/solver on published clean inputs; module identity, lemma/assumption and licenses audit, admitted feature/target corpus and adversarial-negative replay all pass. Check the composition against the actual release implementations and the user-program examples. If baseline fails, hold the claim/release or get Andrew's approved revised gate, never substitute test parity. |

### 6.3 Incrementality, operating cost and coverage

Suggested CLI: `andlang verify --aorte|--contracts|--total`, standalone `andlang proof replay
<bundle>`, and opt-in `andlang build --assurance=llvm-ir` (consumes checked evidence, not an implicit
solver run). `verify` plans per function/SCC; separate goal reconstruction, solver search,
certificate replay and package/graph assurance. Driver (not compiler) owns CAS scheduling/eviction,
atomic publish, leases, memory/job caps and explicit budgets. No-op normal build: zero proof
reads/workers. D022 proof records carry read sets (including negative resolutions); cache keys use
canonical body, contract/semantic projections actually read, model/lemma and imported summary
digests, target/profile, VCG, encoding/checker/kernel versions; search also keys
solver/version/options, seed and budget. Stable IDs, no worktree salt. A proof blob is keyed by
proposition and premises too, not a preferred solver's `unsat`. External inputs are explicit, not
ambient package loads. Cross-worktree cache hits do not convey trust: hash/replay relevant evidence,
not cached `proved` bits.

Private callee body edits redo its discharge, not caller search if the summary is unchanged. However
the caller's composed result remains conditional until the **selected new provider** discharges it. A
changed contract/model/witness invalidates actual proof readers, not normal caller objects unless
codegen consumed it explicitly. New source roots, interface candidates, versions or policy changes
require corresponding revalidation. Test corrupt/missing proof, solver upgrades, new imported body vs
changed ABI, and changing only diagnostic spans. Put proof objects under a separate cap so they
cannot evict the normal edit working set. Do not reuse `unknown` under different budgets as a
verdict.

**The edit loop is a required behaviour, not only a key scheme**
([#108](https://github.com/acoliver/andlang/issues/108)). The keys above make reuse possible; this
requires it. There are two loops, and the requirement applies to the first only:

- **Edit loop** (a developer or agent revising code). A failed claim is reported with its clause,
  call-site or check-site identity, its judgment and, if refuted, its witness. After an edit,
  `verify` re-discharges only the obligations whose keyed inputs changed. A body edit does not
  invalidate callers whose summary is unchanged. A contract edit invalidates its actual readers and
  no more. Each of those two cases has a test, and a published warm-edit measurement shows that the
  cost follows the size of the change, not of the package.
- **Acceptance replay** (CI and release). It replays everything from sources and trusts no cache,
  as D023 requires. A release claim never rests on a warm cache, and this loop is not shortened.

Measured 2026-12-11: there is no `verify` command; `make -C formal check` is an acceptance replay
of every source, 62 closed audits in 156 s on a 12-core arm64 Mac, whatever changed; and the
pilot's freshness checks are per artifact. The gate is set when `verify` exists.

Publish proof coverage with denominators fixed from the chosen roots: reachable functions and fully
proved function/goal pairs; covered/excluded semantic features; source check sites by class, not
split SMT queries; live unsafe/FFI obligations and unresolved premises; functions/packages with
complete `E`, `L` or native evidence, keyed by artifact. Record fails/unknowns/non-requested and
reasons, plus mutation detection (wrong tag, width, missing drop/backedge, wrong symbol). Require all
mandatory claims in the release corpus, not all annotations or functions in the compiler. Publish
cold/warm solver/replay p50 and p95, CPU/peak RSS, certificate bytes, solver effort, cache
hit/rebuild counts, physical bytes and invalidation traces. Follow [#2]/[#3]/[#4]/D022 in matched
cold/no-op/edit/interface/20-worktree runs; use same-job CI calibration and reference-host absolute
gates where defined. Report verify and normal cost separately; preserve v0.1 bootstrap-specific and
later matched build gates.

## Decisions and remaining reviews

The [approved v0.2 plan](../roadmap/v0.2-plan.md) records the decision on
the 1.0 boundary, the replacement of D019, the initial targets and the
proof policy. Review target and feature coverage against measured
evidence at v0.4 and v0.8. Any change to the approved release claim
requires an explicit decision. The [formal plan](../roadmap/formal-plan.md)
tracks open obligations, including those outside the sequential profile.

## References

**Andlang.** [Decisions](decisions.md),
[D022](build-architecture.md),
[roadmap](../roadmap/post-0.1.md),
[ownership](../spec/full/07-ownership.md),
[unsafe/FFI](../spec/full/12-unsafe-ffi.md),
[UB](../spec/full/A-undefined-behavior.md),
[contracts][spec-contract], [semantics][spec-sem]; [#2], [#3], [#4], [#10], [#11], [#13], [#14].

**Verification and proof foundations.** [SPARK/GNATprove][spark], [Dafny manual][dafny-ref], [Dafny
proof stability](https://dafny.org/blog/2023/12/01/avoiding-verification-brittleness/),
[Verus][verus], [Verus experience](https://doi.org/10.1145/3694715.3695952), [Creusot][creusot],
[Prusti][prusti], [RustBelt](https://doi.org/10.1145/3158154), [second-class
values](https://doi.org/10.1145/2983990.2984009), [Why3
manual](https://why3.gitlabpages.inria.fr/why3/foreword.html), [Why3 license (AdaCore
mirror)](https://github.com/AdaCore/why3/blob/master/LICENSE), [SMT-LIB][smtlib], [cvc5
Alethe](https://cvc5.github.io/docs/latest/proofs/output_alethe.html),
[SMTCoq](https://smtcoq.github.io/), [Carcara][carcara], [Lean
bit-blasting](https://doi.org/10.1145/3763167), [CBMC](https://www.cprover.org/cbmc/).

**Compilers, validators and redistribution sources.** [Verified Dafny][verified-dafny],
[CakeML][cake-paper], [Pancake][pancake], [Jasmin paper](https://doi.org/10.1145/3133956.3134078),
[Vellvm][vellvm], [Alive2][alive-paper], [ARM-TV][arm-paper], [seL4 validation][sel4-tv], [LangRef],
[LLVM UB], [LLVM redistribution FAQ](https://llvm.org/docs/FAQ.html#license).

[spec-contract]: ../spec/full/19-contracts.md
[spec-sem]: ../spec/full/20-semantics.md
[#2]: https://github.com/acoliver/andlang/issues/2
[#3]: https://github.com/acoliver/andlang/issues/3
[#4]: https://github.com/acoliver/andlang/issues/4
[#10]: https://github.com/acoliver/andlang/issues/10
[#11]: https://github.com/acoliver/andlang/issues/11
[#13]: https://github.com/acoliver/andlang/issues/13
[#14]: https://github.com/acoliver/andlang/issues/14
[spark]: https://docs.adacore.com/spark2014-docs/html/ug/en/source/how_to_view_gnatprove_output.html
[dafny-ref]: https://dafny.org/dafny/DafnyRef/DafnyRef
[verus]: https://doi.org/10.1145/3586037
[creusot]: https://jhjourdan.mketjh.fr/pdf/denis2022creusot.pdf
[prusti]: https://doi.org/10.1145/3360573
[smtlib]: https://smt-lib.org/
[carcara]: https://ufmg-smite.github.io/carcara/
[Z3]: https://github.com/Z3Prover/z3
[cvc5-license]: https://github.com/cvc5/cvc5/blob/main/COPYING
[SymFPU]: https://github.com/martin-cs/symfpu/blob/main/LICENSE
[Boogie]: https://github.com/boogie-org/boogie
[verified-dafny]: https://arxiv.org/html/2512.05262
[dafny-record]: https://arxiv.org/abs/2512.05262
[dafny-artifact]: https://github.com/CakeML/cakeml/tree/751ecd45c16b11ee0c3fd1280be7a6d798b5c457/compiler/dafny
[dafny-artifact-license]: https://github.com/CakeML/cakeml/blob/751ecd45c16b11ee0c3fd1280be7a6d798b5c457/LICENSE
[dafny-pr]: https://github.com/CakeML/cakeml/pull/1277
[dafny-fork]: https://github.com/dnezam/dafny/blob/feat-sexpr-3/LICENSE.txt
[cake-paper]: https://cakeml.org/jfp19.pdf
[cake-space]: https://cakeml.org/oopsla20.pdf
[cake-backend]: https://github.com/CakeML/cakeml/tree/master/compiler/backend
[cake-releases]: https://github.com/CakeML/cakeml/releases
[cake-license]: https://github.com/CakeML/cakeml/blob/master/LICENSE
[cake-build]: https://github.com/CakeML/cakeml/blob/master/build-instructions.sh
[hol-license]: https://github.com/HOL-Theorem-Prover/HOL/blob/master/COPYRIGHT
[poly-license]: https://github.com/polyml/polyml/blob/master/COPYING
[GMP]: https://gmplib.org/manual/Copying.html
[pancake]: https://arxiv.org/html/2501.08249
[pancake-record]: https://arxiv.org/abs/2501.08249
[pancake-code]: https://github.com/CakeML/cakeml/tree/master/pancake
[pancake-news]: https://github.com/CakeML/cakeml/blob/master/pancake/NEWS.md
[pancake-viper]: https://trustworthy.systems/publications/papers/Tyler_LZSWTH_26.pdf
[silicon]: https://github.com/viperproject/silicon
[sel4-license]: https://sel4.systems/Legal/license.html
[compcert]: https://github.com/AbsInt/CompCert/blob/master/LICENSE
[jasmin]: https://github.com/jasmin-lang/jasmin
[jasmin-changes]: https://github.com/jasmin-lang/jasmin/releases
[jasmin-install]: https://jasmin-lang.readthedocs.io/en/stable/misc/installation_guide.html
[jasmin-license]: https://github.com/jasmin-lang/jasmin/blob/v2026.09.0/LICENSE
[jasmin-deps]: https://github.com/jasmin-lang/jasmin/blob/main/opam
[jasmin-pkg]: https://ocaml.org/p/jasmin/2026.09.0
[Zarith]: https://opam.ocaml.org/packages/zarith/
[APRON]: https://opam.ocaml.org/packages/apron/
[PPL]: https://support.bugseng.com/ppl/
[EasyCrypt]: https://github.com/EasyCrypt/easycrypt
[vellvm]: https://vellvm.github.io/vellvm/
[vellvm-faq]: https://vellvm.github.io/vellvm/faq/
[vellvm-releases]: https://github.com/vellvm/vellvm/releases
[vellvm-license]: https://github.com/vellvm/vellvm/blob/bb12ff8/LICENSE.md
[vellvm-license-issue]: https://github.com/vellvm/vellvm/issues/379
[vellvm-deps]: https://github.com/vellvm/vellvm/blob/bb12ff8/rocq-vellvm.opam
[ExtLib]: https://github.com/rocq-community/coq-ext-lib
[Paco]: https://github.com/snu-sf/paco/blob/master/LICENSE
[itree]: https://github.com/DeepSpec/InteractionTrees
[Flocq]: https://flocq.gitlabpages.inria.fr/flocq/html/Flocq.Version.html
[rocq-license]: https://github.com/rocq-prover/rocq/blob/master/LICENSE
[lean-license]: https://github.com/leanprover/lean4/blob/master/LICENSE
[alive]: https://github.com/AliveToolkit/alive2
[alive-paper]: https://users.cs.utah.edu/~regehr/alive2-pldi21.pdf
[alive-license]: https://github.com/AliveToolkit/alive2/blob/master/LICENSE
[re2c]: https://re2c.org/#license
[hiredis]: https://github.com/redis/hiredis/blob/master/COPYING
[arm-paper]: https://users.cs.utah.edu/~regehr/papers/arm-tv.pdf
[arm-tv]: https://github.com/regehr/alive2/tree/arm-tv
[arm-license]: https://github.com/regehr/alive2/blob/arm-tv/LICENSE
[arm-artifact]: https://doi.org/10.5281/zenodo.17013831
[arm-no-aslp]: https://github.com/regehr/alive2/blob/arm-tv/build_no_aslp.sh
[ASLp]: https://github.com/UQ-PAC/aslp
[ANTLR4]: https://www.antlr.org/license
[arm-data]: https://github.com/UQ-PAC/aslp/blob/partial_eval/mra_tools/arch/arch.asl
[sail-arm]: https://github.com/rems-project/sail/blob/sail2/README.md
[sel4-tv]: https://doi.org/10.1145/2491956.2462183
[LangRef]: https://llvm.org/docs/LangRef.html
[LLVM UB]: https://llvm.org/docs/UndefinedBehavior.html
[LLVM license]: https://llvm.org/docs/DeveloperPolicy.html#new-llvm-project-license-framework
[coco]: https://github.com/dafny-lang/dafny/blob/master/Source/DafnyCore/Coco/LICENSE.txt
[ppl12]: https://github.com/BUGSENG/PPL
[OCaml]: https://github.com/ocaml/ocaml/blob/4.14.2/LICENSE
[Dune]: https://github.com/ocaml/dune/blob/main/LICENSE.md
[MenhirLib]: https://opam.ocaml.org/packages/menhirLib/
[vellvm-memory]: https://doi.org/10.1145/3674652

# Application proofs before the interface freeze

Proposal for [#267](https://github.com/acoliver/andlang/issues/267),
part of [#11](https://github.com/acoliver/andlang/issues/11). Start with
[the receipt and batch](../verification.md#prove-the-debit-in-another-package-proposal).
The receipt needs an exact public debit. The loop needs one fact about
consecutive prefixes. Generate modular obligations over checked Core,
try automatic search and let the developer supply that fact as a checked
Andlang lemma on the same goal. Adopt [§19's first profile](../spec/full/19-contracts.md#first-profile)
as the conformance target, subject to the approvals below.

## Which decisions apply

[D023](decisions.md#d023-formal-verification-one-semantics-for-programs-and-the-compiler)
requires one Rocq semantics and independent replay. Use the
[verification conditions and proof search](formal-verification.md#2-user-formalism-and-modular-verification)
for both application and compiler code. The cost is an operation model,
source and site bindings through lowering, and a proof that the generated
conditions suffice for the actual Core runs. A new check or cleanup edge
needs coverage before its enclosing goal can pass. Expose any unproved
link as a premise. An independently extracted model could simplify the
arithmetic, but it would also need a correspondence argument for outcomes,
widths, evaluation order and cleanup. A proof about that model alone
cannot authorize claims about the application.

[D028](decisions.md#d028-checked-intent-adequacy-protocols-and-protected-claims-11)
requires one source grammar, independent I, A and R judgments and
protected intent. Keep requirements in reviewable `.and` modules. A
helper edit can change what it means to charge the fee. Compare resolved
claims at the merge base, even when the edited helper lives outside the
file that states the requirement. Follow the [adequacy obligations](contract-adequacy.md#1-define-the-question-independently-of-the-answer-a1a6)
and use the research controls as follows:

| Control | Failure to expose |
|---|---|
| [A, domain and refinement](contract-research.md#a-requirements-completeness-and-refinement) | A provider excludes exact funds by requiring a positive balance after payment. The previously valid call `(32,30,2)` fails. |
| [B, vacuity and coverage](contract-research.md#b-when-a-successful-proof-tells-us-too-little) | Replace the required domain by `false`. The implication holds vacuously. A missing fee dependency suggests a test; the two permitted balances demonstrate the gap. |
| [E, mathematical boundaries](contract-research.md#e-demanding-mathematical-examples-and-artifact-boundaries) | Adding a fee of 1 to `i64.MAX` in the admission test overflows. Check the mathematical test and the guarded machine operations separately. |
| [H, proof maintenance](contract-research.md#h-proof-maintenance) | Renumber blocks consistently and replay. Swap only the branch targets and reject the old binding. |

[D030](decisions.md#d030-the-gate-4-pilot-clause-functions-core-goals-observed-calls)
fixes clause functions, site identities, Core goals and observed calls.
Keep its witness test for executable ambiguity. Generalize its handoff:
application writers edit `.and`; the producer regenerates Rocq terms.
The [pilot](contract-pilot.md#4-export-and-replay) keeps its hand-written
Rocq proofs and solver-free audit.

The [project goals](goals.md#formal-semantics-and-program-verification)
put limits on this choice. Ownership supplies the starting frame (G1).
Erasure preserves checks and adds no runtime proof objects (G2). Separate
summary and provider digests keep proof search off the ordinary build
path (G3). Authors see the failing clause and remaining formula in their
own language (G4). The report names the provider, excluded operations
and trust boundary (G5b). Exercise the same path on compiler code (G6).
Measure ordinary checking, search and replay separately with the
[maintenance cases](../evals/proof-maintenance.md#cases). Require zero
caller searches on a private fix. No cost results are claimed here.

## What to adopt from other systems

[SPARK preconditions](https://docs.adacore.com/spark2014-docs/html/ug/en/source/subprogram_contracts.html#preconditions)
put admission on the caller. [Postconditions](https://docs.adacore.com/spark2014-docs/html/ug/en/source/subprogram_contracts.html#postconditions)
let the caller reason about normal completion. Adopt that division at
`pay.charged`. Keep Andlang's borrow rules and tagged `Err` return.
[Dafny's SkippingLemma](https://github.com/dafny-lang/dafny/blob/461f2d2e009b35601f131d1dba8356c86bd4f7e5/docs/OnlineTutorial/Lemmas.md#L98-L149)
supplies a fact the loop needs and incurs a separate proof. Use that
pattern for `extend`. Restrict the source quantifier to a bounded range
and require replay even when automation finds the step.

The following Eidic links require access to its private repository.
[Eidic's verification command](https://github.com/eidic/eidic/blob/4531cc76521c6c0acc5ed2df3304be89aa832834/docs/enhanced-verification.md#L3-L45)
asks Z3 about conditions from MIR. Adopt opt-in checking and failure on
incomplete required conditions. Decline solver unsatisfiability as final
evidence. The separate [core-profile budget](https://github.com/eidic/eidic/blob/4531cc76521c6c0acc5ed2df3304be89aa832834/formal/extract/eidic/budget.eid#L1-L42)
returns `Over` with the original balance on refusal. Its Lean
[`spend_refines`](https://github.com/eidic/eidic/blob/4531cc76521c6c0acc5ed2df3304be89aa832834/formal/extract/Budget/Proofs.lean#L59-L68)
relates the generated function to a natural-number design. The
[proof file](https://github.com/eidic/eidic/blob/4531cc76521c6c0acc5ed2df3304be89aa832834/formal/extract/Budget/Proofs.lean#L1-L15)
identifies the trusted extractor, compiler and ownership analysis. Keep
the independent law and explicit trust accounting. Avoid requiring
application authors to maintain another model of the executable code.

In Aeneas, [Rust `list_nth_mut1`](https://github.com/AeneasVerif/aeneas/blob/6aaefc2be07fd1dc53a4074c383c29b33ff369fb/tests/src/tutorial/src/lib.rs#L123-L132)
returns a mutable reference. The [generated Lean loop](https://github.com/AeneasVerif/aeneas/blob/6aaefc2be07fd1dc53a4074c383c29b33ff369fb/tests/lean/Tutorial/Tutorial.lean#L193-L222)
returns an element and a function that rebuilds the list, or fails.
The [separate theorem](https://github.com/AeneasVerif/aeneas/blob/6aaefc2be07fd1dc53a4074c383c29b33ff369fb/tests/lean/Tutorial/Solutions.lean#L51-L59)
uses the index bound and specifies replacing that element for every
new value. Separate generated terms from maintained proofs in Andlang
too. Defer returned mutable loans: a frame at return would miss the
later write through the reference.

[Rattle's threat model](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/docs/THREAT_MODEL_DETAILS.md#L3-L8)
starts the proved translation at MIR. A trusted front end could present
a different program. [AnTT](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/antt/docs/overview.md#L9-L13)
checks the terms from elaboration and tactics with a separate kernel.
[Rattle lists](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/docs/THREAT_MODEL_DETAILS.md#L204-L214)
that interface and contract interpretation among its trusted parts.
Adopt the explicit inventory. Retain Rocq and require separate evidence
for source elaboration before closing the guide's `front` premise.

## Replay control for #268

The [#268 handoff](https://github.com/acoliver/andlang/issues/267#issuecomment-7974611139)
compares Rocq at `7454445e` with Lean at `61a9b104`. The payment tests
what the claim says. The lexer tests what a replay binds it to.

**Payment model.** [Rocq `Debit`](https://github.com/acoliver/andlang/blob/7454445e3151b590c0cdc0de87cd08564b36e027/formal/theories/Adequacy.v#L167-L257)
and [Lean `D028.Debit`](https://github.com/acoliver/andlang/blob/61a9b10470dc3842175d9856a4e27f0c0ae70f35/formal/lean/Pilot/Adequacy.lean#L104-L160)
use natural numbers. In both, `direct` combines `implementation` and
`refinement` to prove `∀ b w f, requirement b w f (body b w f)`, including
preservation on insufficient funds. The proof that the body meets the
weak summary needs `0 < w`. For `(100,30,2)` that summary allows both
68 and 70. The requirement excludes 70. The [input list](https://github.com/acoliver/andlang/blob/61a9b10470dc3842175d9856a4e27f0c0ae70f35/formal/lean/inputs.sha256)
pins the model and audit, but omits [the fixture](https://github.com/acoliver/andlang/blob/7454445e3151b590c0cdc0de87cd08564b36e027/formal/cases/adequacy/exact_fee.and#L3-L15).
Neither proof establishes extraction from that source or `i64` safety.

**Generated code.** Trace [`Lexer.byte_is`](https://github.com/acoliver/andlang/blob/7454445e3151b590c0cdc0de87cd08564b36e027/compiler/src/lexer.and#L178-L184)
through the [Core exporter](https://github.com/acoliver/andlang/blob/7454445e3151b590c0cdc0de87cd08564b36e027/formal/pilot/export_byte_is.py#L245-L316)
to [`byte_is_ensures_0`](https://github.com/acoliver/andlang/blob/7454445e3151b590c0cdc0de87cd08564b36e027/formal/pilot/ByteIsCore.v#L58-L94).
Writing the pilot owner as `A/u0:lexer:Lexer.byte_is/determined/root`
gives `A/andlang:lexer:Lexer.byte_is/determined/root` with the resolved
[package name](../../compiler/andlang.toml). This illustrates the ID
mapping only. Methods remain outside `app1`. The [pilot row](../../formal/pilot/report.json)
binds `u0_lexer_Lexer_byte_is_ensures_0_determined` to
[`byte_is_adequate`](https://github.com/acoliver/andlang/blob/7454445e3151b590c0cdc0de87cd08564b36e027/formal/pilot/ByteIsProof.v#L53-L62).
Its status is `conditional` on [four premises](../../formal/pilot/Report.md#status-and-evidence):
`core-export`, `core-fragment`, `str-length` and `usize-64`.

Two results accepted for the same inputs agree even across different
fuel and check settings. [Rocq](https://github.com/acoliver/andlang/blob/7454445e3151b590c0cdc0de87cd08564b36e027/formal/pilot/Fragment.v#L253-L282)
requires length and index below `2^64`, and the input byte and every
text element below 256. [Lean `Pilot.determination`](https://github.com/acoliver/andlang/blob/61a9b10470dc3842175d9856a4e27f0c0ae70f35/formal/lean/Pilot/Lexer.lean#L42-L53)
quantifies over naturals without those explicit bounds. [Port.lean](https://github.com/acoliver/andlang/blob/61a9b10470dc3842175d9856a4e27f0c0ae70f35/formal/lean/Port.lean)
transfers code and skips the `Prop` definitions. The correspondence of
the statements and proofs still needs review.

In the [reported scratch test](https://github.com/acoliver/andlang/issues/267#issuecomment-7974611139),
changing `(Eq 9 7 8)` to `(Ne 9 7 8)` kept the locator but changed the
helper. `sh formal/lean/check.sh` rejected the stale hash. Fresh translation
alone succeeded. `lake build Pilot` then failed in `Pilot.Lexer`,
`Pilot.Controls` and `Pilot.Observed`. After restoration, with `ANDC`
set to a prebuilt self-hosted compiler, all three fresh exports matched.
Lean replayed 7,738 declarations including 2,768 theorem constants and
reported `propext`, `Quot.sound` and `Classical.choice`. Record those
results separately. The compiler was not rebuilt at the pin and Rocq
was not recompiled. Neither stale inputs nor a failed derivation refutes
determination. Neither run changes the pilot verdict.

The [#225 decision](https://github.com/acoliver/andlang/issues/225#issuecomment-7721479785)
keeps Rocq through v0.2 and #211. Lean research selects neither the user
language nor acceptable evidence.

## Approvals before v0.3

Apply the [decision checklist](decision-checklist.md#formal-semantics-and-user-programs-d023-d028)
before freezing interfaces. The following choices need approval. None
changes the [v0.2 gates](../roadmap/v0.2-plan.md), Gate 7 migration or
[standard library obligations](../roadmap/formal-plan.md#standard-library-proofs-before-10).

- [ ] **Profile.** Approve §19's deterministic slice, direct calls and
  bounded `while` first. Leave maps and broader sequences on the
  [0.9 track](../roadmap/formal-plan.md#6-the-v09-specification-subset).
- [ ] **Syntax.** Review [§2.15](../spec/full/02-grammar.md#215-proposed-extensions-for-170-inactive),
  especially `effects`, independent requirements, snapshots and the
  small tactic set. This narrows the [#170 experiment](https://github.com/acoliver/andlang/issues/170).
  Grammar activation needs separate approval.
- [ ] **Public writes.** [Formal plan §6, rule 1](../roadmap/formal-plan.md#6-the-v09-specification-subset)
  relies on ownership so clauses need no frames. Approve a departure for
  `app1`: require public `effects(...)` even when it lists every `mut`
  root. A shorter list promises to preserve the omitted roots. Check
  that promise against the body. The declaration cannot grant access
  beyond the parameter modes. The [verification design](formal-verification.md#21-clauses-logic-and-effects)
  allows narrower `reads` and `modifies` clauses but keeps them optional.
  The compiler lead [accepted #212's summaries for v0.3](https://github.com/acoliver/andlang/issues/212#issuecomment-7703929498)
  as one effect projection and deferred new language syntax. Approving
  `effects(...)` for `app1` would be an exception to that deferral. This
  clause lists writes only. `app1` rejects I/O and allocation, so their public
  form stays with that projection. [Typed services](https://github.com/acoliver/andlang/blob/b872a3f63bd669316a7b92c881af9e17ff0f144a/docs/design/typed-services.md#L11-L23)
  proposes `needs` in the same position, after the return type and before
  contracts. Settle the order of the two clauses before activating either.
- [ ] **Calls and service.** Approve the [call rules](../spec/full/19-contracts.md#what-a-call-establishes)
  and the separate `service` goal. A law about normal returns alone stays
  true for a body that always panics. A discarded result gets no row of
  its own. The [adequacy rules](contract-adequacy.md) allow ignoring a value
  only after a proof that nothing required is lost. `app1` instead proves
  the caller's goals on every alternative of the discarded result.
- [ ] **Law files.** Approve the `[verify]` manifest table that
  [lists law modules](../spec/full/19-contracts.md#roots-and-laws). It
  extends [pkg.manifest] and avoids a directory scan.
- [ ] **Edits.** Approve the [reuse and approval rules](../spec/full/19-contracts.md#changes-and-approval):
  what an edit invalidates, what survives a failed run, and which changes
  to promises need independent review.
- [ ] **Interfaces.** Freeze cross-package IDs, protected semantic
  dependencies and separate fulfillment records with D022. Require the
  [#108](https://github.com/acoliver/andlang/issues/108) failure, repair
  and resume tests before relying on reuse.
- [ ] **Proof format.** Approve versioned Core goals, explicit premises,
  generated Rocq terms and independent reconstruction. Require evidence
  for the model, generation, erasure and source binding before reporting
  unconditional source success.
- [ ] **Reporting.** Approve selection, budgets, exit codes and the
  [strict policy](../spec/full/19-contracts.md#commands-and-reports).
  Approve the [negative evidence rules](../spec/full/19-contracts.md#negative-evidence)
  separately: D028 §2.3 gives no two-result witness for a unique wrong
  answer or an impossible postcondition. Keep the pilot unchanged.
  Approve the checked harness that builds witness entries with public
  constructors. The pilot used only entries reached by real callers.
  Require independent approval of changed intent and new premises.

The [coverage matrix](../roadmap/formal-plan.md#3-coverage-matrix-for-11)
tracks delivery. The proposal adds no library implementation or checked
application theorem. The guide supplies expected results for review.

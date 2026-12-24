# Application proofs before the interface freeze

Proposal for [#267](https://github.com/acoliver/andlang/issues/267),
part of [#11](https://github.com/acoliver/andlang/issues/11). Start with
[the receipt and batch](../verification.md#prove-the-debit-in-another-package-proposal).
The receipt needs an exact public debit. The loop needs one fact about
consecutive prefixes. Generate modular obligations over checked Core,
try automatic search and let the developer supply that fact as a checked
Andlang lemma on the same goal. Adopt [§19's first profile](../spec/full/19-contracts.md#first-profile)
as the conformance target, with the decisions below. It stays inactive.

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

## Decisions

The compiler lead ruled on these on 2026-12-23, in a
[first](https://github.com/acoliver/andlang/pull/269#issuecomment-7987483192)
and a [second review](https://github.com/acoliver/andlang/pull/269#issuecomment-8008552686)
of [#269](https://github.com/acoliver/andlang/pull/269). The reviews did not
rule separately on calls and service or on edits. All of it takes effect
when #269 merges. None of it activates syntax or changes the
[v0.2 gates](../roadmap/v0.2-plan.md), Gate 7 migration or
[standard library obligations](../roadmap/formal-plan.md#standard-library-proofs-before-10).
The verifier and the application replay are separate work.

- **Profile.** Approved as the first conformance target: §19's
  deterministic slice, direct calls and bounded `while`. It leaves out
  methods, maps and general sequences that real programs use. Those stay on
  the [0.9 track](../roadmap/formal-plan.md#6-the-v09-specification-subset),
  and a selected declaration outside the slice is reported.
- **Syntax.** [§2.15](../spec/full/02-grammar.md#215-proposed-extensions-for-170-inactive)
  is approved as the inactive grammar, with `apply`, `compute` and `omega`
  as the only tactics. Some true lemmas will need restating before these
  can prove them. Activation is a separate decision.
- **Loop measures.** `decreases` is optional. A missing measure is
  `uncovered` only where descent is needed, so an author at `--aorte` or
  `--contracts` need not write one that nothing checks. A measure without
  an invariant is accepted too, with the invariant taken as `true`.
- **Public writes.** A required `effects(...)` was declined, because
  [formal plan §6, rule 1](../roadmap/formal-plan.md#6-the-v09-specification-subset)
  already bounds a call by ownership. It is approved as an optional
  narrowing. Without it the bound is every `mut` root, for private
  functions too. A caller then loses facts about a `mut` argument that a
  private function never writes, unless that function says so.
- **Determination.** Require one result only for an operation with an
  attached requirement and for any operation the policy names. Requiring
  it everywhere would report `ensures result >= 0` as `weak` with no way to
  say that the freedom is intended.
- **Calls and service.** Keep the [call rules](../spec/full/19-contracts.md#what-a-call-establishes)
  and a separate `service` goal, because a law about normal returns stays
  true for a body that always panics. A provider failure outside the
  required domain can block `service` without refuting it.
- **Discarded results.** Approved without a row of their own. The caller
  proves its goals on every alternative, including `Err` after a permitted
  write. That is the proof the [adequacy rules](contract-adequacy.md) ask
  for. The cost is that no row names the discard, so a report cannot show
  that it was considered.
- **Law files.** Approved: list law modules under `[verify]` in the
  [manifest](../spec/full/09-modules.md). An import would make the provider
  depend on its client, and D028 rules out scanning directories. The
  protected baseline catches an entry that is removed.
- **Edits.** Keep the [reuse and review rules](../spec/full/19-contracts.md#changes-and-approval).
  Editing a helper used by a requirement needs review even when its summary
  is unchanged. This adds reviews, but a helper edit could otherwise weaken
  a requirement unnoticed.
- **Interfaces.** Approved in direction. Fix the meaning of identities,
  summaries and fulfillment records now. Freeze their bytes with D022,
  after the #108 tests and tests with two instances of one package, a
  replaced provider and stale or forged records.
- **Proof format.** Approved in direction: generated Rocq goals over
  checked Core, explicit premises and independent reconstruction. Report no
  unconditional source result until the model, generation, erasure and
  source binding have evidence.
- **Reporting.** The statuses and exit codes are approved. The
  5 and 30 second budgets are starting defaults, not measurements.
- **Negative evidence.** The [three additions](../spec/full/19-contracts.md#negative-evidence)
  are approved and amend [D028](decisions.md#d028-checked-intent-adequacy-protocols-and-protected-claims-11).
  Two permitted results cannot expose a contract whose only permitted
  result is wrong. Determination keeps the two-result test, and the pilot
  keeps its rules.
- **Witness harness.** Approved: a checked harness may build entries
  through public operations. Its states may never occur in the application,
  so it can refute a claim about all admitted entries but shows nothing
  about which states the application reaches.

These need evidence that does not exist yet:

| Before | Evidence |
|---|---|
| Grammar activation | Matching accept, reject and collision cases in both parsers, tree-sitter, the formatter and diagnostics |
| The D022 freeze in v0.3 | Closed schemas with test vectors, and the identity and provider tests above |
| Relying on proof reuse | The [#108](https://github.com/acoliver/andlang/issues/108) failure, repair and resume tests, with measured costs |
| Unconditional source results | Replayed links from source through elaboration and ownership to the checked Core |

The [coverage matrix](../roadmap/formal-plan.md#3-coverage-matrix-for-11)
tracks delivery. The proposal adds no library implementation or checked
application theorem. The guide supplies expected results for review.

## Proposed rules awaiting a decision

These four proposals answer items 1, 2, 3 and 6 of the
[review of the merged text](https://github.com/acoliver/andlang/pull/269#issuecomment-8019869861).
The compiler lead has not ruled on them. This section changes no rule in
§19 and activates nothing. If a proposal is adopted, its wording goes into
the section named with it.

No verifier exists, so the verification outcomes below were worked out by
hand from the rules. Each table assumes a development run with contracts
`all`, search and replay that close every true goal, and the one open
premise `front`, as in [the guide](../verification.md#prove-the-debit-in-another-package-proposal).
A closed row is therefore `conditional`. At `aecd5a10`, `andlang check`
in both compilers accepts the example programs once the inactive loop
clauses are removed. For that check the library examples were given a
`main`. It covers acceptance only.

### Process startup

Nothing in the source calls `main`, so no row asks whether its
preconditions hold:

```andlang
fn main()
    requires false
{
    assert(false)
}
```

Every goal about this body assumes `false`. The function is private and
owes no `inhabited` row. Making it `pub` adds one, which is `vacuous`, but
only from `--contracts` up.

**Proposal** (§19.10, call permission). When the selection includes the
executable's `main`, treat process startup as a call to it with no
arguments and no assumed facts. Give each precondition the row
`I/OWNER/call-permitted/startup.requires.N` at the clause's span. Require
it from `--aorte` in every contract mode, ghost preconditions included. A
library function named `main` gets no such row.

The alternative is to forbid preconditions on `main`. Take a second program
whose `main` has `requires limit() > 0`, where `limit` is a total `pure fn`
with `ensures result == 8`. At `--aorte` the choices give:

| Rule | `requires false` | `requires limit() > 0` |
|---|---|---|
| Current text | No row for the precondition. Exit 0. | No row for the precondition. Exit 0. |
| Startup row (proposed) | `startup.requires.0` is `refuted`. Exit 1. | `startup.requires.0` is `conditional`. Exit 0. |
| No preconditions on `main` | Source error. Exit 2. | Source error. Exit 2. |

The proposed row for the first program is
`I/app:main:main/call-permitted/startup.requires.0`, with span 2:5/14.
The `site-safe` row of its assertion still closes, because that goal
assumes the precondition. The alternative needs no new identity, but it
rejects programs that both compilers accept today.

### Providers supplied only as an interface

The text makes each required goal of such a provider
`uncovered:missing-provider`. It does not say which goals to list, and
rows such as `site-safe` cannot be known without the body.

**Proposal** (§19.10, roots and laws). For a selected function supplied
only by its interface, list the rows its declaration determines and mark
each of these `uncovered:missing-provider`:

- `frame`, at every level
- `clause-holds` and `clause-defined` for each postcondition, at the level
  that selects it
- `clause-holds` for each type invariant on the result and final `mut`
  parameters, at every level, with `return.all` in place of `return.N`
- `termination` and `no-panic`, at `--total`
- for a helper used in logic, `helper-function` and its totality rows, at
  the level that uses it

List no body sites, loops or private calls. Definedness of the provider's
preconditions and its A rows need only the interface, so check them as
usual. An A `defined` row can therefore close while the I `clause-defined`
row for the same expression stays `uncovered`, because the I row speaks of
the body's own returns.

The alternative is one `coverage` row for the function. Suppose `shop`
gets only the interface of `pay` from the guide. With the proposal,
`andlang verify --total --root=shop:lib:receipt` lists these rows for the
missing body:

```text
I/pay:lib:charged/clause-defined/ensures.1.expr.1.range.0
I/pay:lib:charged/clause-defined/ensures.1.expr.2.range.0
I/pay:lib:charged/clause-holds/ensures.0
I/pay:lib:charged/clause-holds/ensures.1
I/pay:lib:charged/frame/root
I/pay:lib:charged/no-panic/root
I/pay:lib:charged/termination/root
```

Both choices exit 1. They differ in what the report can say:

| Question | Rows from the declaration (proposed) | One `coverage` row |
|---|---|---|
| Which goal does the receipt's `ensures.0` row name under `providers`? | `I/pay:lib:charged/clause-holds/ensures.1`, listed as `uncovered` | The same goal, which has no row in the report |
| What is open at `--aorte --contract-mode=none`? | `frame` alone | `coverage` |
| What does a baseline comparison show when the source of `pay` arrives? | The seven rows keep their IDs. Body rows are added. | `coverage` is removed. All seven rows and the body rows are added. |

§19.6 makes a client's derivation `conditional` on the exact provider goal,
which is why the proposal lists them. One identity does change when the
source arrives. For a function returning a type with an invariant,
`return.all` becomes one row per normal return, and a baseline comparison
reports that as a removal.

### A false type invariant inside a clause

A clause can build a value whose type invariant is false. The I rows cover
that. The A and R rows name only partial operations and helper premises.
In a library package `p`:

```andlang
pub copy struct Positive {
    pub n: i64,
}
    invariant n > 0

pub pure fn ok(p: Positive) -> bool
    ensures result == (p.n > 0)
{
    p.n > 0
}

pub fn choose() -> i64
    ensures result == 1 || !ok(Positive { n: result })
{
    1
}
```

The body returns 1, so its own check never reaches the construction. A
quantifies over other results. At 0 the clause builds an invalid
`Positive`.

**Proposal** (§19.10, identities and negative evidence). In A and R, give
each type invariant at a construction or helper argument inside a clause a
`defined` row. Its identity is the clause's `.expr.N`, then the boundary
path used in I. A replayed false invariant refutes that row. Stop the
evaluation there. Do not call the helper, and do not count the clause as
false. The two rows here are:

```text
A/p:lib:choose/defined/ensures.0.expr.5.arg.0.p:lib:type@Positive.invariant.0
A/p:lib:choose/defined/ensures.0.expr.6.constructed.p:lib:type@Positive.invariant.0
```

Assume a policy asks for `determined` on `choose`. At `--contracts` the
possible readings of result 0 give:

| Reading of the false invariant | `defined` at `expr.6` | `determined` | Exit |
|---|---|---|---|
| Definedness failure (proposed) | `refuted` at 0 | `uncovered`, since a clause it reads is undefined | 1 |
| The clause is false | no row | `conditional`: only 1 is left | 0 |
| Ignore the invariant and call `ok` | no row | `weak`: 1 and 0 both pass | 1 |

Under the proposal the `expr.5` row closes, because evaluation reaches the
call only with a valid `Positive`. The second reading passes a contract
whose run-time check would accept 0: today's compilers do not check the
invariant at this construction, so `ok` returns false there and the clause
is true. The third uses the summary of `ok` for an argument that its proof
excluded.

An author who means to exclude such results can say so. With
`ensures result > 0 && (result == 1 || !ok(Positive { n: result }))` every
construction is valid, only 1 is permitted, and the run exits 0 under the
proposal.

[D028](decisions.md#d028-checked-intent-adequacy-protocols-and-protected-claims-11)
and [formal plan §2.3](../roadmap/formal-plan.md#23-what-counts-as-evidence)
refute a clause as undefined only by a replayed trap. Adoption needs a
sentence in both that adds a replayed false type invariant.

### Loop guards that write

§19.7 says that guards must not write, and gives no row, status or exit
code for one that does. The ban matters because the code after the loop may
assume the invariants and the false guard. Both compilers accept a guard
that writes:

```andlang-fragment
fn clear(mut b: bool) -> bool
    ensures !b && !result
{
    b = false
    false
}

fn main() {
    var b = true
    while clear(mut b)
        invariant b
    {}
    assert(b)
}
```

The invariant holds on entry and no back edge runs. Obligation 4 then
offers `b` to the assertion, although the guard has just set `b` to false.

**Proposal** (§19.7 and the I identities in §19.10). A `while` guard may
not write storage that is live at the loop header. That includes locals,
and writes made by a callee or by cleanup. Where the checked Core has a
store or a callee bound in the guard that covers such storage, require
`I/OWNER/guard/loop.N.root` from `--aorte` in every mode. An observed write
makes it `refuted`. Otherwise it is `uncovered:incompatible-effects`,
unless a replayed proof shows that no admitted entry reaches the write. A
guard that cannot write owes no row, so the guide's batch example is
unchanged.

There are two alternatives. One reports every such guard as
`unsupported:writing-guard`. The other permits the write and proves the
exit from the state after the guard. Compare them on the program above, on
the same program with the guard `false && clear(mut b)`, and on a correct
countdown:

```andlang-fragment
fn take_one(mut n: i64) -> bool
    ensures result == (old(n) > 0)
    ensures !result || n == old(n) - 1
    ensures result || n == old(n)
{
    if n > 0 {
        n -= 1
        return true
    }
    false
}

fn main() {
    var n: i64 = 3
    while take_one(mut n)
        invariant n >= 0
    {}
    assert(n == 0)
}
```

| Rule, at `--aorte` | `clear(mut b)` | `false && clear(mut b)` | `take_one(mut n)` |
|---|---|---|---|
| `guard` row (proposed) | `guard` is `refuted`. Exit 1. | `guard` is `conditional`. Exit 0. | `guard` is `refuted`. Exit 1. |
| `unsupported:writing-guard` | Exit 1 | Exit 1 | Exit 1 |
| Permit the write | The assertion is `refuted`. Exit 1. | Exit 0 | The assertion follows from the summary and `n >= 0`. Exit 0. |

The last column is the cost of the ban: a correct program fails until the
call moves into the body. At `--aorte` this version exits 0 under all three
rules:

```andlang-fragment
while true
    invariant n >= 0
{
    if !take_one(mut n) { break }
}
```

Permitting the write changes obligations 2 to 4 of §19.7, including the
state in which a measure is saved. The proposal keeps the ban for `app1`.
The question returns when lists enter the profile: `compiler/src` has eight
loops of the form `while xs.pop() is Some(x)`. They are `unsupported` today
because `app1` excludes methods and heap collections.

### Questions for the lead

1. Startup: add the row, or forbid preconditions on `main`?
2. Interface-only providers: list rows from the declaration, or one
   `coverage` row?
3. Is a false type invariant inside a clause a definedness failure? If so,
   D028 and formal plan §2.3 each need the sentence above.
4. Writing guards: keep the ban and add the `guard` row, or define them now?

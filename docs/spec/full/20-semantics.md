# 20. Semantics and verification of the language [sem]

Every shipped feature must have a versioned formal definition independent
of how the compiler implements it. The same semantics gives meaning to
[application contracts and requirements](19-contracts.md) and to the
compiler, verifier and standard library written in Andlang.

A feature's definition tells us what a program means. A proof establishes
a particular property for a stated set of programs under named assumptions.
Releases must report that coverage separately. This chapter describes
the requirements of D023, D028 and D031 and identifies the evidence available
during v0.2. See the [design decisions](../../design/decisions.md) and
[theorem ledger](../../design/formal-verification.md#13-theorem-ledger).

## 20.1 Core language [sem.core]

The language definition maps source bytes, resolved package inputs and a
target configuration to a typed Core program. This mapping includes
parsing, name resolution, type and trait checks, constant evaluation and
the expansion of surface constructs. Each desugaring has a rule and
conformance cases. A compiler dump alone cannot establish that the mapping
is faithful.

Core makes the order of operations explicit. For example, an early return
through `?` must preserve the specified cleanup order and apply the enclosing
function's postconditions to its return value. A short-circuited expression
must skip checks in its unevaluated operand. The semantics records moves,
borrows, initialized places, drops, deferred actions and checks for bounds,
overflow and contracts.

Observable behavior includes return values, changes to caller-visible
state, external events and defined failures. A defined panic differs from
undefined behavior. A proof of memory safety alone permits a defined panic.
Termination and the absence of particular failures need separate arguments.

The [executable Core design](../../design/executable-core.md) describes
the current representation, supported operations and open cases. The
definition of Core is versioned with the specification.

## 20.2 Reference interpreter [sem.interp] [full]

The self-hosted compiler's `andlang interp` executes Core. The test suite
compares interpreted and compiled runs. For supported contracts, the
interpreter can also [check a proposed counterexample](../../design/observed-calls.md)
by evaluating the actual predicate on the observed result and an alternative.
A successful check is evidence about that call.

A reached external operation needs a host binding or an explicitly selected
model. Otherwise the interpreter refuses it. A result that relies on a model
carries that assumption through its callers. Agreement with one native run
does not discharge it. A stop due to an interpreter limit cannot establish
divergence or a program failure.

Use `andlang test --interp` to run package tests under the interpreter.
The [v0.2 gates](../../roadmap/v0.2-plan.md) define the required coverage.
Longer term, the same semantics should govern `comptime` evaluation ([ct]).
A planned `--check-ub` mode would diagnose violations such as invalid
pointer provenance, misaligned access and reads of uninitialized memory
on executed paths, including paths through `unsafe` code.

## 20.3 Mechanized soundness model [sem.model]

The ownership soundness goal is that from a well-formed initial state,
every accepted safe Core program in the model preserves typing,
initialization and loan invariants at every step. It can continue, reach
a defined outcome or run forever without reaching undefined behavior.

The [Rocq development](../../../formal/README.md) includes a proof that
an ownership graph accepted by the validator satisfies its certification
predicate (`validated10_certified`). This closes the v0.2 model gate.
The theorem concerns the graph supplied to the validator. Applying it to
source requires a faithful translation of that source and correspondence
between the implementation and the proved rules.

The [checker migration](../../design/ownership-migration.md) tracks that
work separately. The candidate reports unsupported programs and compares
decisions with existing checks. Its census measures coverage. It gives no
permission to compile a program. Extensions such as concurrency, raw
pointers and safe interfaces to unsafe library code need their own models
and evidence. For example, a safe interface to an `unsafe` collection
must preserve its representation invariant across every permitted
sequence of calls.

### Standard library proofs

An application can use a library function's contract without expanding
its body. Its proof still depends on the selected implementation meeting
that contract. D031 requires [independent proof replay for all of `std`](../../roadmap/formal-plan.md#standard-library-proofs-before-10)
before 1.0, even for code outside the initial compilation profile.
Prove the library's behavior against its requirements, including safety
and cleanup. Record any assumptions about external services separately.

## 20.4 Compiler assurance [sem.compiler]

| Evidence | What it establishes |
|---|---|
| [Conformance tests](../../evals/conformance.md) | Specific programs implement the tested rules and diagnostics. |
| [sem.diff] [Differential tests](../../design/executable-core.md) | On covered runs, compare output, status and panic behavior across implementations. Refusals are reported separately. |
| [Bootstrap fixed point](../../evals/results/v0.1.md) | Successive compiler generations reproduce the same C output on the measured inputs. |
| [Lexer pilot](../../../formal/pilot/Report.md) | Rocq checks implementation and adequacy obligations on exported Core under the report's named assumptions. |
| [Compilation proof](#205-certified-pipeline-semcertified) | The planned argument relates a particular source program and its proved properties to the module passed to LLVM. |

The longer-term test plan adds generated well-typed programs and
translation validation of selected compiler passes. A passing test
or a reproducible bootstrap cannot stand in for a proof.
Claims about the program, the verifier and code generation each require
evidence for their own statement.

## 20.5 Certified pipeline [sem.certified]

D023 supersedes D019's proposed CompCert backend. The 1.0 target is
a composed argument for each accepted artifact in the approved profile.
The [milestone ledger](../../design/formal-verification.md) stages this
work through a limited 0.9 reference artifact.

| Step | Required connection |
|---|---|
| Source elaboration (E) | The exact source and resolved dependencies elaborate to the checked Core program. |
| Ownership (S) | The Core program obeys the proved ownership rules under the stated environment assumptions. |
| Program verification (V) | The requested safety and functional claims hold for that program, including the contracts used at calls. |
| Lowering (L) | The exact pre-optimization IR module submitted to the pinned LLVM preserves the relevant Core behavior and checked properties. |

A source proof can be useful before these steps compose. Reports must
identify where the argument ends. At 1.0, D028 also requires separate
results for contract adequacy and application requirements on the
reference artifact.
A proof of correct compilation alone cannot establish that a requirement
was stated or that a contract is strong enough to imply it.

## 20.6 What is trusted [sem.tcb]

The initial target is safe, sequential code with aborting panics on
Linux x86-64, Linux AArch64 and macOS arm64. Each target needs its own
evidence. The [coverage plan](../../roadmap/formal-plan.md) records
staged reviews and open obligations.

Independent replay checks evidence against the exact goals and premises.
The compiler and solver may search for evidence. Their verdicts alone
carry no proof credit. The trusted base includes the proof kernel and
the stated connection between the model and the artifact being checked.

The 1.0 argument ends at LLVM's input. LLVM optimization and machine code
generation, linking, loading, the runtime and platform remain explicit
assumptions. A foreign implementation requires a named premise or checked
evidence about the actual provider. Publish what was proved, what was
tested, what remains assumed and what is still open for each release.

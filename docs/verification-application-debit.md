# Application contract example: debit

## Property

For an admitted withdrawal, debit the requested amount and the fee from the opening balance. With balance 100, withdrawal 30 and fee 2, the only permitted returned balance is 68.

## Andlang programs

`formal/cases/adequacy/application_debit.and` has the strong postcondition `result == balance - withdrawal - fee`. Its preconditions require nonnegative balance and fee, a positive withdrawal no larger than the balance, and a fee no larger than the remainder after withdrawal. The successful call returns 68.

`formal/cases/adequacy/application_debit_weak.and` has the plausible but weak postcondition `result >= 0 && result < balance`. Its body omits the fee and returns 70 for `(100, 30, 2)`. The weak clause accepts that output. It also accepts 68, so it does not determine the balance or imply the debit requirement.

The source uses ordinary executable contracts. The current compiler checks their syntax, types and purity and can run them with contract checks. **Not enforced today:** no checker proves either postcondition for every admissible input. A run checks only the executions it performs. Statements below about source-to-Core correspondence and static proof are not claims about implemented verifier behavior.

## Arithmetic boundary

The Rocq model uses natural numbers bounded by `i64::MAX` for all three inputs. Under the preconditions, both subtractions are nonnegative and at most the opening balance, so they cannot overflow or underflow signed i64. The final bound is also in range. This models the admitted successful path with Andlang's checked i64 subtraction. Inputs outside the preconditions are caller errors and are not covered. The model does not prove that compiler arithmetic or source elaboration implements this model.

## Rocq result

`formal/cases/adequacy/ApplicationDebit.v` is a hand-written model, not a translation from emitted Core. It states proofs for:

- `correct_meets_strong`: the body `b - w - f` meets the exact strong contract on every admitted input.
- `wrong_meets_weak`: the body `b - w` meets the weak range contract on every admitted input.
- `wrong_counterexample_not_strong`: for `(100, 30, 2)`, the weak body returns 70, the weak contract holds, and the strong contract does not.
- `correct_example`: the correct result for `(100, 30, 2)` is 68 and satisfies the strong contract.

Rocq 9.3.1 checked all four theorems. They concern only the mathematical model. No proof connects it to the Andlang programs or their emitted Core.

### Observed runs

On this worktree, both stage0 and the self-hosted compiler accepted both files. Stage0 `run --contracts=all` printed `68` and `70`. The self-hosted interpreter printed `68` and `70`; self-hosted `build --release --contracts=all` executables also printed `68` and `70`. These are execution tests, not universal proofs.

Commands (from the worktree root, with temp variables set as required):

```sh
./target/debug/andlang check formal/cases/adequacy/application_debit.and
./target/debug/andlang check formal/cases/adequacy/application_debit_weak.and
./target/debug/andlang run --contracts=all formal/cases/adequacy/application_debit.and
./target/debug/andlang run --contracts=all formal/cases/adequacy/application_debit_weak.and
./.andlang-tmp/andc check --error-format=short formal/cases/adequacy/application_debit.and
./.andlang-tmp/andc check --error-format=short formal/cases/adequacy/application_debit_weak.and
./.andlang-tmp/andc interp --error-format=short --contracts=all formal/cases/adequacy/application_debit.and
./.andlang-tmp/andc interp --error-format=short --contracts=all formal/cases/adequacy/application_debit_weak.and
./.andlang-tmp/andc build --release --contracts=all formal/cases/adequacy/application_debit.and -o .andlang-tmp/debit
./.andlang-tmp/debit
./.andlang-tmp/andc build --release --contracts=all formal/cases/adequacy/application_debit_weak.and -o .andlang-tmp/debit-weak
./.andlang-tmp/debit-weak
```

Both `check` pairs exited 0. In the output order above, the run, interpreter and compiled execution commands printed `68`, `70` per engine. `cargo build` succeeded before those runs.

### Checking the model

Run these commands in `formal/cases/adequacy` with Rocq 9.3.1:

```sh
rocq compile ApplicationDebit.v
rocq compile ApplicationDebitAssumptions.v
rocq check -silent ApplicationDebit
```

The kernel check exited 0. Each of the four `Print Assumptions` queries printed `Closed under the global context`. The model expresses the signed maximum as `N.to_nat 9223372036854775807%N` so that `lia` can prove the three input bounds without evaluating a unary numeral of that size.

## Independent replay obligations

The table names the goals required by the app1 inventory in §19.10 for this operation. A verifier and `andlang proof replay` do not exist yet, so this is the obligation map, not a bundle or a replay verdict. “Model proof” means only a theorem in `ApplicationDebit.v`.

| Goal / judgment | Replay reconstructs from source and checked Core | Evidence supplied | Remaining premises, including `front` | This Rocq file |
|---|---|---|---|---|
| Coverage at the declaration root (I) | Resolve the selected function and all operations in its body and clauses; establish the fixed target, width and contract mode are app1-supported. | Source/Core digests and coverage record. | `front`: resolved source elaborates to the checked Core; target and mode identity; trusted Core checker/decoder boundary. | Does not discharge. The file has no source/Core link. |
| `requires.0`, `requires.1` definedness (I) | Reconstruct ordered executable preconditions and prove each expression defined at entry. `balance - withdrawal` in the second clause must be evaluated only after the first clause permits it, or otherwise proved defined under the entry conditions. | Checked proof for clause evaluation safety. | `front`; source clause identity/order; checked arithmetic and short-circuit semantics. | Does not discharge. The mathematical `admitted` predicate assumes already-defined arithmetic. |
| Call permission / admitted entry (I) | At each call, prove the preconditions and argument invariants in the resulting state. | Per-call evidence. | `front`; caller facts and any callee summaries. | No call site proof. The concrete input is just a test. |
| Body safety and `no-panic` (I) | For every admitted path, prove both subtractions stay in i64 range and no other checked operation panics. Prove termination separately if required. | Universal path proof, with arithmetic range facts. | `front`; precise checked-i64 semantics and runtime correspondence. No external library is involved here. | Arithmetic bounds are represented in the model, but body safety and termination of emitted Core are not proved. |
| `ensures.0` definedness (I) | Prove the postcondition expression is defined on every normal return. | Definedness evidence. | `front`; return value and checked subtraction semantics. | Does not discharge for Core. |
| `ensures.0` clause-holds (I) | Prove returned result is nonnegative on every normal return. | Universal proof over normal returns. | `front`; return/cleanup semantics. | Implied by the strong equality and admissibility only within the hand-written model, not linked to Core. |
| `ensures.1` definedness and clause-holds (I) | Prove `balance - withdrawal - fee` is defined and equals `result` on every normal return. | Universal proof over normal returns. | `front`; checked arithmetic, old-entry binding, return and cleanup semantics. | `correct_meets_strong` is the mathematical body/result identity only; no definedness or source correspondence is discharged. |
| A domain, admission and inclusion | From the independently supplied requirements, prove required inputs are inhabited, every required input satisfies the preconditions, and the declared operation covers that domain. | Domain witness and universal inclusion proof. | `front`; independently protected requirement and selected declaration identity. | Does not establish any application domain requirement. The example’s concrete input is not a universal domain proof. |
| A feasibility | For each admitted entry prove at least one possible normal observation satisfies all clauses, using the app1 observation universe. | Witness construction for each admitted input. | `front`; observation and frame model; normal-return interpretation. | `correct_meets_strong` constructs the arithmetic result in a model but does not prove Core feasibility, frame, or return. |
| A determination | Where the operation has an attached requirement, prove any two permitted normal observations are structurally equal at the required observation boundary. | Universal pair-of-observations proof. | `front`; checked contract semantics and observation projection. | Does not discharge. Model equality is not linked to source or Core. |
| R `law` for exact debit | For every required, admitted entry and every normal observation permitted by the contract, prove the independent law: paid balance is exactly opening balance minus withdrawal minus fee. | Universal implication proof from clauses to protected law. | `front`; independently fixed law; clause identities; normal-observation semantics. | `correct_meets_strong` proves equality for a hand-written result, not the contract-to-requirement implication over reconstructed Core. |
| R `service` | For each required entry prove selected provider returns normally with an allowed observation, composing inclusion with termination, no-panic, frame and clause-holds. | Composition certificate and provider goal identities. | `front`; provider binding and every composed goal; runtime/platform premises. | Does not discharge. The universal equation is not a service/termination theorem. |
| Weak-contract rejection control | Reconstruct the weak clause and show the concrete alternative `Paid 70` is admitted by it but violates the independent fee law. | Counterexample witness with exact input/output and clause evaluation. | `front`; evidence that the weak clause and wrong body are the selected source/Core; checked arithmetic semantics. | Proves the counterexample only for hand-written `waived_fee`, weak predicate and arithmetic law. It does not prove that source/Core compiles to them. |

The distinction matters: the strong implementation theorem is not adequacy, and a weak contract theorem is not evidence that the faulty body meets the strong contract. The exact input `(100, 30, 2)` yields the separating result 70 versus required 68.

## Tamper control

A proof of a fixed proposition cannot be reused after its type changes. The source contains a negative control asking Rocq to treat the weak-body theorem as evidence for the strong result. Compiling a copy without `Fail` produced the expected type error: `wrong_meets_weak` proves `weak_contract`, where the declaration requires `strong_contract`.

```coq
Fail Definition wrong_as_strong :
  forall b w f, admitted b w f -> strong_contract b w f (waived_fee b w f)
  := wrong_meets_weak.
```

The same distinction is demonstrated positively by `wrong_counterexample_not_strong`. For a clause mutation, replacing the strong equality by the weak range predicate changes the proposition, not merely its proof. A replay must reconstruct the altered goal from the altered source and reject stale evidence whose type was the old goal. This repository does not yet have that replay command; the proof-file type mismatch above is the executable control, not a test of a future bundle implementation.

## Evidence for open design questions

This note adopts no §19.10 rule. The example supplies limited evidence for two points:

- Requirements must be independently fixed. If a candidate can replace the exact fee law with `result < balance`, the wrong implementation passes. This agrees with D028’s separation of implementation, adequacy and requirements; it does not choose a protected-claim policy.
- `front` is indispensable. The Rocq theorem is true of hand-written arithmetic functions, but alone says nothing about the Andlang body. Replay must reconstruct the goal from source and checked Core and report the source-to-Core premise as open unless separately proved.

The example does not exercise startup preconditions, invariant behavior during clause evaluation, or writing guards. It gives no evidence for the [rules on them](design/application-verification.md#rules-added-on-2027-01-02) adopted with #285.

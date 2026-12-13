# Adequacy regression corpus

For [#11](https://github.com/acoliver/andlang/issues/11), using the judgments
and report vocabulary of [D028](../../../docs/roadmap/formal-plan.md).
The tables give expected findings for a future verifier. Today the
[reference model](../../theories/Adequacy.v) checks mathematical cases in
Rocq and the Andlang files replay specific calls. Neither changes
the language or implements a production report format.

## Start with one transaction

A customer with 100 withdraws 30 and owes 2. The required result is 68.
The clause “nonnegative and smaller than the input balance” also permits
70. A correct body can satisfy that clause on every input and still leave
its callers unable to establish the fee requirement. Keep three rows.

| Judgment | Question | Expected evidence |
| --- | --- | --- |
| I, implementation | Does the correct body satisfy the weak summary? | Yes in the natural-number model for positive withdrawals, by good_body_weak_summary. |
| A, adequacy | Does the summary constrain the observable result enough? | Weak. Both 68 and 70 pass identical executable clauses. |
| R, requirement | Does the summary imply the independent debit law? | Refuted implication. Paid 70 violates the law. This does not accuse the correct body of returning 70. |

With the exact summary, implementation, refinement and uniqueness are
proved for the mathematical model. With the faulty body and exact clause,
I is refuted by a real failing call. The law adds the two debits in
mathematical arithmetic. The implementation checks available funds before
subtracting. Insufficient funds must preserve the balance. In the Andlang
example the caller retains its input on Err. It has no database side effects.

Run from the repository root, substituting your self-hosted executable.

```sh
make -C formal check
python3 formal/cases/adequacy/replay.py ./andlang
python3 formal/cases/adequacy/replay.py ./andlang --engine run
python3 formal/cases/adequacy/replay.py target/debug/andlang --engine run
```

Formal CI covers the Rocq module. The compiler's test suite runs the
replay with all three engines (`stage0/tests/formal_cases.rs`).
The separate replay prints JSON only
after checking the two alternatives, boundary outputs, the faulty body's
unchecked value and the exact failing postcondition with checks enabled.
It rejects a refusal, unrelated panic or different contract on the second
alternative. The inputs include zero fee, exact funds, one unit short
and a debit sum above signed 64-bit maximum. These runs do not establish
translation correctness or universal machine arithmetic safety.

The interpreter replay also checks a record from `--observe charged`
with `--alternative 70`. In `withdraw.and` the actual call returns 68
and its postcondition admits 70. `exact_fee.and` calls the same-named
function twice. On the first call the range check accepts 70 but the fee
check rejects it. On the second call 70 is the actual result: both
checks pass, but an equal alternative is not a weak witness. Native
runs do not produce observation records.

## What a diagnostic must distinguish

Finite.exact proves the Boolean check equivalent to the stated domain,
coverage, feasibility and implication obligations. clean_exact connects
that check to absence of findings **and** an inhabited required domain.
forbidden_exact characterizes each reported forbidden output in both
directions. The input and output lists define the universe. Omitting an
outcome from that universe can conceal a bug. Supply the universe and
law independently of the body and proposed clauses.

| Case in the model | Expected finding and witness |
| --- | --- |
| empty_domain | Vacuous. No required input exists. Zero reported bad outputs cannot rescue this. |
| narrowed_domain | Uncovered. The candidate excludes the required insufficient-funds input. |
| missing_error | Uncovered. The input is admitted but no guard handles the error. |
| incompatible_overlap | Refuted feasibility. On true, yes and wrong demand opposite tags. No outcome is possible. |
| overlapping_agreement | Accept. Multiple applicable clauses agree. |
| unreachable_overlap | Accept the domain law. Report the unreachable wrong guard separately as vacuous. |
| none_allowed | Refuted feasibility in the supplied empty outcome universe. |
| tautology | Weak. On a required success, false is allowed. |
| deterministic_but_wrong | Weak. The only allowed tag is wrong. A two-output test alone would miss this. |
| intended_choice | Accept either replica. The law deliberately allows both. |
| fee_only | Weak. A positive fee says nothing about deducting 30. The value 98 fails the law. |
| nsf_must_preserve | Refute an NSF transition from 31 to 0. Returning the right tag is insufficient. |
| observer_gap | Tracking only success erases the difference between 68 and 70. |

Rocq must reject unrelated, swapped, changed_observer and dropped_nsf as
proofs of the fixed goal. The build fails if any of those definitions
starts type-checking. Both direct and alternate must check. In particular,
a different proof may use different helpers. These tests exercise proof
types. Protecting the approved goal itself and invalidating stale evidence
across packages remain separate compiler and review obligations.

## When must two permitted results agree?

[Determination.v](../../theories/Determination.v) adds a separate check
for deterministic observations. `Bounded.search` returns the first listed
input and pair of results for which the input is required, admitted and
covered, both results satisfy the clauses, and their observations differ.
`search_sound` proves those facts for every returned witness.
`no_witness_iff_universal` proves that no pair is found exactly when all
such results agree under the supplied natural-number observer. The search
uses neither the implementation nor the independent law to filter results.

`strict_acceptance` requires `Finite.meaning` in both modes. Requesting
agreement adds the universal condition. An intentionally free choice of
replica passes without that request. Finding no pair cannot rescue an empty
required domain, excluded input, missing case, impossible outcome or
violation of the law.

The debit controls keep the input `(100, 30, 2)` and the two listed results
`Paid 68` and `Paid 70` fixed. The weak clause permits both. Observing the
balance reveals the pair; observing only success hides it. The success law
then passes, but the fee law still fails. A clause permitting only 70 also
fails the fee law despite determining the balance. The exact clause passes
both checks. `weakb_spec` and `exact_money_spec` relate the executable tests
to `Debit.weak` and `Debit.requirement` for all natural-number inputs.

The search covers only the supplied lists and observer. It does not prove
that a real call returns both results, that the lists are exhaustive for
Andlang, or that a revision preserves the observer.

## Calls, duties and histories

| Case | Expected finding and limit |
| --- | --- |
| Caller.gap and filtered | Range 2 through 10 admits 9 = 3 × 3. The caller needs the stronger predicate or a checked filter. No distribution claim follows. |
| no_acquisition and cleanup_failure | Acquisition error creates no duty. A failed close leaves Held 1 outstanding. |
| caller_owes and caller_settles | Transfer exports the exact duty. Global settlement needs receipt and a successful close. |
| wrong_identity, stale_after_reuse and double_close | Reject mismatched receipt, stale read after reacquisition and repeated close. legal_reuse succeeds. Fresh epoch allocation is an environmental premise. |
| same_result | Both return 68. The read after close violates the intermediate protocol. |
| conditional and lying_driver | A second acquisition succeeds under the named foreign release premise. A driver can report success while retaining the slot. Propagate the premise. |
| lost_update and serial_ab/serial_ba | Even with atomic individual accesses, both readers can see 10 and leave 9. Either serial order leaves 8. This is a logical race witness in the model. |
| cyclic_order | Opposite strict ranks are impossible. Report failure of that ordering argument. A reachable deadlock needs separate evidence of blocking. |

These are small, explicit histories. The model assumes one slot and
supplied epochs. It does not prove arbitrary cleanup, scheduler fairness,
race freedom or a real foreign implementation.

## Evidence boundaries

An unreplayed solver assignment remains a candidate. Budget exhaustion is
unknown. A missing semantic operation is unsupported. A broken replay is
a tool error. None may satisfy a required proof in strict mode. A foreign
premise is conditional and needs explicit policy acceptance. The examples
pin the obligations a report would have to justify. They do not simulate
a solver timeout or implement the policy gate. No mutation run is needed.

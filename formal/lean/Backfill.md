# Backfill, first proof batch (compiler-3, #268)

Base: `61a9b10470dc3842175d9856a4e27f0c0ae70f35` (conversion tip).
Main reference: `7454445e3151b590c0cdc0de87cd08564b36e027`.
Toolchain: `leanprover/lean4:v4.10.0`.

`Pilot.lean` imports the three modules below and `Replay.lean`
requires every theorem in them.

This batch gives separate names to claims that Lean already
proved inside grouped theorems. It adds 54 theorem constants and
no new mathematical claim. It does not change the mapped or
pending audit counts in `port.py`.

| Module | Theorems | Definitions | Rocq source |
|---|---|---|---|
| `Pilot/BackfillCore0.lean` | 0 | 5 | `Syntax.v` |
| `Pilot/BackfillAdequacy.lean` | 36 | 2 | `Adequacy.v` |
| `Pilot/BackfillDetermination.lean` | 18 | 0 | `Determination.v` |

## Correspondence

### Core0

| Rocq (`Syntax`) | Lean |
|---|---|
| `carrier`, `erased`, `bit` | `Core0.carrier`, `Core0.erased`, `Core0.bit` |
| `int_val`, `unit_val` | `Core0.intVal`, `Core0.unitVal` |

The three wrappers differ from the source in their universes:

| Name | Rocq 9.3.1 | Lean |
|---|---|---|
| `carrier` | `Type@{carrier.u0} -> Type@{carrier.u0}` | `Sort u → Sort u` |
| `erased` | `Type@{erased.u0} -> Set` | `Sort u → Type` |
| `bit` | `Type@{bit.u0} -> Set` | `Sort u → Type` |

None of the Rocq three is universe polymorphic, but each accepts
`Type` below its global level and, by cumulativity, a proposition
such as `True`. Lean needs `Sort u` for both. One difference
remains: Rocq rejects `(carrier True : Prop)`, while in Lean
`Core0.carrier True` is a `Prop`.

`Pilot/BackfillUniverses.lean` applies each wrapper to a larger
universe and to `True`, and checks that `Tree` over the three is
`Value`, `Ty` and `Fact`. The domain of a tree's `F` is still
`Type`; see [universe levels](BackfillCore1.md#universe-levels).

Other names in the same area already had counterparts, so they
are not declared again:

| Rocq | Existing Lean target |
|---|---|
| `Syntax.value`, `ty`, `facts`, `store` | `Pilot.Memory.Value`, `Ty`, `Core0.Facts`, `Pilot.Memory.Store` |
| `Syntax.prefix` | `Pilot.Ownership.isPart` |
| `Memory.shape_eqb`, `shape_eqb_refl` | `Pilot.Memory.shapeEq`, `shapeEqRefl` |
| `Semantics.anchor_live` | `Core0.live` |
| `Examples.partial_move_read_is_wrong` | `Core0.Examples.partialMove` |
| `Examples.expired_loan_is_wrong` | `Core0.Examples.expired` |
| `Examples.uninitialized_anchor_is_wrong` | `Core0.Examples.deadAnchor` |
| `Examples.conflicting_write_is_wrong` | `Core0.Examples.conflict` |

### Adequacy

Targets are under `D028`.

| Rocq | Lean |
|---|---|
| `Finite.Boundary.compatible_partition` | `Finite.Boundary.compatiblePartition` |
| `Finite.Boundary.incompatible_overlap` | `Finite.Boundary.incompatibleOverlap` |
| `Finite.Boundary.overlapping_agreement` | `Finite.Boundary.overlappingAgreement` |
| `Finite.Boundary.unreachable_overlap` | `Finite.Boundary.unreachableOverlapAdequate`, `unreachableOverlapDead` |
| `Finite.Boundary.missing_error` | `Finite.Boundary.missingError` |
| `Finite.Boundary.narrowed_domain` | `Finite.Boundary.narrowedDomain` |
| `Finite.Boundary.empty_domain` | `Finite.Boundary.emptyDomain` |
| `Finite.Boundary.vacuous_success` | `Finite.Boundary.vacuousSuccess` |
| `Finite.Boundary.tautology` | `Finite.Boundary.tautology` |
| `Finite.Boundary.deterministic_but_wrong` | `Finite.Boundary.deterministicButWrong` |
| `Finite.Boundary.none_allowed` | `Finite.Boundary.noneAllowed` |
| `Finite.Boundary.intended_choice` | `Finite.Boundary.intendedChoice` |
| `Debit.omitted_fee` | `Debit.omittedFeeWeak68`, `omittedFeeWeak70`, `omittedFeeRequirement68`, `omittedFeeNotRequirement70` |
| `Debit.nsf_must_preserve` | `Debit.nsfMustPreserve` |
| `Debit.fee_only` | `Debit.feeOnlyBound`, `feeOnlyNotRequirement` |
| `Debit.tag_agrees`, `observer_gap` | `Debit.tagAgrees`, `observerGap` |
| `Debit.only_tag` | `Debit.tagOnly` (already in `Pilot.Adequacy`) |
| `Debit.restricted`, `success_only` | `Debit.restricted`, `successOnly` (the theorem is already in `Pilot.Adequacy`) |
| `Lease.no_acquisition` | `Lease.noAcquisition` |
| `Lease.cleanup_failure` | `Lease.cleanupFailure` |
| `Lease.caller_owes` | `Lease.callerOwesState`, `callerOwesNotSettled` |
| `Lease.caller_settles` | `Lease.callerSettles` |
| `Lease.wrong_identity` | `Lease.wrongIdentity` |
| `Lease.double_close` | `Lease.doubleClose` |
| `Lease.stale_after_reuse` | `Lease.staleAfterReuse` |
| `Lease.legal_reuse` | `Lease.legalReuse` |
| `close_needs_the_epoch` | `Lease.closeNeedsTheEpoch` |
| `Caller.gap` | `Caller.gap9` |
| `one_is_not_prime` | `Caller.oneIsNotPrime` |
| `Interleaving.lost_update`, `serial_ab`, `serial_ba` | `Interleaving.lostUpdate`, `serialAb`, `serialBa` |

### Determination

Targets are under `D028`.

| Rocq | Lean |
|---|---|
| `DebitControls.input_universe`, `required`, `admitted` | written inline as `[tx]` and `DebitControls.allInputs` |
| `DebitControls.fee_pair_pinned` | `DebitControls.feePair` (existing) |
| `DebitControls.fee_law_rejects_even_without_determination` | `DebitControls.rejectWeak` (existing) |
| `DebitControls.forgetting_amount_hides_pair` | `DebitControls.forgettingAmountSearch`, `forgettingAmountSuccessAmount`, `forgettingAmountSuccessTagOnly`, `forgettingAmountExactTagOnly` |
| `DebitControls.positive_exact_contract` | `DebitControls.positiveExactSearch`, `positiveExactAccept` |
| `DebitControls.deterministic_but_wrong` | `DebitControls.deterministicWrongSearch`, `deterministicWrongAccept` |
| `ChoiceControl.intentional_choice` | `Choice.intentionalChoiceSearch`, `intentionalChoiceAcceptFalse`, `intentionalChoiceAcceptTrue` |
| `ChoiceControl.no_vacuous_acceptance` | `Choice.noVacuousEmptyDomain`, `noVacuousRequiredNone`, `noVacuousAdmittedNone`, `noVacuousNoClauses`, `noVacuousEmptyOutputs`, `noVacuousOverlappingWrong`, `noVacuousPartition` |

Statements were compared with the Rocq source by reading both.
No premise was added or removed.

## Rejected statements

`negative.sh` carries the four `Fail Definition` checks from
`Adequacy.v`. Each term checks at its own type, then must fail at
`Debit.Goal` with the expected type mismatch as the only output.

| Rocq | Term checked in Lean | Its type |
|---|---|---|
| `Debit.unrelated` | `@Eq.refl Nat 1` | `1 = 1` |
| `Debit.swapped` | `Debit.goodBodyWeakSummary` | weak summary, under `0 < w` |
| `Debit.changed_observer` | `onlyTag`, `Debit.tagOnly` restated with `tagAgrees` | tag agreement |
| `Debit.dropped_nsf` | `restrictedSuccess`, `Debit.successOnly` at `Debit.restricted` | requirement, under `w + f ≤ b` |

Limits: each control rejects one term at one type. It does not show
that the other proposition is unprovable or that no other proof of
`Goal` could be built from the term. `Goal` itself holds by
`Debit.direct`. The probe files are temporary, so `Replay.lean`
does not list their declarations and they get no independent replay.
The Lean kernel checks the accepted ones when `negative.sh` runs.
The expected error text is tied to Lean 4.10.0.

## Reproduce

```sh
cd formal/lean
sh check.sh
sh negative.sh
```

`check.sh` without `ANDC` uses the checked-in compiler exports.
Replay must report only `propext`, `Quot.sound` and
`Classical.choice`.

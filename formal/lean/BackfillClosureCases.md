# ClosureCases correspondence

Base `13398932c75316805bb07e087294b688909dba66`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/ClosureCases.v` | `f67d0e4fd0a7763d969f125c80ad9ad5f4d942cf` | `3bb3a972b3155f233bc8f714ad1472b3dd13ae23574cf3c09d2df3bc2beb454c` |
| `formal/theories/ClosureCasesAssumptions.v` | `e732a40d9dadc2cd075a33c634ba22b4180552ab` | `4207b2d6b7600d15dd7a65db3a6a3262cb8473774064a59faf204ab6dc0118a7` |

[ClosureCases.v](../theories/ClosureCases.v) checks names against the capture count. A saved closure prevents lowering for every job list. Restoring the outer scope keeps the activation's names and caller stack. All six refusals quantify over every postcondition.

The exclusive closure writes 9 twice before returning 7. The audit omits `twice_runs`, so Replay requires that theorem separately. In `combined`, index 0 selects the first field. The shared closure reads the second. Cleanup replaces the pair after the last read. Both destructions visit 10 before 11.

`gap_obligations` pairs eight refusals from ClosureCases, LastCases and Selection. The audit keeps that tuple in position ten. The four local tactics supply proof steps.

[Proofs](Pilot/BackfillClosureCases.lean) use the manual CallGraph machine. [Contracts](Pilot/BackfillClosureCasesStatements.lean) check the statements and left-nested products. The table records a manual comparison. Neither kernel proves equivalence between the two machines.

## Declaration map

### `Core0.ClosureCases` (22)

```text
Core0.ClosureCases.private_names -> Core0.ClosureCases.private_names
Core0.ClosureCases.no_escape -> Core0.ClosureCases.no_escape
Core0.ClosureCases.restore_keeps_names -> Core0.ClosureCases.restore_keeps_names
Core0.ClosureCases.change -> Core0.ClosureCases.change
Core0.ClosureCases.closure -> Core0.ClosureCases.closure
Core0.ClosureCases.twice -> Core0.ClosureCases.twice
Core0.ClosureCases.twice_checks -> Core0.ClosureCases.twice_checks
Core0.ClosureCases.twice_runs -> Core0.ClosureCases.twice_runs
Core0.ClosureCases.unused_bad -> Core0.ClosureCases.unused_bad
Core0.ClosureCases.owner_conflict -> Core0.ClosureCases.owner_conflict
Core0.ClosureCases.ambient_fallthrough -> Core0.ClosureCases.ambient_fallthrough
Core0.ClosureCases.unrelated -> Core0.ClosureCases.unrelated
Core0.ClosureCases.gap -> Core0.ClosureCases.gap
Core0.ClosureCases.forged -> Core0.ClosureCases.forged
Core0.ClosureCases.closure_gap -> Core0.ClosureCases.closure_gap
Core0.ClosureCases.closure_lie -> Core0.ClosureCases.closure_lie
Core0.ClosureCases.through_closure -> Core0.ClosureCases.through_closure
Core0.ClosureCases.stored_bad -> Core0.ClosureCases.stored_bad
Core0.ClosureCases.gap_obligations -> Core0.ClosureCases.gap_obligations
Core0.ClosureCases.combined -> Core0.ClosureCases.combined
Core0.ClosureCases.combined_checks -> Core0.ClosureCases.combined_checks
Core0.ClosureCases.combined_order -> Core0.ClosureCases.combined_order
```

### `Core0.ClosureCasesAssumptions` (1)

```text
Core0.ClosureCasesAssumptions.audited -> Core0.ClosureCasesAssumptions.audited
```

## Supporting proofs

Lean-only declarations:
- `Core0.ClosureCases.Contracts.private_names_type`
- `Core0.ClosureCases.Contracts.no_escape_type`
- `Core0.ClosureCases.Contracts.restore_keeps_names_type`
- `Core0.ClosureCases.Contracts.change_eq`
- `Core0.ClosureCases.Contracts.closure_eq`
- `Core0.ClosureCases.Contracts.twice_eq`
- `Core0.ClosureCases.Contracts.twice_checks_type`
- `Core0.ClosureCases.Contracts.twice_runs_type`
- `Core0.ClosureCases.Contracts.unused_bad_type`
- `Core0.ClosureCases.Contracts.owner_conflict_type`
- `Core0.ClosureCases.Contracts.ambient_fallthrough_type`
- `Core0.ClosureCases.Contracts.unrelated_eq`
- `Core0.ClosureCases.Contracts.gap_eq`
- `Core0.ClosureCases.Contracts.forged_eq`
- `Core0.ClosureCases.Contracts.closure_gap_type`
- `Core0.ClosureCases.Contracts.closure_lie_type`
- `Core0.ClosureCases.Contracts.through_closure_type`
- `Core0.ClosureCases.Contracts.stored_bad_type`
- `Core0.ClosureCases.Contracts.gap_obligations_eq`
- `Core0.ClosureCases.Contracts.combined_eq`
- `Core0.ClosureCases.Contracts.combined_checks_type`
- `Core0.ClosureCases.Contracts.combined_order_type`
- `Core0.ClosureCases.Contracts.audited_eq`

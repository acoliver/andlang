# Flags correspondence

Base `13398932c75316805bb07e087294b688909dba66`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Flags.v` | `17267e0d967b0469a8903d5b63e38ddb76f2440f` | `c68ad354b24e7ae8a4b5fe8f03050b2d5c95161690de0740da5c68747a8739b9` |

The guard covers every store that satisfies the refinement. It carries the refinement through every ordinary successor. The step proof uses the extended event log on commit. A failing hook aborts before commit. The prefix proof accepts any initial control, store and log that meet the stated premises.

[Proofs](Pilot/BackfillFlags.lean) use the manual Core0 machine. [Contracts](Pilot/BackfillFlagsStatements.lean) state the required types and equations separately. The map records a manual comparison. Neither kernel checks equivalence between the languages.

## Declaration map

### `Core0.Flags` (9)

```text
Core0.Flags.refinement -> Core0.Flags.refinement
Core0.Flags.valid -> Core0.Flags.valid
Core0.Flags.closed -> Core0.Flags.closed
Core0.Flags.admitted_state -> Core0.Flags.admitted_state
Core0.Flags.step -> Core0.Flags.step
Core0.Flags.prefixes -> Core0.Flags.prefixes
Core0.Flags.pre -> Core0.Flags.pre
Core0.Flags.finite -> Core0.Flags.finite
Core0.Flags.finite_closed -> Core0.Flags.finite_closed
```

## Supporting proofs

Lean-only declarations:
- `Core0.Flags.Contracts.refinement_eq`
- `Core0.Flags.Contracts.valid_eq`
- `Core0.Flags.Contracts.closed_eq`
- `Core0.Flags.Contracts.admitted_state_eq`
- `Core0.Flags.Contracts.step_type`
- `Core0.Flags.Contracts.prefixes_type`
- `Core0.Flags.Contracts.pre_eq`
- `Core0.Flags.Contracts.finite_eq`
- `Core0.Flags.Contracts.finite_closed_type`

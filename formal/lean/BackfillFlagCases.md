# FlagCases correspondence

Base `13398932c75316805bb07e087294b688909dba66`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/FlagCases.v` | `d2b7c97290e6dceb83642b7f431138bcf41cf510` | `b2b9c582b7cc916ad8ab8cd5a76a51b89dda733f05231be6912c2e8867f7e80b` |
| `formal/theories/FlagCasesAssumptions.v` | `67dc580d540a6c703ae5dce588b99f1d3d5e88cf` | `dba016c6c2a5f64de560f423323bc66f263a57cde2efb5e68cbc2cb428d261bf` |

A single flag describes both fields. A move clears both. Keeping the pair calls hook 8 before destroying fields 10 and 11. If hook 8 fails, the trace ends there and the store stays intact. The audit begins with `Flags.step` and `Flags.prefixes`.

[Proofs](Pilot/BackfillFlagCases.lean) use the manual Core0 machine. [Contracts](Pilot/BackfillFlagCasesStatements.lean) state the required types and equations separately. The map records a manual comparison. Neither kernel checks equivalence between the languages.

## Declaration map

### `Core0.FlagCases` (15)

```text
Core0.FlagCases.live -> Core0.FlagCases.live
Core0.FlagCases.vacant -> Core0.FlagCases.vacant
Core0.FlagCases.whole -> Core0.FlagCases.whole
  constructors: SetFlag=SetFlag ClearFlag=ClearFlag
Core0.FlagCases.take -> Core0.FlagCases.take
Core0.FlagCases.always -> Core0.FlagCases.always
Core0.FlagCases.conditional -> Core0.FlagCases.conditional
Core0.FlagCases.post -> Core0.FlagCases.post
Core0.FlagCases.whole_move -> Core0.FlagCases.whole_move
Core0.FlagCases.conditional_move -> Core0.FlagCases.conditional_move
Core0.FlagCases.hooked_closed -> Core0.FlagCases.hooked_closed
Core0.FlagCases.checked_runs -> Core0.FlagCases.checked_runs
Core0.FlagCases.moved_skips_hook -> Core0.FlagCases.moved_skips_hook
Core0.FlagCases.retained_runs_hook -> Core0.FlagCases.retained_runs_hook
Core0.FlagCases.retained_can_abort -> Core0.FlagCases.retained_can_abort
Core0.FlagCases.half_rejected -> Core0.FlagCases.half_rejected
```

### `Core0.FlagCasesAssumptions` (1)

```text
Core0.FlagCasesAssumptions.audited -> Core0.FlagCasesAssumptions.audited
```

## Supporting proofs

Lean-only declarations:
- `Core0.FlagCases.Contracts.live_eq`
- `Core0.FlagCases.Contracts.vacant_eq`
- `Core0.FlagCases.Contracts.set_type`
- `Core0.FlagCases.Contracts.clear_type`
- `Core0.FlagCases.Contracts.whole_iff`
- `Core0.FlagCases.Contracts.take_eq`
- `Core0.FlagCases.Contracts.always_eq`
- `Core0.FlagCases.Contracts.conditional_eq`
- `Core0.FlagCases.Contracts.post_eq`
- `Core0.FlagCases.Contracts.whole_move_type`
- `Core0.FlagCases.Contracts.conditional_move_type`
- `Core0.FlagCases.Contracts.hooked_closed_type`
- `Core0.FlagCases.Contracts.checked_runs_type`
- `Core0.FlagCases.Contracts.moved_skips_hook_type`
- `Core0.FlagCases.Contracts.retained_runs_hook_type`
- `Core0.FlagCases.Contracts.retained_can_abort_type`
- `Core0.FlagCases.Contracts.half_rejected_type`
- `Core0.FlagCases.Contracts.audited_eq`

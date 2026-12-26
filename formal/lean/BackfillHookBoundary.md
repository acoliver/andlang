# HookBoundary correspondence

Base `13398932c75316805bb07e087294b688909dba66`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/HookBoundary.v` | `52dbb128888d5657d8640691ce98c010c1b4e806` | `3c07222e0ff3d6fef83f9a4a920116c0b5d2d3fdea95fbaa1637eb9753c60424` |
| `formal/theories/HookBoundaryAssumptions.v` | `6ece8a56ca0eb8e010afeec973b6bb97ef79afdb` | `e9bbbc7e2d9a82be258c04b99f557231598794f4d698231f5045cfdf3672fa23` |

Both entries satisfy the ordinary library contract. The hooked machine accepts the whole move and rejects the field move. After twelve ordinary steps the callee still holds the first field. The lifetime rule forbids that pop. The plain field example quantifies over the trace.

[Proofs](Pilot/BackfillHookBoundary.lean) use the manual Core0 machine. [Contracts](Pilot/BackfillHookBoundaryStatements.lean) state the required types and equations separately. The map records a manual comparison. Neither kernel checks equivalence between the languages.

## Declaration map

### `Core0.HookBoundary` (19)

```text
Core0.HookBoundary.d -> Core0.HookBoundary.d
Core0.HookBoundary.select_body -> Core0.HookBoundary.select_body
Core0.HookBoundary.gone -> Core0.HookBoundary.gone
Core0.HookBoundary.split_slot -> Core0.HookBoundary.split_slot
Core0.HookBoundary.admitted_entry -> Core0.HookBoundary.admitted_entry
Core0.HookBoundary.result0 -> Core0.HookBoundary.result0
Core0.HookBoundary.both -> Core0.HookBoundary.both
Core0.HookBoundary.inputs0 -> Core0.HookBoundary.inputs0
Core0.HookBoundary.ordinary -> Core0.HookBoundary.ordinary
Core0.HookBoundary.same_result -> Core0.HookBoundary.same_result
Core0.HookBoundary.whole_allowed -> Core0.HookBoundary.whole_allowed
Core0.HookBoundary.field_blocked -> Core0.HookBoundary.field_blocked
Core0.HookBoundary.plain_field -> Core0.HookBoundary.plain_field
Core0.HookBoundary.no_hook_certificate -> Core0.HookBoundary.no_hook_certificate
Core0.HookBoundary.follow -> Core0.HookBoundary.follow
Core0.HookBoundary.at_pop -> Core0.HookBoundary.at_pop
Core0.HookBoundary.half -> Core0.HookBoundary.half
Core0.HookBoundary.ordinary_pop -> Core0.HookBoundary.ordinary_pop
Core0.HookBoundary.half_forbidden -> Core0.HookBoundary.half_forbidden
```

### `Core0.HookBoundaryAssumptions` (1)

```text
Core0.HookBoundaryAssumptions.audited -> Core0.HookBoundaryAssumptions.audited
```

## Supporting proofs

Lean-only declarations:
- `Core0.HookBoundary.Contracts.d_eq`
- `Core0.HookBoundary.Contracts.select_body_eq`
- `Core0.HookBoundary.Contracts.gone_eq`
- `Core0.HookBoundary.Contracts.split_slot_eq`
- `Core0.HookBoundary.Contracts.admitted_entry_eq`
- `Core0.HookBoundary.Contracts.result0_eq`
- `Core0.HookBoundary.Contracts.both_type`
- `Core0.HookBoundary.Contracts.inputs0_type`
- `Core0.HookBoundary.Contracts.ordinary_type`
- `Core0.HookBoundary.Contracts.same_result_type`
- `Core0.HookBoundary.Contracts.whole_allowed_type`
- `Core0.HookBoundary.Contracts.field_blocked_type`
- `Core0.HookBoundary.Contracts.plain_field_type`
- `Core0.HookBoundary.Contracts.no_hook_certificate_type`
- `Core0.HookBoundary.Contracts.follow_eq`
- `Core0.HookBoundary.Contracts.at_pop_eq`
- `Core0.HookBoundary.Contracts.half_eq`
- `Core0.HookBoundary.Contracts.ordinary_pop_type`
- `Core0.HookBoundary.Contracts.half_forbidden_type`
- `Core0.HookBoundary.Contracts.audited_eq`

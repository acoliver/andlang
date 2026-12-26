# MissingBody correspondence

Base `13398932c75316805bb07e087294b688909dba66`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/MissingBody.v` | `71cc60fff28528b4fc28c45b3901b98f13d49dec` | `a82eb13a16a5f016112d58c908f45cecd85b62183177c2d2900019ad4128e9a6` |
| `formal/theories/MissingBodyAssumptions.v` | `9f2809192e260be8f72854f9b5ada178d027ad3f` | `92947ecd7f6299e9f53213ee8ec6876f32d7615dde8e9219e52facd50c55d270` |

The caller can prove both calls without inspecting the body. Removing only the instruction at PC 2 keeps the signature and receive function. At that entry the stability premise yields false. Execution reaches `Wrong` with fuel 80, so no postcondition gives a certificate.

[Proofs](Pilot/BackfillMissingBody.lean) use the manual Core0 machine. [Contracts](Pilot/BackfillMissingBodyStatements.lean) state the required types and equations separately. The map records a manual comparison. Neither kernel checks equivalence between the languages.

## Declaration map

### `Core0.MissingBody` (6)

```text
Core0.MissingBody.missing_body -> Core0.MissingBody.missing_body
Core0.MissingBody.caller_still_proved -> Core0.MissingBody.caller_still_proved
Core0.MissingBody.missing_entry_unprovable -> Core0.MissingBody.missing_entry_unprovable
Core0.MissingBody.incomplete_library -> Core0.MissingBody.incomplete_library
Core0.MissingBody.reaches_missing_entry -> Core0.MissingBody.reaches_missing_entry
Core0.MissingBody.missing_body_has_no_certificate -> Core0.MissingBody.missing_body_has_no_certificate
```

### `Core0.MissingBodyAssumptions` (1)

```text
Core0.MissingBodyAssumptions.audited -> Core0.MissingBodyAssumptions.audited
```

## Supporting proofs

Lean-only declarations:
- `Core0.MissingBody.Contracts.missing_body_eq`
- `Core0.MissingBody.Contracts.caller_still_proved_type`
- `Core0.MissingBody.Contracts.missing_entry_unprovable_type`
- `Core0.MissingBody.Contracts.incomplete_library_type`
- `Core0.MissingBody.Contracts.reaches_missing_entry_type`
- `Core0.MissingBody.Contracts.missing_body_has_no_certificate_type`
- `Core0.MissingBody.Contracts.audited_eq`

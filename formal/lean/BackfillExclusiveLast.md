# ExclusiveLast correspondence

Base `54466e2304f08435e47837808ab0547609e516c1`

The extraction proof uses no uniqueness or validity premise. The authorization proofs retain the extra mask and the other writers. The index and reuse certificates check the original programs at bound 40. The audit reuses Selection.selectionFor.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/ExclusiveLast.v` | `4f4655265176e2d80c9f7e449de81971d50939e5` | `9b6056f996202439cbbb5a4479c967d4baf931de857611b115a84c040985a058` |
| `formal/theories/ExclusiveLastAssumptions.v` | `73aff80a8283bf0ee0504882b2ca2519df5ffa10` | `8fba275d6628e33013828593e805b490accd19575c2dd02f6e4656571083a6b3` |

## Declaration map

### `Core0.ExclusiveLast` (18)

```text
Core0.ExclusiveLast.extract_exact -> Core0.ExclusiveLast.extract_exact
Core0.ExclusiveLast.owner_excluded -> Core0.ExclusiveLast.owner_excluded
Core0.ExclusiveLast.acquire -> Core0.ExclusiveLast.acquire
Core0.ExclusiveLast.set9 -> Core0.ExclusiveLast.set9
Core0.ExclusiveLast.indexed -> Core0.ExclusiveLast.indexed
Core0.ExclusiveLast.writes_selected -> Core0.ExclusiveLast.writes_selected
Core0.ExclusiveLast.indexed_conflict -> Core0.ExclusiveLast.indexed_conflict
Core0.ExclusiveLast.two_disjoint -> Core0.ExclusiveLast.two_disjoint
Core0.ExclusiveLast.duplicate_key -> Core0.ExclusiveLast.duplicate_key
Core0.ExclusiveLast.competing -> Core0.ExclusiveLast.competing
Core0.ExclusiveLast.premature -> Core0.ExclusiveLast.premature
Core0.ExclusiveLast.delayed -> Core0.ExclusiveLast.delayed
Core0.ExclusiveLast.reuse -> Core0.ExclusiveLast.reuse
Core0.ExclusiveLast.still_exclusive -> Core0.ExclusiveLast.still_exclusive
Core0.ExclusiveLast.reused -> Core0.ExclusiveLast.reused
Core0.ExclusiveLast.reuse_checks -> Core0.ExclusiveLast.reuse_checks
Core0.ExclusiveLast.private_exclusion -> Core0.ExclusiveLast.private_exclusion
Core0.ExclusiveLast.indexed_checks -> Core0.ExclusiveLast.indexed_checks
```

### `Core0.ExclusiveLastAssumptions` (1)

```text
Core0.ExclusiveLastAssumptions.audited -> Core0.ExclusiveLastAssumptions.audited
```

## Supporting proofs

Lean-only declarations:
- `Core0.ExclusiveLast.Contracts.extract_exact_type`
- `Core0.ExclusiveLast.Contracts.owner_excluded_type`
- `Core0.ExclusiveLast.Contracts.acquire_eq`
- `Core0.ExclusiveLast.Contracts.set9_eq`
- `Core0.ExclusiveLast.Contracts.indexed_eq`
- `Core0.ExclusiveLast.Contracts.writes_selected_type`
- `Core0.ExclusiveLast.Contracts.indexed_conflict_type`
- `Core0.ExclusiveLast.Contracts.two_disjoint_type`
- `Core0.ExclusiveLast.Contracts.duplicate_key_type`
- `Core0.ExclusiveLast.Contracts.competing_type`
- `Core0.ExclusiveLast.Contracts.premature_type`
- `Core0.ExclusiveLast.Contracts.delayed_type`
- `Core0.ExclusiveLast.Contracts.reuse_eq`
- `Core0.ExclusiveLast.Contracts.still_exclusive_type`
- `Core0.ExclusiveLast.Contracts.reused_type`
- `Core0.ExclusiveLast.Contracts.reuse_checks_type`
- `Core0.ExclusiveLast.Contracts.private_exclusion_type`
- `Core0.ExclusiveLast.Contracts.indexed_checks_type`
- `Core0.ExclusiveLast.Contracts.audited_eq`

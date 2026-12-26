# Neighbors correspondence

Base `13398932c75316805bb07e087294b688909dba66`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Neighbors.v` | `2711d8a5c9883c39d727cde8ab707714792742f2` | `40b4d1e8c2e21a87f9c9941814684624860fcdb4d1f9d496f1368219656e1cfb` |
| `formal/theories/NeighborsAssumptions.v` | `24646c662b4f145782a4580ced762b7f7a7de1b5` | `de34927808799c3b8667773d59b00bb05723e2a37d9af9f46217a94a9c8ba41b` |

[Neighbors.v](../theories/Neighbors.v) ends the loan before replacing the pair or changing its second field. The join clears slot 1 on both paths. The copy, break and fall proofs constrain the final facts without imposing a return value. Separate runs check the returned values 17, 4 and 4 and the final stores.

The audit starts with `ClosureCases.gap_obligations`, then `legal_neighbors`. The latter starts with `ClosureCases.through_closure` and `LastCases.overwritten_slot`. Three run equalities follow the two tuples. The four local tactics supply proof steps.

[Proofs](Pilot/BackfillNeighbors.lean) use the manual CallGraph machine. [Contracts](Pilot/BackfillNeighborsStatements.lean) check the statements and left-nested products. The table records a manual comparison. Neither kernel proves equivalence between the two machines.

Lean 4.10 emits two functions for `owned_break`. The first returns `some (.Owner x, 4)` for any input. The second looks up a node by program counter. `ReplayAxioms.jsonl` pins both unsafe compiler records. Replay checks that each IR function exists and that its owner and structural type match the recorded entry. It does not compare the instruction bodies.

## Declaration map

### `Core0.Neighbors` (17)

```text
Core0.Neighbors.pair_post -> Core0.Neighbors.pair_post
Core0.Neighbors.pattern_end -> Core0.Neighbors.pattern_end
Core0.Neighbors.index_end -> Core0.Neighbors.index_end
Core0.Neighbors.copied -> Core0.Neighbors.copied
Core0.Neighbors.copy_end -> Core0.Neighbors.copy_end
Core0.Neighbors.copy_preserved -> Core0.Neighbors.copy_preserved
Core0.Neighbors.owned_break -> Core0.Neighbors.owned_break
Core0.Neighbors.break_end -> Core0.Neighbors.break_end
Core0.Neighbors.break_preserved -> Core0.Neighbors.break_preserved
Core0.Neighbors.stored_end -> Core0.Neighbors.stored_end
Core0.Neighbors.killed_join -> Core0.Neighbors.killed_join
Core0.Neighbors.join_end -> Core0.Neighbors.join_end
Core0.Neighbors.saved_copy -> Core0.Neighbors.saved_copy
Core0.Neighbors.two_full -> Core0.Neighbors.two_full
Core0.Neighbors.saved_end -> Core0.Neighbors.saved_end
Core0.Neighbors.fall_preserved -> Core0.Neighbors.fall_preserved
Core0.Neighbors.legal_neighbors -> Core0.Neighbors.legal_neighbors
```

### `Core0.NeighborsAssumptions` (1)

```text
Core0.NeighborsAssumptions.audited -> Core0.NeighborsAssumptions.audited
```

## Supporting proofs

Lean-only declarations:
- `Core0.Neighbors.Contracts.pair_post_eq`
- `Core0.Neighbors.Contracts.pattern_end_type`
- `Core0.Neighbors.Contracts.index_end_type`
- `Core0.Neighbors.Contracts.copied_eq`
- `Core0.Neighbors.Contracts.copy_end_type`
- `Core0.Neighbors.Contracts.copy_preserved_type`
- `Core0.Neighbors.Contracts.owned_break_eq`
- `Core0.Neighbors.Contracts.break_end_type`
- `Core0.Neighbors.Contracts.break_preserved_type`
- `Core0.Neighbors.Contracts.stored_end_type`
- `Core0.Neighbors.Contracts.killed_join_eq`
- `Core0.Neighbors.Contracts.join_end_type`
- `Core0.Neighbors.Contracts.saved_copy_eq`
- `Core0.Neighbors.Contracts.two_full_eq`
- `Core0.Neighbors.Contracts.saved_end_type`
- `Core0.Neighbors.Contracts.fall_preserved_type`
- `Core0.Neighbors.Contracts.legal_neighbors_eq`
- `Core0.Neighbors.Contracts.audited_eq`

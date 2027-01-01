# GraphWatch correspondence

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphWatch.v` | `6f8453e07107b692dfacf0f1104321a508893112` | `7470e1196ccf96d99228e376679b50ce02d01443131b41b294c0a69fe61d4f2b` |

Controls uses the same descriptor, callee rows and caller for all three runs. Name 0 locks the second field through the parameter grant. The accepted run writes the first field, ends the name, then writes the second. The two rejected runs change one node each.

## Declaration map

### `Core0.GraphWatch` (26)

```text
Core0.GraphWatch.Controls.pair -> Core0.GraphWatch.Controls.pair
Core0.GraphWatch.Controls.f -> Core0.GraphWatch.Controls.f
Core0.GraphWatch.Controls.x -> Core0.GraphWatch.Controls.x
Core0.GraphWatch.Controls.part -> Core0.GraphWatch.Controls.part
Core0.GraphWatch.Controls.graphs -> Core0.GraphWatch.Controls.graphs
Core0.GraphWatch.Controls.main -> Core0.GraphWatch.Controls.main
Core0.GraphWatch.Controls.put -> Core0.GraphWatch.Controls.put
Core0.GraphWatch.Controls.body -> Core0.GraphWatch.Controls.body
Core0.GraphWatch.Controls.good -> Core0.GraphWatch.Controls.good
Core0.GraphWatch.Controls.named -> Core0.GraphWatch.Controls.named
Core0.GraphWatch.Controls.named_is_the_parameter_part -> Core0.GraphWatch.Controls.named_is_the_parameter_part
Core0.GraphWatch.Controls.G4 -> Core0.GraphWatch.Controls.G4
Core0.GraphWatch.Controls.callee_rows -> Core0.GraphWatch.Controls.callee_rows
Core0.GraphWatch.Controls.F0 -> Core0.GraphWatch.Controls.F0
Core0.GraphWatch.Controls.store0 -> Core0.GraphWatch.Controls.store0
Core0.GraphWatch.Controls.main_rows -> Core0.GraphWatch.Controls.main_rows
Core0.GraphWatch.Controls.v11 -> Core0.GraphWatch.Controls.v11
Core0.GraphWatch.Controls.accepted -> Core0.GraphWatch.Controls.accepted
Core0.GraphWatch.Controls.certified_good -> Core0.GraphWatch.Controls.certified_good
Core0.GraphWatch.Controls.runs -> Core0.GraphWatch.Controls.runs
Core0.GraphWatch.Controls.late -> Core0.GraphWatch.Controls.late
Core0.GraphWatch.Controls.late_rejected -> Core0.GraphWatch.Controls.late_rejected
Core0.GraphWatch.Controls.late_runs -> Core0.GraphWatch.Controls.late_runs
Core0.GraphWatch.Controls.stale -> Core0.GraphWatch.Controls.stale
Core0.GraphWatch.Controls.stale_rejected -> Core0.GraphWatch.Controls.stale_rejected
Core0.GraphWatch.Controls.stale_runs -> Core0.GraphWatch.Controls.stale_runs
```

## Supporting proofs

Lean-only declarations:
- `Core0.GraphWatch.Controls.Contracts.pair_eq`
- `Core0.GraphWatch.Controls.Contracts.f_eq`
- `Core0.GraphWatch.Controls.Contracts.x_eq`
- `Core0.GraphWatch.Controls.Contracts.part_eq`
- `Core0.GraphWatch.Controls.Contracts.graphs_eq`
- `Core0.GraphWatch.Controls.Contracts.main_eq`
- `Core0.GraphWatch.Controls.Contracts.put_eq`
- `Core0.GraphWatch.Controls.Contracts.body_eq`
- `Core0.GraphWatch.Controls.Contracts.good_eq`
- `Core0.GraphWatch.Controls.Contracts.named_eq`
- `Core0.GraphWatch.Controls.Contracts.named_is_the_parameter_part_type`
- `Core0.GraphWatch.Controls.Contracts.G4_eq`
- `Core0.GraphWatch.Controls.Contracts.callee_rows_eq`
- `Core0.GraphWatch.Controls.Contracts.F0_eq`
- `Core0.GraphWatch.Controls.Contracts.store0_eq`
- `Core0.GraphWatch.Controls.Contracts.main_rows_eq`
- `Core0.GraphWatch.Controls.Contracts.v11_eq`
- `Core0.GraphWatch.Controls.Contracts.accepted_type`
- `Core0.GraphWatch.Controls.Contracts.certified_good_type`
- `Core0.GraphWatch.Controls.Contracts.runs_type`
- `Core0.GraphWatch.Controls.Contracts.late_eq`
- `Core0.GraphWatch.Controls.Contracts.late_rejected_type`
- `Core0.GraphWatch.Controls.Contracts.late_runs_type`
- `Core0.GraphWatch.Controls.Contracts.stale_eq`
- `Core0.GraphWatch.Controls.Contracts.stale_rejected_type`
- `Core0.GraphWatch.Controls.Contracts.stale_runs_type`
- `Core0.GraphWatch.Controls.noInterface`
- `Core0.GraphWatch.Controls.noOwner`

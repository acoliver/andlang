# Returned origin backfill

Base `613b8522a2a37f48561a5deb4823bc64ef835664`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/ReturnedOrigin.v` | `c05be9ba76c4367c6492eb522315082bc23ff349` | `96c49981cfb21431b237ac2b5cf40a4c9bfd82509a8e2b3a2bdbece2de353eba` |

## Declaration map

### `Core0.ReturnedOrigin` (15)

```text
Core0.ReturnedOrigin.input -> Core0.ReturnedOrigin.Input
  constructors: Whole=whole Projected=projected
Core0.ReturnedOrigin.arg -> Core0.ReturnedOrigin.arg
Core0.ReturnedOrigin.reader -> Core0.ReturnedOrigin.reader
Core0.ReturnedOrigin.graph -> Core0.ReturnedOrigin.graph
Core0.ReturnedOrigin.live -> Core0.ReturnedOrigin.live
Core0.ReturnedOrigin.bound -> Core0.ReturnedOrigin.bound
Core0.ReturnedOrigin.no_table -> Core0.ReturnedOrigin.no_table
Core0.ReturnedOrigin.tables -> Core0.ReturnedOrigin.tables
Core0.ReturnedOrigin.witness -> Core0.ReturnedOrigin.witness
Core0.ReturnedOrigin.accepted -> Core0.ReturnedOrigin.accepted
Core0.ReturnedOrigin.safe -> Core0.ReturnedOrigin.safe
Core0.ReturnedOrigin.result -> Core0.ReturnedOrigin.result
Core0.ReturnedOrigin.released -> Core0.ReturnedOrigin.released
Core0.ReturnedOrigin.later -> Core0.ReturnedOrigin.later
Core0.ReturnedOrigin.after_release -> Core0.ReturnedOrigin.after_release
```

## Scope

`Pilot.BackfillReturnedOrigin` uses `GraphLoop.validate7` on the actual program. Both readers borrow a shared argument and return a shared view of the first integer. Lending the entire pair blocks writes to either field while the view lives. Lending the first field permits a write to the second. `no_table` derives the first successor from entry membership and node validation for arbitrary evidence, rows, return type and final facts. It then uses `GraphRegion.eval5Atom` to check the conflicting store.

`safe` derives the projected program's certificate from `validated7Certified`. `result` states the exact value, store and empty trace for arbitrary input integers. `after_release` checks both destinations after leaving the region, with rows for both possible selectors. `Pilot.BackfillReturnedOriginStatements` checks the five results and the two lending shapes. This detached map does not change the published inventory or establish equivalence between the provers.


## Exact source-shaped equalities

`Pilot.BackfillReturnedOriginStatements` names the definitions' exact shapes as `live_eq`, `bound_eq`, `tables_eq`, `witness_eq`, and `later_eq`. `bound_eq` exposes the complete shared child footprint, including the child location, empty chain prefix, owner location, and shared owner footprint.

Duplicating the final row still permits validation but fails the unchanged exact list contract. The restored list has seven rows.

## Supporting declarations

The statement modules check the translated terms. Supplementary results and inferred constructor aliases receive no historical proof credit.

Lean-only declarations in BackfillReturnedOriginStatements:
- `Core0.ReturnedOrigin.Contracts.wholeInput`
- `Core0.ReturnedOrigin.Contracts.projectedInput`
- `Core0.ReturnedOrigin.Contracts.conflict`
- `Core0.ReturnedOrigin.Contracts.accepts`
- `Core0.ReturnedOrigin.Contracts.certificate`
- `Core0.ReturnedOrigin.Contracts.returnsFirst`
- `Core0.ReturnedOrigin.Contracts.bothDestinations`
- `Core0.ReturnedOrigin.Contracts.live_eq`
- `Core0.ReturnedOrigin.Contracts.bound_eq`
- `Core0.ReturnedOrigin.Contracts.tables_eq`
- `Core0.ReturnedOrigin.Contracts.witness_eq`
- `Core0.ReturnedOrigin.Contracts.later_eq`

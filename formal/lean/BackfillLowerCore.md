# LowerCore correspondence

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/LowerCore.v` | `9052f21828af23511c09727f4afbfbb9c21dba51` | `43e0940663fc4813487cfe81f73c428dd691d0a8736148779aadeb8375487a93` |

Sequence places the right statement first. The left statement jumps to its entry. Both arms must translate, including an arm the test never selects. The Layout section discharges the program before the statement in built. The top-level layout_ok takes the statement first.

## Declaration map

### `Core0.LowerCore` (10)

```text
Core0.LowerCore.halt -> Core0.LowerCore.halt
Core0.LowerCore.build -> Core0.LowerCore.build
Core0.LowerCore.lower -> Core0.LowerCore.lower
Core0.LowerCore.placed -> Core0.LowerCore.Placed
  constructors: Empty=empty Discarded=discarded Stored=stored Sequence=sequence Branch=branch Loop=loop Scoped=scoped
Core0.LowerCore.contains -> Core0.LowerCore.contains
Core0.LowerCore.head -> Core0.LowerCore.head
Core0.LowerCore.tail -> Core0.LowerCore.tail
Core0.LowerCore.split_code -> Core0.LowerCore.split_code
Core0.LowerCore.built -> Core0.LowerCore.built
Core0.LowerCore.layout_ok -> Core0.LowerCore.layout_ok
```

## Supporting proofs

Lean-only declarations:
- `Core0.LowerCore.Contracts.halt_eq`
- `Core0.LowerCore.Contracts.build_eq`
- `Core0.LowerCore.Contracts.lower_eq`
- `Core0.LowerCore.Contracts.placed_cases`
- `Core0.LowerCore.Contracts.contains_eq`
- `Core0.LowerCore.Contracts.head_type`
- `Core0.LowerCore.Contracts.tail_type`
- `Core0.LowerCore.Contracts.split_code_type`
- `Core0.LowerCore.Contracts.built_type`
- `Core0.LowerCore.Contracts.layout_ok_type`

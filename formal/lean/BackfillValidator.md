# Validator correspondence

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Validator.v` | `cbaae78c94f256000885fdcf2acadf52ac269326` | `b9ea31862f137a61a237919d958302b8622dbf21caf6968f1f382f115d5746b1` |

`Pilot.Witness` supplies the manual table validator, its edge lemma, and both
audited theorems. `Pilot.BackfillValidator` names the row and its equality
decision, proves membership, and checks the seven historical tables. A missing
slot fails. An empty edge list runs the exit test. Validation checks all rows,
including both incoming environments at the loop join.

The equivalence concerns a supplied table. Safety covers every walk from the
entry and all initial clocks and value maps. Neither theorem promises that a
search finds a table. The generated examples have no declaration pairs here.

## Declaration map

### `Core0.Validator` (26)

```text
Core0.Validator.code -> Origins.Code
Core0.Validator.graph_of -> Origins.graphOf
Core0.Validator.row -> Origins.Row
Core0.Validator.table -> Origins.Table
Core0.Validator.table_invariant -> Origins.tableInv
Core0.Validator.row_eq -> Origins.rowEq
Core0.Validator.present -> Origins.present
Core0.Validator.edge_ok -> Origins.edgeOk
Core0.Validator.row_ok -> Origins.rowOk
Core0.Validator.validate -> Origins.validate
Core0.Validator.present_exact -> Origins.presentExact
Core0.Validator.edge_exact -> Origins.edgeExact
Core0.Validator.validate_exact -> Origins.validateExact
Core0.Validator.validated_safety -> Origins.validatedSafety
Core0.Validator.Cases.p -> Origins.ValidatorCases.p
Core0.Validator.Cases.loan -> Origins.ValidatorCases.loan
Core0.Validator.Cases.clean -> Origins.ValidatorCases.clean
Core0.Validator.Cases.choices -> Origins.ValidatorCases.choices
Core0.Validator.Cases.rows -> Origins.ValidatorCases.rows
Core0.Validator.Cases.loop_join -> Origins.ValidatorCases.loop_join
Core0.Validator.Cases.omitted_predecessor -> Origins.ValidatorCases.omitted_predecessor
Core0.Validator.Cases.missing_back_state -> Origins.ValidatorCases.missing_back_state
Core0.Validator.Cases.wrong_exit -> Origins.ValidatorCases.wrong_exit
Core0.Validator.Cases.dangling -> Origins.ValidatorCases.dangling
Core0.Validator.Cases.unknown -> Origins.ValidatorCases.unknown
Core0.Validator.Cases.empty_forgery -> Origins.ValidatorCases.empty_forgery
```

## Statement checks

Lean-only declarations:
- `Origins.ValidatorContracts.code_eq`
- `Origins.ValidatorContracts.graph_of_eq`
- `Origins.ValidatorContracts.row_eq`
- `Origins.ValidatorContracts.table_eq`
- `Origins.ValidatorContracts.table_invariant_eq`
- `Origins.ValidatorContracts.row_decision_eq`
- `Origins.ValidatorContracts.present_eq`
- `Origins.ValidatorContracts.edge_ok_eq`
- `Origins.ValidatorContracts.row_ok_eq`
- `Origins.ValidatorContracts.validate_eq`
- `Origins.ValidatorContracts.present_exact_type`
- `Origins.ValidatorContracts.edge_exact_type`
- `Origins.ValidatorContracts.validate_exact_type`
- `Origins.ValidatorContracts.validated_safety_type`
- `Origins.ValidatorContracts.p_eq`
- `Origins.ValidatorContracts.loan_eq`
- `Origins.ValidatorContracts.clean_eq`
- `Origins.ValidatorContracts.choices_eq`
- `Origins.ValidatorContracts.rows_eq`
- `Origins.ValidatorContracts.loop_join_type`
- `Origins.ValidatorContracts.omitted_predecessor_type`
- `Origins.ValidatorContracts.missing_back_state_type`
- `Origins.ValidatorContracts.wrong_exit_type`
- `Origins.ValidatorContracts.dangling_type`
- `Origins.ValidatorContracts.unknown_type`
- `Origins.ValidatorContracts.empty_forgery_type`

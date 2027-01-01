# BridgeCases correspondence

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/BridgeCases.v` | `273ec53ab2e35249614a5d1d3c43c5c386188f9c` | `0b859b1342a30835f18e4c638f29e1683e7db310a9de629d615a0d3d9656df8c` |

The header uses segment 26 for one pass. The certificate takes the union over all segment lengths and so applies to every finite prefix. The negative example translates successfully. Its failing run rules out every postcondition.

## Declaration map

### `Core0.BridgeCases` (21)

```text
Core0.BridgeCases.test -> Core0.BridgeCases.test
Core0.BridgeCases.set -> Core0.BridgeCases.set
Core0.BridgeCases.loop -> Core0.BridgeCases.loop
Core0.BridgeCases.good -> Core0.BridgeCases.good
Core0.BridgeCases.bad -> Core0.BridgeCases.bad
Core0.BridgeCases.final_store -> Core0.BridgeCases.final_store
Core0.BridgeCases.unsupported_call -> Core0.BridgeCases.unsupported_call
Core0.BridgeCases.unsupported_view -> Core0.BridgeCases.unsupported_view
Core0.BridgeCases.empty_loop_back_edge -> Core0.BridgeCases.empty_loop_back_edge
Core0.BridgeCases.target -> Core0.BridgeCases.target
Core0.BridgeCases.emitted -> Core0.BridgeCases.emitted
Core0.BridgeCases.positive_run -> Core0.BridgeCases.positive_run
Core0.BridgeCases.negative_run -> Core0.BridgeCases.negative_run
Core0.BridgeCases.graph_result -> Core0.BridgeCases.graph_result
Core0.BridgeCases.no_bad_certificate -> Core0.BridgeCases.no_bad_certificate
Core0.BridgeCases.bad_is_translated -> Core0.BridgeCases.bad_is_translated
Core0.BridgeCases.post -> Core0.BridgeCases.post
Core0.BridgeCases.segment -> Core0.BridgeCases.segment
Core0.BridgeCases.header -> Core0.BridgeCases.header
Core0.BridgeCases.certified_target -> Core0.BridgeCases.certified_target
Core0.BridgeCases.safe_original -> Core0.BridgeCases.safe_original
```

## Supporting proofs

Lean-only declarations:
- `Core0.BridgeCases.Contracts.test_eq`
- `Core0.BridgeCases.Contracts.set_eq`
- `Core0.BridgeCases.Contracts.loop_eq`
- `Core0.BridgeCases.Contracts.good_eq`
- `Core0.BridgeCases.Contracts.bad_eq`
- `Core0.BridgeCases.Contracts.final_store_eq`
- `Core0.BridgeCases.Contracts.unsupported_call_type`
- `Core0.BridgeCases.Contracts.unsupported_view_type`
- `Core0.BridgeCases.Contracts.empty_loop_back_edge_type`
- `Core0.BridgeCases.Contracts.target_eq`
- `Core0.BridgeCases.Contracts.emitted_type`
- `Core0.BridgeCases.Contracts.positive_run_type`
- `Core0.BridgeCases.Contracts.negative_run_type`
- `Core0.BridgeCases.Contracts.graph_result_type`
- `Core0.BridgeCases.Contracts.no_bad_certificate_type`
- `Core0.BridgeCases.Contracts.bad_is_translated_type`
- `Core0.BridgeCases.Contracts.post_eq`
- `Core0.BridgeCases.Contracts.segment_eq`
- `Core0.BridgeCases.Contracts.header_type`
- `Core0.BridgeCases.Contracts.certified_target_type`
- `Core0.BridgeCases.Contracts.safe_original_type`

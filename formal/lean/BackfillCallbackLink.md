# CallbackLink correspondence

Base `54466e2304f08435e47837808ab0547609e516c1`

The receiver proof checks each listed node, including both test successors. The capture certificate follows both calls at bound 64. An explicit panic retains both slots and skips the deferred hook. The modular proof checks the two entries separately under admits_call and links them for arbitrary integer arguments.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Callbacks.v` | `388e9292d1c587a26b2ca275215e51173f819029` | `f23757f74d2ebce815731cbca94284fc30ed7db8a721161648960757238e344e` |
| `formal/theories/CallbackLink.v` | `409994b637efe86a9cd199252dac2a2004f76324` | `a40e160df2a20fc7e3412d82ee7575788eca30b36c06a2ada20b36b547bb1f33` |
| `formal/theories/CallbackLinkAssumptions.v` | `b119858652c6f7a1a3c90547e4197ba2f5d4dfd3` | `828f36c9798ae19899772e961567ae11f1fa7cac7b6cfa050c266e3bb285b506` |

## Declaration map

### `Core0.Callbacks` (26)

```text
Core0.Callbacks.listed_spec -> Core0.Callbacks.listed_spec
Core0.Callbacks.successor -> Core0.Callbacks.successor
Core0.Callbacks.receiver_closed -> Core0.Callbacks.receiver_closed
Core0.Callbacks.forwarded -> Core0.Callbacks.forwarded
Core0.Callbacks.mut -> Core0.Callbacks.mutableSig
Core0.Callbacks.shared -> Core0.Callbacks.shared
Core0.Callbacks.send -> Core0.Callbacks.send
Core0.Callbacks.twice -> Core0.Callbacks.twice
Core0.Callbacks.writes_capture -> Core0.Callbacks.writes_capture
Core0.Callbacks.different_target -> Core0.Callbacks.different_target
Core0.Callbacks.bad -> Core0.Callbacks.bad
Core0.Callbacks.hidden_capture -> Core0.Callbacks.hidden_capture
Core0.Callbacks.hidden_argument -> Core0.Callbacks.hidden_argument
Core0.Callbacks.missing_successor -> Core0.Callbacks.missing_successor
Core0.Callbacks.invented_continuation -> Core0.Callbacks.invented_continuation
Core0.Callbacks.no_ambient_callback -> Core0.Callbacks.no_ambient_callback
Core0.Callbacks.hole -> Core0.Callbacks.hole
Core0.Callbacks.captured_checks -> Core0.Callbacks.captured_checks
Core0.Callbacks.mismatch -> Core0.Callbacks.mismatch
Core0.Callbacks.cannot_upgrade_capture -> Core0.Callbacks.cannot_upgrade_capture
Core0.Callbacks.live_conflict -> Core0.Callbacks.live_conflict
Core0.Callbacks.cannot_capture_live_owner -> Core0.Callbacks.cannot_capture_live_owner
Core0.Callbacks.aborting -> Core0.Callbacks.aborting
Core0.Callbacks.callback_abort -> Core0.Callbacks.callback_abort
Core0.Callbacks.no_private_operand -> Core0.Callbacks.no_private_operand
Core0.Callbacks.callback_edge -> Core0.Callbacks.callback_edge
```

### `Core0.CallbackLink` (15)

```text
Core0.CallbackLink.binary -> Core0.CallbackLink.binary
Core0.CallbackLink.args -> Core0.CallbackLink.args
Core0.CallbackLink.test -> Core0.CallbackLink.test
Core0.CallbackLink.answer -> Core0.CallbackLink.answer
Core0.CallbackLink.compare_graph -> Core0.CallbackLink.compare_graph
Core0.CallbackLink.admits_call -> Core0.CallbackLink.admits_call
Core0.CallbackLink.both -> Core0.CallbackLink.both
Core0.CallbackLink.comparator -> Core0.CallbackLink.comparator
Core0.CallbackLink.binary_inputs -> Core0.CallbackLink.binary_inputs
Core0.CallbackLink.receiver -> Core0.CallbackLink.receiver
Core0.CallbackLink.linked_comparator -> Core0.CallbackLink.linked_comparator
Core0.CallbackLink.compare_less -> Core0.CallbackLink.compare_less
Core0.CallbackLink.compare_equal -> Core0.CallbackLink.compare_equal
Core0.CallbackLink.compare_greater -> Core0.CallbackLink.compare_greater
Core0.CallbackLink.comparison_result -> Core0.CallbackLink.comparison_result
```

### `Core0.CallbackLinkAssumptions` (1)

```text
Core0.CallbackLinkAssumptions.audited -> Core0.CallbackLinkAssumptions.audited
```

## Supporting proofs

Lean-only declarations:
- `Core0.Callbacks.Contracts.listed_spec_type`
- `Core0.Callbacks.Contracts.successor_eq`
- `Core0.Callbacks.Contracts.receiver_closed_type`
- `Core0.Callbacks.Contracts.forwarded_type`
- `Core0.Callbacks.Contracts.mut_eq`
- `Core0.Callbacks.Contracts.shared_eq`
- `Core0.Callbacks.Contracts.send_eq`
- `Core0.Callbacks.Contracts.twice_eq`
- `Core0.Callbacks.Contracts.writes_capture_type`
- `Core0.Callbacks.Contracts.different_target_type`
- `Core0.Callbacks.Contracts.bad_eq`
- `Core0.Callbacks.Contracts.hidden_capture_type`
- `Core0.Callbacks.Contracts.hidden_argument_type`
- `Core0.Callbacks.Contracts.missing_successor_type`
- `Core0.Callbacks.Contracts.invented_continuation_type`
- `Core0.Callbacks.Contracts.no_ambient_callback_type`
- `Core0.Callbacks.Contracts.hole_eq`
- `Core0.Callbacks.Contracts.captured_checks_type`
- `Core0.Callbacks.Contracts.mismatch_eq`
- `Core0.Callbacks.Contracts.cannot_upgrade_capture_type`
- `Core0.Callbacks.Contracts.live_conflict_eq`
- `Core0.Callbacks.Contracts.cannot_capture_live_owner_type`
- `Core0.Callbacks.Contracts.aborting_eq`
- `Core0.Callbacks.Contracts.callback_abort_type`
- `Core0.Callbacks.Contracts.no_private_operand_type`
- `Core0.Callbacks.Contracts.callback_edge_type`
- `Core0.CallbackLink.Contracts.binary_eq`
- `Core0.CallbackLink.Contracts.args_eq`
- `Core0.CallbackLink.Contracts.test_eq`
- `Core0.CallbackLink.Contracts.answer_eq`
- `Core0.CallbackLink.Contracts.compare_graph_eq`
- `Core0.CallbackLink.Contracts.admits_call_eq`
- `Core0.CallbackLink.Contracts.both_eq`
- `Core0.CallbackLink.Contracts.comparator_type`
- `Core0.CallbackLink.Contracts.binary_inputs_type`
- `Core0.CallbackLink.Contracts.receiver_type`
- `Core0.CallbackLink.Contracts.linked_comparator_type`
- `Core0.CallbackLink.Contracts.compare_less_type`
- `Core0.CallbackLink.Contracts.compare_equal_type`
- `Core0.CallbackLink.Contracts.compare_greater_type`
- `Core0.CallbackLink.Contracts.comparison_result_type`
- `Core0.CallbackLink.Contracts.audited_eq`

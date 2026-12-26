# CallbackCopy

Base `54466e2304f08435e47837808ab0547609e516c1`.

The receiver moves slot 1 while slot 0 stays private. The callback writes through the forwarded grant before it reads the snapshot. The shared and mutable receivers quantify over the program, the saved destination and the remaining stack. The mutable case admits either initialization bit for slot 1 at reservation.

The table records manual translations. Kernel replay checks the Lean statements. It does not prove equivalence to Rocq. Lean uses indexed list lookup for the function table and nested `PProd` values for the ordered audits.

| Source | Git blob | SHA-256 |
| --- | --- | --- |
| `formal/theories/CallbackCopy.v` | `debe759ff6d37a44a856ed1b6a2171fb78e8b1cf` | `1349c55bda54ada253318b18afca4362548e3351ade07c773f26ae8ce35e6f2d` |
| `formal/theories/CallbackInterface.v` | `d981fcd6393b5b019be3ae527e3fda8bf12961c9` | `eb25a327ce5acd5255a518c8b837223849fc9276f14372a9f99796f3bc3a0970` |
| `formal/theories/CallbackMutable.v` | `2b727eac48cdd59b0f83212ed9402481931e9a26` | `6dcb82358416a445658ccf3be1c65aa52ac011a9b5cb4fd61b83651a182bdd8c` |
| `formal/theories/CallbackCopyAssumptions.v` | `65b5fb9654611e72cfe207102f4b20b6abd8f9b8` | `15b013452799bedd8c6e86eafa3eac8db28544089fac05dab92d27dd55db0a44` |
| `formal/theories/CallbackInterfaceAssumptions.v` | `51b527d58c095ff0df1ea5a98cb3d95e5bb35e46` | `1f1f0b352096fbf99a8dbb596326d7cd7528f06be7d6bcdac6a3cd507c4bf949` |
| `formal/theories/CallbackMutableAssumptions.v` | `a1fb5685560f0973f4686fa488e4f12c6d94a36f` | `31758bc7afc006a72b359d9aeae4b846c6af20e12327bba0272f382737118734` |

Lean-only declarations support the proofs and check the operands and statements. They count separately.
`Core0.CallbackCopy.forwardedInputs`
`Core0.CallbackCopy.slotsMatch`
`Core0.CallbackCopy.outer`
`Core0.CallbackCopy.site`
`Core0.CallbackCopy.inner`
`Core0.CallbackCopy.replaceAndReturn`
`Core0.CallbackCopy.forwardSlot`
`Core0.CallbackCopy.Contracts.snapshot_eq`
`Core0.CallbackCopy.Contracts.slot_eq`
`Core0.CallbackCopy.Contracts.invoke_eq`
`Core0.CallbackCopy.Contracts.filled_eq`
`Core0.CallbackCopy.Contracts.moved_eq`
`Core0.CallbackCopy.Contracts.snapshot_result_type`
`Core0.CallbackCopy.Contracts.snapshot_certified_type`
`Core0.CallbackCopy.Contracts.move_rejected_type`
`Core0.CallbackCopy.Contracts.audited_eq`
`Core0.CallbackInterface.Contracts.callback_grants_eq`
`Core0.CallbackInterface.Contracts.callback_inputs_type`
`Core0.CallbackInterface.Contracts.callback_nested_scope_eq`
`Core0.CallbackInterface.Contracts.callback_nested_grants_eq`
`Core0.CallbackInterface.Contracts.callback_nested_inputs_type`
`Core0.CallbackInterface.Contracts.accepts_eq`
`Core0.CallbackInterface.Contracts.callback_receiver_type`
`Core0.CallbackInterface.Contracts.pass_eq`
`Core0.CallbackInterface.Contracts.choices_eq`
`Core0.CallbackInterface.Contracts.read_target_type`
`Core0.CallbackInterface.Contracts.literal_target_type`
`Core0.CallbackInterface.Contracts.target_library_type`
`Core0.CallbackInterface.Contracts.both_sites_type`
`Core0.CallbackInterface.Contracts.from_site_eq`
`Core0.CallbackInterface.Contracts.results_type`
`Core0.CallbackInterface.Contracts.upgrade_eq`
`Core0.CallbackInterface.Contracts.upgrade_rejected_type`
`Core0.CallbackInterface.Contracts.audited_eq`
`Core0.CallbackMutable.Contracts.callback_mut_grants_eq`
`Core0.CallbackMutable.Contracts.callback_mut_receiver_scope_eq`
`Core0.CallbackMutable.Contracts.callback_mut_forwarded_eq`
`Core0.CallbackMutable.Contracts.callback_mut_accepts_eq`
`Core0.CallbackMutable.Contracts.callback_mut_receiver_inputs_type`
`Core0.CallbackMutable.Contracts.target_inputs_type`
`Core0.CallbackMutable.Contracts.argument_slots_type`
`Core0.CallbackMutable.Contracts.callback_mut_receiver_type`
`Core0.CallbackMutable.Contracts.send_eq`
`Core0.CallbackMutable.Contracts.choices_eq`
`Core0.CallbackMutable.Contracts.snapshot_target_type`
`Core0.CallbackMutable.Contracts.capture_target_type`
`Core0.CallbackMutable.Contracts.target_library_type`
`Core0.CallbackMutable.Contracts.both_sites_type`
`Core0.CallbackMutable.Contracts.results_type`
`Core0.CallbackMutable.Contracts.shared_receiver_eq`
`Core0.CallbackMutable.Contracts.mismatch_eq`
`Core0.CallbackMutable.Contracts.upgrade_rejected_type`
`Core0.CallbackMutable.Contracts.private_slot_eq`
`Core0.CallbackMutable.Contracts.private_slot_rejected_type`
`Core0.CallbackMutable.Contracts.audited_eq`

## Declaration map

### `Core0.CallbackCopy` (8)

```text
Core0.CallbackCopy.snapshot -> Core0.CallbackCopy.snapshot
Core0.CallbackCopy.slot -> Core0.CallbackCopy.slot
Core0.CallbackCopy.invoke -> Core0.CallbackCopy.invoke
Core0.CallbackCopy.snapshot_result -> Core0.CallbackCopy.snapshot_result
Core0.CallbackCopy.filled -> Core0.CallbackCopy.filled
Core0.CallbackCopy.moved -> Core0.CallbackCopy.moved
Core0.CallbackCopy.snapshot_certified -> Core0.CallbackCopy.snapshot_certified
Core0.CallbackCopy.move_rejected -> Core0.CallbackCopy.move_rejected
```

### `Core0.CallbackInterface` (17)

```text
Core0.CallbackInterface.callback_grants -> Core0.CallbackInterface.callback_grants
Core0.CallbackInterface.callback_inputs -> Core0.CallbackInterface.callback_inputs
Core0.CallbackInterface.callback_nested_scope -> Core0.CallbackInterface.callback_nested_scope
Core0.CallbackInterface.callback_nested_grants -> Core0.CallbackInterface.callback_nested_grants
Core0.CallbackInterface.callback_nested_inputs -> Core0.CallbackInterface.callback_nested_inputs
Core0.CallbackInterface.accepts -> Core0.CallbackInterface.accepts
Core0.CallbackInterface.callback_receiver -> Core0.CallbackInterface.callback_receiver
Core0.CallbackInterface.pass -> Core0.CallbackInterface.pass
Core0.CallbackInterface.choices -> Core0.CallbackInterface.choices
Core0.CallbackInterface.read_target -> Core0.CallbackInterface.read_target
Core0.CallbackInterface.literal_target -> Core0.CallbackInterface.literal_target
Core0.CallbackInterface.target_library -> Core0.CallbackInterface.target_library
Core0.CallbackInterface.both_sites -> Core0.CallbackInterface.both_sites
Core0.CallbackInterface.from_site -> Core0.CallbackInterface.from_site
Core0.CallbackInterface.results -> Core0.CallbackInterface.results
Core0.CallbackInterface.upgrade -> Core0.CallbackInterface.upgrade
Core0.CallbackInterface.upgrade_rejected -> Core0.CallbackInterface.upgrade_rejected
```

### `Core0.CallbackMutable` (20)

```text
Core0.CallbackMutable.callback_mut_grants -> Core0.CallbackMutable.callback_mut_grants
Core0.CallbackMutable.callback_mut_receiver_scope -> Core0.CallbackMutable.callback_mut_receiver_scope
Core0.CallbackMutable.callback_mut_forwarded -> Core0.CallbackMutable.callback_mut_forwarded
Core0.CallbackMutable.callback_mut_accepts -> Core0.CallbackMutable.callback_mut_accepts
Core0.CallbackMutable.callback_mut_receiver_inputs -> Core0.CallbackMutable.callback_mut_receiver_inputs
Core0.CallbackMutable.target_inputs -> Core0.CallbackMutable.target_inputs
Core0.CallbackMutable.argument_slots -> Core0.CallbackMutable.argument_slots
Core0.CallbackMutable.callback_mut_receiver -> Core0.CallbackMutable.callback_mut_receiver
Core0.CallbackMutable.send -> Core0.CallbackMutable.send
Core0.CallbackMutable.choices -> Core0.CallbackMutable.choices
Core0.CallbackMutable.snapshot_target -> Core0.CallbackMutable.snapshot_target
Core0.CallbackMutable.capture_target -> Core0.CallbackMutable.capture_target
Core0.CallbackMutable.target_library -> Core0.CallbackMutable.target_library
Core0.CallbackMutable.both_sites -> Core0.CallbackMutable.both_sites
Core0.CallbackMutable.results -> Core0.CallbackMutable.results
Core0.CallbackMutable.shared_receiver -> Core0.CallbackMutable.shared_receiver
Core0.CallbackMutable.mismatch -> Core0.CallbackMutable.mismatch
Core0.CallbackMutable.upgrade_rejected -> Core0.CallbackMutable.upgrade_rejected
Core0.CallbackMutable.private_slot -> Core0.CallbackMutable.private_slot
Core0.CallbackMutable.private_slot_rejected -> Core0.CallbackMutable.private_slot_rejected
```

### `Core0.CallbackCopyAssumptions` (1)

```text
Core0.CallbackCopyAssumptions.audited -> Core0.CallbackCopyAssumptions.audited
```

### `Core0.CallbackInterfaceAssumptions` (1)

```text
Core0.CallbackInterfaceAssumptions.audited -> Core0.CallbackInterfaceAssumptions.audited
```

### `Core0.CallbackMutableAssumptions` (1)

```text
Core0.CallbackMutableAssumptions.audited -> Core0.CallbackMutableAssumptions.audited
```

# FlagTransfer

Base `54466e2304f08435e47837808ab0547609e516c1`.

Each local invariant checks permission and preserves the store predicate on ordinary successors. A hook panic leaves the frame in the store. A half-live record fails the pop permission check.

The table records manual translations. Kernel replay checks the Lean statements. It does not prove equivalence to Rocq. Lean uses indexed list lookup for the function table and nested `PProd` values for the ordered audits.

| Source | Git blob | SHA-256 |
| --- | --- | --- |
| `formal/theories/FlagLink.v` | `efd06c740babc3b815e5bd8d4f4f6b093ac66075` | `6b531861041a188372c257e8f3f5373802b68640f9bfe8aec3435e9c2283a898` |
| `formal/theories/FlagTransfer.v` | `f337322c9bd34c6aabf6becb75a296261b213b02` | `16947d732f48b9131db4f4bcf55ce09960d14fd1c7944623ff16805e4b46839f` |
| `formal/theories/FlagTransferAssumptions.v` | `b70405e41191dbcc7ed50814d9aebbef1d1502cb` | `54df9e73aa06a8b8eed0e9bd74cc23511b78b2422d10a6e7ba95e9f1959908a4` |

Lean-only declarations support the proofs and check the operands and statements. They count separately.
`Core0.FlagTransfer.returned`
`Core0.FlagLink.Contracts.stable_eq`
`Core0.FlagLink.Contracts.proves_eq`
`Core0.FlagLink.Contracts.function_ok_eq`
`Core0.FlagLink.Contracts.library_eq`
`Core0.FlagLink.Contracts.attach_type`
`Core0.FlagLink.Contracts.link_closed_type`
`Core0.FlagLink.Contracts.link_type`
`Core0.FlagLink.Contracts.path_zero`
`Core0.FlagLink.Contracts.path_succ`
`Core0.FlagLink.Contracts.straight_type`
`Core0.FlagTransfer.Contracts.d_eq`
`Core0.FlagTransfer.Contracts.g_eq`
`Core0.FlagTransfer.Contracts.cleared_eq`
`Core0.FlagTransfer.Contracts.domain0_eq`
`Core0.FlagTransfer.Contracts.post0_eq`
`Core0.FlagTransfer.Contracts.flags_eq`
`Core0.FlagTransfer.Contracts.inputs_type`
`Core0.FlagTransfer.Contracts.callee_type`
`Core0.FlagTransfer.Contracts.caller_proof_type`
`Core0.FlagTransfer.Contracts.linked_flags_type`
`Core0.FlagTransfer.Contracts.safe_prefix_type`
`Core0.FlagTransfer.Contracts.once_type`
`Core0.FlagTransfer.Contracts.abort_type`
`Core0.FlagTransfer.Contracts.pop_eq`
`Core0.FlagTransfer.Contracts.half_eq`
`Core0.FlagTransfer.Contracts.cannot_weaken_type`
`Core0.FlagTransfer.Contracts.audited_eq`

## Declaration map

### `Core0.FlagLink` (9)

```text
Core0.FlagLink.stable -> Core0.FlagLink.stable
Core0.FlagLink.proves -> Core0.FlagLink.proves
Core0.FlagLink.function_ok -> Core0.FlagLink.function_ok
Core0.FlagLink.library -> Core0.FlagLink.library
Core0.FlagLink.linked -> Core0.FlagLink.linked
  constructors: Attach=Attach
Core0.FlagLink.link_closed -> Core0.FlagLink.link_closed
Core0.FlagLink.link -> Core0.FlagLink.link
Core0.FlagLink.path -> Core0.FlagLink.path
Core0.FlagLink.straight -> Core0.FlagLink.straight
```

### `Core0.FlagTransfer` (16)

```text
Core0.FlagTransfer.d -> Core0.FlagTransfer.d
Core0.FlagTransfer.g -> Core0.FlagTransfer.g
Core0.FlagTransfer.cleared -> Core0.FlagTransfer.cleared
Core0.FlagTransfer.domain0 -> Core0.FlagTransfer.domain0
Core0.FlagTransfer.post0 -> Core0.FlagTransfer.post0
Core0.FlagTransfer.flags -> Core0.FlagTransfer.flags
Core0.FlagTransfer.inputs -> Core0.FlagTransfer.inputs
Core0.FlagTransfer.callee -> Core0.FlagTransfer.callee
Core0.FlagTransfer.caller_proof -> Core0.FlagTransfer.caller_proof
Core0.FlagTransfer.linked_flags -> Core0.FlagTransfer.linked_flags
Core0.FlagTransfer.safe_prefix -> Core0.FlagTransfer.safe_prefix
Core0.FlagTransfer.once -> Core0.FlagTransfer.once
Core0.FlagTransfer.abort -> Core0.FlagTransfer.abort
Core0.FlagTransfer.pop -> Core0.FlagTransfer.pop
Core0.FlagTransfer.half -> Core0.FlagTransfer.half
Core0.FlagTransfer.cannot_weaken -> Core0.FlagTransfer.cannot_weaken
```

### `Core0.FlagTransferAssumptions` (1)

```text
Core0.FlagTransferAssumptions.audited -> Core0.FlagTransferAssumptions.audited
```

# Call entry

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/CallEntry.v` | `98361897af08e380e0ae0685d67c5b3a2b9c3235` | `e96a52a6af0354e66ac13d4809293e82d3f866896a9afbd5d011d361f3d31313` |

`reserve_pair` looks up the descriptor and entry PC together. The graph keeps
that PC while an owned argument runs. `resume_pair` appends its value to the
slots. Neither step requires a matching result channel.

`gather_pair` and `activate_pair` require the table row and the channel.
Activation checks the grants again. Success saves the outer scope and both
continuations on their respective stacks. The graph starts at the selected PC
with the original trace. The proof stops before the body runs.

`failure_iff` compares `Wrong` on both machines. The graph can also abort, but
none of the four cases of `Paired` admits an abort. `right` runs the decoder
with the supplied failure function even for phases outside the relation.

## Declaration map

### `Core0.CallEntry` (28)

```text
Core0.CallEntry.channel -> Core0.CallEntry.channel
Core0.CallEntry.invoke -> Core0.CallEntry.invoke
Core0.CallEntry.caller -> Core0.CallEntry.caller
Core0.CallEntry.left -> Core0.CallEntry.left
Core0.CallEntry.right -> Core0.CallEntry.right
Core0.CallEntry.paired -> Core0.CallEntry.Paired
  constructors: rejected=rejected collecting=collecting suspended=suspended entered=entered
Core0.CallEntry.reserve_pair -> Core0.CallEntry.reserve_pair
Core0.CallEntry.resume_pair -> Core0.CallEntry.resume_pair
Core0.CallEntry.activate_pair -> Core0.CallEntry.activate_pair
Core0.CallEntry.gather_pair -> Core0.CallEntry.gather_pair
Core0.CallEntry.failure_iff -> Core0.CallEntry.failure_iff
Core0.CallEntry.Cases.d -> Core0.CallEntry.Cases.d
Core0.CallEntry.Cases.g -> Core0.CallEntry.Cases.g
Core0.CallEntry.Cases.M -> Core0.CallEntry.Cases.M
Core0.CallEntry.Cases.gs -> Core0.CallEntry.Cases.gs
Core0.CallEntry.Cases.C -> Core0.CallEntry.Cases.C
Core0.CallEntry.Cases.r -> Core0.CallEntry.Cases.r
Core0.CallEntry.Cases.k -> Core0.CallEntry.Cases.k
Core0.CallEntry.Cases.args -> Core0.CallEntry.Cases.args
Core0.CallEntry.Cases.source -> Core0.CallEntry.Cases.source
Core0.CallEntry.Cases.target -> Core0.CallEntry.Cases.target
Core0.CallEntry.Cases.exact_index -> Core0.CallEntry.Cases.exact_index
Core0.CallEntry.Cases.slots -> Core0.CallEntry.Cases.slots
Core0.CallEntry.Cases.enter_s -> Core0.CallEntry.Cases.enter_s
Core0.CallEntry.Cases.enter_g -> Core0.CallEntry.Cases.enter_g
Core0.CallEntry.Cases.intact -> Core0.CallEntry.Cases.intact
Core0.CallEntry.Cases.stale -> Core0.CallEntry.Cases.stale
Core0.CallEntry.Cases.wrong_channel -> Core0.CallEntry.Cases.wrong_channel
```

## Supporting proofs

Lean-only declarations:
- `Core0.CallEntry.Contracts.channel_eq`
- `Core0.CallEntry.Contracts.invoke_eq`
- `Core0.CallEntry.Contracts.caller_eq`
- `Core0.CallEntry.Contracts.left_eq`
- `Core0.CallEntry.Contracts.right_eq`
- `Core0.CallEntry.Contracts.rejected_type`
- `Core0.CallEntry.Contracts.collecting_type`
- `Core0.CallEntry.Contracts.suspended_type`
- `Core0.CallEntry.Contracts.entered_type`
- `Core0.CallEntry.Contracts.paired_only`
- `Core0.CallEntry.Contracts.reserve_pair_type`
- `Core0.CallEntry.Contracts.resume_pair_type`
- `Core0.CallEntry.Contracts.activate_pair_type`
- `Core0.CallEntry.Contracts.gather_pair_type`
- `Core0.CallEntry.Contracts.failure_iff_type`
- `Core0.CallEntry.Contracts.d_eq`
- `Core0.CallEntry.Contracts.g_eq`
- `Core0.CallEntry.Contracts.M_eq`
- `Core0.CallEntry.Contracts.gs_eq`
- `Core0.CallEntry.Contracts.C_eq`
- `Core0.CallEntry.Contracts.r_eq`
- `Core0.CallEntry.Contracts.k_eq`
- `Core0.CallEntry.Contracts.args_eq`
- `Core0.CallEntry.Contracts.source_eq`
- `Core0.CallEntry.Contracts.target_eq`
- `Core0.CallEntry.Contracts.slots_eq`
- `Core0.CallEntry.Contracts.enter_s_eq`
- `Core0.CallEntry.Contracts.enter_g_eq`
- `Core0.CallEntry.Contracts.exact_index_type`
- `Core0.CallEntry.Contracts.intact_type`
- `Core0.CallEntry.Contracts.stale_type`
- `Core0.CallEntry.Contracts.wrong_channel_type`

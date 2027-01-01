# ReflectCore correspondence

Base `c7d5f4ed45c78ee0ed4866ac11fb05b3fce3d6f0`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/ReflectCore.v` | `d29de33081b39dead66de31fa44af3b018d62540` | `b3a90a6f72d0bbc35697e024924aa6cd604ea40652a801df3f209cac97320efc` |
| `formal/theories/ReflectCoreAssumptions.v` | `02874c5cc97fc538129ad60b1ccc176b714b9229` | `69325ba8956de3130aefa8e53ef9b64d4aa4178d70406c3ccde376335ac7b88e` |

`prepend` takes a configuration and an outcome. The Reflection section adds the program and outcome to `seen`, `peel` and `reflect_run`, in that order. `peel` carries the next store and log into the remaining observation. A terminal result must equal the requested outcome.

`reflect_run` decreases fuel on graph steps. Sequence decomposition and resuming Next decrease syntax rank at the same fuel. The converse uses `CoreBridge.simulate`. A short budget can miss a return, so `no_terminal` quantifies over every budget. The spin example returns to node 1 after three graph steps.

The proof uses `Core2.advance`, `Core2.Reaches` and `Effects.observe` from the
manual ports. `LastCases.graph` supplies the empty tables and indexed lookup
in `spinning`. The statement module checks this expansion. Lean's `PProd`
holds the five proofs in the same left-nested order as Rocq's `audited`.
The three Ltac scripts implement proof steps and have no declaration pairs.
The map records a manual comparison, not a proof of equivalence between kernels.

## Declaration map

### `Core0.ReflectCore` (15)

```text
Core0.ReflectCore.weight -> Core0.ReflectCore.weight
Core0.ReflectCore.pending -> Core0.ReflectCore.pending
Core0.ReflectCore.rank -> Core0.ReflectCore.rank
Core0.ReflectCore.terminal -> Core0.ReflectCore.terminal
Core0.ReflectCore.finishes -> Core0.ReflectCore.finishes
Core0.ReflectCore.prepend -> Core0.ReflectCore.prepend
Core0.ReflectCore.seen -> Core0.ReflectCore.seen
Core0.ReflectCore.peel -> Core0.ReflectCore.peel
Core0.ReflectCore.reflect_run -> Core0.ReflectCore.reflect_run
Core0.ReflectCore.exact_outcomes -> Core0.ReflectCore.exact_outcomes
Core0.ReflectCore.no_terminal -> Core0.ReflectCore.no_terminal
Core0.ReflectCore.spin -> Core0.ReflectCore.spin
Core0.ReflectCore.spinning -> Core0.ReflectCore.spinning
Core0.ReflectCore.spin_lower -> Core0.ReflectCore.spin_lower
Core0.ReflectCore.spin_forever -> Core0.ReflectCore.spin_forever
```

### `Core0.ReflectCoreAssumptions` (1)

```text
Core0.ReflectCoreAssumptions.audited -> Core0.ReflectCoreAssumptions.audited
```

## Supporting proofs

Lean-only declarations:
- `Core0.ReflectCore.Contracts.weight_eq`
- `Core0.ReflectCore.Contracts.pending_eq`
- `Core0.ReflectCore.Contracts.rank_eq`
- `Core0.ReflectCore.Contracts.terminal_eq`
- `Core0.ReflectCore.Contracts.finishes_eq`
- `Core0.ReflectCore.Contracts.prepend_type`
- `Core0.ReflectCore.Contracts.seen_eq`
- `Core0.ReflectCore.Contracts.peel_type`
- `Core0.ReflectCore.Contracts.reflect_run_type`
- `Core0.ReflectCore.Contracts.exact_outcomes_type`
- `Core0.ReflectCore.Contracts.no_terminal_type`
- `Core0.ReflectCore.Contracts.spin_eq`
- `Core0.ReflectCore.Contracts.spinning_eq`
- `Core0.ReflectCore.Contracts.spin_lower_type`
- `Core0.ReflectCore.Contracts.spin_forever_type`
- `Core0.ReflectCore.Contracts.audited_eq`
- `Core0.ReflectCore.Controls.short_budget`
- `Core0.ReflectCore.Controls.not_more`
- `Core0.ReflectCore.Controls.wrong_is_terminal`
- `Core0.ReflectCore.Controls.done_exact`

# CoreBridge correspondence

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/CoreBridge.v` | `78175a38b93bc10acb0de5cfd1926e2b9ae97050` | `91bbb010656a48e845315cdd13f62b1d788fb43fb62ff99e293c31de11139e97` |

Simulation discharges the program and the requested outcome in that order. Neither state nor src takes a program. Skip and sequence can cost zero graph steps. Leaving a scope restores its saved permissions. The final four steps return unit with the source store and an empty log. The induction uses reachability, without a bound on source steps.

## Declaration map

### `Core0.CoreBridge` (15)

```text
Core0.CoreBridge.resume -> Core0.CoreBridge.Resume
  constructors: End=endAt Then=thenRun LeaveScope=leaveScope
Core0.CoreBridge.consumes -> Core0.CoreBridge.Consumes
  constructors: Drop=drop Put=put Decide=decide AgainAt=againAt
Core0.CoreBridge.state -> Core0.CoreBridge.state
Core0.CoreBridge.src -> Core0.CoreBridge.src
Core0.CoreBridge.aligned -> Core0.CoreBridge.Aligned
  constructors: AtStmt=atStmt AtExpr=atExpr AtValue=atValue
Core0.CoreBridge.eventually -> Core0.CoreBridge.eventually
Core0.CoreBridge.follows -> Core0.CoreBridge.follows
Core0.CoreBridge.after -> Core0.CoreBridge.after
Core0.CoreBridge.one -> Core0.CoreBridge.one
Core0.CoreBridge.backward -> Core0.CoreBridge.backward
Core0.CoreBridge.initial -> Core0.CoreBridge.initial
Core0.CoreBridge.simulate -> Core0.CoreBridge.simulate
Core0.CoreBridge.preserve_failure -> Core0.CoreBridge.preserve_failure
Core0.CoreBridge.preserve_store -> Core0.CoreBridge.preserve_store
Core0.CoreBridge.source_safety -> Core0.CoreBridge.source_safety
```

## Supporting proofs

Lean-only declarations:
- `Core0.CoreBridge.Contracts.resume_cases`
- `Core0.CoreBridge.Contracts.consumes_cases`
- `Core0.CoreBridge.Contracts.state_eq`
- `Core0.CoreBridge.Contracts.src_eq`
- `Core0.CoreBridge.Contracts.aligned_cases`
- `Core0.CoreBridge.Contracts.eventually_eq`
- `Core0.CoreBridge.Contracts.follows_eq`
- `Core0.CoreBridge.Contracts.after_eq`
- `Core0.CoreBridge.Contracts.one_type`
- `Core0.CoreBridge.Contracts.backward_type`
- `Core0.CoreBridge.Contracts.initial_eq`
- `Core0.CoreBridge.Contracts.simulate_type`
- `Core0.CoreBridge.Contracts.preserve_failure_type`
- `Core0.CoreBridge.Contracts.preserve_store_type`
- `Core0.CoreBridge.Contracts.source_safety_type`

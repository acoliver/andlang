# OwnedReturn correspondence

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/OwnedReturn.v` | `85a097b7d167e5bf9c321b5cb75f7e583b9064b0` | `265c9c9e9d80462942f668e71f9bab10c13c00b1d62b55437893d61770b35550` |

The source returns a value to any saved consumer. The graph also checks the
saved result shape before it pops the frame. The two stacks and destinations
vary independently. The comparison starts after cleanup and uses the empty
trace and a hook function that never fails. A mismatched shape gives Wrong.

`typed_delivery` uses the delivery judgment to recover the saved signature.
`typed_tail_pop` uses the store after the atom runs. The three examples show
why discarding the value does not remove the graph check. The source accepts
every result type. The graph rejects an integer signature and accepts unit.

## Declaration map

### `Core0.OwnedReturn` (13)

```text
Core0.OwnedReturn.parent -> Core0.OwnedReturn.parent
Core0.OwnedReturn.source -> Core0.OwnedReturn.source
Core0.OwnedReturn.target -> Core0.OwnedReturn.target
Core0.OwnedReturn.agree -> Core0.OwnedReturn.agree
Core0.OwnedReturn.pop_exact -> Core0.OwnedReturn.pop_exact
Core0.OwnedReturn.typed_delivery -> Core0.OwnedReturn.typed_delivery
Core0.OwnedReturn.typed_tail_pop -> Core0.OwnedReturn.typed_tail_pop
Core0.OwnedReturn.callee -> Core0.OwnedReturn.callee
Core0.OwnedReturn.caller_stmt -> Core0.OwnedReturn.caller_stmt
Core0.OwnedReturn.example_graph -> Core0.OwnedReturn.example_graph
Core0.OwnedReturn.source_accepts -> Core0.OwnedReturn.source_accepts
Core0.OwnedReturn.graph_refuses -> Core0.OwnedReturn.graph_refuses
Core0.OwnedReturn.graph_accepts -> Core0.OwnedReturn.graph_accepts
```

## Statement checks

Lean-only declarations:
- `Core0.OwnedReturn.Contracts.parent_eq`
- `Core0.OwnedReturn.Contracts.source_eq`
- `Core0.OwnedReturn.Contracts.target_eq`
- `Core0.OwnedReturn.Contracts.agree_eq`
- `Core0.OwnedReturn.Contracts.pop_exact_type`
- `Core0.OwnedReturn.Contracts.typed_delivery_type`
- `Core0.OwnedReturn.Contracts.typed_tail_pop_type`
- `Core0.OwnedReturn.Contracts.callee_eq`
- `Core0.OwnedReturn.Contracts.caller_stmt_eq`
- `Core0.OwnedReturn.Contracts.example_graph_eq`
- `Core0.OwnedReturn.Contracts.source_accepts_type`
- `Core0.OwnedReturn.Contracts.graph_refuses_type`
- `Core0.OwnedReturn.Contracts.graph_accepts_type`

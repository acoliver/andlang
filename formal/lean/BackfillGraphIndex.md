# GraphIndex correspondence

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphIndex.v` | `e2e8f86e62ab4d40dc7a771f9837768236620c26` | `daa7530d0c9ec39798d2e6f27eaaa186de4ff3cd016736f5222dfdee860cfe90` |

## Declaration map

### `Core0.GraphIndex` (12)

```text
Core0.GraphIndex.row8 -> Core0.GraphIndex.Row8
Core0.GraphIndex.present8 -> Core0.GraphIndex.present8
Core0.GraphIndex.present8_in -> Core0.GraphIndex.present8In
Core0.GraphIndex.eval8 -> Core0.GraphIndex.eval8
Core0.GraphIndex.unw8 -> Core0.GraphIndex.unw8
Core0.GraphIndex.sink8 -> Core0.GraphIndex.sink8
Core0.GraphIndex.sel_check -> Core0.GraphIndex.selCheck
Core0.GraphIndex.idx_check -> Core0.GraphIndex.idxCheck
Core0.GraphIndex.view_cont8 -> Core0.GraphIndex.viewCont8
Core0.GraphIndex.finV8 -> Core0.GraphIndex.finV8
Core0.GraphIndex.view_call8 -> Core0.GraphIndex.viewCall8
Core0.GraphIndex.node8_ok -> Core0.GraphIndex.node8Ok
```

## Scope and audit

`GraphIndexAssumptions.v` audits only `present8_in`. The sole historical target is `Core0.GraphIndex.present8In`. The existing proof over `Validator.r_row8` remains a separate replay root for the generated checker. It cannot supply membership on the manual `GraphJobs.Row7 × GraphNames.snm`. Neither proof gives a converse: the inherited job comparison rejects even equal pending WatchMut jobs.

The checker uses `Int` for Z and `Nat` for N, with a sign guard before conversion. Selection past the flattened integer leaves accepts a terminal BadIndex panic without a successor. A negative literal, missing shape or denied access fails. In bounds, jobs8 must establish the watch and the next row must contain the resulting names. The contracts fix the equations and the controls exercise the inherited decoder. No equivalence or whole-program safety claim follows from this table.

## Supporting proofs

Lean-only declarations:
- `Validator.Row.present8In`
- `Core0.GraphIndex.Controls.exactRow`
- `Core0.GraphIndex.Controls.unsupportedJob`
- `Core0.GraphIndex.Controls.selection`
- `Core0.GraphIndex.Controls.indexBoundary`
- `Core0.GraphIndex.Controls.outcomes`
- `Core0.GraphIndex.Controls.reads`
- `Core0.GraphIndex.Controls.branches`
- `Core0.GraphIndex.Controls.unwinding`
- `Core0.GraphIndex.Controls.regions`
- `Core0.GraphIndex.Controls.views`
- `Core0.GraphIndex.Controls.jobFailures`
- `Core0.GraphIndex.Controls.layers`
- `Core0.GraphIndex.Contracts.row8_type`
- `Core0.GraphIndex.Contracts.membership`
- `Core0.GraphIndex.Contracts.present8_equation`
- `Core0.GraphIndex.Contracts.eval8_equation`
- `Core0.GraphIndex.Contracts.unw8_equation`
- `Core0.GraphIndex.Contracts.sink8_equation`
- `Core0.GraphIndex.Contracts.selCheck_equation`
- `Core0.GraphIndex.Contracts.idxCheck_equation`
- `Core0.GraphIndex.Contracts.viewCont8_equation`
- `Core0.GraphIndex.Contracts.finV8_equation`
- `Core0.GraphIndex.Contracts.viewCall8_equation`
- `Core0.GraphIndex.Contracts.node8Ok_equation`
- `Core0.GraphIndex.Contracts.panic`
- `Core0.GraphIndex.Contracts.negative`

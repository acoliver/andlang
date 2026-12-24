# GraphNested backfill (#268)

Base `110b57f2760f278610dd6b93ab4e5e05b228bb92`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphNested.v` | `88ed7046fdebbccb7d923fb1cb8c6b6847418360` | `7190127d76a7402342d3e73d5670c78a954a8449db169785b9afd534bd840841` |

## Declaration map

### `Core0.GraphNested` (61)

```text
Core0.GraphNested.authorize_protect -> Core0.GraphNested.authorizeProtect
Core0.GraphNested.reserve_protect -> Core0.GraphNested.reserveProtect
Core0.GraphNested.inputs_protect -> Core0.GraphNested.inputsProtect
Core0.GraphNested.plain -> Core0.GraphNested.plain
Core0.GraphNested.reserve_plain -> Core0.GraphNested.reservePlain
Core0.GraphNested.scope_ext -> Core0.GraphNested.scopeExt
Core0.GraphNested.pend -> Core0.GraphNested.pend
Core0.GraphNested.scopeL -> Core0.GraphNested.scopeL
Core0.GraphNested.layers -> Core0.GraphNested.layers
Core0.GraphNested.scopeL_layers -> Core0.GraphNested.scopeLLayers
Core0.GraphNested.pend_ok -> Core0.GraphNested.pendOk
Core0.GraphNested.bounded -> Core0.GraphNested.bounded
Core0.GraphNested.ready -> Core0.GraphNested.ready
Core0.GraphNested.atom_in -> Core0.GraphNested.atomIn
Core0.GraphNested.atomK -> Core0.GraphNested.atomK
Core0.GraphNested.args_with -> Core0.GraphNested.argsWith
Core0.GraphNested.eval_ok -> Core0.GraphNested.evalOk
Core0.GraphNested.in_somes -> Core0.GraphNested.inSomes
Core0.GraphNested.realG_entry -> Core0.GraphNested.realGEntry
Core0.GraphNested.pend_clear -> Core0.GraphNested.pendClear
Core0.GraphNested.bounded_real -> Core0.GraphNested.boundedReal
Core0.GraphNested.nested_reserve -> Core0.GraphNested.nestedReserve
Core0.GraphNested.nested_inputs -> Core0.GraphNested.nestedInputs
Core0.GraphNested.nested_atom -> Core0.GraphNested.nestedAtom
Core0.GraphNested.node4_ok -> Core0.GraphNested.node4Ok
Core0.GraphNested.valid_app -> Core0.GraphNested.validApp
Core0.GraphNested.I4 -> Core0.GraphNested.I4
Core0.GraphNested.C4 -> Core0.GraphNested.C4
Core0.GraphNested.frameL -> Core0.GraphNested.frameL
Core0.GraphNested.finK -> Core0.GraphNested.finK
Core0.GraphNested.VS -> Core0.GraphNested.VS
Core0.GraphNested.ctx -> Core0.GraphNested.Ctx
  constructors: CTop=cTop CArg=cArg
Core0.GraphNested.inv4 -> Core0.GraphNested.Inv4
  constructors: QAt=qAt QCompute=qCompute QDeliver=qDeliver QReturn=qReturn QGather=qGather
Core0.GraphNested.settled -> Core0.GraphNested.settled
Core0.GraphNested.ctx_settled -> Core0.GraphNested.ctxSettled
Core0.GraphNested.J -> Core0.GraphNested.J
Core0.GraphNested.FR -> Core0.GraphNested.FR
Core0.GraphNested.I -> Core0.GraphNested.I
Core0.GraphNested.C -> Core0.GraphNested.C
Core0.GraphNested.SC -> Core0.GraphNested.SC
Core0.GraphNested.frame4_stable -> Core0.GraphNested.frame4Stable
Core0.GraphNested.validate4_fn -> Core0.GraphNested.validate4Fn
Core0.GraphNested.validated4_fn -> Core0.GraphNested.validated4Fn
Core0.GraphNested.validate4 -> Core0.GraphNested.validate4
Core0.GraphNested.validated4_certified -> Core0.GraphNested.validated4Certified
Core0.GraphNested.Controls.put -> Core0.GraphNested.Controls.put
Core0.GraphNested.Controls.get -> Core0.GraphNested.Controls.get
Core0.GraphNested.Controls.x -> Core0.GraphNested.Controls.x
Core0.GraphNested.Controls.y -> Core0.GraphNested.Controls.y
Core0.GraphNested.Controls.z -> Core0.GraphNested.Controls.z
Core0.GraphNested.Controls.body -> Core0.GraphNested.Controls.body
Core0.GraphNested.Controls.graph_with -> Core0.GraphNested.Controls.graphWith
Core0.GraphNested.Controls.graph -> Core0.GraphNested.Controls.graph
Core0.GraphNested.Controls.evidence -> Core0.GraphNested.Controls.evidence
Core0.GraphNested.Controls.main_rows -> Core0.GraphNested.Controls.mainRows
Core0.GraphNested.Controls.check -> Core0.GraphNested.Controls.check
Core0.GraphNested.Controls.accepted -> Core0.GraphNested.Controls.accepted
Core0.GraphNested.Controls.certified_graph -> Core0.GraphNested.Controls.certifiedGraph
Core0.GraphNested.Controls.runs -> Core0.GraphNested.Controls.runs
Core0.GraphNested.Controls.pending_boundary -> Core0.GraphNested.Controls.pendingBoundary
Core0.GraphNested.Controls.needs_nesting -> Core0.GraphNested.Controls.needsNesting
```

## Semantics and limits

Lean-only declarations: `Core0.GraphNested.Layers`, `Core0.GraphNested.Symbols`, `Core0.GraphNested.Kont`, `Core0.GraphNested.argK`, `Core0.GraphNested.evalAtom` and `Core0.GraphNested.evalCall`.

The private argument loop passes membership evidence to the evaluator to prove that each expression operand is smaller than its enclosing call. `argsWith` exposes the original callback type. Only reservation uses `plain`. An empty layer still restricts atoms. Both the initial and final readiness checks run on the original layer stack.

The map pairs declarations by name. It does not prove equivalence across proof assistants.

`Pilot.BackfillGraphNestedStatements` checks the translated contracts. Replay requires all 23 named proof roots.

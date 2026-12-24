# Destruction-order backfill

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Destruction.v` | `9dc509deddf271622d3acafd06c62ddd0e3756a2` | `3d1904ced629a337d3f4a76e0b6311e09ca23d7609f0743ed630427fce9abfbd` |

`Pilot.Destruction` implements the definitions and general proofs. `Pilot.BackfillDestruction` contains the source examples, including both deferred-execution cases. `Pilot.BackfillDestructionStatements` checks the source proof statements, including `after_defers`. The declaration map includes all 38 declarations from the pinned Rocq file.

## Dependencies

| Lean module | Rocq source | Imports |
|---|---|---|
| `Pilot.Destruction` | `theories/Destruction.v` | `Pilot.Deferred` |
| `Pilot.BackfillDestruction` | `theories/Destruction.v` | `Pilot.Destruction` |
| `Pilot.BackfillDestructionStatements` | `theories/Destruction.v` | `Pilot.BackfillDestruction` |

## Declaration map

### `Core0.Destruction` (29)

```text
Core0.Destruction.cell -> Core0.Destruction.Cell
    constructors: Absent=absent Leaf=leaf Pair=pair
Core0.Destruction.full -> Core0.Destruction.full
Core0.Destruction.legal -> Core0.Destruction.legal
Core0.Destruction.event -> Core0.Destruction.Event
    constructors: User=user Destroy=destroy Retire=retire Evaluated=evaluated Install=install
Core0.Destruction.hook_events -> Core0.Destruction.hookEvents
Core0.Destruction.order -> Core0.Destruction.order
Core0.Destruction.binding -> Core0.Destruction.Binding
Core0.Destruction.binding_order -> Core0.Destruction.bindingOrder
Core0.Destruction.expected -> Core0.Destruction.expected
Core0.Destruction.task -> Core0.Destruction.Task
    constructors: Visit=visit Emit=emit
Core0.Destruction.meaning -> Core0.Destruction.meaning
Core0.Destruction.push_binding -> Core0.Destruction.push
Core0.Destruction.schedule -> Core0.Destruction.schedule
Core0.Destruction.tick -> Core0.Destruction.tick
Core0.Destruction.nodes -> Core0.Destruction.nodes
Core0.Destruction.cost -> Core0.Destruction.cost
Core0.Destruction.execute -> Core0.Destruction.execute
Core0.Destruction.tick_exact -> Core0.Destruction.tickExact
Core0.Destruction.run_exact -> Core0.Destruction.runExact
Core0.Destruction.build_order -> Core0.Destruction.buildOrder
Core0.Destruction.scope_order -> Core0.Destruction.scopeOrder
Core0.Destruction.assign -> Core0.Destruction.assign
Core0.Destruction.assign_order -> Core0.Destruction.assignOrder
Core0.Destruction.close_region -> Core0.Destruction.closeRegion
Core0.Destruction.after_defers -> Core0.Destruction.afterDefers
Core0.Destruction.destruction_order -> Core0.Destruction.destructionOrder
Core0.Destruction.justified -> Core0.Destruction.Justified
    constructors: Hole=hole Owned=owned Plain=plain Hook=hook NestedHook=nestedHook
Core0.Destruction.full_trace -> Core0.Destruction.fullTrace
Core0.Destruction.legal_trace -> Core0.Destruction.legalTrace
```

### `Core0.Destruction.Examples` (9)

```text
Core0.Destruction.Examples.slots -> Core0.Destruction.Examples.slots
Core0.Destruction.Examples.reverse_bindings_forward_fields -> Core0.Destruction.Examples.reverseBindingsForwardFields
Core0.Destruction.Examples.moved_by_rhs -> Core0.Destruction.Examples.movedByRhs
Core0.Destruction.Examples.overwrite -> Core0.Destruction.Examples.overwrite
Core0.Destruction.Examples.incomplete_receiver -> Core0.Destruction.Examples.incompleteReceiver
Core0.Destruction.Examples.failed_rhs -> Core0.Destruction.Examples.failedRhs
Core0.Destruction.Examples.observe -> Core0.Destruction.Examples.observe
Core0.Destruction.Examples.deferred_move -> Core0.Destruction.Examples.deferredMove
Core0.Destruction.Examples.no_deferred_move -> Core0.Destruction.Examples.noDeferredMove
```

## Lean-only declarations

`bindAppend` is a private Lean proof helper with no Rocq counterpart.

The 29 declarations in `Core0.Destruction` and nine in `Core0.Destruction.Examples` account for all 38 source declarations. The correspondence records names and declaration kinds, not machine-checked cross-language equivalence. The focused pinned Lean build checks the Lean terms and statements.

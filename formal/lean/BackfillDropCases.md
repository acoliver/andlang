# DropCases and Lifetime backfill (#268)

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/DropCases.v` | `7cb3b31987816322bf7e01b030cb5b8257988e66` | `9a8f066cb3ff284589f88dde3d5c7c9252551c41175a74cc7d0eea5433f55634` |
| `formal/theories/Lifetime.v` | `425fc857c4eaaabae6904abddee1ee6fcd4a1033` | `8d68c0455f0ca962e826cb05bf4019ea5adb8b15e79e6fa295b18f70aad0380a` |

## Declaration map

### `Core0.DropCases` (21)

```text
Core0.DropCases.ids -> Core0.DropCases.ids
Core0.DropCases.ordinary_layout -> Core0.DropCases.ordinaryLayout
Core0.DropCases.hooked -> Core0.DropCases.hooked
Core0.DropCases.run -> Core0.DropCases.run
Core0.DropCases.block -> Core0.DropCases.block
Core0.DropCases.block_order -> Core0.DropCases.blockOrder
Core0.DropCases.two -> Core0.DropCases.two
Core0.DropCases.empty_pair -> Core0.DropCases.emptyPair
Core0.DropCases.block_checks -> Core0.DropCases.blockChecks
Core0.DropCases.block_safe -> Core0.DropCases.blockSafe
Core0.DropCases.self_move -> Core0.DropCases.selfMove
Core0.DropCases.after_rhs -> Core0.DropCases.afterRhs
Core0.DropCases.replacement -> Core0.DropCases.replacement
Core0.DropCases.replacement_order -> Core0.DropCases.replacementOrder
Core0.DropCases.failed_hook_no_install -> Core0.DropCases.failedHookNoInstall
Core0.DropCases.partial -> Core0.DropCases.partialMove
Core0.DropCases.skip_moved -> Core0.DropCases.skipMoved
Core0.DropCases.hooked_partial_forbidden -> Core0.DropCases.hookedPartialForbidden
Core0.DropCases.local_call -> Core0.DropCases.localCall
Core0.DropCases.pop_after_defer -> Core0.DropCases.popAfterDefer
Core0.DropCases.callee_abort_skips_both -> Core0.DropCases.calleeAbortSkipsBoth
```

### `Core0.Lifetime` (30)

```text
Core0.Lifetime.layout -> Core0.Lifetime.Layout
  constructors: Layout=mk
  fields: leaf=leaf hook=hook
Core0.Lifetime.child -> Core0.Lifetime.child
Core0.Lifetime.pair -> Core0.Lifetime.pair
Core0.Lifetime.project -> Core0.Lifetime.project
Core0.Lifetime.old -> Core0.Lifetime.old
Core0.Lifetime.bindings -> Core0.Lifetime.bindings
Core0.Lifetime.movable -> Core0.Lifetime.movable
Core0.Lifetime.request -> Core0.Lifetime.Request
  constructors: Plain=plain Moving=moving Replacing=replacing Leaving=leaving Popping=popping
Core0.Lifetime.request_of -> Core0.Lifetime.requestOf
Core0.Lifetime.departing -> Core0.Lifetime.departing
Core0.Lifetime.permitted -> Core0.Lifetime.permitted
Core0.Lifetime.expected -> Core0.Lifetime.expected
Core0.Lifetime.plan -> Core0.Lifetime.plan
Core0.Lifetime.plan_exact -> Core0.Lifetime.planExact
Core0.Lifetime.failing -> Core0.Lifetime.failing
Core0.Lifetime.drain -> Core0.Lifetime.drain
Core0.Lifetime.drain_exact -> Core0.Lifetime.drainExact
Core0.Lifetime.advance -> Core0.Lifetime.advance
Core0.Lifetime.closed -> Core0.Lifetime.closed
Core0.Lifetime.progress_preservation -> Core0.Lifetime.progressPreservation
Core0.Lifetime.observe -> Core0.Lifetime.observe
Core0.Lifetime.all_prefixes -> Core0.Lifetime.allPrefixes
Core0.Lifetime.plain -> Core0.Lifetime.plain
Core0.Lifetime.plain_tree -> Core0.Lifetime.plainTree
Core0.Lifetime.plain_slots -> Core0.Lifetime.plainSlots
Core0.Lifetime.plain_lift -> Core0.Lifetime.plainLift
Core0.Lifetime.ordered_step -> Core0.Lifetime.orderedStep
Core0.Lifetime.pre -> Core0.Lifetime.pre
Core0.Lifetime.finite -> Core0.Lifetime.finite
Core0.Lifetime.finite_closed -> Core0.Lifetime.finiteClosed
```

## Scope and checks

[Lifetime](Pilot/BackfillLifetime.lean) decodes each control with `CallGraph.decode`.
The request uses absolute places and the current store. `Destruction.execute`
runs the schedule. An invalid underlying `Effects.execute` step stays wrong.
If a destructor hook fails, the trace ends at hook entry and the store still
holds the pre-commit values. [The proofs](Pilot/BackfillLifetimeProofs.lean)
derive progress from ordered steps and safety by induction on observation fuel.

[DropCases](Pilot/BackfillDropCases.lean) uses the LastCases graphs and pair
and the CallCases initial store. The eight execution equalities reduce at fuel
100. The block certificate uses `CallCases.finiteEntry` at 40. `blockSafe`
applies `plainLift` and `allPrefixes` for every failure predicate, fuel,
matching store and observed outcome. The callee example checks both the
successful pop and the abort that leaves both slots in the store.

[DropCases contracts](Pilot/BackfillDropCasesStatements.lean) check the graph
definitions and all ten statements. [Lifetime contracts](Pilot/BackfillLifetimeStatements.lean)
check the nine supporting statements. The map records a manual translation.
Kernel replay checks the Lean proofs, not equivalence with Rocq.

## Audit

`DropCasesAssumptions.v` (blob `a6c8e91b3a75d461aab98e95d50b6f24b16f93fb`)
selects `Effects.clearSound`, six Lifetime proofs and five DropCases proofs.
`port.py` maps these twelve claims. Run `sh formal/lean/check.sh` for kernel
replay and `python3 -B formal/port_coverage.py` for the declaration inventory.

# Origins and Witness backfill (#268)

Base `a8975bf79a3a300b960ae67e142b5640afc2c364`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Origins.v` | `49abefc3ace8d9d3b84a81f8333ec50dd5fd8c2e` | `635593958a54a88b973b6ace336102504dd5f64bbc622007c3c34918bae13005` |
| `formal/theories/Witness.v` | `ea9268daa97f1e92d177254f0dde58da88682614` | `c6c45f3457b5dbb4937e554599a65a375aeabf6b4ba14e2af768663a8715b999` |

## Declaration map

### `Core0.Origins` (71)

```text
Core0.Origins.origin -> Origins.Origin
  constructors: Scalar=scalar Loan=loan
Core0.Origins.op -> Origins.Op
  constructors: Bind=bind AssignView=assignView Last=last Use=use Write=write Pass=pass Unknown=unknown
Core0.Origins.env -> Origins.Env
Core0.Origins.lookup -> Origins.lookup
Core0.Origins.forget -> Origins.forget
Core0.Origins.insert -> Origins.insert
Core0.Origins.bind -> Origins.bind
Core0.Origins.inserted -> Origins.inserted
Core0.Origins.lookup_insert -> Origins.Historical.lookupInsert
Core0.Origins.absent -> Origins.absent
Core0.Origins.excludes -> Origins.excludes
Core0.Origins.transfer -> Origins.transfer
Core0.Origins.derives -> Origins.Derives
  constructors: Nil=nil Edge=edge
Core0.Origins.check -> Origins.check
Core0.Origins.exact_check -> Origins.exactCheck
Core0.Origins.clock -> Origins.Clock
Core0.Origins.values -> Origins.Values
Core0.Origins.stamp -> Origins.stamp
Core0.Origins.bump -> Origins.bump
Core0.Origins.set -> Origins.set
Core0.Origins.run_edge -> Origins.runEdge
Core0.Origins.run -> Origins.run
Core0.Origins.agrees -> Origins.agrees
Core0.Origins.lookup_forget -> Origins.lookupForget
Core0.Origins.bind_agrees -> Origins.Historical.bindAgrees
Core0.Origins.lookup_member -> Origins.member
Core0.Origins.edge_sound -> Origins.Historical.edgeSound
Core0.Origins.origin_safety -> Origins.originSafety
Core0.Origins.Examples.root -> Origins.Examples.root
Core0.Origins.Examples.field -> Origins.Examples.field
Core0.Origins.Examples.sibling -> Origins.Examples.sibling
Core0.Origins.Examples.bad -> Origins.Examples.bad
Core0.Origins.Examples.good -> Origins.Examples.good
Core0.Origins.Examples.rejects -> Origins.Examples.rejects
Core0.Origins.Examples.accepts -> Origins.Examples.accepts
Core0.Origins.Examples.pattern_bad -> Origins.Examples.patternBad
Core0.Origins.Examples.pattern_stale -> Origins.Examples.patternStale
Core0.Origins.Examples.before_write -> Origins.Examples.beforeWrite
Core0.Origins.Examples.copied -> Origins.Examples.copied
Core0.Origins.Examples.struct_bad -> Origins.Examples.structBad
Core0.Origins.Examples.sibling_ok -> Origins.Examples.siblingOk
Core0.Origins.Examples.fake_last -> Origins.Examples.fakeLast
Core0.Origins.Examples.intervening_bad -> Origins.Examples.interveningBad
Core0.Origins.Examples.intervening_good -> Origins.Examples.interveningGood
Core0.Origins.Examples.reassign_bad -> Origins.Examples.reassignBad
Core0.Origins.Examples.reassign_ok -> Origins.Examples.reassignOk
Core0.Origins.Examples.stale_copy -> Origins.Examples.staleCopy
Core0.Origins.Examples.deferred_bad -> Origins.Examples.deferredBad
Core0.Origins.Examples.deferred_ok -> Origins.Examples.deferredOk
Core0.Origins.Examples.unknown_closed -> Origins.Examples.unknownClosed
Core0.Origins.payload -> Origins.Payload
  constructors: Number=number OwnedText=ownedText Product=product
Core0.Origins.copies -> Origins.copies
Core0.Origins.projection -> Origins.Projection
  constructors: Field=field Variant=variant Element=element
Core0.Origins.anchor -> Origins.anchor
Core0.Origins.matched -> Origins.matched
Core0.Origins.Patterns.pair -> Origins.Patterns.pair
Core0.Origins.Patterns.some_pair -> Origins.Patterns.somePair
Core0.Origins.Patterns.issue35_no_derivation -> Origins.Patterns.issue35NoDerivation
Core0.Origins.Patterns.issue35_after_use -> Origins.Patterns.issue35AfterUse
Core0.Origins.Patterns.copy_pair -> Origins.Patterns.copyPair
Core0.Origins.Patterns.no_binding_on_miss -> Origins.Patterns.noBindingOnMiss
Core0.Origins.Patterns.projected_fields -> Origins.Patterns.projectedFields
Core0.Origins.Patterns.index_protects_collection -> Origins.Patterns.indexProtectsCollection
Core0.Origins.Patterns.index_after_use -> Origins.Patterns.indexAfterUse
Core0.Origins.Patterns.parent_write_stales_field_view -> Origins.Patterns.parentWriteStalesFieldView
Core0.Origins.Patterns.field_write_stales_whole_view -> Origins.Patterns.fieldWriteStalesWholeView
Core0.Origins.Patterns.sibling_write_keeps_view -> Origins.Patterns.siblingWriteKeepsView
Core0.Origins.Patterns.index_blocks_other_field -> Origins.Patterns.indexBlocksOtherField
Core0.Origins.Patterns.variant_blocks_other_field -> Origins.Patterns.variantBlocksOtherField
Core0.Origins.Patterns.pass_keeps_the_loan -> Origins.Patterns.passKeepsTheLoan
Core0.Origins.invalidation_exact -> Origins.invalidationExact
```

### `Core0.Witness` (18)

```text
Core0.Witness.graph -> Origins.Graph
Core0.Witness.invariant -> Origins.Invariant
Core0.Witness.certificate -> Origins.Certificate
  fields: starts=starts closed=closed
Core0.Witness.walk -> Origins.Walk
  constructors: Here=here Follow=follow
Core0.Witness.prefix -> Origins.walkPrefix
Core0.Witness.witness_safety -> Origins.witnessSafety
Core0.Witness.Tests.borrow -> Origins.Tests.borrow
Core0.Witness.Tests.write -> Origins.Tests.write
Core0.Witness.Tests.released -> Origins.Tests.released
Core0.Witness.Tests.loop -> Origins.Tests.loop
Core0.Witness.Tests.live -> Origins.Tests.live
Core0.Witness.Tests.accepts_loop -> Origins.Tests.acceptsLoop
Core0.Witness.Tests.join -> Origins.Tests.join
Core0.Witness.Tests.rejects_join -> Origins.Tests.rejectsJoin
Core0.Witness.Tests.rejects_missing_exit -> Origins.Tests.rejectsMissingExit
Core0.Witness.Tests.join_ok -> Origins.Tests.joinOk
Core0.Witness.Tests.either -> Origins.Tests.either
Core0.Witness.Tests.accepts_join -> Origins.Tests.acceptsJoin
```

## Scope and checks

The two tables pair 89 declarations, including 46 proofs required by
`Replay.lean`. They record a manual translation. Neither the inventory nor
kernel replay checks equivalence to Rocq.

`Pilot.BackfillOrigins` uses the environment, transfer and generation semantics
from `Pilot.Origins`. The three `Historical` adapters restore source argument
order without changing the interface used by `Pilot.OriginOrder`. Insertion
permutes arbitrary rows, including duplicates, by the four rules of Rocq's
`Sorting.Permutation`. Only lookup through insertion requires freshness.
A failed match passes without binding. The first variant or element projection
stops field descent. The runtime examples check generation failures directly,
independently of the rejection proofs.

`Pilot.BackfillWitness` uses the graph, certificate and walk of `Pilot.Witness`.
The parentheses on `closed` keep its multiline type together for the field
scanner. The loop and safe join have explicit invariants. The unsafe join
admits no certificate for any invariant or postcondition, by the borrowed
prefix alone. Missing code differs from an exit with an empty edge list.
`Pilot.BackfillOriginsStatements` checks theorem signatures and projection
boundaries, including a field prefix before an element or variant.

Lean-only declarations for the imported permutation relation and its helper:
`Origins.Permutation`, `Origins.Permutation.refl`.

Lean-only declarations behind the source-order adapters:
`Origins.lookupInsert`, `Origins.bindAgrees`, `Origins.edgeSound`.

Lean-only declaration `Origins.Edges` abbreviates a list of operation and
successor pairs.

`Pilot.Witness` imports `Pilot.WitnessCore` and still exports the same names.
The split keeps the separate Validator.v declarations and audit targets out
of the Witness.v reverse inventory. No validator proof or audit mapping changes.

## Audit

`inputs.sha256` already pins both sources and their audits. `port.py` maps
`OriginsAssumptions.v`'s `audited` members to `Origins.originSafety` and
`Origins.invalidationExact`, and `WitnessAssumptions.v`'s `witness_safety`
to `Origins.witnessSafety`. The audit blobs are
`134bb6dc2b2af8253d19b4ac0bcd2e7e82412937` and
`3dbbd2f3e1adea7bf68f347091339ba4c2d37009`, respectively.
Lean 4.10.0's `#print axioms` over the 46 paired proofs reports only
`propext` and `Quot.sound` in aggregate. Run `sh formal/lean/check.sh`
for the full kernel replay and `python3 -B formal/port_coverage.py` for
the inventory.

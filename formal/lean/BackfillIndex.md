# Indexed collection proof slice (#268)

Base `200a79c0a1bf89d30ada032baa6808b7ae6ac68f`; Lean `4.10.0`.

The translation preserves indexed addresses as `((mode, place), index)`. The
checker masks each address to `(mode, place)`, so ownership remains attached to
the collection place rather than an individual element. The translated
operational model does not consult the checker during execution.

`Pilot.BackfillIndexSoundness` contains the independent proof ports for
`IndexSoundness.v`, including the complete `index_guarantees` conjunction.
`Pilot.BackfillIndexStatements` checks the component statements and the full
conjunction independently. Every translated theorem is a required root of
`Replay.lean`. No new premise, axiom, or evaluation shortcut was added.

## Pinned sources

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Index.v` | `5bdc9f7b9c33b4f30d0d4f604ebe238879c9b140` | `aa1bc778ca74c8edc00a82490a2a91c2d88da3030b566766bbc76f2cb3cc3fd7` |
| `formal/theories/IndexSoundness.v` | `b3abf4bfd65cc9f0b8e79cc07fda49db4e7b409f` | `aa71784f4328804103930cd169107f9ed20ebbeb5907939c5750f143fd94b71c` |

Lean-only declarations: `Core2.Index.runConfig` and
`Core2.IndexSoundness.putSame`. They are convenience construction and a helper
for the translated store-frame result, respectively.


## Modules and checks

| Lean module | Rocq source | Imports |
|---|---|---|
| `Pilot.BackfillIndex` | `Index.v` definitions | `Pilot.BackfillCore2Soundness` |
| `Pilot.BackfillIndexSoundness` | all declarations and proofs from `IndexSoundness.v` | `Pilot.BackfillIndex` |
| `Pilot.BackfillIndexStatements` | independent statement contracts | `Pilot.BackfillIndexSoundness` |

The list-update proofs use no new assumptions. `IndexAssumptions.v` contains a
single `Print Assumptions index_guarantees` command. The exact bundled theorem
is now paired with `Core2.IndexSoundness.indexGuarantees` in `formal/port.py`.

## Declaration map

### `Core0.Index` (18)

```text
Core0.Index.heap -> Core2.Index.Heap
Core0.Index.inputs -> Core2.Index.Inputs
Core0.Index.address -> Core2.Index.Address
Core0.Index.mask -> Core2.Index.mask
Core0.Index.protected -> Core2.Index.protectMask
Core0.Index.same_place -> Core2.Index.samePlace
Core0.Index.put -> Core2.Index.put
Core0.Index.set_at -> Core2.Index.setAt
Core0.Index.op -> Core2.Index.Op
  constructors: Bind=bind End=end Copy=copy Store=store Replace=replace
Core0.Index.member -> Core2.Index.member
Core0.Index.context -> Core2.Index.Context
  constructors: Context=mk
  fields: leaves=leaves ambient=ambient
Core0.Index.allowed -> Core2.Index.allowed
Core0.Index.check -> Core2.Index.check
Core0.Index.config -> Core2.Index.Config
  constructors: Run=mk
  fields: mem=mem views=views code=code reads=reads
Core0.Index.outcome -> Core2.Index.Outcome
  constructors: More=more Done=done Bounds=bounds Wrong=wrong
Core0.Index.advance -> Core2.Index.advance
Core0.Index.reaches -> Core2.Index.Reaches
  constructors: Here=here Later=later
Core0.Index.run -> Core2.Index.run
```

### `Core0.IndexSoundness` (29)

```text
Core0.IndexSoundness.masked_access -> Core2.IndexSoundness.maskedAccess
Core0.IndexSoundness.masked_move -> Core2.IndexSoundness.maskedMove
Core0.IndexSoundness.allowed_clear -> Core2.IndexSoundness.allowedClear
Core0.IndexSoundness.mask_nth -> Core2.IndexSoundness.maskNth
Core0.IndexSoundness.separated -> Core2.IndexSoundness.Separated
  constructors: Empty=empty Push=push
Core0.IndexSoundness.live -> Core2.IndexSoundness.live
Core0.IndexSoundness.valid -> Core2.IndexSoundness.valid
Core0.IndexSoundness.overlap_self -> Core2.IndexSoundness.overlapSelf
Core0.IndexSoundness.apart -> Core2.IndexSoundness.apart
Core0.IndexSoundness.put_other -> Core2.IndexSoundness.putOther
Core0.IndexSoundness.replace_live -> Core2.IndexSoundness.replaceLive
Core0.IndexSoundness.set_at_length -> Core2.IndexSoundness.setAtLength
Core0.IndexSoundness.set_at_here -> Core2.IndexSoundness.setAtHere
Core0.IndexSoundness.store_live -> Core2.IndexSoundness.storeLive
Core0.IndexSoundness.selected -> Core2.IndexSoundness.selected
Core0.IndexSoundness.safe_step -> Core2.IndexSoundness.safeStep
Core0.IndexSoundness.preserve -> Core2.IndexSoundness.preserve
Core0.IndexSoundness.index_safety -> Core2.IndexSoundness.indexSafety
Core0.IndexSoundness.exclusive_apart -> Core2.IndexSoundness.exclusiveApart
Core0.IndexSoundness.shared_stable -> Core2.IndexSoundness.sharedStable
Core0.IndexSoundness.store_here -> Core2.IndexSoundness.storeHere
Core0.IndexSoundness.shorter -> Core2.IndexSoundness.shorter
Core0.IndexSoundness.finished -> Core2.IndexSoundness.finished
Core0.IndexSoundness.finishes -> Core2.IndexSoundness.finishes
Core0.IndexSoundness.checked_run -> Core2.IndexSoundness.checkedRun
Core0.IndexSoundness.other_offset -> Core2.IndexSoundness.otherOffset
Core0.IndexSoundness.store_effect -> Core2.IndexSoundness.storeEffect
Core0.IndexSoundness.store_frame -> Core2.IndexSoundness.storeFrame
Core0.IndexSoundness.index_guarantees -> Core2.IndexSoundness.indexGuarantees
```

## Scope and remaining gaps

All declarations in the two pinned Index source files have name correspondences,
including constructors and structure fields. `index_guarantees` is machine-mapped
to the single assumptions audit in `IndexAssumptions.v`. The correspondence
records describe name links, not theorem equivalence. The Lean target does not
claim proof of the whole Core2 or Core1 semantics beyond the imported theorem
interfaces and their already replayed proofs.

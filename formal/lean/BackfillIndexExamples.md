# Index examples backfill (#268)

Base `a8975bf79a3a300b960ae67e142b5640afc2c364`. Lean `4.10.0`.

This module gives one Lean counterpart for every declaration in
`theories/IndexExamples.v`. It uses the integrated `Core2.Index` and
`Core2.IndexSoundness` API. The fixtures `xs`, `initial`, `execute`,
`twoReads`, and `stale` are defined here once and reused by the Panics port.
All 22 example proofs are required names in `Replay.lean`.

## Pinned source

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/IndexExamples.v` | `35fa1a61195f3b820b5380130c4cb175150a0a39` | `c5096596e0e73622e407ead10d9b3664f8d4c981b9f05aa376ddb019608b96a5` |

## Modules

| Lean module | Rocq source | Imports |
|---|---|---|
| `Pilot.BackfillIndexExamples` | all declarations from `IndexExamples.v` | `Pilot.BackfillIndex`, `Pilot.BackfillIndexSoundness` |

## Declaration map

### `Core0.IndexExamples` (33)

```text
Core0.IndexExamples.root -> Core0.IndexExamples.root
Core0.IndexExamples.xs -> Core0.IndexExamples.xs
Core0.IndexExamples.ys -> Core0.IndexExamples.ys
Core0.IndexExamples.D -> Core0.IndexExamples.D
Core0.IndexExamples.initial -> Core0.IndexExamples.initial
Core0.IndexExamples.execute -> Core0.IndexExamples.execute
Core0.IndexExamples.two_reads -> Core0.IndexExamples.twoReads
Core0.IndexExamples.both_shared -> Core0.IndexExamples.bothShared
Core0.IndexExamples.exact_offsets -> Core0.IndexExamples.exactOffsets
Core0.IndexExamples.at_length -> Core0.IndexExamples.atLength
Core0.IndexExamples.empty_collection -> Core0.IndexExamples.emptyCollection
Core0.IndexExamples.shared_then_writer -> Core0.IndexExamples.sharedThenWriter
Core0.IndexExamples.writer_then_reader -> Core0.IndexExamples.writerThenReader
Core0.IndexExamples.two_writers -> Core0.IndexExamples.twoWriters
Core0.IndexExamples.shared_is_read_only -> Core0.IndexExamples.sharedIsReadOnly
Core0.IndexExamples.stale -> Core0.IndexExamples.stale
Core0.IndexExamples.reject_stale -> Core0.IndexExamples.rejectStale
Core0.IndexExamples.stale_is_wrong -> Core0.IndexExamples.staleIsWrong
Core0.IndexExamples.after_end -> Core0.IndexExamples.afterEnd
Core0.IndexExamples.expired_name -> Core0.IndexExamples.expiredName
Core0.IndexExamples.siblings -> Core0.IndexExamples.siblings
Core0.IndexExamples.sibling_allowed -> Core0.IndexExamples.siblingAllowed
Core0.IndexExamples.only_selected_element_changes -> Core0.IndexExamples.onlySelectedElementChanges
Core0.IndexExamples.old -> Core0.IndexExamples.old
Core0.IndexExamples.ambient_parent_blocks_index -> Core0.IndexExamples.ambientParentBlocksIndex
Core0.IndexExamples.pending_reader_blocks_index_write -> Core0.IndexExamples.pendingReaderBlocksIndexWrite
Core0.IndexExamples.held -> Core0.IndexExamples.heldView
Core0.IndexExamples.indexed_blocks_parent -> Core0.IndexExamples.indexedBlocksParent
Core0.IndexExamples.indexed_allows_sibling -> Core0.IndexExamples.indexedAllowsSibling
Core0.IndexExamples.older_name_cannot_bypass_mask -> Core0.IndexExamples.olderNameCannotBypassMask
Core0.IndexExamples.receiver_cannot_activate_over_index -> Core0.IndexExamples.receiverCannotActivateOverIndex
Core0.IndexExamples.undeclared_bind -> Core0.IndexExamples.undeclaredBind
Core0.IndexExamples.undeclared_replace -> Core0.IndexExamples.undeclaredReplace
```

# Rejection with arbitrary tables

Base `b505d3d3c02ee0d4779c8bb43f15250bdfbe2906`.

`validate10` requires a table for each original function. Appending callback descriptors cannot remove that requirement. The second move fails at PC 9, at the join at 12, or on the second visit to 11. A test requires both successors even if the operator returns a constant.

In the six view graphs the first function forces a conflicting write at 8, 10, 8, 8, 10 and 10 respectively. Rebinding name 1 leaves alias 2 live. The last three graphs overwrite the whole value while a payload view is live. The match arm and the pattern differ at the fallthrough and in the rows for the other arm.

The nine `validate11` verdicts use the emitted tables. Neither universal proof assumes those tables or a particular caller. The paths describe required rows, not execution traces. Replay checks the Lean proofs. The comparison to Rocq is manual.

| Source | Git blob | SHA-256 |
| --- | --- | --- |
| `formal/theories/OgMoved.v` | `e0680cfe1c0f4384ce93f57667cd0600048e76fc` | `51086c9163f1f3626b635aa52fb7ccc8562e0c4ce53584cc636106ec4c9306d4` |
| `formal/theories/OgBranchMoved.v` | `d7b499c3b30a1eb85b3e9cd7cf3e70849a9727b7` | `0191a2dcd7440b9c5a1eb57ca08adc9ea4b60b78ea7d8ba8d536921aafdc6da6` |
| `formal/theories/OgLoopMoved.v` | `5450b8b282970357b240cc5291f909a1c047bd0a` | `285cc8de2d6ac9ec1f0612c81515a9b83b367f558ce0033c1859bda717c707c2` |
| `formal/theories/OgPairReassignBad.v` | `d11e8572db6d8dacde85ba59789fe95d27c457c2` | `3baec5c0b1432bbdd38424b15a5a2a7ea47cd94bedbdd4b35863484433a1527a` |
| `formal/theories/OgPairAliasBad.v` | `4f5a7ded2113d3a37d15a5051c83f931dbf6c1db` | `ecf1298a2be4786bb26a2db8917287fd0b3ef92a429c16e20d024c6b4a8bd0ba` |
| `formal/theories/OgPairFieldsBad.v` | `1bc714889071abe7fec03243a01a566a348f20b0` | `f07b68cece0191e31d4df29210aa4fd9a57d1c16856134694dafd9449eb0735c` |
| `formal/theories/OgPairCopyPayloadBad.v` | `4e2326654000980090d0a20fccefc2c547b41ddc` | `7501beeed4d54b3527b603f0a232ecc72f3a195a0fd853e8fbb31b1d63d4ec08` |
| `formal/theories/OgPairMatchArmBad.v` | `f68ad37497fd99d0a8ae4ef57d9df330fea989cf` | `3836f3209736d8f1411ed14c4bb2b98755e004b88f2d1f18408b298184ed4820` |
| `formal/theories/OgPairPatternBad.v` | `d8c1964aae64c31d38d703a0a54553050162dbb4` | `06e989052eb920640203967691f37f6a1d0175d1dde340f0c1d896a4e46bb8a0` |
| `formal/theories/OgNoTable.v` | `af771555dc7e4537e0320a221850ba7a2428b31e` | `b3eb5b2c91fac3a3322065383e7cae231ba2b8e2ba7745155660e09e4d7e90a9` |
| `formal/theories/OgNoTableAssumptions.v` | `e68405afbae54b3ea14652255b917375adb99f80` | `cb15c9d53b7f5611e827fc56a45f0cf872241012ac667e65df2b636b64258f15` |
| `formal/theories/OgViewConflict.v` | `5628d462a8d5c406c82c3bf2128bb689b477c550` | `76397b6bf2d5a7e8c923800bb47696b817d52ae7415cb348bd9a5a50b3b5bdb5` |
| `formal/theories/OgViewConflictAssumptions.v` | `4ed96600a9196df31aa5ff0ed9217b574505d8f5` | `767f9c7867b5e7b064f50f43cf4e9f95adf33453aa47beec9df3500982c4560d` |

Lean-only declarations build the program lookup functions and check the statements, graph literals, ordered rows and audit tuples.
`Core0.OgData.program`
`Core0.OgData.Contracts.program_eq`
`Core0.OgData.Contracts.graph`
`Core0.OgData.Contracts.intT`
`Core0.OgData.Contracts.unitT`
`Core0.OgData.Contracts.pairT`
`Core0.OgData.Contracts.localFn`
`Core0.OgData.Contracts.takePair`
`Core0.OgData.Contracts.compareFn`
`Core0.OgData.Contracts.unitNode`
`Core0.OgData.Contracts.zeroNode`
`Core0.OgData.Contracts.moveStart`
`Core0.OgData.Contracts.moved_g_eq`
`Core0.OgData.Contracts.branch_g_eq`
`Core0.OgData.Contracts.loop_g_eq`
`Core0.OgData.Contracts.sourceFn`
`Core0.OgData.Contracts.writeFn`
`Core0.OgData.Contracts.viewStart`
`Core0.OgData.Contracts.viewEnd`
`Core0.OgData.Contracts.reassign_g_eq`
`Core0.OgData.Contracts.alias_g_eq`
`Core0.OgData.Contracts.field_g_eq`
`Core0.OgData.Contracts.tagged`
`Core0.OgData.Contracts.readFn`
`Core0.OgData.Contracts.payload_g_eq`
`Core0.OgData.Contracts.armStart`
`Core0.OgData.Contracts.arm_g_eq`
`Core0.OgData.Contracts.pattern_g_eq`
`Core0.OgData.Contracts.row`
`Core0.OgData.Contracts.block`
`Core0.OgData.Contracts.off`
`Core0.OgData.Contracts.onBit`
`Core0.OgData.Contracts.hole`
`Core0.OgData.Contracts.emptyPair`
`Core0.OgData.Contracts.fullPair`
`Core0.OgData.Contracts.calleeRows`
`Core0.OgData.Contracts.moved_evidence_eq`
`Core0.OgData.Contracts.outer`
`Core0.OgData.Contracts.iter8`
`Core0.OgData.Contracts.readyPair`
`Core0.OgData.Contracts.takenPair`
`Core0.OgData.Contracts.beforeTest`
`Core0.OgData.Contracts.branch_evidence_eq`
`Core0.OgData.Contracts.loop_evidence_eq`
`Core0.OgData.Contracts.firstView`
`Core0.OgData.Contracts.reassign_evidence_eq`
`Core0.OgData.Contracts.alias_evidence_eq`
`Core0.OgData.Contracts.field_evidence_eq`
`Core0.OgData.Contracts.tagFact`
`Core0.OgData.Contracts.tagStart`
`Core0.OgData.Contracts.tagRow`
`Core0.OgData.Contracts.payload_evidence_eq`
`Core0.OgData.Contracts.armRows`
`Core0.OgData.Contracts.arm_evidence_eq`
`Core0.OgData.Contracts.pattern_evidence_eq`
`Core0.OgData.Contracts.request`
`Core0.OgData.Contracts.moved_request_eq`
`Core0.OgData.Contracts.moved_verdict_type`
`Core0.OgData.Contracts.branch_request_eq`
`Core0.OgData.Contracts.branch_verdict_type`
`Core0.OgData.Contracts.loop_request_eq`
`Core0.OgData.Contracts.loop_verdict_type`
`Core0.OgData.Contracts.reassign_request_eq`
`Core0.OgData.Contracts.reassign_verdict_type`
`Core0.OgData.Contracts.alias_request_eq`
`Core0.OgData.Contracts.alias_verdict_type`
`Core0.OgData.Contracts.field_request_eq`
`Core0.OgData.Contracts.field_verdict_type`
`Core0.OgData.Contracts.payload_request_eq`
`Core0.OgData.Contracts.payload_verdict_type`
`Core0.OgData.Contracts.arm_request_eq`
`Core0.OgData.Contracts.arm_verdict_type`
`Core0.OgData.Contracts.pattern_request_eq`
`Core0.OgData.Contracts.pattern_verdict_type`
`Core0.OgNoTable.Contracts.rejected_eq`
`Core0.OgNoTable.Contracts.bad_frame_type`
`Core0.OgNoTable.Contracts.first_needed_type`
`Core0.OgNoTable.Contracts.moved_type`
`Core0.OgNoTable.Contracts.branch_moved_type`
`Core0.OgNoTable.Contracts.loop_moved_type`
`Core0.OgNoTable.Contracts.audited_eq`
`Core0.OgViewConflict.Contracts.impossible_eq`
`Core0.OgViewConflict.Contracts.first_frame_type`
`Core0.OgViewConflict.Contracts.required_left_type`
`Core0.OgViewConflict.Contracts.reassign_write_type`
`Core0.OgViewConflict.Contracts.alias_write_type`
`Core0.OgViewConflict.Contracts.field_write_type`
`Core0.OgViewConflict.Contracts.payload_write_type`
`Core0.OgViewConflict.Contracts.arm_write_type`
`Core0.OgViewConflict.Contracts.pattern_write_type`
`Core0.OgViewConflict.Contracts.audited_eq`

## Declaration map

### `Core0.OgMoved` (10)

```text
Core0.OgMoved.g -> Core0.OgMoved.g
Core0.OgMoved.ifc -> Core0.OgMoved.ifc
Core0.OgMoved.own -> Core0.OgMoved.own
Core0.OgMoved.ph -> Core0.OgMoved.ph
Core0.OgMoved.evidence -> Core0.OgMoved.evidence
Core0.OgMoved.main_rows -> Core0.OgMoved.main_rows
Core0.OgMoved.start -> Core0.OgMoved.start
Core0.OgMoved.result -> Core0.OgMoved.result
Core0.OgMoved.after -> Core0.OgMoved.after
Core0.OgMoved.verdict -> Core0.OgMoved.verdict
```

### `Core0.OgBranchMoved` (10)

```text
Core0.OgBranchMoved.g -> Core0.OgBranchMoved.g
Core0.OgBranchMoved.ifc -> Core0.OgBranchMoved.ifc
Core0.OgBranchMoved.own -> Core0.OgBranchMoved.own
Core0.OgBranchMoved.ph -> Core0.OgBranchMoved.ph
Core0.OgBranchMoved.evidence -> Core0.OgBranchMoved.evidence
Core0.OgBranchMoved.main_rows -> Core0.OgBranchMoved.main_rows
Core0.OgBranchMoved.start -> Core0.OgBranchMoved.start
Core0.OgBranchMoved.result -> Core0.OgBranchMoved.result
Core0.OgBranchMoved.after -> Core0.OgBranchMoved.after
Core0.OgBranchMoved.verdict -> Core0.OgBranchMoved.verdict
```

### `Core0.OgLoopMoved` (10)

```text
Core0.OgLoopMoved.g -> Core0.OgLoopMoved.g
Core0.OgLoopMoved.ifc -> Core0.OgLoopMoved.ifc
Core0.OgLoopMoved.own -> Core0.OgLoopMoved.own
Core0.OgLoopMoved.ph -> Core0.OgLoopMoved.ph
Core0.OgLoopMoved.evidence -> Core0.OgLoopMoved.evidence
Core0.OgLoopMoved.main_rows -> Core0.OgLoopMoved.main_rows
Core0.OgLoopMoved.start -> Core0.OgLoopMoved.start
Core0.OgLoopMoved.result -> Core0.OgLoopMoved.result
Core0.OgLoopMoved.after -> Core0.OgLoopMoved.after
Core0.OgLoopMoved.verdict -> Core0.OgLoopMoved.verdict
```

### `Core0.OgPairReassignBad` (10)

```text
Core0.OgPairReassignBad.g -> Core0.OgPairReassignBad.g
Core0.OgPairReassignBad.ifc -> Core0.OgPairReassignBad.ifc
Core0.OgPairReassignBad.own -> Core0.OgPairReassignBad.own
Core0.OgPairReassignBad.ph -> Core0.OgPairReassignBad.ph
Core0.OgPairReassignBad.evidence -> Core0.OgPairReassignBad.evidence
Core0.OgPairReassignBad.main_rows -> Core0.OgPairReassignBad.main_rows
Core0.OgPairReassignBad.start -> Core0.OgPairReassignBad.start
Core0.OgPairReassignBad.result -> Core0.OgPairReassignBad.result
Core0.OgPairReassignBad.after -> Core0.OgPairReassignBad.after
Core0.OgPairReassignBad.verdict -> Core0.OgPairReassignBad.verdict
```

### `Core0.OgPairAliasBad` (10)

```text
Core0.OgPairAliasBad.g -> Core0.OgPairAliasBad.g
Core0.OgPairAliasBad.ifc -> Core0.OgPairAliasBad.ifc
Core0.OgPairAliasBad.own -> Core0.OgPairAliasBad.own
Core0.OgPairAliasBad.ph -> Core0.OgPairAliasBad.ph
Core0.OgPairAliasBad.evidence -> Core0.OgPairAliasBad.evidence
Core0.OgPairAliasBad.main_rows -> Core0.OgPairAliasBad.main_rows
Core0.OgPairAliasBad.start -> Core0.OgPairAliasBad.start
Core0.OgPairAliasBad.result -> Core0.OgPairAliasBad.result
Core0.OgPairAliasBad.after -> Core0.OgPairAliasBad.after
Core0.OgPairAliasBad.verdict -> Core0.OgPairAliasBad.verdict
```

### `Core0.OgPairFieldsBad` (10)

```text
Core0.OgPairFieldsBad.g -> Core0.OgPairFieldsBad.g
Core0.OgPairFieldsBad.ifc -> Core0.OgPairFieldsBad.ifc
Core0.OgPairFieldsBad.own -> Core0.OgPairFieldsBad.own
Core0.OgPairFieldsBad.ph -> Core0.OgPairFieldsBad.ph
Core0.OgPairFieldsBad.evidence -> Core0.OgPairFieldsBad.evidence
Core0.OgPairFieldsBad.main_rows -> Core0.OgPairFieldsBad.main_rows
Core0.OgPairFieldsBad.start -> Core0.OgPairFieldsBad.start
Core0.OgPairFieldsBad.result -> Core0.OgPairFieldsBad.result
Core0.OgPairFieldsBad.after -> Core0.OgPairFieldsBad.after
Core0.OgPairFieldsBad.verdict -> Core0.OgPairFieldsBad.verdict
```

### `Core0.OgPairCopyPayloadBad` (10)

```text
Core0.OgPairCopyPayloadBad.g -> Core0.OgPairCopyPayloadBad.g
Core0.OgPairCopyPayloadBad.ifc -> Core0.OgPairCopyPayloadBad.ifc
Core0.OgPairCopyPayloadBad.own -> Core0.OgPairCopyPayloadBad.own
Core0.OgPairCopyPayloadBad.ph -> Core0.OgPairCopyPayloadBad.ph
Core0.OgPairCopyPayloadBad.evidence -> Core0.OgPairCopyPayloadBad.evidence
Core0.OgPairCopyPayloadBad.main_rows -> Core0.OgPairCopyPayloadBad.main_rows
Core0.OgPairCopyPayloadBad.start -> Core0.OgPairCopyPayloadBad.start
Core0.OgPairCopyPayloadBad.result -> Core0.OgPairCopyPayloadBad.result
Core0.OgPairCopyPayloadBad.after -> Core0.OgPairCopyPayloadBad.after
Core0.OgPairCopyPayloadBad.verdict -> Core0.OgPairCopyPayloadBad.verdict
```

### `Core0.OgPairMatchArmBad` (10)

```text
Core0.OgPairMatchArmBad.g -> Core0.OgPairMatchArmBad.g
Core0.OgPairMatchArmBad.ifc -> Core0.OgPairMatchArmBad.ifc
Core0.OgPairMatchArmBad.own -> Core0.OgPairMatchArmBad.own
Core0.OgPairMatchArmBad.ph -> Core0.OgPairMatchArmBad.ph
Core0.OgPairMatchArmBad.evidence -> Core0.OgPairMatchArmBad.evidence
Core0.OgPairMatchArmBad.main_rows -> Core0.OgPairMatchArmBad.main_rows
Core0.OgPairMatchArmBad.start -> Core0.OgPairMatchArmBad.start
Core0.OgPairMatchArmBad.result -> Core0.OgPairMatchArmBad.result
Core0.OgPairMatchArmBad.after -> Core0.OgPairMatchArmBad.after
Core0.OgPairMatchArmBad.verdict -> Core0.OgPairMatchArmBad.verdict
```

### `Core0.OgPairPatternBad` (10)

```text
Core0.OgPairPatternBad.g -> Core0.OgPairPatternBad.g
Core0.OgPairPatternBad.ifc -> Core0.OgPairPatternBad.ifc
Core0.OgPairPatternBad.own -> Core0.OgPairPatternBad.own
Core0.OgPairPatternBad.ph -> Core0.OgPairPatternBad.ph
Core0.OgPairPatternBad.evidence -> Core0.OgPairPatternBad.evidence
Core0.OgPairPatternBad.main_rows -> Core0.OgPairPatternBad.main_rows
Core0.OgPairPatternBad.start -> Core0.OgPairPatternBad.start
Core0.OgPairPatternBad.result -> Core0.OgPairPatternBad.result
Core0.OgPairPatternBad.after -> Core0.OgPairPatternBad.after
Core0.OgPairPatternBad.verdict -> Core0.OgPairPatternBad.verdict
```

### `Core0.OgNoTable` (6)

```text
Core0.OgNoTable.rejected -> Core0.OgNoTable.rejected
Core0.OgNoTable.bad_frame -> Core0.OgNoTable.bad_frame
Core0.OgNoTable.first_needed -> Core0.OgNoTable.first_needed
Core0.OgNoTable.moved -> Core0.OgNoTable.moved
Core0.OgNoTable.branch_moved -> Core0.OgNoTable.branch_moved
Core0.OgNoTable.loop_moved -> Core0.OgNoTable.loop_moved
```

### `Core0.OgNoTableAssumptions` (1)

```text
Core0.OgNoTableAssumptions.audited -> Core0.OgNoTableAssumptions.audited
```

### `Core0.OgViewConflict` (9)

```text
Core0.OgViewConflict.impossible -> Core0.OgViewConflict.impossible
Core0.OgViewConflict.first_frame -> Core0.OgViewConflict.first_frame
Core0.OgViewConflict.required_left -> Core0.OgViewConflict.required_left
Core0.OgViewConflict.reassign_write -> Core0.OgViewConflict.reassign_write
Core0.OgViewConflict.alias_write -> Core0.OgViewConflict.alias_write
Core0.OgViewConflict.field_write -> Core0.OgViewConflict.field_write
Core0.OgViewConflict.payload_write -> Core0.OgViewConflict.payload_write
Core0.OgViewConflict.arm_write -> Core0.OgViewConflict.arm_write
Core0.OgViewConflict.pattern_write -> Core0.OgViewConflict.pattern_write
```

### `Core0.OgViewConflictAssumptions` (1)

```text
Core0.OgViewConflictAssumptions.audited -> Core0.OgViewConflictAssumptions.audited
```

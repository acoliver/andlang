# Captures backfill (#268)

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Captures.v` | `4a4c746db4aa573f8a9880d0185f77dacf8ffe0a` | `c5c5aac1b3115c711a3f5f6cf9ee092b9c2fb28a5012630932cd5976dfd61b9d` |

## Declaration map

### `Core0.Captures` (30)

```text
Core0.Captures.body -> Core0.Captures.Body
  constructors: Inspect=inspect ChangeTo=changeTo Both=both
Core0.Captures.invoke -> Core0.Captures.invoke
Core0.Captures.use -> Core0.Captures.Use
  constructors: Call=call ReadOwner=readOwner WriteOwner=writeOwner SaveClosure=saveClosure
Core0.Captures.lower_use -> Core0.Captures.lowerUse
Core0.Captures.wrap -> Core0.Captures.wrap
Core0.Captures.installs -> Core0.Captures.Installs
  constructors: NoCaptures=noCaps Capture=capture
Core0.Captures.bound -> Core0.Captures.bound
Core0.Captures.lower -> Core0.Captures.lower
Core0.Captures.uses_type -> Core0.Captures.UsesType
  constructors: Stop=stop NextUse=next
Core0.Captures.closure_type -> Core0.Captures.closureType
Core0.Captures.wrap_typed -> Core0.Captures.wrapTyped
Core0.Captures.lower_typed -> Core0.Captures.lowerTyped
Core0.Captures.no_escape -> Core0.Captures.noEscape
Core0.Captures.capture_safety -> Core0.Captures.captureSafety
Core0.Captures.Examples.p -> Core0.Captures.Examples.p
Core0.Captures.Examples.F -> Core0.Captures.Examples.F
Core0.Captures.Examples.cap -> Core0.Captures.Examples.cap
Core0.Captures.Examples.set -> Core0.Captures.Examples.set
Core0.Captures.Examples.writer -> Core0.Captures.Examples.writer
Core0.Captures.Examples.repeated_call -> Core0.Captures.Examples.repeatedCall
Core0.Captures.Examples.shared_cannot_write -> Core0.Captures.Examples.sharedCannotWrite
Core0.Captures.Examples.caller_cannot_write -> Core0.Captures.Examples.callerCannotWrite
Core0.Captures.Examples.cannot_capture_ambient_by_number -> Core0.Captures.Examples.cannotCaptureAmbientByNumber
Core0.Captures.Examples.cannot_save -> Core0.Captures.Examples.cannotSave
Core0.Captures.Examples.released_after_last_call -> Core0.Captures.Examples.releasedAfterLastCall
Core0.Captures.Examples.unused_ill_typed -> Core0.Captures.Examples.unusedIllTyped
Core0.Captures.Examples.names_ambient -> Core0.Captures.Examples.namesAmbient
Core0.Captures.Examples.ambient_would_type -> Core0.Captures.Examples.ambientWouldType
Core0.Captures.confined -> Core0.Captures.Confined
  constructors: ReadsCapture=reads WritesCapture=writes Sequence=sequence
Core0.Captures.footprint -> Core0.Captures.footprint
```

## Scope and checks

The Lean definitions use `Pilot.Ownership`, `Pilot.Memory`, and `Core0` directly. In particular, closure body lookups use inherited `resolve`, `clear_of`, `available`, and `StmtType`; capture installation borrows against `rest ++ outer`, and wrapping restores only the capture prefix around the lowered uses. The source examples are retained as typed rejection and acceptance cases, not replaced with a separate capture model.

`BackfillCapturesStatements.lean` independently checks the lowered grammar, closure contract, typing lemmas, safety root, and footprint theorem. It is imported by `Pilot.lean`. `Replay.lean` requires the existing audit roots `Core0.Captures.captureSafety` and `Core0.Captures.footprint`; `port.py` maps the two `CapturesAssumptions.v` members to exactly those roots.

The source and audit inputs are pinned in `inputs.sha256`. The new translated declarations and statement contracts are pinned there as well. Run `python3 -B formal/port_coverage.py --output /tmp/captures-coverage.json`, `PATH=$HOME/.elan/bin:$PATH lean --run Port.lean`, `PATH=$HOME/.elan/bin:$PATH lake build`, and `PATH=$HOME/.elan/bin:$PATH lake env lean --run Replay.lean` from `formal/lean`.

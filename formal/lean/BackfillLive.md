# Live-name history backfill

Base `200a79c0a1bf89d30ada032baa6808b7ae6ac68f`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Live.v` | `015f00999fbf4a0c87d8ea8098e7d47af5233b50` | `a2a7b1a0a896d8f22cf36479083e71ab00f91dd1458811924f6a49d830579355` |

`Live.v` contributes definitions and three checked proofs. Its `Syntax.v` and `Origins.v` dependencies already have Lean counterparts in `Pilot.Origins`. The map pairs every declaration in the pinned source. It does not add an assumptions audit or claim machine-checked cross-language equivalence.

The imported `Pilot.BackfillLive` module is included by `Pilot.lean`. The three translated theorem statements have type-checking examples in `Pilot.BackfillStatements`. `Replay.lean` requires `Live.maskExact`, `Live.projection`, and `Live.erasedLast`, along with the Lean-only helper `Live.clearShared`.

## Dependencies

| Lean module | Rocq source | Imports |
|---|---|---|
| `Pilot.BackfillLive` | `theories/Live.v` | `Pilot.Origins` |

The port uses existing origin semantics and proofs, including `Origins.transfer`, `Origins.bind`, `Origins.lookup`, `Origins.Derives`, `Origins.check`, `Origins.agrees`, `Origins.run`, and `Origins.originSafety`.

## Declaration map

### `Core0.Live` (13)

```text
Core0.Live.writer -> Live.Writer
    constructors: Writer=mk
    fields: key=key root=root fields=fields
Core0.Live.extract -> Live.extract
Core0.Live.names -> Live.Names
    constructors: Names=mk
    fields: active=active suffix=suffix writers=writers
Core0.Live.replace -> Live.replace
Core0.Live.empty -> Live.empty
Core0.Live.change -> Live.change
Core0.Live.bind -> Live.bind
Core0.Live.selected -> Live.selected
Core0.Live.locks -> Live.locks
Core0.Live.mask_exact -> Live.maskExact
Core0.Live.history -> Live.History
    constructors: Empty=empty Acquire=acquire Edge=edge
Core0.Live.projection -> Live.projection
Core0.Live.erased_last -> Live.erasedLast
```

## Notes

Lean-only declaration `Live.clearShared` is a proof helper for the list-mask induction. It has no direct Rocq declaration.

`maskExact` expresses the equivalence between clearing a write against the projected shared locks and `Origins.transfer` accepting the write. `projection` erases named-view history to the corresponding origin derivation. `erasedLast` applies the existing origin safety theorem to that derivation. `change` translates `Live.change`; its name does not denote control flow.

The correspondence table and `coverage_links.py` validate declaration names, kinds, source pin, constructors, fields, and reverse classification. They do not check semantic equivalence. The Lean build checks the translated terms and theorem statements.

# Exit routing backfill

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Exit.v` | `af37d80300260ce74e3a81baa3a168e151f03f4e` | `7f38602475f330151ad1c1ec88e747b36e075a8074a8d8233091b0c98f24dd12` |

`Pilot.Exit` supplies the routing definitions and all eleven general proofs. `Pilot.BackfillExit` adds the two example definitions and six example proofs. The map pairs every declaration in the pinned source. It does not add an assumptions audit or claim machine-checked cross-language equivalence.

`Pilot.BackfillExitStatements` checks all seventeen theorem statements and both example definitions. The four results in `ExitAssumptions.v` correspond to `Core0.Exit.exitSafety`, `Core0.Exit.exitsExact`, `Core0.Exit.noIteration`, and `Core0.Exit.routeExact`.

## Dependencies

| Lean module | Rocq source | Imports |
|---|---|---|
| `Pilot.Exit` | `theories/Exit.v` | `Pilot.Safety` |
| `Pilot.BackfillExit` | `theories/Exit.v` | `Pilot.Exit`, `Pilot.BackfillCore0` |
| `Pilot.BackfillExitStatements` | `theories/Exit.v` | `Pilot.BackfillExit` |

The examples use `Pilot.Ownership.loans` and the existing `Core0.unitVal` and `Core0.intVal` constructors for values of type `Pilot.Memory.Value`.

## Declaration map

### `Core0.Exit` (34)

```text
Core0.Exit.jump -> Core0.Exit.Jump
    constructors: Fall=fall Break=brk Continue=next Return=ret
Core0.Exit.target -> Core0.Exit.Target
    constructors: Go=go LeaveLoop=leaveLoop LeaveFn=leaveFn
Core0.Exit.boundary -> Core0.Exit.Boundary
    constructors: Block=block Iter=iter
Core0.Exit.region -> Core0.Exit.Region
    constructors: Region=mk
    fields: kind=kind held=held actions=actions
Core0.Exit.stack -> Core0.Exit.Stack
Core0.Exit.live -> Core0.Exit.liveLoans
Core0.Exit.catches -> Core0.Exit.catches
Core0.Exit.split_exit -> Core0.Exit.splitExit
Core0.Exit.exits -> Core0.Exit.Exits
    constructors: AtFunction=atFn AtHandler=atHandler Past=past
Core0.Exit.split_exact -> Core0.Exit.splitExact
Core0.Exit.jobs -> Core0.Exit.Jobs
Core0.Exit.drain -> Core0.Exit.drain
Core0.Exit.route -> Core0.Exit.route
Core0.Exit.partition -> Core0.Exit.partition
Core0.Exit.drained_once -> Core0.Exit.drainedOnce
Core0.Exit.live_append -> Core0.Exit.liveAppend
Core0.Exit.retains -> Core0.Exit.retains
Core0.Exit.exit_safety -> Core0.Exit.exitSafety
Core0.Exit.nearest -> Core0.Exit.nearest
Core0.Exit.no_iteration -> Core0.Exit.noIteration
Core0.Exit.destination -> Core0.Exit.destination
Core0.Exit.routing -> Core0.Exit.routing
Core0.Exit.exits_exact -> Core0.Exit.exitsExact
Core0.Exit.annotate -> Core0.Exit.annotate
Core0.Exit.annotated -> Core0.Exit.annotated
Core0.Exit.route_exact -> Core0.Exit.routeExact
Core0.Exit.Examples.loan -> Core0.Exit.Examples.loan
Core0.Exit.Examples.frames -> Core0.Exit.Examples.frames
Core0.Exit.Examples.returned -> Core0.Exit.Examples.returned
Core0.Exit.Examples.broken -> Core0.Exit.Examples.broken
Core0.Exit.Examples.continued -> Core0.Exit.Examples.continued
Core0.Exit.Examples.normal -> Core0.Exit.Examples.normal
Core0.Exit.Examples.stray -> Core0.Exit.Examples.stray
Core0.Exit.fall_iteration -> Core0.Exit.fallIteration
```

## Notes

Lean writes Rocq's `drain saved out keep` as `drain saved keep out` and `flat_map actions out` as `out.bind Region.actions`. `noIteration` expresses `Forall` by quantifying over every member of the stack. `routeExact` uses `Option.map` for the match on the destination.

The examples check the complete job lists, retained loans and destinations by reduction. `stray` rejects a continue without an iteration. `fallIteration` checks that fall-through uses the supplied program counter even at an iteration boundary.

`coverage_links.py` checks the source pin, declaration names and kinds, constructors, fields, reverse classification and imported replay roots. The Lean build checks the translated terms and theorem statements.

Rocq's region API accepts `@region True`, so its action domain includes the
proposition `True`. Lean's `Region (A : Type u)` accepts `Prop` and types in
`Type`, but not the proposition `True` as an argument. The affected Lean
translations are narrower, and full equivalence is blocked until the Lean
interface can represent the Rocq domain, including `True`.

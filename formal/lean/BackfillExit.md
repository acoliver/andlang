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
| `Pilot.BackfillExitSort` | `theories/Exit.v`, Section Route | `Pilot.BackfillExitStatements` |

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

## Proof actions

Rocq accepts `@region True`. An action in that region is a proof of `True`.
Lean's `Core0.Exit.Region Prop` instead stores propositions such as `True`
and `False`. The direct `Type u` interface still serves ordinary callers.

[The lifted interface](Pilot/BackfillExitSort.lean) takes `A : Sort u`.
`Core0.Exit.Lifted.Region A`, `Stack A` and `Jobs A` use the existing types
at `PLift A` because Lean's `List` and `Prod` require a type. An action
`a : A` enters a frame as `PLift.up a` and leaves as the second component
of a job. Its `down` projection recovers `a`. No inhabitant of `A` is
required to build an empty frame.

The eleven general theorems above have the same names under
`Core0.Exit.Lifted`. They use the original `splitExit`, `drain`, `route`
and `annotate`. Both `retains` and `exitSafety` quantify over `a : A`.
`drainedOnce` compares the full lists, including repeated actions.

`proofRoutes` checks the jobs, loans and destinations for continue, break,
return and fall-through on a nested stack. `noHandler` checks stray loop
jumps and a frame over `False`. Since proofs of a proposition are equal in
Lean, `ordinaryReturn` uses three distinct actions from `Examples.frames`
to check their order.

The focused replay over `Pilot.Safety` checked the 17 original Exit roots,
the 14 lifted roots and the Deferred and Destruction safety results. The
Exit roots used only `propext` and `Quot.sound`. The declaration map still
names the direct interface. It does not certify equivalence with Rocq.

# Generator exploration and completeness (#268)

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Generate.v` | `0e66194fd4f3047a6be44259e54f1470dc5ce3f1` | `f23a2c2fe797991533f608425131f45cd3f6663bb7718d49f0c5f0ad95a54fbc` |
| `formal/theories/GenerateAssumptions.v` | `46d0ab04bbf036ca7ece8603f4b31d23a8d43e52` | `656c11ada20289dc77a3bd538866ecf7dd113ed66c5f4db2f371d64ab4af88f1` |

`Pilot.Generate` explores successful transfers. Validation still reads the
original graph. Every discovered row belongs to any certificate that contains
the initial rows. A rejected table therefore rules out even propositional
invariants. The bound counts words over the graph's names and origins, including
repetitions. Every fresh successor consumes one more position in this finite
list. Exploration itself only inspects reachable rows.

Lean-only declaration `Generate.NoDup` expresses list distinctness by requiring
each head to be absent from the tail and the tail to be distinct.

`Pilot.GenerateStatements` checks the 28 theorem types, including the nine
examples, against separately stated contracts. `Replay.lean` lists all 28
roots. The four `port.py` audit leaves correspond to the four proofs bundled
as a conjunction in `Generate.auditClaims`. These pairs record manual
translations. Replay checks the Lean proofs but does not establish equivalence
between provers.

## Alphabets that contain proofs

Rocq accepts `True` as the alphabet type in [`words` and `in_words`](../theories/Generate.v#L195-L206).
For example, `@in_words True` proves that `[I; I]` belongs to
`@words True [I] 2`. The same proof can fill both positions.

Lean's [`words` and `inWords`](Pilot/Generate.lean#L345-L363) take `A : Sort u`.
Lean lists require a type, so each letter `x : A` occupies one position as
`PLift.up x`. The inclusion premise still quantifies over `x : A`. Every
stored letter `y` comes from `y.down` since `PLift.up y.down = y` by
reflexivity. This representation needs no inhabitant or equality test for `A`.

The [independent contract](Pilot/GenerateStatements.lean#L43-L68) states the
length bound and inclusion premise for every `Sort u`. It checks the repeated
proof with `inWords True`, two identical letters in the alphabet, and an
empty alphabet of type `False`. The `[Nat, Bool]` check covers a higher
universe separately.

Graph rows still use ordinary lists. The Lean-only declarations
`Generate.listWords` and `Generate.inListWords` adapt the lifted alphabet
and its membership proof to ordinary lists. The contract checks both
original recursion equations for arbitrary lists, including result order.
These helpers add no historical declarations.

## Declaration map

### `Core0.Generate` (48)

```text
Core0.Generate.next_row -> Generate.nextRow
Core0.Generate.successors -> Generate.successors
Core0.Generate.frontier -> Generate.frontier
Core0.Generate.explore -> Generate.explore
Core0.Generate.answer -> Generate.Answer
  constructors: Accepted=accepted Rejected=rejected Exhausted=exhausted
Core0.Generate.generate -> Generate.generate
Core0.Generate.edge_step -> Generate.edgeStep
Core0.Generate.next_exact -> Generate.nextExact
Core0.Generate.fresh -> Generate.fresh
Core0.Generate.saturated -> Generate.saturated
Core0.Generate.models -> Generate.models
Core0.Generate.inside -> Generate.inside
Core0.Generate.forward -> Generate.forward
Core0.Generate.least -> Generate.least
Core0.Generate.generated -> Generate.generated
Core0.Generate.rejection -> Generate.rejection
Core0.Generate.edges -> Generate.edges
Core0.Generate.dst -> Generate.dst
Core0.Generate.literal -> Generate.literal
Core0.Generate.names -> Generate.names
Core0.Generate.origins -> Generate.origins
Core0.Generate.bounded -> Generate.bounded
Core0.Generate.forgotten -> Generate.forgotten
Core0.Generate.distinct_forget -> Generate.distinctForget
Core0.Generate.bounded_forget -> Generate.boundedForget
Core0.Generate.bounded_bind -> Generate.boundedBind
Core0.Generate.lookup_member -> Generate.lookupMember
Core0.Generate.bounded_transfer -> Generate.boundedTransfer
Core0.Generate.words -> Generate.words
Core0.Generate.in_words -> Generate.inWords
Core0.Generate.universe -> Generate.rowUniverse
Core0.Generate.bounded_row -> Generate.boundedRow
Core0.Generate.within -> Generate.within
Core0.Generate.stays -> Generate.stays
Core0.Generate.enough -> Generate.enough
Core0.Generate.bound -> Generate.bound
Core0.Generate.terminates -> Generate.terminates
Core0.Generate.complete -> Generate.complete
Core0.Generate.Tests.discovers_join_and_loop -> Generate.Tests.discoversJoinAndLoop
Core0.Generate.Tests.budget_is_unknown -> Generate.Tests.budgetIsUnknown
Core0.Generate.Tests.closed_self_loop -> Generate.Tests.closedSelfLoop
Core0.Generate.Tests.unreachable_unknown -> Generate.Tests.unreachableUnknown
Core0.Generate.Tests.reachable_unknown -> Generate.Tests.reachableUnknown
Core0.Generate.Tests.missing_node -> Generate.Tests.missingNode
Core0.Generate.Tests.failed_exit -> Generate.Tests.failedExit
Core0.Generate.Tests.bad_join -> Generate.Tests.badJoin
Core0.Generate.Tests.one_bad_arm -> Generate.Tests.oneBadArm
Core0.Generate.Tests.no_invariant -> Generate.Tests.noInvariant
```

### `Core0.GenerateAssumptions` (1)

```text
Core0.GenerateAssumptions.audited -> Generate.auditClaims
```

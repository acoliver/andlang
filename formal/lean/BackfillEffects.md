# Effects backfill (#268)

Base `a8975bf79a3a300b960ae67e142b5640afc2c364`. The pinned Rocq source has
23 declarations, all paired below with a Lean declaration. The map pairs names
and constructors. It does not establish equivalence between Rocq and Lean.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Effects.v` | `582db06a62bc357a06d6e1627f51885ab57473b7` | `d1c3f8808124579afd39de75c36532980f529c7d3cfd0c37b9ffbd68f56db34a` |

## Declaration map

### `Core0.Effects` (23)

```text
Core0.Effects.effect -> Core0.Effects.Effect
  constructors: Bad=bad Next=next ReadAtom=readAtom Write=write Retire=retire ShapeOf=shapeOf Ready=ready Reserve=reserve Push=push Pop=pop Project=project Emit=emit Panic=panic Finish=finish
Core0.Effects.trace -> Core0.Effects.Trace
Core0.Effects.outcome -> Core0.Effects.Outcome
  constructors: Wrong=wrong More=more Aborted=aborted Done=done
Core0.Effects.clear_slot -> Core0.Effects.clearSlot
Core0.Effects.clear_facts -> Core0.Effects.clearFacts
Core0.Effects.clear_sound -> Core0.Effects.clearSound
Core0.Effects.execute -> Core0.Effects.execute
Core0.Effects.checks -> Core0.Effects.checks
Core0.Effects.typed -> Core0.Effects.typed
Core0.Effects.safe -> Core0.Effects.safe
Core0.Effects.prefix_match -> Core0.Effects.prefixMatch
Core0.Effects.effect_sound -> Core0.Effects.effectSound
Core0.Effects.closed -> Core0.Effects.closed
Core0.Effects.progress_preservation -> Core0.Effects.progressPreservation
Core0.Effects.observe -> Core0.Effects.observe
Core0.Effects.all_prefixes -> Core0.Effects.allPrefixes
Core0.Effects.widen -> Core0.Effects.widen
Core0.Effects.pre -> Core0.Effects.pre
Core0.Effects.finite -> Core0.Effects.finite
Core0.Effects.finite_closed -> Core0.Effects.finiteClosed
Core0.Effects.reaches -> Core0.Effects.Reaches
  constructors: Here=here Step=step
Core0.Effects.reachable_safe -> Core0.Effects.reachableSafe
Core0.Effects.abort_source -> Core0.Effects.abortSource
```

## Semantics and restrictions

The Lean definitions are in [Pilot.BackfillEffects](Pilot/BackfillEffects.lean)
and [Pilot.BackfillEffectsProofs](Pilot/BackfillEffectsProofs.lean). The nine
Rocq proof declarations paired with theorem roots are `clear_sound`,
`prefix_match`, `effect_sound`, `progress_preservation`, `all_prefixes`,
`widen`, `finite_closed`, `reachable_safe` and `abort_source`.

The port imports the existing Core0, Core1 and Core2 definitions and soundness
results, plus `Pilot.BackfillPanics`. It models effects over a shared flat store
with a suspended-caller prefix. `execute` is independent of `checks`; the
proofs connect them through `effectSound`. Atom execution retains literal
equality as well as shape equality. `push` checks live inputs and appends
parameter slots and empty locals. `project` checks the selected return path on
the caller prefix and uses `returnScope`. A failed user hook appends its event
before aborting.

`K`, `fails`, `post`, `inv` and `decode` are parameters. `observe` terminates
on every terminal outcome, including `wrong`. Only the sufficient invariant
`finite` uses `pre`; `progressPreservation` and `reachableSafe` do not require
finite execution. The nine proof statements are also stated in
[Pilot.BackfillEffectsStatements](Pilot/BackfillEffectsStatements.lean), which
checks their signatures and implicit arguments. This signature check does not
prove cross-assistant equivalence.

`Effect` and `Outcome` accept `K : Sort u`, so continuations may be indexed by
types at higher universes or by propositions. The statement file checks both
`Effect (ULift Nat)` and `Effect Prop`, as well as `Outcome Prop`. The
proposition-valued case only permits the operations and proofs Lean's Prop
elimination rules allow; this change does not turn proposition-indexed states
into computational data or provide arbitrary elimination from `Prop` into
`Type`. The other carriers (`Value`, `Facts`, `Store`, scopes and definitions)
remain those of the existing Core0/Core1/Core2 port. Broader universe
generalization of those modules and the proposition-valued semantics of their
data are outside this Effects change.

The port is a manual translation. The declaration map checks that each listed
name and constructor exists with the expected kind, but it does not compare
semantics or proof terms. Proof assumptions are not independently established
by the map. In `CallCasesAssumptions.v`, the audited `Effects.reachable_safe`,
`Effects.all_prefixes` and `Effects.abort_source` members map to their paired
Lean roots. [CallGraph](BackfillCallGraph.md) and [CallCases](BackfillCallCases.md)
cover the other six members. That audit
source is context, not a declaration-map input: blob
`7244172c5ee716a31efb8c6ae70655b68f9d3766`, SHA-256
`7a0941b4e790c939cc99e3e154e12a13c69f89020325f489529c09a8d28c1279`.

## Verification

The Lean build of `Pilot.BackfillEffectsStatements` and `Pilot` passed with
warnings treated as errors. The nine Effects proof roots reported only
`propext` and `Quot.sound` in their combined `#print axioms` output. Replay
checks include all nine theorem roots. These checks do not establish
Rocq-to-Lean theorem equivalence.

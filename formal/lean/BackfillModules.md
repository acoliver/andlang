# Modules (#268)

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Modules.v` | `2f83c57be86069b8a7d44d643f0ddf464600266d` | `0421930b8ee9594e490a3c5780127e901b09ac0936c23896df8644e7bbad1e6c` |

`port.py` maps all eight members of `formal/theories/ModulesAssumptions.v`
(blob `4c35c3b962910a79f28501f7720c8aee118972bd`, SHA-256
`d35661fea694b2177480833a24d1d20ef1865bfde0f95e1950c4f97c0b1108d5`).

## Declaration map

### `Core0.Modules` (18)

```text
Core0.Modules.unary -> Core0.Modules.unary
Core0.Modules.invoke -> Core0.Modules.invoke
Core0.Modules.recursive -> Core0.Modules.recursive
Core0.Modules.simple -> Core0.Modules.simple
Core0.Modules.inputs -> Core0.Modules.inputs
Core0.Modules.entry_shape -> Core0.Modules.entryShape
Core0.Modules.prefix -> Core0.Modules.prefixFacts
Core0.Modules.int_form -> Core0.Modules.intForm
Core0.Modules.slot_ok -> Core0.Modules.slotOk
Core0.Modules.one_body -> Core0.Modules.oneBody
Core0.Modules.output -> Core0.Modules.output
Core0.Modules.two_sites_and_recursion -> Core0.Modules.twoSitesAndRecursion
Core0.Modules.recursive_returns -> Core0.Modules.recursiveReturns
Core0.Modules.view_domain -> Core0.Modules.viewDomain
Core0.Modules.pick -> Core0.Modules.pick
Core0.Modules.view_body -> Core0.Modules.viewBody
Core0.Modules.only_path -> Core0.Modules.onlyPath
Core0.Modules.link_view -> Core0.Modules.linkView
```

## Proof scope

`Modules.v` declares no constructors or fields. [CallGraph](BackfillCallGraph.md)
supplies the program, nodes and sinks. [Modular](BackfillLoops.md) supplies
`ResultAt` (`ByValue=byValue ByView=byView ByScoped=byScoped`). The eight
Ltac commands expand into proof steps rather than declaration pairs.

[Proofs](Pilot/BackfillModulesProofs.lean) reuse [intForm and output](Pilot/BackfillModules.lean).
The recursive body checks both test outcomes for arbitrary integer reads.
Each call resumes with any integer allowed by its signature. The 22 and 30
step segments bound local obligations, not recursion depth. The concrete
run returning 7 is separate. The view body and caller use 18 and 24 steps.
The caller checks every permitted projection using the unique selector path.

[Contracts](Pilot/BackfillModulesStatements.lean) check all 18 declarations
and the inherited `link`, `linkClosed` and `segments` audit roots. The table
records a manual translation, not a proof of cross-language equivalence.

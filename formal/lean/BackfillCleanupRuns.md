# CleanupRuns backfill (#268)

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/CleanupRuns.v` | `a7260af632752506c322a4c5230caab09b3b1cbd` | `1658338003de58b971e83acdaa069131d00327d28ae0b7b39bb797b72ec95a9d` |

## Declaration map

### `Core0.CleanupRuns` (12)

```text
Core0.CleanupRuns.run -> Core0.CleanupRuns.run
Core0.CleanupRuns.wrong_excludes_certificate -> Core0.CleanupRuns.wrongExcludesCertificate
Core0.CleanupRuns.read_first -> Core0.CleanupRuns.readFirst
Core0.CleanupRuns.write_first -> Core0.CleanupRuns.writeFirst
Core0.CleanupRuns.write_first_uncertified -> Core0.CleanupRuns.writeFirstUncertified
Core0.CleanupRuns.Loop.literal -> Core0.CleanupRuns.Loop.literal
Core0.CleanupRuns.Loop.comparison_entry -> Core0.CleanupRuns.Loop.comparisonEntry
Core0.CleanupRuns.Loop.with_result -> Core0.CleanupRuns.Loop.withResult
Core0.CleanupRuns.Loop.printed -> Core0.CleanupRuns.Loop.printed
Core0.CleanupRuns.Loop.entered -> Core0.CleanupRuns.Loop.entered
Core0.CleanupRuns.Loop.entered_uncertified -> Core0.CleanupRuns.Loop.enteredUncertified
Core0.CleanupRuns.Loop.rejected -> Core0.CleanupRuns.Loop.rejected
```

## Scope

The audit input `formal/theories/CleanupRunsAssumptions.v` is pinned by git
blob `a988c621282b382647cf9c16fc362dab854ec30b` and SHA-256
`b33ba075a17d01d0260fb9463df632b183d784371a4081777a314a6887794674`.
Its eight audited declarations map by their exact theorem roots: `Core0.CleanupRuns.wrongExcludesCertificate`,
`Core0.CleanupRuns.readFirst`, `Core0.CleanupRuns.writeFirst`,
`Core0.CleanupRuns.writeFirstUncertified`, `Core0.CleanupRuns.Loop.printed`,
`Core0.CleanupRuns.Loop.entered`,
`Core0.CleanupRuns.Loop.enteredUncertified`, and
`Core0.CleanupRuns.Loop.rejected`. The Lean table is a manual declaration
correspondence, not a proof of cross-assistant equivalence.

Lean-only declarations in the five added modules are
`Core0.CleanupRuns.emitted`, `Core0.CleanupRuns.pair`,
`Core0.CleanupRuns.update`, `Core0.CleanupRuns.release`,
`Core0.OgPairDeferOrder.g`, `Core0.OgPairDeferOrderBad.g`,
`Core0.OgClosureLoopBad.g`, `Core0.CleanupRuns.Encode.positive`,
`Core0.CleanupRuns.Encode.integer`, `Core0.CleanupRuns.Encode.magnitude`,
`Core0.CleanupRuns.Encode.succMagnitude`,
`Core0.CleanupRuns.Encode.positiveMagnitude`, `Core0.CleanupRuns.Encode.readInt`,
`Core0.CleanupRuns.Encode.readInteger`, `Core0.CleanupRuns.Encode.fields`,
`Core0.CleanupRuns.Encode.loc`, `Core0.CleanupRuns.Encode.ref`,
`Core0.CleanupRuns.Encode.permission`, `Core0.CleanupRuns.Encode.locks`,
`Core0.CleanupRuns.Encode.ty`, `Core0.CleanupRuns.Encode.value`,
`Core0.CleanupRuns.Encode.slot`, `Core0.CleanupRuns.Encode.atom`,
`Core0.CleanupRuns.Encode.passing`, `Core0.CleanupRuns.Encode.formals`,
`Core0.CleanupRuns.Encode.origins`, `Core0.CleanupRuns.Encode.result`,
`Core0.CleanupRuns.Encode.expression`, `Core0.CleanupRuns.Encode.arguments`,
`Core0.CleanupRuns.Encode.argument`, `Core0.CleanupRuns.Encode.statement`,
`Core0.CleanupRuns.Encode.tail`, `Core0.CleanupRuns.Encode.descriptor`,
`Core0.CleanupRuns.Encode.grant`, `Core0.CleanupRuns.Encode.scope`,
`Core0.CleanupRuns.Encode.sink`, `Core0.CleanupRuns.Encode.job`,
`Core0.CleanupRuns.Encode.body`, `Core0.CleanupRuns.Encode.use`,
`Core0.CleanupRuns.Encode.boundary`, `Core0.CleanupRuns.Encode.node`,
`Core0.CleanupRuns.Encode.program`, `Core0.CleanupRuns.Encode.readGraph`, `Core0.CleanupRuns.Encode.writeGraph`,
`Core0.CleanupRuns.Encode.printedGraph`, `Core0.CleanupRuns.Encode.patchedGraph`,
`Core0.OgClosureLoopBad.ifc`, `Core0.OgClosureLoopBad.own`,
`Core0.OgClosureLoopBad.ph`, `Core0.OgClosureLoopBad.start`,
`Core0.OgClosureLoopBad.result`, `Core0.OgClosureLoopBad.after`,
`Core0.OgClosureLoopBad.evidence`,
`Core0.OgClosureLoopBad.mainRows`,
`Core0.OgClosureLoopBad.validatorInputs`.

The full encoder maps every `CallGraph.Program` component, including all PCs
and receive slots; `readGraph`, `writeGraph`, `printedGraph`, and `patchedGraph`
prove direct equality to the extracted Rocq graphs. `validatorInputs` proves
equality of every supplied GraphIndex input. `Loop.rejected` reduces the
extracted `Machine.r_validate10` on the encoded graph for every integer.
Execution results come from the Lean graph semantics; rejection of
certification for wrong executions uses `graphSafety`. The historical machine
observations remain separate replay roots, not audited Rocq-to-Lean mappings:
`Machine.test_CleanupRuns_read_first_0`,
`Machine.test_CleanupRuns_write_first_0`,
`Machine.test_CleanupRuns_Loop_printed_0`, `CleanupRuns.printed`,
`CleanupRuns.entered`, and `CleanupRuns.rejected`.

No claim is made for a new GraphApply port, general equivalence, source
lowering, String contents, or the fixtures' validate11 verdicts.

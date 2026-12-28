# Graph proof support and ownership MIR locations (#268)

At `e4fb87e982c1bce97f97c6607228ff0be5132973`, all ten theorems support Lean proofs or tests. They add no historical pairs. [GraphSupport.lean](GraphSupport.lean) checks each theorem by environment name, module, type and exact transitive assumptions. Its examples stay outside `Pilot`.

## Which direction does equality go?

The [GraphRegion lemmas](../theories/GraphRegion.v#L14) derive equality from a successful comparison. The [private proofs](Pilot/BackfillGraphRegionStatements.lean#L25) show that a value compares equal to itself. Their environment names start with `_private.Pilot.BackfillGraphRegionStatements.0.Core0.GraphRegion.Statements.`. The table gives the suffix and direct named users in this group. Each also has an [anonymous type check](Pilot/BackfillGraphRegionStatements.lean#L52). P means `propext` and Q means `Quot.sound`.

| Proof | Domain | Direct named users | Assumptions |
|---|---|---|---|
| `listEqbRefl` | `List A`, given reflexivity of the element test, `A : Type u` | path, chain, level | P |
| `fieldEqbRefl` | `field` | path | none |
| `pathEqbRefl` | `path` | source | P |
| `srcEqbRefl` | `Source` | mode/source, chain, level | P, Q |
| `msEqbRefl` | `mode × Source` | level | P, Q |
| `chainEqbRefl` | `Chain` | level | P, Q |
| `boundaryEqbRefl` | `Core0.Exit.Boundary` | level | P, Q |
| `levelEqbRefl` | `Level` | none | P, Q |

The list and level proofs also establish the anonymous level-list example. The [historical map](BackfillGraphRegion.md#L16) already accounts for the forward implications.

[Core0.GraphCheck.Statements.factEqBReflexive](Pilot/BackfillGraphCheckStatements.lean#L45) is public statement support. It proves `∀ a : Fact, factEqB a a = true` using P. Two examples use it for the reverse implications on facts and lists. [GraphCheck.fact_eqb_spec](../theories/GraphCheck.v#L332) goes the other way and [maps to factEqBSpec](BackfillGraphCheck.md#L50).

[Core0.GraphNested.evalCall](Pilot/BackfillGraphNested.lean#L91) is a public unfolding equation with assumptions P and Q. Reservation sees `args.map plain`. Evaluation sees `args` under `L :: Ss`. The continuation checks readiness again on the resulting facts before calling `K`. Missing functions, non-owned returns and failed reservation yield false. [GraphNested.v](../theories/GraphNested.v#L115) defines this branch in `eval_ok`; the [map](BackfillGraphNested.md#L81) already lists the equation as Lean-only.

[frame4Stable](Pilot/BackfillGraphNestedFrame.lean#L97) rewrites with it. [NestedLoans](Pilot/BackfillNestedLoans.lean#L50) uses it in `reachesContinuation` (compiled body `._unary`), `checkedDescendant`, `descendantCompatible`, `ThreeSlots.noTable`, `ThreeSlots.disjointOperand` twice and `ThreeSlots.accepted`. Four [anonymous cases](Pilot/BackfillGraphNestedStatements.lean#L83) check failed calls. Anonymous examples are source uses, not additional named proof roots.

## How to tell the two location modes apart

The [ownership generator](transfer/ownership_mir.py) invokes `oc` and compiles its Rocq graphs. [suite.render](transfer/suite.py#L129) uses the [mode-9 template](transfer/ElementLocation.lean.inc) unless `current_locations=True`. Both predicates must use `r_node11_ok` for ownership MIR. They take exactly arguments 0, 2, 3 and 4 of `validate11` (graph, owner function, placeholders and evidence), then the function index and PCs. `onlyAt2` needs a failed row at each PC. Both tests require all other PCs to pass.

Mode 9 also returned true at every expected rejection in the [manifest](transfer/ownership_mir_cases.json). [Mode11.lean.inc](Mode11.lean.inc) adds a separate scoped `Hand` row based on [the handoff example](Pilot/BackfillGraphHandoffControls.lean#L10). The [mode-11 rule](../theories/GraphHandoff.v#L129) accepts that row. Mode 9 adds a failure at PC 0, so neither location test can pass with the same designated PCs. This row is a constructed control, not a compiler export.

For the real single-PC case, `trail_bad` fails at function 2, PC 19. Swapping in just the graph or evidence from `trail_good` makes that assertion false. `pt_or_borrow_bad` needs function 3, PCs 24 and 37. The other pairs are `f_or_moved_eaten_twice` (3, 23 and 32) and `defer_jump_move_cont_bad` (1, 30 and 25). The [six pins](Mode11.tsv) include the scoped-use rejection at function 1, PC 27. Preserve selection and extraction order, since the renderer numbers operands within a group.

## Reproduce the focused checks

Verify [GraphSupport.sha256](GraphSupport.sha256) from `formal/lean`. Use [Lean 4.10.0](lean-toolchain) with the four imported modules built. Elaborate `GraphSupport.lean` with warnings as errors. For the fixture checks, use [the self-hosted compiler](../../tools/bootstrap) with the checkout's `std` and `runtime`, compiled `Core0` theories and Rocq JSON extraction.

In an empty scratch directory, put `formal/lean` and `formal/lean/transfer` on the Python import path. With `python3 -B`, set the recursion limit to 20000 and call `expected, locations = ownership_mir.generate(compiler, mode11.FOCUS)` with an absolute compiler path. Call `suite.render('trial.json', locations, current_locations=True)` there. Compare `Engine.lean` byte for byte with [Pilot/Validator.lean](Pilot/Validator.lean) and build `Engine.olean` there. Write the string returned by `mode11.controls(Path.cwd())` to `Control.lean`. Elaborate it with that directory on `LEAN_PATH`. Use `-M1536 -j1 -DwarningAsError=true -s65536` for direct Lean runs.

[mode11.py](mode11.py) verifies the six sets of bytes before combining the first three modules. It accepts the renderer output or the same output with the exact [isolated verdict line](transfer/check.py#L159). For each rejection, `check_render(case, text)` checks the generated calls against the manifest. Run each generated module and [replay its roots](transfer/ReplayElement.lean) separately for verdict evidence. A text match alone does not check a proof.

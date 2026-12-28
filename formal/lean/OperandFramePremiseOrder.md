# OperandFrame induction principles

[OperandFrame.v, lines 61–62](../theories/OperandFrame.v#L61-L62) asks Rocq to generate `expr_frame_ind` and `args_frame_ind` together. `operands_preserve` uses the second principle. At `67d4df446fb257346bec6f5e34a4fadf25c2a410`, the source has 5430 bytes, Git blob `358b70ccb1b1e6cb684b1d235e23e62134b7d8d1` and SHA-256 `cacb865771739a6294662a49b7797f0df305d4616c30a7a2345b00f4d74338c2`.

[The Lean module](Pilot/BackfillOperandFrameSchemes.lean) fixes the table `T` and layout `I`. Both principles take two predicates in the same order. Each returns `Prop` and takes the derivation as its last argument. The expression principle concludes `E C P F e t G h` for `h : Core2.ExprType T I C P F e t G`. The arguments principle concludes `A C P F ps xs G h` for `h : Core2.ArgumentsType T I C P F ps xs G`. The qualification matters because `Core0.ExprType` takes loans instead of a table.

Compare the [Rocq constructors](../theories/Core2Typing.v#L32-L47) with [Lean's mutual types](Pilot/BackfillCore2Typing.lean#L42). Both principles take these five cases, in order:

| Case | Evidence in Rocq order | Conclusion |
| --- | --- | --- |
| Atom | `atomType` proof `u` | `E C P F (.atom e) t G (.atom u)` |
| Owned call | Lookup `i`, return `r`, plan `p`, arguments `a`, `A (protect C L) P F d.parameters xs G a`, then `b : inputsOk (P ++ G) C d gs` | `E C P F (.call f xs) t G (.callOwned i r p a b)` |
| Nil | No premises | `A C P F [] [] F .nil` |
| Lend | Loan mode `l`, tail `u`, then `A C P F ps xs G u` | `A C P F ((pm,t)::ps) (.lend a::xs) G (.lend l u)` |
| Take | Owned argument `o`, expression `x`, `E C P F e t G x`, tail `y`, then `A C P G ps xs H y` | `A C P F ((.byTake,t)::ps) (a::xs) H (.takeExpr o x y)` |

Lean puts the activation proof before the call hypothesis and the tail derivation before the expression hypothesis. Each wrapper swaps those two pairs. The type contracts restate the full signatures and apply the named wrappers. [Replay](Replay.lean) requires all four theorems. The stock scanner does not index the two outputs of `Scheme`. [The inventory](BackfillChildLast.md) classifies the four roots as Lean-only and adds no historical pairs. The comparison across kernels is manual.

## Reproduce the comparison

Compile the sources in `_CoqProject` order with Rocq 9.3.1 and the listed logical roots. Compile this probe with the same roots:

```coq
From Core0 Require Import OperandFrame.
Set Printing All.
Print expr_frame_ind.
Print args_frame_ind.
Print Assumptions expr_frame_ind.
Print Assumptions args_frame_ind.
```

Use Lean 4.10.0 in `formal/lean`. Verify `inputs.sha256`, run `Port.lean` with `--run`, then build the imports in dependency order with Lake, one module at a time, ending with `Pilot`. With the build library on `LEAN_PATH`, check [OperandFrameControls.lean](OperandFrameControls.lean) with `-M1536 -j1 -DwarningAsError=true` and run `Replay.lean` with `-M1536 -j1 --run`. The controls apply both principles to arbitrary motives and cases. For each principle `fail_if_success` rejects reversed motives, each adjacent case swap, the two recursor orders and a missing lend hypothesis. To see an individual error, replace the corresponding final `exact` with the rejected application, without `fail_if_success`. Restore the valid application and check again.

Use this Lean probe to inspect the proof bodies before reduction. Check the recursor names, the two swaps, the final indices and the wrapper each contract uses. Proof equality alone cannot distinguish proofs of the same proposition.

```lean
import Pilot
open Core0.OperandFrame
set_option pp.proofs true
#check @Core2.ExprType.rec
#check @Core2.ArgumentsType.rec
#print expr_frame_ind
#print args_frame_ind
#print Contracts.expr_frame_ind_type
#print Contracts.args_frame_ind_type
#print axioms expr_frame_ind
#print axioms args_frame_ind
#print axioms Contracts.expr_frame_ind_type
#print axioms Contracts.args_frame_ind_type
```

For strict linking, run `coverage_refs.py` with an output file outside `formal`. Pass that file as `--lean-refs` and the built `formal` directory as `--rocq-globs` to `port_coverage.py --verify-linked`. It checks the indexed pairs. Run `port_coverage.py --check` separately to compare the stored baseline, then `port.py --require-all` for the audit mappings.

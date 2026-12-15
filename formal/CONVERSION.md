# Lean and Z3 conversion

Only `research/lean-z3-conversion` receives this work. Upstream flows from
`main` into this branch. Keep the 0.2 compiler, release checks and Rocq
reference working unchanged. Do not publish these changes to main.

## Current evidence

Upstream tested through `7bee0080737ecc88017a9ce4596e4014524d07e0` on
2026-12-15. The delta from `d62c534` adds six graphs for computed slice
bounds and passing a returned view to another call. The rebuilt compiler
reproduced all six graphs byte for byte. Interpreter and native outputs
agreed on `og_slice_bounds` (`5 2 true 3`), `og_call_view` (`8 3`) and
`og_call_view_two` (`3`).

The comparison replays the six verdict proofs over Std in isolated Lean
environments. It pairs `OgCallViewTwo` with `OgCallViewHoldBad` explicitly
because the two programs have different names. Lean and Rocq check the
exact rejection locations below and rule out the next program point.

| Rejected graph | Frame | Program point | Conflict with a closure's mutable borrow |
| --- | ---: | ---: | --- |
| OgSliceBoundsBad | 1 | 29 | Reading `xs` to compute a bound for a slice of `ys` |
| OgCallViewBad | 2 | 24 | Lending a view of `pool` to the outer call |
| OgCallViewHoldBad | 3 | 28 | Holding the second origin `q` through the outer call |

The self-hosted compiler's `emit-c` accepted all three rejected programs.
Upstream tracks this discrepancy under [#217](https://github.com/acoliver/andlang/issues/217).
The exporter separately refused an outer result that could retain a view,
a receiver mode mismatch, an inclusive slice and a bound that mutates a
list. Each returned status 3 with no graph. The graph tracks borrowing
during bound evaluation and holds the whole slice base. These checks
do not prove numeric bounds or the behavior of a trusted library call
returning a view. This delta adds no audit commands.

The graph checks the borrow at address creation. It represents a raw pointer
as a copyable scalar and recognizes runtime functions by symbol and arity.
Their effects through pointers and the assumption that they do not call back
into the program remain trusted under [#211](https://github.com/acoliver/andlang/issues/211).
These examples do not establish general lowering correctness or equivalence
of the manual `OgRejected.only_at` translation.

| Reference | Evidence on this branch | Scope still open |
| --- | --- | --- |
| Core0 Syntax, Memory, Semantics, Typing, Soundness and Examples | Lean kernel checked the eight memory lemmas, expression evaluation, writes, continuations, progress, preservation and Core0.core0_safety. The worked examples include the positive and negative controls from issues 15 and 16. | Review the manual translation against the Rocq definitions. Core0 excludes later language extensions. |
| ContractPilot ReportAssumptions | All 12 report claims have Lean proofs over the exported programs, including the loop, the recursive boundary, the decreasing suffix and the precondition failures. The concrete suite checks 60 result statements. | The exporter and manually ported machine need a semantic correspondence argument. No source-to-LLVM result follows. |
| Solver search | The withdrawal and byte_is witnesses replay through the self-hosted interpreter. Symbolic execution checks bytes_at, its predicate and same_bytes for pattern lengths 0 through 4, with symbolic arrays and indices. A changed comparison trips the postcondition. | Bounded queries and handwritten encodings provide diagnostics only. Generalize the typed input and replay layer. |
| Ownership evidence | Lean and Rocq agreed on 227 graphs, 8,548 rows and 42,472 slot readiness checks. Lean proved and executed 104 accepting and 123 refusing validate10 verdicts plus both join controls. | The general GraphApply.validated10_certified theorem is still open in Lean. |

The recorded Lean assumptions were propext, Quot.sound and Classical.choice.
Four negative controls failed as intended. See [the Lean runbook](lean/README.md) and
[the solver runbook](z3/README.md) for the trust boundaries.

## Reproduce

The lean mode needs Lean 4.10.0 with Lake and a SHA-256 tool. It works
independently of Rocq and the compiler when ANDC is unset. The complete
comparison also uses Rocq 9.3.0, GNU Make, Python 3, z3-solver 4.14.0
(bindings and CLI) and a fresh self-hosted compiler. Use a clean checkout.
Run these commands at repository root.

```sh
python3 -B formal/port.py --mapped
python3 -B formal/port.py --pending
sh formal/verify-conversion.sh lean

# Build the current compiler from its seed in a temporary directory.
work=$(mktemp -d)
export ANDLANG_STD_DIR="$PWD/stage0/std" ANDLANG_RUNTIME_DIR="$PWD/stage0/runtime"
cc -std=c11 -O1 -fno-strict-aliasing -fwrapv -ffp-contract=off -w \
  -o "$work/seed" bootstrap/andlang.c -lm
export ANDC="$work/andlang"
"$work/seed" build --error-format=short compiler -o "$ANDC"
JOBS=4 sh formal/verify-conversion.sh all
```

The all mode checks compiler exports and observations, replay, failure controls,
solver experiments and the ownership comparison. Use solver or compare for
a focused run. Use `make -C formal check` separately for fresh Rocq
certification. Development artifacts have no certification credit.

## Work remaining

At this upstream revision the manifest contains 441 sources and 88 audit
files. There are 104 Print Assumptions commands. 34 have explicit mappings
including duplicate references to the lexer report, and 70 are still open.
Several commands check tuples containing many obligations. Count neither
aliases nor test cases as additional migrated theorems. The inventory checks
for drift in named mappings. Kernel replay separately requires the listed
Lean roots to exist. Neither procedure verifies statement equivalence.

1. Keep the existing Adequacy and Determination mappings under review.
   The solver gets no proof credit. Replay its witnesses independently.
2. Port Core1 and Core2, then work in dependency order through argument
   loans, loops, cleanup, callbacks, captures, names and the graph modules.
   Reuse the parameterized memory model. Replace simplified projections as
   full models arrive. Keep the existing negative controls.
3. Keep comparing all extracted graph inputs and verdicts. Prove
   validation implies certification, graph safety, and the target-specific
   lowering obligations the compiler lead adds. Retain the distinction
   between a tested translation and a proved one.
4. Audit all remaining manifest modules, examples and generated cases,
   including those without Print Assumptions. Finish the self-hosted export
   and solver integration without introducing a runtime dependency. Revisit
   assumptions, reproducibility, packaging and performance before any
   migration recommendation. `python3 -B formal/port.py --require-all`
   deliberately returns nonzero while any audit command lacks a mapping.
   Even zero is only one prerequisite for parity.

## Upstream synchronization

Use the exact branch above in a clean checkout. Fetch both heads and verify
the remote conversion tip before starting. If upstream is already an ancestor,
stop. Synchronization covers only new upstream changes. Merge with
the conversion tip as first parent and main as second. Check the merged
tree, preserving both histories. Do not force a ref, rebase, or resolve
a disagreement by dropping either side. Inspect conflicts before publishing.
For a GitHub tree-based update, check the proposed tree hash against the
local Git merge tree and use a non-forced update with the expected old tip.

Run `python3 -B formal/port.py --since PREVIOUS_MAIN --pending` after the
merge. Inspect new proof files, generated data, contract surfaces, and
compiler changes. Review changed sources and proofs before amending
lean/inputs.sha256. Rebuild the compiler, regenerate data with the actual
exporters and rerun the relevant checks. Record the upstream SHA tested,
new proofs, failures and open scope. Publish only to the conversion ref.
If the conversion tip moves, defer or re-evaluate the delta on the new tip.
Leave the initial migration to its active worker.

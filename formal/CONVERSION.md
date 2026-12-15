# Lean and Z3 conversion

Only `research/lean-z3-conversion` receives this work. Upstream flows from
`main` into this branch. Keep the 0.2 compiler, release checks and Rocq
reference working unchanged. Do not publish these changes to main.

## Current evidence

Last tested upstream was `cebaa8cfe3a0c31371c490829a1b9220f8ac5715`.
The branch includes both pilot histories. It now goes beyond their PRs.

| Reference | Evidence on this branch | Scope still open |
| --- | --- | --- |
| Core0 Syntax, Memory, Semantics, Typing, Soundness and Examples | Lean kernel checked the eight memory lemmas, expression evaluation, writes, continuations, progress, preservation and Core0.core0_safety. The worked examples include the positive and negative controls from issues 15 and 16. | Review the manual translation against the Rocq definitions. Core0 excludes later language extensions. |
| ContractPilot ReportAssumptions | All 12 report claims have Lean proofs over the exported programs, including the loop, the recursive boundary, the decreasing suffix and the precondition failures. The concrete suite checks 60 result statements. | The exporter and manually ported machine need a semantic correspondence argument. No source-to-LLVM result follows. |
| Solver search | The withdrawal and byte_is witnesses replay through the self-hosted interpreter. Symbolic execution checks bytes_at, its predicate and same_bytes for pattern lengths 0 through 4, with symbolic arrays and indices. A changed comparison trips the postcondition. | Bounded queries and handwritten encodings provide diagnostics only. Generalize the typed input and replay layer. |
| Ownership evidence | Lean and Rocq independently computed the same ordered PC and slot readiness projection for 177 graphs, 6,072 rows, 29,172 slots. | This comparison does not check validate10 verdicts. The simplified one-local graph proof cannot stand in for GraphApply.validated10_certified. |

Clean Linux snapshot replay took 86 seconds here. It checked 1,219 declarations
including 583 theorem constants, some generated automatically. The recorded
Lean assumptions were propext, Quot.sound and Classical.choice. Four negative
controls failed as intended. See [the Lean runbook](lean/README.md) and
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

At this upstream revision the manifest contains 391 sources and 88 audit
files. There are 104 Print Assumptions commands. 22 have explicit mappings
including duplicate references to the lexer report, and 82 are still open.
Several commands check tuples containing many obligations. Count neither
aliases nor test cases as additional migrated theorems. The inventory checks
for drift in named mappings. Kernel replay separately requires the listed
Lean roots to exist. Neither procedure verifies statement equivalence.

1. Next port Adequacy and Determination, including the finite search results,
   non-vacuity, debit, lease, caller and ordering examples. Cover every member
   of each audited tuple before mapping it. Extend the solver to replay
   counterexamples against the corresponding executable examples.
2. Port Core1 and Core2, then work in dependency order through argument
   loans, loops, cleanup, callbacks, captures, names and the graph modules.
   Reuse the parameterized memory model. Replace simplified projections as
   full models arrive. Keep the existing negative controls.
3. Derive the full typed graph inputs and validation functions from the
   same source. Compare every acceptance, refusal and control. Prove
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
continue porting outstanding work. Otherwise perform a normal merge with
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
If interrupted, resume from the remote branch and the first outstanding
obligation. Keep syncing after parity to catch new work.

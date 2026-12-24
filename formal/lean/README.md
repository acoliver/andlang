# Can Lean replace Rocq for this part of Andlang?

This is an opt-in implementation of selected obligations from the existing
Rocq development. The Lean check runs without Rocq, OCaml, external solvers
or the compiler. The optional comparisons exercise the same inputs in both
systems. Keep the current release checks in place while evaluating
[#225](https://github.com/acoliver/andlang/issues/225).

## Run from the repository root

Use a POSIX shell, sha256sum or shasum, and Lean with Lake. The tested Linux
toolchain is pinned to Lean 4.10.0 for reproducibility. With elan installed,
install it with `elan toolchain install leanprover/lean4:v4.10.0`.
There are no external Lake dependencies. Run check first in a fresh checkout.

```sh
sh formal/lean/check.sh
sh formal/lean/negative.sh

# Optional. Supply an absolute path to a working compiler, with its std
# and runtime directories configured as for the existing Python exporters.
ANDC=/absolute/path/to/andlang sh formal/lean/check.sh

# Optional. With the repository's Rocq prerequisites (tested on 9.3.0).
make -C formal check
sh formal/lean/cross.sh
sh formal/lean/trials.sh "$PWD/trial-inputs"
```

The last command requires a new directory. Keep those trial files outside
version control. For a cold Lake rebuild use `(cd formal/lean && lake clean)`
then run check again. Only check with ANDC re-exports the compiler programs
and checks interpreter observations. Snapshot mode checks sixteen pinned source
files and regenerates the three ignored Lean modules before building.
On source drift, review the constructor grammar, interpreter, claims and
proofs before updating inputs.sha256. Hashes detect change, they cannot
establish semantic equivalence.

The comparison runner also checks the new shadow ownership MIR (`oc`)
when `ANDC` is set. After building the Rocq development, run the focused
comparison with:

```sh
ANDC=/absolute/path/to/andlang python3 -B formal/lean/transfer/ownership_mir.py --jobs 4
```

The case manifest mirrors `stage0/tests/ownership_mir.rs`, including
its positive, negative and unsupported programs. A fingerprint detects
upstream fixture changes; update the manifest only after reviewing the
source, expected verdicts and conflicting operations. Repeat `--case NAME`
to replay just the cases added or changed by an upstream delta. The full
comparison still runs every case. Selected accepting cases also check
actual interpreter output. The compiler emits
the actual graph, Rocq checks its verdict, and the extracted validator
is replayed by Lean's kernel for each emitted case. Unsupported forms
must exit 3 without a graph. This is shadow-mode evidence, not a proof
of MIR construction, production admission, or language safety.

## What crossed the boundary

| Input | Mechanical transfer | Evidence and remaining work |
| --- | --- | --- |
| theories/Syntax.v | Port.lean checks the tracked Pilot/Loans.lean against its rewrite of 14 selected declarations, including path overlap, intent, access and loan resolution | Ownership.lean reproves the prefix criterion, symmetry, shared and exclusive loan cases, conflict and sibling behavior. Memory.lean and Core.lean implement the typed store and runtime relation. |
| pilot/ByteIsCore.v, SameBytesCore.v, BytesAtCore.v | Five compiler-exported code objects, 56 blocks including both contract helpers, become Pilot/Generated.lean | Machine.lean is a manual port of the executable fragment in Fragment.v. Lexer.lean and Recursive.lean reason directly about generated code. No source-to-Core or machine equivalence theorem. |
| pilot/ObservedCalls.v | 60 result statements for 20 calls become Lean theorems checked by reduction | Covers both result predicates as well as bodies. Entry-count observations are excluded. The bytes_at loop is proved separately in Body.lean and Entry.lean. |
| Ownership graph fixtures | Cross.lean reads constructor trees. Rocq separately evaluates ready_treeb over evidence and main rows. The script diffs ordered PC and slot readiness lists. | At cebaa8cf, 177 graphs, 6,072 rows and 29,172 slot checks agreed. Only readiness is compared. For full validate10 verdicts see the [Rocq extraction experiment](https://github.com/acoliver/andlang/pull/230). |

Port.lean accepts a restricted grammar and checks inventories. It consumes
Rocq data and statements, never tactic scripts or unchecked proof terms.
It skips explicit Prop declarations in the code exports. The proofs of
general results are written in Lean. Review the translated statements as
well as the proofs. An incorrect translator could change the question.
A future shared typed exporter could remove much of the syntax dependence.
Evaluate [Babel-formal](https://github.com/LLM4Rocq/babel-formal) separately
on proof repair before taking on another dependency.

## What is proved

* For all lists of natural numbers, indices, sought values, contract modes
  and fuel, byte_is either times out or returns the exact lookup comparison.
  Nine units suffice for the body and three for the predicate. Every return
  satisfies the predicate, and any two accepted results agree, even across
  different fuel and mode choices. This includes the out-of-bounds case.
* Recursive.lean proves the three parts of SameBytesSpec.full_correct
  for the actual same_bytes program. For a valid source window, a cursor
  no greater than the pattern length and a source length below 2^64,
  all execution budgets in either mode give a timeout or the exact
  remaining-suffix comparison. A depth budget of
  `15 * (remaining_bytes + 1)` suffices. Any true return means the
  remaining source slice and pattern suffix agree, and conversely on return.
  The proof is by induction on remaining length. A recursive call uses
  eleven blocks with contract checks or five without. With checks enabled,
  an invalid window or cursor trips the precondition by fifteen blocks.
  A separate mutation skips the second byte of a two-byte pattern, turning
  a mismatch into a false match. This models the depth budget in Fragment.v,
  with no claim about instruction counts or LLVM performance.
* Boundary.lean proves the observable cases at the first recursive call
  and a decreasing measure for the remaining suffix. Window.lean links
  the generated postcondition to same_bytes, proves it is exact and rules
  out conflicting accepted results. Body.lean proves the outer loop by
  induction on remaining bytes with a suffix invariant. Entry.lean covers
  both modes, all budgets, precondition failure and the original bound
  of 24 + 4 times the pattern length + 15 times (length + 1). The proof
  uses a source length below 2^64 and an in-range sum of start and pattern
  length, equivalent to the original guard for valid lengths.
* Memory.lean implements all eight memory lemmas on trees parameterized by
  the cell representation. Core.lean defines executable Core0 steps, the
  expression and statement typing judgments and typed continuations.
  Safety.lean derives progress and preservation and proves Core0.core0_safety
  for every reachable state from a well-typed initial configuration.
  Examples.lean checks assignment through a view, branch scope, snapshots,
  partial moves, exclusive and shared loans, and a loop guard. This result
  is for the small Core0 language. The full CallGraph theorem is separate.
* Move.lean proves a successful partial move blocks immediate reuse and
  preserves disjoint fields. Graph.lean connects validation to an independent
  step relation. For arbitrary tables and reachable states, acceptance implies
  coverage and either an exit or a step. No table can certify the double
  move example. There is one local, fixed ambient loans, branches, moves and
  stops. Cycles are allowed. Calls, cleanup, dynamic loans and the complete
  graph validator are outside this theorem.
* Contracts.lean uses Std, decide and omega for guarded 64-bit addition,
  bounds, mathematical integer withdrawal and a pending-job join projection.
  A positive fee creates distinct outcomes satisfying the weak predicate.
  This argument does not model every signed machine operation. The separate
  [Z3 experiment](https://github.com/acoliver/andlang/pull/229) searches
  for concrete counterexamples and replays them through Andlang.
* Controls.lean changes the guard, result and contract, and exercises a
  missing link, empty window, short fuel and overflow with checks on and off.
  negative.sh requires failure on an unknown operation, dropped observation,
  false expected result and unrelated local axiom.

## Replay and trust

Replay.lean loads a fresh Std, collects safe, nonpartial declarations in
the pilot delta and replays them through Lean's own kernel. It checks named
roots, rejects local axioms and checks transitive assumptions over all the
theorems. This uses the same kernel implementation. Std, the kernel and
toolchain remain trusted. The permitted assumptions are propext, Quot.sound
and Classical.choice. Review that difference against Rocq policy. Reject
new assumptions, including sorryAx. Recheck the replay API and run the
failure controls when upgrading the pin.

On cebaa8cf, the Linux replay checked 1,219 declarations including 583
theorem constants (many are automatically generated). The three allowed
assumptions were observed. The fresh exports and interpreter observations
matched. These are counts inside Lean, not counts of migrated Rocq proofs.

## Paired Qwen 4 35B A3B trial

trials.sh creates two matching statement pairs, path_overlap_prefix and
overlaps_prefix, from the actual sources. It compiles four reference files
as positive controls. No model is invoked. For a fresh attempt expose only
one .in file per isolated workspace. Ask for tactics to complete the final
proof. Append the Rocq body between Proof. and Qed. or append the indented
Lean proof after the existing by and close the namespace. Keep statements
and checkers read-only. Review any generated code before running it.
For a port attempt also provide the counterpart's complete proof. Score
these tracks separately.

Use the same model digest, quantization, prompt, token and wall-clock limits,
tool access and hardware, randomized arm order and at least three seeds.
Require statement review, kernel acceptance and assumptions review. Count
timeouts and failed proofs. Record repairs, tokens and prover time separately.
These two tasks calibrate the harness. Before recommending a switch, extend
to full graph validation, the lexer loop, call and cleanup behavior, LLVM
semantics and a lock invariant under the conditions in #225. Prefer Std,
deriving, simp and arithmetic automation first. Keep a single source of
compiler data and retire the experimental duplicate if the port stalls.

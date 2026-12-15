# Moving the self-hosted compiler to the proved ownership rules

Proposed implementation sequence for [v0.2 (a)6–7 and gate 3](../roadmap/v0.2-plan.md).
Start the replacement checker after the gate 1 validator proof replays
for the agreed graph. The existing live-borrow pass remains in force
until cutover. Leave Rust stage0 on its bootstrap rules.

## Keep one admission point

In [check_main.and](../../compiler/src/check_main.and), `owned` calls
`flowed` and then `borrow_checked`. Put the new decision in `owned`,
after elaboration and before any live-function pruning. Keep its result
contract so every consumer sees the same main function or the same failure.

| Consumer | Path to exercise |
|---|---|
| Source and tooling | `check_command`, including `--test` and `--fix`, and [facts_command](../../compiler/src/facts.and). Recheck rewritten sources from scratch. |
| Native output | `compile_c` for single-unit emission and `build_c` for builds, split emission, run and native tests. Include library builds. |
| Core and interpretation | [interp_command](../../compiler/src/interp_main.and) for both commands. Include the test listing and each interpreter test worker. |

The `ir` and `flow` dumps expose earlier stages. Keep those useful for
debugging. No consumer may treat a dump as ownership approval. The
interpreter currently lowers its executable Core **after** admission.
Calling the interpreter from `owned` would introduce a cycle. Factor out
the elaborated operations and their source mapping needed before
admission. Keep execution and emission downstream.

## First implementation change after gate 1

1. Separate body elaboration from the loop calling `flow_fn` in `flowed`.
   Keep old move annotations and drop information available to the
   backends. Run the candidate from the same elaborated bodies, with
   independent analysis state. A failed old move check must not prevent
   measuring the candidate on a well-typed input. Compare separate builds
   if the old pass mutates shared bodies.
2. Build one graph per function and link descriptors before validating
   calls. Preserve expression order, projection paths, moves, capture
   layouts, cleanup on every exit and loop back edges. Carry
   [check-site identities](contract-pilot.md) and spans through expansion.
   Account for templates, instances, closures, tests and library bodies.
   The current [borrow_fn](../../compiler/src/borrow.and) skips instances.
   Reuse a template result only when it covers those instantiations.
3. Compute initialization and loans together. Derive move and destruction
   flags from those facts and compare them with the backend inputs before
   retiring old annotations. Preserve the return-origin and escape checks
   that precede `check_live_borrows`. The acyclic
   [borrow plan](../../compiler/src/borrow_cfg.and) summarizes loops.
   [Use notes](../../compiler/src/borrow_evidence.and) help diagnostics.
   Neither supplies the required invariant.
4. Submit the graph, independently determined entry and postcondition,
   and the proposed rows to the gate 1 validator. Replaying the theorem
   on examples alone does not check a compiler run. Use the proved
   computation or establish correspondence of its executable realization.
   Keep the first conflicting source operation, related site and spec rule
   for diagnostics. Do not label missing evidence as a user loan error.

A useful first end-to-end test is the call in
[the argument pair](../../formal/cases/ownership/argument.bad.and).
Verify that the earlier loan is still present at the nested write and
that the sequenced neighbor passes. Then add an unrelated trailing owned
argument. It cannot erase the earlier loan. Inspect the graph as well as
the result. A missing write can make even a correct validator accept.
[CoreBridge.source_safety](../../formal/theories/CoreBridge.v) applies
only where its lowering succeeds. Track any remaining source-to-graph
assumptions explicitly.

## Decisions for the candidate (2026-12-14)

Gate 1 closed on [`validated10_certified`](../../formal/theories/GraphApply.v).
These choices fix the shape of the candidate.

- **One transfer, two uses.** Release points are graph nodes (`Borrow`,
  `EndChild`, region exits) chosen by lowering, so last-use inference
  happens when the graph is built. The row check of `validate10` is
  closure of the table under a symbolic transfer. Port that transfer to
  Andlang once, following the Rocq slices and names. A worklist over it
  from the requested entry rows yields the table, keeping states that
  differ as alternatives. The same boolean row check then rechecks the
  finished table, and only that check admits. Grants, view plans,
  private names and callback interfaces are the inputs the transfer cannot
  derive. The builder supplies them, and the check verifies them.
- **Tie to Rocq by oracle.** The port is a hand translation and not a
  proof. A command exports a graph, request and table as a Rocq file whose
  `Example` asserts `validate10 ... = true`. CI compiles those files for
  the ownership pairs, the challenge cases and a fixed sample of compiler
  functions, and for altered tables that must be rejected. Disagreement
  in either direction is a defect. The release claim is "rules proved,
  checker tested" until the port itself is mechanically related.
- **Computed indices.** First try to lower a collection projection to a
  child loan through `Via`, which the validator already checks, keeping
  the index expression's effects and the bounds exit. `FnBuilder.here`
  is the deciding case. If that cannot express it, add an explicit
  conversion to an unsigned index with the existing bounds panic and its
  own acceptance-implies-`certified` proof. Raw negative input stays
  malformed either way.
- **Evidence layout.** Rows are `row8`: PC, slot facts, levels with
  pending jobs, and private names. Callback evidence is the receiver
  interface, the application-site map and the stand-in descriptors
  (`ifc`, `own`, `ph`). [ownership-evidence.md](ownership-evidence.md)
  still describes the `validate3` prototype and is superseded on layout.
- **Lowering abstractions.** `andlang og` gives the graph's verdict only.
  Move checking still runs separately, and parent initialisation (E0505,
  E0510) stays there. An operator, a built-in, or a call of a concrete
  library function becomes a stand-in with the operation's signature.
  This trusts the library to keep its signatures, and the library is
  checked separately. `String` is an opaque integer leaf. A `str` local
  is a private name: `s.as_str()` watches `s`, a literal watches a slot
  of its own that is never written, a copy aliases, and a read touches.
  Liveness only decides where each name ends. A misplaced end can reject
  a program but never admit one. A literal lent to a borrowed parameter
  gets a temporary slot. A computed value lent to a borrowed parameter,
  or a call followed by a lent operand, keeps source order. Its earlier
  shared lends are held as child loans (`Borrow`). The value is computed
  into a temporary under them, and the loans end after the node. This is
  done only at a node's top, after no `mut`, moved or computed owned
  argument (literals are allowed). Child loans are opened only where no
  parameter is borrowed, because a child loan would shift a borrowed
  parameter's index. `match`
  on integers and `bool`s tests each literal arm in turn, and its last
  arm stands on the checked match's exhaustiveness. A tuple is shaped
  like a struct. An enum is its tag together with every variant's
  payload: a sum kept as a product, so writing the whole value meets a
  loan of any payload. A variant pattern of a place is tested by a
  stand-in that reads the place. A plain binding copies an integer or
  `bool` into a slot of its own ([pat.bind]). Otherwise it borrows: one
  shared name per leaf of the bound part, read by printing its fields,
  and ended after its last use or at the end of the arm. `for` over a range
  keeps its bound in a temporary. Unsupported forms exit 3 with their
  name.

## Compare without granting permission

Build two executables from the same revision, one with each decision
path. Keep the candidate internal to the comparison until ready. Use the
same sources, feature choices and target with separate build caches.
Run both on **check-only** inputs first. Report the rule and primary
location alongside each decision. Compare positive behavior only on
known legal programs.

| Old | Candidate | Disposition |
|---|---|---|
| Accept | Accept with validated evidence | Check the legal result. Shared acceptance of a known negative is a defect. |
| Accept | Ownership conflict | Minimize and classify the newly rejected case. Fix a real violation or document the conservative rejection and its justification. |
| Reject | Accept with validated evidence | Check the disputed operation, the lowering and the spec before allowing any relaxation. Keep a regression for the decision. |
| Reject | Ownership conflict | Compare the actual rule and site. Rejection for an unrelated error fails the test. |
| Either | Unsupported, missing rows, validator failure, exhausted analysis or crash | Record separately and block admission by the candidate. No retry with weaker rules. |

## Cutover and rollback

From the repository root run these commands against each build, using
`candidate` for the path to that executable. The paired runner executes
only legal neighbors. Retain the versioned ownership fixtures too.

```sh
"$candidate" check --error-format=short compiler
"$candidate" check --test --error-format=short compiler
python3 formal/cases/ownership/check.py "$candidate" --positive interp
python3 formal/cases/ownership/check.py "$candidate" --positive run
```

Require the [known failures outside the 22 pairs](../../formal/cases/ownership/README.md#coverage-beyond-the-22-pairs)
to be caught with their legal neighbors accepted. Exercise the milestone's
branch, loop, pattern, capture, defer, partial move and receiver cases.
Run compiler and standard library conformance and the existing
[bootstrap comparison](../../.github/workflows/stage0.yml) through the
candidate. Fix violations in those sources without exemptions. Confirm
the compiler it builds performs the same checks on itself.

Switch `owned` once, across all consumers. Remove the old admission path
and any comparison switch. Preserve existing diagnostic and unsupported
statuses, and stop before execution or output on failure. Invalidate
cached decisions across checker changes. If a regression forces a
rollback, revert the cutover as a unit and reopen gate 3. Never ship a
per-program escape to the old checker.

Report the claim at the level actually supported. With tested
correspondence alone the [roadmap](../roadmap/v0.2-plan.md) calls it
“rules proved, checker tested.” The [graph theorem](../../formal/theories/CallGraph.v)
alone does not verify the compiler.

## Find the first lowering blocker in every body

Run the diagnostic command from the repository root on a self-hosted build.

```sh
./andlang og-census --error-format=short compiler > /tmp/og.tsv
./andlang og-census --error-format=short --test compiler > /tmp/og-test.tsv
```

Read the tab-separated `count` rows in descending frequency. Each gives
the count, source group (user or std), graph membership and status. Find
examples in the `body` rows by group, membership, function index, file,
IR name and status. Require exit zero and a final `total` row. If
elaboration fails the census cannot run.

Each concrete body gets a fresh lowering context with the program's call
indices. Only the first refusal per body is visible. A nested field type
can dominate many unrelated functions. Rerun after each change. A
`lowered` body still needs linking, evidence and validation. No graph is
admitted by this command. `outside` includes prelude bodies probed in
isolation. The census probes generic instances numbered by the graph
like other concrete bodies. Templates, instances outside the graph and
declarations without bodies get separate counts. Library coverage is
limited to the prelude and modules loaded by the input.

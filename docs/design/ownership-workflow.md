# Gate 3 development loop

Choose one rule, check it against real callers, and leave the next contributor
a reproducible result. This is a suggested way to implement the
[ownership migration](ownership-migration.md). The [0.2 release gates](../roadmap/v0.2-plan.md)
and the [cutover checks](ownership-migration.md#cutover-and-rollback) still apply.

## Choose the next change

1. Record the base SHA and build options. Compare the same compiler sources,
   test mode and standard library before and after. Also check the edited
   compiler against itself. Track additions and removals separately, since
   changing the checker changes the population being measured.
2. Fix any lost valid program, missed conflict or unexplained change in the
   site of a rejection first. For remaining work, group unsupported operations
   by the rule that would handle them. A first refusal hides later ones.
3. Count distinct directly blocked functions and distinct callers affected
   by a missing callee. Deduplicate callers, including cycles. Use qualified
   names and concrete type arguments since function numbers move. Show a
   representative source location. Pick a common rule with a small testable
   change. Treat callers as potential gains until the rerun confirms them.

Use the compiler lead's per-function report when available. The
[census proposal](https://github.com/acoliver/andlang/pull/192) is optional.
Without a census, start with a real failing caller and search for the same
operation in its neighbors. Mark unmeasured counts as unknown.

Keep separate counts for unsupported lowering, validation passes in
isolation, confirmed conflicts, false rejections, stand-in artifacts,
exhausted budgets and unexplained failures. For example, if three callers
fail because a callee has a placeholder descriptor, implement the callee
and recheck all three before changing the callers. A placeholder or an
isolated pass never authorizes a program.

## Reproduce and implement

Write down the order of effects, which loans remain live and where each
temporary ends. Select a legal example, its closest illegal neighbor and
a nearby operation still outside the supported fragment. Use existing
examples when possible. Check the exact conflict and record the reason
for any unsupported result.

Follow the [CI rule for known bugs](../../CONTRIBUTING.md#never-require-a-known-bug-for-ci-to-pass).
A legal program needs a positive test. For example, [`rx_while`](https://github.com/acoliver/andlang/issues/247)
must be able to pass when the pilot validates an early return through a
`while` loop with a postcondition. Keep the illegal neighbor as a separate
negative test. Apply the same expectations to the Rust suites and the
pin scan.

Share a lowering rule across syntax forms when their ownership effects
agree. Match every projection explicitly in the rule so a new variant
requires a decision. For example, indexing a local and indexing a returned
reference can share type projection. The returned loan must already be
live during the first index. Keep that difference in the caller.
Check moves, conditional evaluation, early exits, cleanup and receiver
activation. Refuse cases the graph cannot represent faithfully.

## Check the edit

From the repository root, use a fresh output path for each build. Keep
baseline and candidate caches separate. With a current bootstrap compiler
in `BOOT`, this example checks two existing cases. Replace the pair for
the rule under study.

```sh
set -eu
work=$(mktemp -d)
export ANDLANG_CACHE_DIR="$work/cache"
"$BOOT" build --error-format=short compiler -o "$work/andc"
"$work/andc" check --error-format=short compiler
"$work/andc" og formal/oracle/og_head_lend.and > "$work/legal.v"
"$work/andc" og formal/oracle/og_head_lend_bad.and > "$work/conflict.v"
cmp "$work/legal.v" formal/theories/OgHeadLend.v
cmp "$work/conflict.v" formal/theories/OgHeadLendBad.v
```

An `og` exit of zero means export succeeded. Inspect the verdict inside
the graph and the rejection site. When lowering cannot produce evidence,
require exit 3, a reason and no graph. Test this safety property separately
from whether a particular legal program is supported. Never execute a
known illegal case.
Use the [paired comparison](../../tools/ownership_diff.md) for broader
coverage. A changed graph needs review before updating its checked-in
copy. For a pure optimization require identical output.

- During edits run affected examples and, for proof changes, follow the
  [incremental Rocq instructions](../../formal/development.md). Avoid
  simultaneous development and reference builds in one checkout.
- Before integration run `cargo test --test ownership_graph`, the
  [contributor checks](../../CONTRIBUTING.md#before-a-pull-request) and
  the full reference replay with `make -C formal check` for proof changes.
  Keep independent bootstrap and platform CI. Request independent review
  of rule changes with the cases and assumptions above.
- While CI runs, investigate independent blockers. Match failures to
  the tested SHA and record cancelled jobs separately from passing jobs.
  Recheck affected results after upstream changes.

## Check a projection rule across spellings

Run `cargo test --test ownership_projection -- --nocapture` with
`ANDLANG_TEST_STAGE1` set to the absolute path of the compiler under test.
Use the PR's `GITHUB_SHA` to reproduce the generated identifier. The test
only asks the compiler to check or export a graph. It never executes
generated Andlang programs.

The [generator](../../stage0/tests/ownership_projection.rs) derives the
expected result from which owner is written and when. Each fixed-array
rank gets both direct and named references. Swap the two owners and try
each index as the first conflicting write. The unrelated writes and
writes after the copy must pass. A conflict needs the expected operation,
source coordinate and rule code. The graph export must agree on the
verdict and rejection PC. The two paths share lowering, so agreement alone
cannot establish source correspondence.

The [nested-slice](https://github.com/acoliver/andlang/pull/326) and
[closure](https://github.com/acoliver/andlang/issues/217#issuecomment-8144043192)
pairs start pending. Only a pair of explicit refusals with no graph may
remain pending. Lowering either member requires both to give the expected
results. Promote each solved pair to required coverage in the same PR.
Budget exhaustion, crashes, front-end errors, a wrong site and an
accepted conflict always fail. No gain cancels a regression.

Linux PR CI also compiles the base revision of the generator against the
new compiler. On first introduction it uses the new file. Review changes
to the workflow and expectations separately from the implementation.

For a new rule, give the smallest failing input and state the invariant
for every additional projection. Identify which origin, parent grants and
cleanup actions survive on each continuing edge, and which end on an
exit. Cite the source-to-graph lemma or record the missing obligation.
Report the integrated corpus delta separately from generated cases.

## Record the result

A short commit or PR note is enough. Use the same target, tool versions,
job limit and cache conditions for performance comparisons. Separate local
build, census, graph comparison, proof replay and review time from CI wait.
Time the actual operation before optimizing it. If the same rule keeps
coming back, compare a shared translation with the existing one on the
same cases before adding another exception.

```text
Base and candidate SHA, target, input set and mode
Shared rule and duplication removed, or the ownership difference requiring a separate path
Representative caller, required verdict, observed verdict and open issues
Newly validated and lost functions, new inputs, remaining failures by cause
Local timings by phase, CI run and status, independent review findings
Next blocker and why it comes first
```

After two different families, report which steps saved time or found
defects in [#233](https://github.com/acoliver/andlang/issues/233). Drop
steps that add overhead without improving the result.

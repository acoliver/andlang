# Compare Gate 3 decisions

Build the tool from the repository root. Use matching source revisions,
targets and feature choices for the two compilers, with separate build
caches. The existing self-hosted compiler can fill both roles for the
first comparison while the graph is still behind `og`.

```sh
./andlang test --error-format=short tools/ownership_diff.and
./andlang build --error-format=short tools/ownership_diff.and -o /tmp/ownership_diff
/tmp/ownership_diff ./andlang ./andlang og
/tmp/ownership_diff ./old ./candidate check
```

The tool invokes only `check` and `og`. It scans both directories under
[the ownership cases](../formal/cases/ownership/README.md), matching
good and bad filenames. Each result gives the path, comparison, old
decision and candidate decision. The two summaries count inputs needing
review, so one pair can contribute two. Keep running the existing
manifest checker for inventory, per-case codes and legal executions.
This comparison uses the current shared E0601–E0603 family and cannot
detect deletion of both sides of a pair.

- In `og` mode, a zero exit just means the compiler printed a Rocq file.
  Read the exported verdict. A rejection with a PC is provisional until
  checked against the source operation. A refusal during elaboration
  never counts as a graph decision. Budget exhaustion, unsupported forms,
  invalid output, unexplained validation failures and child failures
  remain visible separately. Use an outer timeout for a hung compiler.
- In `check` mode, a negative needs a single ownership error on its
  marked line. Inspect changed diagnostics, lost rejections and shared
  misses. A new rejection of a marked negative is progress. Rejecting
  its legal neighbor still fails.

Exit 0 means the observed source decisions meet those expectations.
Exit 1 means review is needed, including provisional graph rejections.
Usage and malformed inventory errors exit 2. Require both summaries.
No result here grants admission or substitutes for Rocq replay.

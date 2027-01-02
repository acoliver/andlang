# Can an extracted validator serve as a development oracle?

From `formal/`, compile the manifest first with Rocq 9.3 (`make check`).
Use the same environment with OCaml 4.14, then run `sh extraction/check.sh`.
The script creates a scratch module and extracts the actual GraphApply.validate10
and all the compiler-generated Og graph requests in the manifest. It compiles
the resulting OCaml bytecode, checks the verdicts and removes all outputs.
The default extraction keeps natural numbers exact. The Stdlib mapping for
booleans lets the driver inspect the result directly.

Each call is wrapped as a function so OCaml must execute the computation.
The Rocq module checks that each expected Boolean is justified by that
fixture's verdict theorem. Two explicit branch-join controls keep both
deferred jobs and then drop one. Unexpected layouts halt the experiment.
Run only on a matching clean checkout and compiled project. Regenerate
the compiler oracles separately to check source-to-graph drift.

The output size includes the closed input graphs. It does not estimate the
size of a standalone checker. A useful next measurement would feed multiple
queries to a single process with a validated decoder and compare latency
against incremental Rocq replay. The OCaml runtime and extraction mappings
remain assumptions for that comparison.

This is an opt-in experiment for [#222](https://github.com/acoliver/andlang/issues/222).
It adds no compiler dependency and installs no runtime. Agreement on this
corpus cannot certify extraction, Andlang lowering or the hand port.

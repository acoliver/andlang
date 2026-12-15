# Shortening the edit loop

From this directory with Rocq 9.3, run `make -j4 dev` for local work.
GNU Make schedules independent modules using the dependencies from
`rocq dep -f _CoqProject`. Change the job count to fit available memory.
One make invocation per working tree. Avoid concurrent dev and check runs
in the same checkout because they share compiled modules.

The source audit still runs on every invocation. An assumptions module
must emit only closed-context results whenever it compiles. Unchanged
modules are reused based on timestamps. This target provides **no**
certification result. Use `make check` for the full forced recompilation,
assumption audits and independent kernel replay. CI still runs that command.
The smaller `make check-pilot` is also unchanged.

Run `make dev-clean` after changing installations, plugins, search paths,
branches or restoring files with unreliable timestamps. This removes the
current manifest's compiled objects and the generated dependency metadata.
Use a fresh checkout when modules were removed or renamed. The lightweight
tool stamp covers executable path, version and library location only.

## Checking the tradeoff

On a clean checkout, record time and peak memory for `make check`, then
`make dev-clean`, `make -j4 dev`, and an immediate repeat. Touch a leaf
oracle and rebuild, then touch a shared import. Inspect the ROCQ lines.
Use the same revision, toolchain and job cap. Rebuilding the dependency
file after a source edit is expected. A no-change invocation should have
no compile lines. The full check does more work than the development build.

This is a short-term experiment for [#220](https://github.com/acoliver/andlang/issues/220).
[andlang-build #80](https://github.com/acoliver/andlang-build/issues/80)
discusses content-addressed proof actions shared across worktrees.

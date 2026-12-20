# Contributing

This is what a change has to satisfy before CI passes, written mainly for
changes to the standard library and the runtime. Everything here is
checked by a test or a CI step named beside it.

For ownership checker changes, see the [Gate 3 development loop](docs/design/ownership-workflow.md)
for choosing a blocker and comparing results before the full checks.

## Two compilers read the same library

| | Rust `stage0/` | Self-hosted `compiler/` |
|---|---|---|
| Milestone it implements | v0.09 | v0.2 |
| Standard library | `stage0/std/*.and`, embedded when stage0 is built | the same files, read from disk when it runs |
| Runtime | `stage0/runtime/andlang_rt.h`, embedded | the same file, read from disk |
| Finds them | always (they are in the binary) | `ANDLANG_STD_DIR` and `ANDLANG_RUNTIME_DIR`, else `stage0/std` and `stage0/runtime` under the current directory |

So after editing a library or runtime file, rebuild stage0 (`cargo
build`) before testing with it, and run the self-hosted compiler from
the repository root or with both variables set (#26).

Both compilers must accept the library and give the same result. The
self-hosted compiler enforces rules stage0 does not: a move into a
`take` parameter must be written `take x` (E0507), inside the library
too. In `compiler/`, the self-hosted compiler's `check --fix compiler`
adds the markers.

## Changing the standard library

- **The API is specified.** `docs/spec/full/16-stdlib.md` and
  `docs/spec/core/stdlib.md` are normative, and settled questions are in
  `docs/design/decisions.md` (for example D021, `env.get`). Implementing
  what the spec says needs no decision. A new item, or a shape that
  differs from the spec, is a design decision: raise it in an issue
  first.
- **A prelude file** (compiled into every program) is listed in
  `prelude!` in `stage0/src/driver.rs` and in `STD_FILES` in
  `compiler/src/loader.and`, in the same order.
- **A module imported as `std.name`** is listed in `MODULES` in
  `stage0/src/package/bundled.rs` and in `is_bundled` in
  `compiler/src/loader.and`. A file that is in neither is not found.
- **`std.mem` and `std.ptr`** functions are known to the two checkers
  (`compiler/src/check_calls.and`, `stage0/src/check/unsafe_.rs`), not
  defined in a file. The exception is `std.mem.take_out`, which is
  written in `prelude.and` and found by its `@lang` attribute.
- **Generated files:** `primitives.and`, `tuple_cmp.and` and
  `tuple_clone_fmt_hash.and` come from `tools/gen_prelude.py`. Change
  the generator, not the files (`python3 tools/gen_prelude.py --check`).
- **Operating system access** is an `extern "C"` declaration of an
  `and_rt_*` function in the module and its definition in
  `stage0/runtime/andlang_rt.h`, for macOS and Linux. `std/fs.and` is
  the pattern: the runtime returns the system's error code and the
  module turns it into `io.Error`.
- **The compiler uses the library.** `compiler/src` calls `std.fs`,
  `std.path`, `std.env` and `std.process`, so a renamed or reshaped item
  changes `compiler/` in the same commit.
- **Size limits** (`cargo test --test size_limits`): a function in
  `stage0/std` or `compiler/` is at most 60 lines, and a file at most
  1000.

## Tests are fixtures

A fixture is a program under `tests/` with its expected behaviour in a
comment header:

```andlang
// spec: std.modules
// since: v0.09
// stdout: a/b\nsrc/main.and\n
// `path.join` puts one separator between the two parts.
import std.path

fn main() {
    println(path.join("a", "b"))
    println(path.join("src/", "main.and"))
}
```

- `// spec:` is required, and each label must be defined in
  `docs/spec/full` (`cargo test --test spec_refs`).
- `// since:` and `// until:` are milestones. stage0 runs fixtures up to
  v0.09 and the self-hosted compiler those that apply at v0.2; the two
  are compared on fixtures that apply to both.
- Run fixtures (`tests/run`): `stdout`, `stdout-file` (a file beside the
  fixture), `stderr`, `stderr-contains`, `exit`, `args`, `stdin`,
  `stdin-file`, and `command: test` to run it with `andlang test`.
- Diagnostic fixtures (`tests/compile_fail`, `tests/check`):
  `expect-error: E0401 at 23:25`, `expect-warning`, and
  `no-other-diagnostics`.

### Never require a known bug for CI to pass

Tests must assert the behaviour required by the specification. This rule
applies to fixtures, snapshots, generated expectations and CI scripts.
A fix must pass the existing test. Never require a crash, wrong result,
missed diagnostic or refusal of a legal program because the current
compiler exhibits it.

Keep the reproducer and the correct expectation. If a fix must wait,
link the open issue and run the case in a separately reported pending
set. Show the expected and actual outcomes. A known failure stays visible
and earns no pass. A correct result passes immediately. Promote the case
to required coverage when fixed. Never hide other failures behind a
skip, a blanket exception or a pending count.

Keep negative tests for invalid programs and specified safety boundaries.
Check the intended reason. Unsafe acceptance must always fail CI.

### The counts are exact

Several tests assert how many programs they covered, so that a fixture
cannot silently stop being run. A new run fixture that both compilers
accept adds one to each of these:

| File | Assertion |
|---|---|
| `stage0/tests/self_host.rs` | `whole_dumps_match(IR, n)`, `whole_dumps_match(FLOW, n)`, `whole_dumps_match(EMIT_C, n)` |
| `stage0/tests/self_host.rs` | `(same, not_ported)` "programs accepted", and `passed` "run fixtures" |
| `stage0/tests/interpreter.rs` | `same + pending` "applicable run fixtures" |
| `stage0/tests/self_host.rs` | `results.len()` "fixtures that use `andlang test`", for a fixture with `// command: test` |

and to `same` in `interpreter.rs` only if the interpreter runs it (below).
A fixture under `tests/run/contract` or `tests/run/box` that the
interpreter runs also changes the `builds_match` totals there. For other
kinds of fixture, run the tests: a failed assertion prints the number it
found.

Count coverage exactly. Never require a fixed number of bugs or pending
cases. A pending case that starts passing must leave the total number
of cases exercised unchanged.

These lines are where two branches that each add a fixture conflict.
After a rebase, take the other side's numbers and add your own again.

### The reference interpreter

`andlang interp` (self-hosted compiler only) runs a program without
compiling it, and `stage0/tests/interpreter.rs` requires the same
output, exit status and panic text as the compiled program, byte for
byte. It does not cover the whole language yet (the count in that test
says how far it has got): a program it cannot run is refused before
anything executes, with exit status 3 and `not yet ported: interpreting
...`. Report that limitation as pending under the rule above. A difference
in execution results is a failure.

## Tools are written in Andlang

No new Python file, or file in any language other than Andlang and the
Rust of stage0, without a named reason in its header: a library the tool
needs that would be onerous to write in Andlang now. The existing Python
tools are being migrated, those on the proof path first
([#100](https://github.com/acoliver/andlang/issues/100)). A replacement
lands beside the tool it replaces, with a control showing that it fails
where the old one fails, before the old one is deleted.

## Before a pull request

CI runs on every push and pull request: the compiler tests on macOS and
Linux (`.github/workflows/stage0.yml`) and the documentation checks on
Linux (`docs.yml`). From the repository root:

```sh
cargo fmt --check
cargo clippy --all-targets -- -D warnings
cargo test --test size_limits
cargo build
./target/debug/andlang check compiler            # stage0 accepts the compiler

cargo build --release
target/release/andlang build --release compiler -o /tmp/andc
/tmp/andc check --error-format=short compiler    # the compiler accepts itself
/tmp/andc fmt --check compiler/src/*.and         # required of compiler/src only

cargo test
cargo test --release --test compile_speed        # `cargo test` skips it
python3 tools/check_doc_links.py
python3 tools/gen_prelude.py --check
```

A new fixture should give its expected output three ways:
`./target/debug/andlang run F`, `/tmp/andc run --error-format=short F`
and `/tmp/andc interp --error-format=short F` (or the refusal above).
Set `ANDLANG_CACHE_DIR` when running fixtures by hand, or each run
leaves an `.andlang-cache` directory beside the source.

`compile_speed` compiles every fixture under `tests/` with an optimized
stage0, in under 10 seconds (the best of up to three passes: one pass on
a shared runner is too noisy to gate on), and requires each one to
compile or to be rejected, as its directory says. In a debug build the
test returns at once, so `cargo test` alone does not run it: a new kind
of fixture can pass everything above and fail there (#45 did).

Two tests have time limits: `interpreter_matches_compiled_run_fixtures`
stops the interpreter after 30 seconds on a fixture, and `compile_speed`
has its 10 seconds. A loaded machine could fail both with nothing wrong.
The author of #63 reported both failing on `main` itself with a load
average between 17 and 192 (the two `Map` fixtures stopped as too slow;
no compile-speed pass under 22 seconds). Later `std/map_set.and` alone
was stopped on 5 of 13 consecutive first CI attempts on Ubuntu, with no
fixture giving different output.

The interpreter test therefore runs a stopped fixture again, alone and
with the same 30 seconds, after the others have finished. It fails only
if the fixture is stopped both times. Each stop prints a line with the
wall time, the processor time the run had used, and the load:

```
tests/run/std/map_set.and: stopped after 30.0 s of wall time, having used 0:07.41 of processor time; ...
```

Little processor time against the wall time means the machine was busy.
Nearly as much means the interpreter is too slow for that program, and
that is a defect to fix, not a limit to raise. `compile_speed` has no
second run: if it fails on a busy machine, say so in the pull request
and let CI be the measurement.

Two more things CI checks that are easy to miss:

- The `bootstrap` job builds the compiler from `bootstrap/andlang.c`
  with only a C compiler. That seed is an earlier build of the compiler
  and reads today's `stage0/std`, so the library has to stay within
  what the seed accepts. [`bootstrap/README.md`](bootstrap/README.md)
  says when the file is regenerated.
- `tools/install-hooks` installs the fast checks as a pre-push hook.

`main` moves often, so rebase before asking for review. Commit subjects
name the area and say what changed (`stdlib: standard streams in
std.io and std.process.Command`); the body says why.

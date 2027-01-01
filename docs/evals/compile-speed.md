# Compile-speed suite

## Goal

G3: Go/C-class build times and small caches. Rust is the main comparison;
C (with ccache) and Go are reference points.

## Scenarios

For each test project, measure:

| Scenario | Description |
|---|---|
| `cold` | empty cache, full build (debug and release) |
| `noop` | rebuild with nothing changed |
| `body_edit` | change one function body in a leaf module |
| `body_edit_core` | change one function body in a module most others import |
| `sig_edit` | change one public function signature in that core module |
| `check_body_edit` | `check` (no codegen) after `body_edit_core` |
| `test_build` | build all tests |
| `cache_size` | size of the cache/target directory after cold debug + release + test builds |
| `edit_growth` | bytes the cache gains from each of five successive `body_edit`s, by kind (objects, linked images, debug files), settled and at peak |

## Projects

| Project | Size | Notes |
|---|---|---|
| `maturity` | all maturity programs | available from v0.03 |
| `andlang_compiler` | the self-hosted compiler | from v0.1 |
| `synthetic_N` | generated packages with N modules, M functions each, a dependency DAG and generic-heavy code | scaling curves; equivalent Rust workspace and C project generated from the same description |
| `port_X` | a real Rust crate ported to Andlang (after v0.7) | apples-to-apples |

## Targets

| Milestone | Target |
|---|---|
| v0.1 | `self_build` cold < 10 s; `body_edit` < 2 s (per-module C caching) |
| v0.3 (build model, D022) | `check_body_edit` < 0.5 s on `andlang_compiler`; `body_edit_core` rebuilds no downstream package; `cache_size` ≤ 1/10 of the equivalent Rust `target/`; 20 concurrent worktrees share one bounded store (each distinct object built once, allocated bytes counted once across hardlinks and clones) |
| v0.3 (tier-1 dylibs) | changing one dependency package in a dev build relinks only that package; link time for the test binary ≤ 1/3 of the static link |
| 0.9 | `body_edit` debug build at least 5× faster than `cargo build` on equivalent projects; cold debug build at least 3× faster than Cargo; warm release rebuild after a leaf `body_edit` re-optimizes only the changed package (ThinLTO summaries cached) |

The v0.1 figures apply to the bootstrap compiler; they are not a cap on a
larger, mature compiler. For 0.9, Go-class development builds are
acceptable and beating Go is the aim (issue #2). Planning targets, to be
calibrated against matched Go and C workloads rather than treated as
results: cold compiler self-build about 30 s or better on the reference
machine; private body edit < 2 s, no-op < 200 ms, incremental check
< 500 ms; self-build intermediates < 500 MiB; the installed native
toolchain (LLVM included, as one shared prebuilt installation) plus its
own development artifacts about 1 GiB, platform SDKs counted separately.
The 20-worktree test, deduplication of identical artifacts, bounded
storage and no downstream rebuild for an unchanged interface are hard
requirements throughout.

CI fails if `cold`, `body_edit` or `cache_size` regress by more than 10%
against the previous release on the reference machine, measured on fixed,
comparable workloads: growth in what the compiler does is separated from
declining efficiency, and a material regression needs evidence before it
triggers optimization work.
## Retained images (v0.1 driver)

The v0.1 driver keeps every executable it has linked, in a directory
named by the hash of the whole program, and never removes one. A body
edit adds one object and one complete linked image. On the reference
M2 Max the cache grows by 4.1 MiB per edit of the compiler, almost all of
it the 3.8 MiB executable. On Linux x86-64 Codex measured 20.1 MiB per
edit, 71.8 to 172.2 MiB over five edits, with a 19.6 MiB executable
([#17](https://github.com/acoliver/andlang/issues/17#issuecomment-7452385905));
the difference is consistent with debug information being linked into
the executable there and left in the objects on macOS. The 75 MB
`cache_size` published for v0.1 already includes an image for every edit
the tool made (three warm-ups and five samples). `edit_growth` makes this visible; bounding it (count linked
images in the store's budget, keep leased ones, evict the rest) is the
D022 store's job in v0.3, not a change to the bootstrap driver.

## Stage0 test-suite criterion (v0.09)

`stage0/tests/compile_speed.rs` compiles every fixture under `tests/`
(run and maturity programs through C generation, compile-fail and check
fixtures through checking; the C compiler is not run) in one process, on
all available cores, and fails above 10 seconds. It runs in CI as
`cargo test --release --test compile_speed`. On the reference M2 Max
(12 cores) the 1,367 fixtures take 1.3 s; serially, about 12 ms each, most
of it lexing, parsing and checking the prelude, which every compilation
repeats.

## Stage timings

`--timings` reports elapsed wall time as `timing STAGE N ns` on stderr,
one line per stage that ran, even if a stage returned diagnostics. No
clock is sampled without the flag. Both compilers take it with `check`,
`emit-c`, `build`, `run` and `test`. The stage boundaries are:

| Stage | Includes |
|---|---|
| `load`, `lex`, `parse` | Read/decode/index the user source, lex it, parse it |
| `load-manifests`, `load-package` | A package, in place of the three above: read the manifests, then read, lex and parse its modules |
| `resolve` | Stage0 only: bind the imports of a package, or of a file with imports. The self-hosted compiler binds them in `check` |
| `expand` | Generate derives, lex and parse derives and prelude, index the combined source |
| `check`, `flow`, `borrow` | Type checking and typed IR construction (including exhaustiveness), then the two ownership passes |
| `emit-c` | C generation, not writing or printing the result |
| `build-executable` | Executable cache lookup; on a miss, also write C and invoke the C compiler/linker. Does not include the final `build -o` copy or execution. |

From the repository root, build the instrumented compiler and sample these
commands (e.g. with a subprocess runner that saves stderr and measures
end-to-end wall time around each invocation):

```sh
cargo build --release
bin=./target/release/andlang
source=tests/maturity/k_nucleotide/main.and  # also run with tests/run/hello.and
"$bin" check --syntax-only --timings "$source"
"$bin" check --timings "$source"
"$bin" emit-c --timings "$source" > /dev/null
work=$(mktemp -d)
CC=cc ANDLANG_CACHE_DIR="$work/cache" "$bin" build --release --timings "$source" -o "$work/program"
```

Use a fresh cache directory for each **cold** build sample, and reuse the
same directory and input for **warm** samples after one successful build.
Cold here refers to the executable cache, not the OS file cache. Discard
three warmups per case and take at least ten samples; report each stage's
median and a separate median for total subprocess wall time (which includes
startup and output). Do not sum stage medians as a proxy for wall time. Run
serially on an otherwise idle machine, recording revision, OS, CPU, Rust
and C compiler versions, and build flags. These single-file timings do not
measure incrementality or set CI thresholds.

### First local sample

Apple M2 Max, macOS 26.4, Rust 1.100.1 release build, Apple Clang 21.0.0,
Andlang `build --release` (`-O2`); tooling changes on top of `0dc3c77`.
Medians in ms, 15 measured runs per case after three warmups:

| Input | Syntax-only wall | Check wall | Emit-C wall (emitter only) | Cold build wall (cache + cc) | Warm build wall (cache step) |
|---|---:|---:|---:|---:|---:|
| `tests/run/hello.and` | 3.029 | 13.827 | 13.950 (0.149) | 99.089 (84.720) | 14.334 (0.090) |
| `tests/maturity/k_nucleotide/main.and` | 3.455 | 14.452 | 16.793 (2.223) | 260.458 (243.469) | 17.938 (0.187) |

| Input (`check`) | Load | Lex | Parse | Expand | Type check | Flow | Borrow |
|---|---:|---:|---:|---:|---:|---:|---:|
| Hello | 0.028 | 0.008 | 0.013 | 4.517 | 3.974 | 0.380 | 0.507 |
| k-nucleotide | 0.036 | 0.105 | 0.134 | 4.348 | 4.370 | 0.438 | 0.545 |

`check` recorded no emitter or executable build stage. These numbers are
an attribution baseline, not a speedup claim against an earlier compiler.

## Proposed adapter cost cases (#128)

Build a producer and a consumer with 1, 8 and 32 same-layout map stages.
Vary runtime lengths and duplicate the same pipeline at 100 sites with
distinct callback bodies. Compare with a hand loop. Record cold and
warm build time, peak memory, cache bytes, object bytes and unique
adapter bodies by layout in dev mode. Separate callback symbols from
adapter bodies. Require no extra adapter specialization solely for
runtime lengths or callback identity. Report inline release costs apart.

Edit a private helper, then change strict mismatch behavior in its
summary. Verify the first edit leaves non-inlining consumer objects
reusable and rechecks the provider. The second must invalidate dependent
contract claims even when ABI bytes match. Record action counts across
the existing shared worktrees. See [the array plan](../design/array-pipelines.md).

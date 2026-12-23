# Performance suite: Andlang vs C and Rust

## Goal

G2: **match Rust** by the first public release (0.9). Geometric mean of Andlang/Rust time ratios
within 1.05×, with no benchmark worse than 1.25×. C is the reference for
"what the hardware can do".

## Benchmarks

Each benchmark has three implementations, `main.and`, `main.c`, `main.rs`,
using the **same algorithm and data structures** (the Computer Language
Benchmarks Game rules: idiomatic, single-threaded unless the benchmark is
explicitly parallel, no SIMD intrinsics or inline assembly unless all three
use equivalent ones, standard library only, no unsafe in Andlang or Rust
except where the C version needs it to be fair). Outputs must match
byte-for-byte.

### Group A: Benchmarks Game

| Benchmark | Stresses | From |
|---|---|---|
| `nbody` | float arithmetic, struct field access | v0.04 |
| `binary_trees` | allocation and deallocation | v0.06 |
| `mandelbrot` | float loops, bit packing, output | v0.06 |
| `fannkuch_redux` | array permutation, integer ops | v0.06 |
| `spectral_norm` | float loops, function calls | v0.07 |
| `k_nucleotide` | hash maps, string slicing | v0.07 |
| `fasta` | random generation, buffered output | v0.07 |
| `reverse_complement` | byte buffers, I/O | v0.08 |

### Group B: are-we-fast-yet (Stefan Marr)

Designed to compare languages using a common core of features. Ported in
order as features land: `Bounce`, `List`, `Mandelbrot`, `NBody`, `Permute`,
`Queens`, `Sieve`, `Storage`, `Towers` (micro); `Richards`, `DeltaBlue`,
`Json`, `CD`, `Havlak` (macro, after v0.07).

### Group C: workloads

| Benchmark | Stresses |
|---|---|
| `json_parse` | parsing a 50 MB JSON file into a tree |
| `brainfuck` | interpreter dispatch loop |
| `lox_interpreter` | tree-walking interpreter on a benchmark script |
| `word_frequency` | strings, maps, sorting on a 100 MB text |
| `generic_sort` | generic code over 10M elements (i64, String, struct) |
| `andlang_lexer` | lexing 1M lines of Andlang |
| `self_build` | the compiler compiling itself (vs `rustc` building an equivalent-size crate, informational) |

### Group E: SIMD (from v0.5)

Each benchmark has a scalar and an explicit-SIMD version in all three
languages (C with intrinsics or vector extensions, Rust with `std::simd` or
`std::arch`, Andlang with `Simd`/`std.arch`).

| Benchmark | Stresses |
|---|---|
| `saxpy`, `dot` | streaming float math, FMA |
| `mat4_mul_batch` | 4×4 matrix batches (graphics transforms) |
| `image_blur` | separable convolution on RGBA8 |
| `rgba_convert` | u8 ↔ f32 conversion, shuffles |
| `utf8_validate` | byte-level SIMD, masks |
| `simd_mandelbrot` | masked float iteration |
| `multiversion_dispatch` | `@multiversion` overhead vs a single target build |

### Group F: graphics and GPU (from v0.6)

| Benchmark | Measures |
|---|---|
| `frustum_cull` | CPU culling of 1M AABBs (SoA, SIMD) |
| `skinning_cpu` | CPU vertex skinning |
| `upload_throughput` | building and uploading `@gpu_layout` buffers through wgpu-native and Vulkan; CPU time per frame |
| `draw_submission` | CPU cost of recording 100k draw calls (wgpu-native, Vulkan, Metal via `objc`) vs C and Rust (wgpu-native / ash / metal-rs) |
| `objc_msg_send` | overhead of the `objc` package per message vs Objective-C and `objc2` |

GPU-side time is reported for information; the comparison is CPU-side
overhead of the binding layers.

### Group D: overhead probes

Targeted tests for costs specific to Andlang's design decisions:

- `overflow_checks`: tight integer loops with and without `@unchecked`
  (tracks decision D008; revisit if > 2% geomean).
- `bounds_checks`: indexed loops where the optimizer should remove checks.
- `drop_flags`: conditional moves in hot loops.
- `closure_calls`: non-escaping closures passed to generic functions (code
  pointer + environment, not specialized).

## Measurement

- Tool: `hyperfine` for wall time (warmup 3, at least 10 runs), plus
  `/usr/bin/time -l` (macOS) or `-v` (Linux) for max RSS, and binary size.
  `perf stat` cycles and instructions on Linux.
- Machines: Linux x86_64 CI runner (pinned instance type) and an Apple
  Silicon machine. Report each separately.
- Compilers: C with `clang -O2 -ffp-contract=off` (and `gcc -O2
  -ffp-contract=off`, informational); Rust stable
  with `--release`, `codegen-units=1`, `lto="thin"`, `panic="abort"`;
  Andlang `--release`.
- `-ffp-contract=off` makes the C twins compute the same IEEE results as
  Andlang ([types.float]: every operation rounds once) and Rust, which never
  fuse `a * b + c`. Clang fuses by default at `-O2`. That changes the
  results (nbody's energy differs from the 12th significant digit after 5M
  steps) and measures a different program.
- Report: per-benchmark ratios to Rust and to C, geometric means per group,
  max ratio, and changes since the previous release.

## Targets by milestone

| Milestone | Backend | Target (geomean vs Rust, groups A+B) |
|---|---|---|
| v0.03–v0.09 | stage0 C output | recorded only |
| v0.1 | self-hosted, C output at `-O2` | ≤ 1.5×, no benchmark > 3× |
| v0.3 | C output per module | Track the [build model](../design/build-architecture.md#10-milestones-and-unresolved-risks) against the C baseline |
| v0.4 | Direct LLVM | ≤ 1.25×, no benchmark > 2× |
| v0.5 | LLVM + SIMD | group E ≤ 1.1× Rust |
| 0.9 (first public release) | LLVM, ThinLTO, PGO optional | ≤ 1.05×, no benchmark > 1.25× (groups A–F) |

Any regression of more than 3% geomean between releases needs an
explanation in the release notes.

## Backend gates

Keep C11 as the reference while evaluating an alternative backend. Before
promoting a candidate:

1. Pass the conformance suite, including compile-fail tests; for the same
   front end, `check` diagnostics must not depend on the selected backend.
   Keep the existing deterministic C output test green. Compare the
   candidate's stdout, stderr (including panic locations), and exit status
   against the reference on the run and maturity corpus. A mismatch blocks
   promotion regardless of timings.
2. Compare like-for-like runtime, peak memory, and binary size on the
   maturity suite using the measurement protocol above. Use the milestone's
   runtime target and explain regressions rather than dropping benchmarks.
3. Measure front end, emission, and cold/warm build costs separately using
   the [stage0 timing procedure](compile-speed.md#stage0-timing-baseline).
   A claimed build-speed win must show up in end-to-end timings as well.

## Running

`python3 tools/bench.py` builds every benchmark under `tests/maturity`
that has `main.and`, `main.c` and `main.rs`, checks that the outputs are
byte-identical, and times them. Results by milestone are in
[`results/`](results/): [v0.03 baseline](results/v0.03-baseline.md),
[v0.1](results/v0.1.md).

## Proposed slice and iterator cases (#128)

Follow the protocol above for a checksum of filtered, mapped byte pairs.
Compare a hand loop, a lazy chain, an explicitly materialized chain and
Rust iterators on identical inputs (0, 1, 31, 32, 33 and 1,048,576
elements). Use a u64 accumulator and consume the checksum. Verify
answers before timing. Count allocations inside the computation,
excluding setup, output and instrumentation. For the copy-only lazy
case require zero intermediate allocations in dev and release and one
pull per input pair on full consumption. Measure early stop separately.
Retain the eager version as a control. Check callback order, abort site
and drops in untimed runs. Apply the milestone performance targets to
the sequential case and publish time, memory and text size.

Report parallel and kernel experiments separately. Record worker count,
chunk size, crossover against the sequential loop and exact integer
agreement, including uneven tails. Include transfer and synchronization
costs. See [the proposed operations](../design/array-pipelines.md).

# One crate at a time: real-disunity on macOS, 2026-12-06

What the edit loop of a Rust workspace gains when part of **one** crate
moves to an Andlang library, measured with
[`tools/one_crate`](../../../../tools/one_crate/README.md). The arms, the two
kinds of edit and the checks are described there; every step below passed
its checks (the crate's seven refresh tests, and a probe test that sees the
edit).

- **Workspace:** real-disunity 57e96002, `render-shadow`'s cascade refresh
  policy moved, the `render-scene` crate downstream.
- **Machine:** Apple M2 Max, 12 cores, macOS 26.4, Apple clang 21.0.0,
  rustc 1.97.0 (the workspace's toolchain), Cargo's default job count.
- **Compiler:** andlang at 07a855b9 (`build --lib`), built with
  `--release`.
- **Load:** the machine was not idle. The one-minute load average was 5.6
  to 23.6 during these runs; each step records it. After each arm's cold build
  the edits run interleaved across arms, so that drifting load falls on
  every arm alike. Cold builds are single runs and are not interleaved.

| File | Settings | Notes |
| --- | --- | --- |
| `default-1.txt` | the workspace's own (`incremental = false` in its `.cargo/config.toml`) | |
| `default-2.txt` | the same | |
| `incremental-1.txt` | rustc incremental compilation forced on | |
| `sequential-disturbed.txt` | the workspace's own, arms one after another | Not used: the load swung between 7.2 and 38.9 while the Rust arm ran (its cold build took 269 s), so the arms are not comparable. Kept because it was run. |

`python3 tools/one_crate/summarize.py evals/results/v0.2/one-crate/*-1.txt
evals/results/v0.2/one-crate/default-2.txt` prints the tables below.

## Median seconds per step, through the tests

| Arm | Provider edit (run 1 / run 2 / incremental) | Caller edit (same) |
| --- | --- | --- |
| `rust` (baseline) | 11.06 / 12.38 / 3.69 | 8.58 / 9.90 / 2.99 |
| `andlang-shared` | **0.94 / 0.96 / 0.88** | 8.62 / 9.96 / 3.13 |
| `rust-shared` (control) | 0.83 / 0.82 / 0.83 | 8.58 / 10.04 / 3.11 |
| `andlang-static` | 10.98 / 12.59 / 4.33 | 8.68 / 9.86 / 2.96 |

Six steps each. The ranges, the split into provider build, `cargo build`
and `cargo test`, and the load of each step are in the files.

- **A provider edit is 11.8× and 12.9× cheaper** as an Andlang shared
  library with the workspace's settings, and 4.2× cheaper with incremental
  compilation on. Cargo rebuilds nothing; the time left is the provider
  build (0.21 to 0.25 s), Cargo's freshness checks and running the tests.
- **The gain is the boundary's.** The Rust `cdylib` behind the same ABI
  gains as much or a little more (13.3×, 15.1×, 4.4×): rustc built the
  provider in about 0.15 s against Andlang's 0.21 to 0.25 s.
- **Linking statically through a build script gains nothing** (1.0×, 1.0×,
  0.9×): Cargo then rebuilds the crate and everything downstream of it, as
  it should.
- **Caller edits do not change**, and cold builds and `target` sizes are
  the same within noise (1,687 to 1,692 MiB, 2,840 to 2,842 MiB with
  incremental on): the code moved is about 60 lines.

## Not measured here

Frame or call cost across the boundary, release builds, Linux (Codex's
Linux figures for the same workload are in section 8 of
[`rust-interop.md`](../../../../docs/design/rust-interop.md)), CI, any crate
other than this one, and the generator that would write the Rust side,
which is written by hand here.

# One crate at a time

What does a Rust project gain from moving part of **one** crate to Andlang,
with everything else left in Rust? This directory measures that on a real
workspace, so the answer is a number and not a claim.

The workload is the cascade refresh policy of real-disunity's
`render-shadow` crate, with the renderer crate downstream of it. The
protocol and the provider's C ABI follow the measurement kit OpenAI Codex
posted on issue 17; here the library is built by `andlang build --lib`
(spec section 12.3.1) instead of hand-edited C, and the script also runs
on macOS.

## What is compared

Each arm gets its own copy of the workspace and the same two edits.

| Arm | The policy is | Rebuilt by |
| --- | --- | --- |
| `rust` | the original Rust, edited in place | Cargo |
| `andlang-shared` | `policy.and`, a shared library | `andlang build --lib=shared`; Cargo is not told |
| `rust-shared` | the same C ABI from a Rust `cdylib` | a separate `cargo build`; the workspace is not told |
| `andlang-static` | `policy.and`, linked statically | a Cargo build script that runs `andlang build --lib` |

`rust-shared` is the control. Whatever the edit loop gains with it comes
from the boundary (a replaceable library with a small C interface), not
from Andlang's compiler. The difference between `andlang-shared` and
`rust-shared` is the part that is Andlang's.

A **provider edit** changes one line of the policy. A **caller edit**
changes a private function of the renderer crate, which no arm should
make faster. After each edit the script runs

```sh
cargo build -p worldrunner-render-scene
cargo test -p observer -p worldrunner-render-shadow --lib -- refresh:: revision_probe
```

and checks that the crate's seven refresh tests pass and that a probe test
observes the edit, so a step that did not really rebuild cannot count.

## Running it

```sh
andlang build --release compiler -o /tmp/andlang
python3 tools/one_crate/measure.py \
    --source PATH/TO/real-disunity --andlang /tmp/andlang --work /tmp/one-crate
```

`--work` must not exist; everything is written there, apart from Cargo's
own download cache. Each arm's cold build runs first; then the edits run
interleaved across arms, so that load which drifts during the run falls on
every arm alike, and each step records the load average. `--incremental on` forces rustc's incremental
compilation on (the workspace turns it off), `--steps` sets how many edits
of each kind, and `--arms` picks arms. The output is one JSON line per
step and a table of the minimum, median and maximum per arm.

## Files

- `policy.and`: the policy as an Andlang library with two exported
  functions.
- `provider.rs`: the same two functions in Rust, for the control.
- `sys.rs`, `adapter.rs`: the Rust side, the declarations of the C
  functions and the methods of `CascadeRefreshPolicy` that call them.
- `build_shared.rs`, `build_static.rs`: the Cargo build scripts of the two
  ways to link. The static one also puts a hash of the library into the
  Rust crate, so that Cargo rebuilds what links it whenever it changes.

`summarize.py RUN...` prints the medians, ranges and ratios of stored
runs. Results are in
[`evals/results/v0.2/one-crate`](../../evals/results/v0.2/one-crate/README.md)
and section 8 of
[`docs/design/rust-interop.md`](../../docs/design/rust-interop.md).

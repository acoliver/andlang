# Andlang

Andlang is a systems programming language for writing software and
**proving that it meets its requirements**. The design targets Rust-class
performance and memory safety, Go-class build times, deterministic
destruction without a garbage collector, and syntax people and coding
agents can read and write reliably.

Every language feature we ship must have a formal meaning. Developers
must be able to use those definitions to verify their own programs,
from a single function to requirements that span packages.

**Andlang 1.0 requires machine-checked proofs for the entire standard
library.** The [library proof plan](docs/roadmap/formal-plan.md#standard-library-proofs-before-10)
uses Rocq to check the evidence. The compiler must also be verified
against the same language definition.

> **Pre-alpha · v0.2 in progress.** The [v0.1 compiler](docs/evals/results/v0.1.md)
> builds itself and emits C11. You can run contracts and inspect individual
> calls today. The [new ownership checker](docs/design/ownership-migration.md)
> is still being integrated.
> General static verification with `andlang verify` is planned before 0.9.
> The full library proofs are still ahead.
> [Current milestones](docs/roadmap/README.md) · [Proof coverage](formal/README.md)

## What should a withdrawal guarantee?

Suppose a successful withdrawal must deduct both the amount and the fee.
A check that the balance decreased would also accept a program that forgot
the fee. Here is the stronger contract from a
[working example](formal/cases/adequacy/exact_fee.and).

```andlang
fn charged(balance: i64, withdrawal: i64, fee: i64) -> i64
    requires withdrawal > 0 && withdrawal <= balance
    requires fee >= 0 && fee <= balance - withdrawal
    ensures balance > result
    ensures balance - withdrawal - fee == result
{
    balance - withdrawal - fee
}
```

For a balance of 100, a withdrawal of 30 and a fee of 2, the first
`ensures` accepts both 68 and 70. The second accepts only 68.
[Try both contracts](docs/verification.md) with the interpreter.

The verification plan asks three separate questions.

1. Does the implementation meet its contract for every permitted input?
2. Does the contract cover the required inputs and rule out unwanted results?
3. Do the contracts of the participating components together imply the
   application's independently stated requirements?

Ordinary builds run without a solver. The planned verifier will run proof
search and independent replay separately, so projects can require checked
evidence in CI.

## Build and run

With the [Andlang toolchain](https://github.com/acoliver/andlang-build)
installed, build the self-hosted compiler from the repository root.
The [bootstrap guide](bootstrap/README.md) covers a first build with only
a C compiler and explains how to select the checkout’s standard library.

```sh
andlang build --locked --release
compiler/target/andl/release/andlang run tests/run/hello.and
```

For the Rust bootstrap compiler and conformance suite, use Cargo.

```sh
cargo build
./target/debug/andlang run tests/run/hello.and   # Hello, world!
cargo test                                       # conformance suite
```

## Project goals

- Give every language feature a formal definition and make program
  verification practical in the edit, build and review cycle.
- Check ownership without lifetime annotations in ordinary code.
- Keep values inline and make copies, allocations and ownership transfers visible.
- Reuse work across builds and worktrees with a bounded shared cache.
- Work with existing C and Rust projects. The separate
  [build tool](https://github.com/acoliver/andlang-build) already consumes
  Cargo dependencies and exports supported Andlang libraries as crates.
  [Broader Rust API compatibility](docs/design/rust-interop.md), Python,
  JavaScript and WebAssembly integration are planned.
- Support shared libraries, portable SIMD, GPU access and direct hardware access.

## Where to start

| I want to… | Start here |
|---|---|
| Write a program | [Core language](docs/spec/core/language.md) and [standard library](docs/spec/core/stdlib.md) |
| Check a specification | [Verifying your programs](docs/verification.md) and [contracts](docs/spec/full/19-contracts.md) |
| See what has been proved | [Ownership model](formal/README.md) and [lexer proof report](formal/pilot/Report.md) |
| Understand the design | [Goals](docs/design/goals.md), [design guide](docs/design/README.md) and [full specification](docs/spec/full/README.md) |
| Follow development | [Roadmap](docs/roadmap/README.md), [evaluations](docs/evals/README.md) and [contributing](CONTRIBUTING.md) |

## Repository layout

| Directory | Contents |
|---|---|
| [compiler/](compiler/) | Self-hosted compiler, Core interpreter and C emitter |
| [bootstrap/](bootstrap/) | C seed for building the compiler without Rust |
| [stage0/](stage0/) | Rust bootstrap compiler, shared library sources, runtime and conformance harness |
| [formal/](formal/) | Rocq models, proofs, reference cases and replay tools |
| [docs/](docs/) | Specification, designs, roadmap and evaluations |
| [tests/](tests/) | Programs that must run or produce specific diagnostics |
| [grammar/](grammar/) and [tools/](tools/) | Tree-sitter grammar, documentation checks and development tools |

Andlang sources use `.and`. The command is `andlang`, also called `andl`.

The name comes from Norse mythology. In Snorri's *Prose Edda*, Andlang
(Old Norse *Ǫndlangr*, "extended, far-reaching") is the second heaven above
Asgard, the refuge that survives Ragnarök.

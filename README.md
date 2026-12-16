# Andlang

Andlang is a systems programming language with Rust-class runtime performance,
Go-class build times, no garbage collector, and syntax that both humans and
LLMs can read and write reliably.

The name comes from Norse mythology. In Snorri's *Prose Edda*, Andlang
(Old Norse *Ǫndlangr*, "extended, far-reaching") is the second heaven above
Asgard: the refuge that survives Ragnarök.

> Status: pre-alpha. Public preview builds may change incompatibly before
> the 0.9 milestone. This repository contains the language specification, design
> documents, roadmap and evaluation plans, and stage0, the bootstrap
> compiler, at milestone v0.08 (integers, floats, loops, functions, structs,
> methods, tuples, enums, pattern matching, `Option` and `Result`, arrays,
> slices, `str`, `String`, `char`, format specs, `Box`, `Drop`, `defer`,
> borrows, generics, traits with associated types, derives, closures, the
> iteration protocol, `List`, `Map`, `Set` and `Arena` written in Andlang;
> modules, packages with path dependencies, `@cfg`, C interop with `unsafe`,
> raw pointers, `extern "C"`, `@export`, `@link` and C strings, the `fs`,
> `env`, `path`, `io` and `process` standard modules, and contracts).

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

## Goals in one paragraph

- Compile like C or Go: small, cached, incremental builds with no 500 GB
  `target/` directories.
- Run like Rust: values stored inline, no GC, no unwinding, no hidden costs.
- Stay memory safe without lifetime annotations in ordinary code.
- Live inside existing ecosystems through C, WASM, Python and JS interop.
- Real shared libraries: same-compiler dylibs for fast dev builds and a
  versioned `@stable` ABI for distributing binaries.
- Built for high-end work: portable SIMD, GPU access (wgpu-native, Vulkan,
  D3D12, Metal) and direct hardware access.

## Repository layout

```
docs/
  spec/      Normative language specification
    core/    Core profile: the subset implemented for v0.1 (self-hosting)
    full/    Full language: the long-term specification
  design/    Goals, non-goals, rationale and the decision checklist
  roadmap/   Milestones from v0.01 (hello world) to v0.1 (self-hosting) and beyond
  evals/     Conformance, maturity, performance, compile-speed and LLM evaluations
grammar/
  tree-sitter-andlang/   Executable grammar; parses every code example in docs/
stage0/      Bootstrap compiler in Rust: Andlang -> C11 (retired after v0.1)
tests/       Conformance tests: run/, compile_fail/
tools/       Doc checks (examples parse, links and spec labels resolve)
```

## Where to start

1. [`docs/design/goals.md`](docs/design/goals.md): what Andlang is trying to be.
2. [`docs/spec/full/README.md`](docs/spec/full/README.md): the full language.
3. [`docs/spec/core/README.md`](docs/spec/core/README.md): the v0.1 subset.
4. [`docs/roadmap/README.md`](docs/roadmap/README.md): how we get there.
5. [`docs/evals/README.md`](docs/evals/README.md): how we know we got there.

## File extension and tools

- Source files use the `.and` extension.
- The command-line tool is `andlang`, with `andl` as a short alias.

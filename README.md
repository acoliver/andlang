# Andlang

Andlang is a systems programming language with Rust-class runtime performance,
Go-class build times, no garbage collector, and syntax that both humans and
LLMs can read and write reliably.

The name comes from Norse mythology. In Snorri's *Prose Edda*, Andlang
(Old Norse *Ǫndlangr*, "extended, far-reaching") is the second heaven above
Asgard: the refuge that survives Ragnarök.

> Status: pre-alpha, local development. The first public release will be
> 0.9. This repository contains the language specification, design
> documents, roadmap and evaluation plans, and stage0, the bootstrap
> compiler, at milestone v0.08 (integers, floats, loops, functions, structs,
> methods, tuples, enums, pattern matching, `Option` and `Result`, arrays,
> slices, `str`, `String`, `char`, format specs, `Box`, `Drop`, `defer`,
> borrows, generics, traits with associated types, derives, closures, the
> iteration protocol, `List`, `Map`, `Set` and `Arena` written in Andlang;
> modules, packages with path dependencies, `@cfg`, C interop with `unsafe`,
> raw pointers, `extern "C"`, `@export`, `@link` and C strings, the `fs`,
> `env`, `path`, `io` and `process` standard modules, and contracts).

Build the self-hosted compiler from the repository root with the default
bootstrap path. It compiles the checked-in C seed, then builds the current
compiler into a private temporary directory as `andlang2`:

```sh
build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT
./tools/bootstrap "$build_dir"
"$build_dir/andlang2" run tests/run/hello.and
```

To also build `andlang3` and check that stage2 and stage3 emit identical
C for the compiler, pass `--verify`:

```sh
./tools/bootstrap "$build_dir" --verify
```

The [bootstrap guide](bootstrap/README.md) covers the seed’s library paths,
manual C compilation and Windows commands. `tools/bootstrap` sets the
library paths itself; manual `cc` and seed invocations need
`ANDLANG_STD_DIR`, `ANDLANG_RUNTIME_DIR` and `--error-format=short`.
For the optional Rust bootstrap compiler and the conformance test
harness, use Cargo. Export both test variables pointing at the verified
stage3 before `cargo test`, and use `ANDLANG_TEST_COMPILER=rust` for
Rust conformance:

```sh
export ANDLANG_TEST_STAGE1="$build_dir/andlang3"
export ANDLANG_TEST_COMPILER="$build_dir/andlang3"
cargo test
ANDLANG_TEST_COMPILER=rust cargo test --test conformance -- --exact conformance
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
runtime/     C runtime shared by the compilers
stage0/      Optional Rust bootstrap compiler and Cargo test harness
std/         Standard library read by the self-hosted compiler
tests/       Conformance tests: run/, compile_fail/
tools/       Bootstrap wrapper and repository checks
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

# Bootstrapping without Rust

The default build starts with `bootstrap/andlang.c`, a checked-in C
translation of the self-hosted compiler in `compiler/`. The executable
`tools/bootstrap` compiles that seed and uses it to build the current
compiler. This path needs a C11 compiler, not Rust or stage0.

From the repository root, build into a private temporary directory:

```sh
build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT
./tools/bootstrap "$build_dir"
"$build_dir/andlang2" run tests/run/hello.and
```

The build writes `andlang2` to the output directory. To also build
`andlang3` and verify that stage2 and stage3 emit identical C for the
compiler, pass `--verify`:

```sh
./tools/bootstrap "$build_dir" --verify
```

`tools/bootstrap OUTPUT_DIR [--verify]` sets `ANDLANG_STD_DIR` and
`ANDLANG_RUNTIME_DIR` to the root `std/` and `runtime/` before the first
seed invocation, so no export is needed for the wrapper. The C seed is
still an older compiler that looks under `stage0/` unless those
variables are set, and it needs `--error-format=short`. The compiler
built by the seed reads the same root directories when it runs.

## Manual C seed build

This is the equivalent seed-first flow without the wrapper. Use a private
temporary directory for the outputs:

```sh
build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT
export ANDLANG_STD_DIR="$PWD/std"
export ANDLANG_RUNTIME_DIR="$PWD/runtime"
cc -std=c11 -O1 -fno-strict-aliasing -fwrapv -ffp-contract=off -w \
   -o "$build_dir/andlang1" bootstrap/andlang.c -lm
"$build_dir/andlang1" build --release --error-format=short compiler -o "$build_dir/andlang2"
"$build_dir/andlang2" run --error-format=short tests/run/hello.and
```

`andlang1` is the older seed compiler. The flags are the ones the
compiler passes to the C compiler. `-fwrapv` and `-fno-strict-aliasing`
are required, and `-ffp-contract=off` keeps float results exact. The
seed invocation needs `--error-format=short` and the variables above.

The C is the same on every host. The compiler asks the standard library
which machine it was compiled for (`std.env.target_os` and the like), and
the runtime answers through the C preprocessor, so one file serves macOS
and Linux on aarch64 and x86_64.

## Optional Rust bootstrap compiler

Stage0 remains available as the Rust bootstrap path and as the Cargo test
harness. Build and run it with Cargo:

```sh
cargo build
./target/debug/andlang run tests/run/hello.and
cargo test
```

Stage0 embeds the library and runtime when it is built. Rebuild it after
changing either tree so its embedded copy is current. Cargo remains the
test harness even when conformance tests use a self-hosted compiler.

### Build the current compiler without a C seed

Run this from the current repository root with the bridge's pinned Rust
toolchain installed. Set `bridge` to a checkout of the bracket-syntax
revision, including its `stage0`, `compiler`, `std`, `runtime` and
`docs/spec`. For a same-tree preflight, use `bridge=$PWD`.

```sh
out=$(mktemp -d)
./tools/bootstrap-rust "$bridge" "$PWD" "$out"
"$out/next-compiler" run tests/run/hello.and
```

Use an empty output directory outside both inputs. Cargo builds stage0
with `--offline --locked`. Stage0 builds `bridge-compiler`, which builds
`current-compiler` using the bridge's library and runtime. With current
resources, `current-compiler` checks its sources and builds `next-compiler`.
The script compares their emitted `current.c` and `next.c` byte for byte.
It needs a C compiler to link the programs but neither checkout needs
`bootstrap/andlang.c`.

## Build with the Andlang toolchain

The root [workspace](../andlang.toml) selects the existing
[compiler package](../compiler/andlang.toml). Test fixtures and tools
remain independent packages. The checked-in `andlang.lock` records the
workspace graph.

With [andlang-build](https://github.com/acoliver/andlang-build) installed
and its dispatcher on `PATH`, set the relocated library paths and run
these commands from the repository root to include local changes:

```sh
export ANDLANG_STD_DIR="$PWD/std"
export ANDLANG_RUNTIME_DIR="$PWD/runtime"
andlang build --locked --release
compiler/target/andl/release/andlang run tests/run/hello.and
```

Omit the package path so the dispatcher uses the build driver. To use the
compiler built from the C seed in place of the installed compiler, also
set `ANDLANG_COMPILER` to its path. The driver keeps the executable under
`compiler/target/andl/release/` and shares cached actions between builds.

## Windows x64

Use a 64-bit MinGW-w64 GCC on `PATH`, with PowerShell in the repository
root. Set both path overrides before compiling and invoking the old seed.
The small wrapper supplies the Windows runtime functions missing from the
checked-in seed. The compiler itself comes from `compiler/src`.

```powershell
$env:ANDLANG_STD_DIR = (Join-Path $PWD 'std')
$env:ANDLANG_RUNTIME_DIR = (Join-Path $PWD 'runtime')
$env:CC = 'gcc -Wl,--stack,33554432'
$buildDir = Join-Path $env:TEMP ('andlang-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $buildDir | Out-Null
gcc -std=c11 -O1 -w -fno-strict-aliasing -fwrapv -ffp-contract=off '-Wa,-mbig-obj' '-Wl,--stack,33554432' bootstrap/windows.c -o (Join-Path $buildDir 'seed.exe')
& (Join-Path $buildDir 'seed.exe') build --release --error-format=short compiler -o (Join-Path $buildDir 'andlang2.exe')
& (Join-Path $buildDir 'andlang2.exe') run --error-format=short tests/run/hello.and
```

Use forward slashes in package paths. This host port targets local drives,
pure Andlang programs and the C backend. MSVC, cross compilation, UNC
paths and Windows stack overflow diagnostics remain outside this check.

The Windows workflow compiles a second copy of the wrapper with
`stage3.c` as its seed in a temporary directory. The resulting compiler
must run hello and reproduce `stage3.c` byte for byte.

## Bridge preflight and cutover rehearsal

Run `tools/check-bootstrap-bridge BRIDGE_DIR CURRENT_DIR [--keep]`
with the pinned Rust toolchain and a C11 compiler installed. The
script uses private source copies and caches. It rejects symlinks in
the copied inputs. Use `--keep` to inspect the temporary directory.

1. Run `tools/bootstrap-rust` on the two copies before copying any seed.
2. Copy the current C seed and `tools/bootstrap`, run it with `--verify`
   and compare its stage3 C with the Rust bootstrap's `current.c`.
3. Run `tests/run/hello.and` with both Rust-path generations and the
   seed-built stage3 and compare their output with the expected greeting.
4. In the private current copy only, the script replaces the seed with
   `stage3.c` and removes the old seed's `std/arena.and`. It repeats
   `tools/bootstrap --verify` with a fresh cache. The rebuilt compiler
   must reproduce the candidate C and run hello.

For changes to the bootstrap scripts or seed, Linux CI runs a preflight
with the same checkout on both sides. To test the transition, supply
two snapshots: the last bracket revision and the newer source tree.
Check their revisions separately. The script compares paths, not Git
history, and neither changes the tracked seed nor creates a tag.

## Temporary bridge for phantom parameters

The C seed reads `std/arena.and` when `ANDLANG_STD_DIR` points at the
root `std/`. It predates the
[phantom parameter rule](../docs/spec/full/08-generics-traits.md) and
requires a physical field to mention T. That file contains only the old
compiler's handle declaration and constructor, with a null pointer as a
tag. Both current compilers load `std/arena_id.and` instead. The shared
operations are in `std/list.and` and use identical native positions and
64-bit generations on both paths. Values never cross between the two
executables.

At the next C seed regeneration, remove `std/arena.and` once the
regenerated compiler reads `std/arena_id.and`. Repeat the bootstrap
fixed-point check above. No alternate build command is required.

## Keeping the C seed current

Regenerate `bootstrap/andlang.c` with `andlang emit-c compiler -o
bootstrap/andlang.c`, using either compiler. The seed does not need to
match the current source exactly, but it must still build a compiler that
matches. The seed is older and can stop accepting new source constructs;
when that happens, update the seed and check the stage2-to-stage3 fixed
point with `tools/bootstrap OUTPUT_DIR --verify`.

## Troubleshooting

- If the seed cannot find a standard-library module or runtime header,
  check that `ANDLANG_STD_DIR` and `ANDLANG_RUNTIME_DIR` point to this
  checkout's root `std/` and `runtime/` directories. Set them before the
  first seed invocation and use `--error-format=short`.
- If `cc` or `gcc` is not found, install a C11 compiler and ensure it is
  on `PATH`. On Windows, use 64-bit MinGW-w64 GCC as described above.
- If the output directory does not exist, create it before running
  `tools/bootstrap` or choose an existing private temporary directory.

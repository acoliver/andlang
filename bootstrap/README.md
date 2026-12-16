# Bootstrapping without Rust

`andlang.c` is the self-hosted compiler (`compiler/`) compiled to C. It
needs only a C11 compiler; Rust and stage0 are not involved
([v0.1 criterion 4](../docs/roadmap/v0.1-mvp.md)).

From the repository root:

```sh
cc -std=c11 -O1 -fno-strict-aliasing -fwrapv -ffp-contract=off -w \
   -o andlang0 bootstrap/andlang.c -lm
./andlang0 build --release --error-format=short compiler -o andlang
./andlang run --error-format=short tests/run/hello.and
```

`andlang0` is a working compiler. Building `compiler/` with it gives the
compiler of the current source. The flags are the ones the compiler
itself passes to the C compiler. `-fwrapv` and `-fno-strict-aliasing` are
required, and `-ffp-contract=off` keeps float results exact. The compiler
reads the standard library from `stage0/std` and the runtime from
`stage0/runtime` (or `ANDLANG_STD_DIR` and `ANDLANG_RUNTIME_DIR`), so run
it from the repository root.

The C is the same on every host. The compiler asks the standard library
which machine it was compiled for (`std.env.target_os` and the like),
and the runtime answers through the C preprocessor, so one file serves
macOS and Linux on aarch64 and x86_64.

## Build with the Andlang toolchain

The root [workspace](../andlang.toml) selects the existing
[compiler package](../compiler/andlang.toml). Test fixtures and tools
remain independent packages. The checked-in `andlang.lock` records the
workspace graph.

With [andlang-build](https://github.com/acoliver/andlang-build) installed
and its dispatcher on `PATH`, run these commands from the repository root
to include local changes to the standard library and runtime.

```sh
export ANDLANG_STD_DIR="$PWD/stage0/std"
export ANDLANG_RUNTIME_DIR="$PWD/stage0/runtime"
andlang build --locked --release
compiler/target/andl/release/andlang run tests/run/hello.and
```

Omit the package path so the dispatcher uses the build driver. To use
the compiler built from the C seed above in place of the installed
compiler, also set `ANDLANG_COMPILER="$PWD/andlang"` in the environment.
The driver keeps the executable under `compiler/target/andl/release/`
and shares cached actions between builds.

The [bootstrap job](../.github/workflows/stage0.yml) first checks the
standalone C bootstrap. It then compiles a pinned revision of the build
driver with stage2, builds the locked workspace and compares the resulting
compiler’s C output for `compiler/` byte for byte with stage3. The
driver checkout needs no submodules. The standalone bootstrap remains
usable offline without the build driver.

## Keeping it current

The file is regenerated with `andlang emit-c compiler -o
bootstrap/andlang.c`, by either compiler. It does not have to match the
current source exactly; it only has to build a compiler that matches.
`stage0/tests/self_host.rs` (`bootstrap_c_builds_the_compiler`) checks
that: the file compiled with `cc` builds `compiler/`, and that build
compiles the compiler to the same C as stage0. CI also builds from the
file on Linux and macOS with only a C compiler on the path. Regenerate
it when that test fails, which happens when the source uses something an
older compiler cannot compile.

## Windows x64

Use a 64-bit MinGW-w64 GCC on PATH, with PowerShell in the repository
root. The small wrapper supplies the Windows runtime functions missing
from the checked-in seed. The compiler itself comes from `compiler/src`.

```powershell
$env:CC = 'gcc -Wl,--stack,33554432'
gcc -std=c11 -O1 -w -fno-strict-aliasing -fwrapv -ffp-contract=off '-Wa,-mbig-obj' '-Wl,--stack,33554432' bootstrap/windows.c -o seed.exe
./seed.exe build --release --error-format=short compiler -o andlang.exe
./andlang.exe run tests/run/hello.and
```

Use forward slashes in package paths. This host port targets local drives,
pure Andlang programs and the C backend. MSVC, cross compilation, UNC paths
and Windows stack overflow diagnostics remain outside this check.

## Temporary bridge for phantom parameters

The C seed reads `stage0/std/arena.and` by name. It predates the
[phantom parameter rule](../docs/spec/full/08-generics-traits.md)
and requires a physical field to mention T. That file contains only
the old compiler's handle declaration and constructor, with a null
pointer as a tag. Both current compilers load `arena_id.and` instead.
The shared operations are in `list.and` and use identical native
positions and 64-bit generations on both paths. Values never cross
between the two executables.

At the next C seed regeneration, remove the old declaration file once
the regenerated compiler reads `arena_id.and`. Repeat the bootstrap
fixed-point check above. No alternate build command is required.

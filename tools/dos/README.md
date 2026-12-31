# Experimental 8086 build

This branch uses the self-hosted compiler, the standard library in
`std/` and the runtime in `runtime/`. It does not build the old Rust
compiler. See [the design discussion](https://github.com/acoliver/andlang/pull/340)
and [#96](https://github.com/acoliver/andlang/issues/96).

From the repository root, use a fresh build directory.

```sh
out=$(mktemp -d)
sh tools/bootstrap "$out" --verify
export ANDLANG="$out/andlang2"
export ANDLANG_STD_DIR="$PWD/std" ANDLANG_RUNTIME_DIR="$PWD/runtime"
rustc --edition=2021 -O tools/dos/watcom.rs -o "$out/watcom"
export ANDLANG_WATCOM="$out/watcom"
sh tools/dos/check.sh
```

The last command is a Linux host test. It uses GCC, nm, Python 3 and rustc.
The arithmetic test compares the portable helpers against Python integers
under UBSan. The negative fixtures require compiler diagnostics or a real
host trap. The link probe has no hosted runtime and no undefined symbols.

For a standalone input, emit and convert in two steps. The converter is
a standalone Rust program retained from the previous branch. It rewrites
compound literals and declaration placement for Watcom. It has no Cargo
or stage0 dependency. Its output targets Watcom extensions, including
inline instructions, interrupt functions and 64-bit integer suffixes.

```sh
"$ANDLANG" emit-c --kernel example.and -o "$out/example.c"
"$ANDLANG_WATCOM" < "$out/example.c" > "$out/example.wcc.c"
wcc -0 -ms -s -zl -zq -fo="$out/example.obj" "$out/example.wcc.c"
```

## Limits

The target is for testing the DOS examples. It is outside the assured LLVM
profile. Do not use this mode as a safety certification. Compile-time
layout and pointer-sized constant evaluation do not yet fully model a
16-bit target. There is no complete allowlist of supported operations.
Actual frame order, segment contracts, stack usage, aliasing across
interrupts and Watcom helper dependencies require target tests. A host
link or a syntax check cannot settle those questions.

For comparison, the last stage0-based DOS implementation is available
in the parent history at `93edb5d7`. Use a separate worktree for that
revision and do not mix the two runtime directories.

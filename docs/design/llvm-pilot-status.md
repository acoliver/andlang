# LLVM object pilot status

## Results at this revision

The opt-in pilot emits a native object for the entry function of a checked `CoreProgram`. It lowers `Goto`, `Branch`, integer `Const`/`Load`/`Store`, checked i64 `Add`, wrapping i64-to-i32 conversion, and `Exit`. It uses the addition's Core site to format the file, line and column, writes the panic to standard error and exits with status 101. This covers the local 64-bit Unix target. It does not implement panic containment.

Not lowered: all Core operations other than those listed above, including `Move`, `Get`, `Set`, `AddrOf`, calls and function values; all terminators other than `Goto`, `Branch`, and `Exit`; non-integer literals; non-i64 arithmetic; and all functions except the entry function. Slot storage is still i64. Conditions are treated as nonzero i64. Comparisons, subtraction, multiplication, loops as tested programs, direct calls, parameters/results, recursion, bool typing, and typed slots/values are not implemented. Unsupported operations print their Core form name and refuse lowering. LLVM API failures in target selection, verification, or object emission still return failure without the LLVM message.

## Comparison harness

From the repository root, set `OUT` to an external build directory containing `bootstrap/andlang2`. Set `LIBRARY_PATH` to the local LLVM library directory, `ANDLANG_STD_DIR` to the checkout's `std` and `ANDLANG_RUNTIME_DIR` to its `runtime`. Run `python3 tools/llvm_pilot/compare.py`. The harness builds the pilot, generates and links the LLVM objects, builds the C programs and compares status, stdout and stderr with the interpreter. It uses `OUT` for binaries, temporary files and the compiler cache.

On the local AArch64 host all three paths returned 42 without output for `safe-add.and`. For `overflow-add.and` they returned 101 with empty stdout and this stderr:

```text
panic: attempt to add with overflow
  at overflow-add.and:3:23
```

The harness also requires the damaged `--omit-add-check` executable to return 0 without output. That control passed. These two programs do not establish general backend parity.

## D022 blockers

| Blocker | Source and section | Checked state |
|---|---|---|
| v0.3 build model | `docs/design/decisions.md` §D022; `docs/design/build-architecture.md` §10; `docs/roadmap/post-0.1.md` v0.3 | Not addressed. The pilot remains opt-in and does not alter the production C build. |
| Panic containment and ABI | `docs/design/decisions.md` §D022; `docs/design/build-architecture.md` §8; `docs/roadmap/post-0.1.md` v0.4 | The checked i64 addition fixture matches the C panic. Containment and general ABI support remain open. |
| Debug information | `docs/design/build-architecture.md` §8; `docs/roadmap/post-0.1.md` v0.4 | No metadata or debugger tests. |
| Drops and aggregates | `docs/design/build-architecture.md` §8; `docs/roadmap/post-0.1.md` v0.4 | Not lowered. |
| Strings and runtime | `compiler/src/core.and` `Prim` and `HostFn`; `docs/design/build-architecture.md` §§7-8 | Not lowered or linked as a runtime surface. |
| Foreign functions | `docs/design/decisions.md` §D022; `docs/design/build-architecture.md` §§7-8 | No target ABI implementation. |
| Target coverage | `docs/design/build-architecture.md` §§5, 7, 10 | Only the local LLVM 21.1.8 installation and local native object execution were checked. |
| LLVM pin and packaging | `docs/design/decisions.md` §D022; `docs/design/build-architecture.md` §5 | The link requires an environment-provided LLVM library path. No distribution packaging exists. |
| Bootstrap isolation | `docs/design/decisions.md` §D022; `docs/design/build-architecture.md` §8 | Compiler production backend and bootstrap seed were not changed. |
| Performance | `docs/design/decisions.md` §D022; `docs/design/build-architecture.md` §9 | No measurements. |

## Assessment

The separate package can import compiler APIs and emit an object. This prototype is not ready to establish backend equivalence or support changing the default build. The remaining Core lowering and runtime behavior must be implemented and tested before drawing that conclusion.

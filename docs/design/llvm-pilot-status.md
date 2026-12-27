# LLVM object pilot status

## Results at this revision

The Core lowering and damage-control changes are in `2fd13f8b` and `ce9eb664`; the comparison harness and this status report are in the following Milestone D commit. This is an incomplete prototype, not a backend parity result and not a proof.

The pilot builds a checked `CoreProgram`, creates one LLVM `main`, emits native object code, and accepts an explicit object path. It uses Core value IDs, function-sized handle tables, pre-creates blocks for the entry function, and lowers `Goto`, `Branch`, integer `Const`/`Load`/`Store`, checked i64 `Add`, wrapping i64-to-i32 conversion, and `Exit`. A test of `overflow-add.and` confirmed the C backend and interpreter both report status 101 and `panic: attempt to add with overflow` with the site `overflow-add.and:3:23`. The LLVM path instead aborts with status 134 and no diagnostic. The opt-in `--omit-add-check` control changes that program to native status 0, and `compare.py` detects the mismatch.

Not lowered: all Core operations other than those listed above, including `Move`, `Get`, `Set`, `AddrOf`, calls and function values; all terminators other than `Goto`, `Branch`, and `Exit`; non-integer literals; non-i64 arithmetic; and all functions except the entry function. Slot storage is still i64. Conditions are treated as nonzero i64. Comparisons, subtraction, multiplication, loops as tested programs, direct calls, parameters/results, recursion, bool typing, and typed slots/values are not implemented. Unsupported operations print their Core form name and refuse lowering. LLVM API failures in target selection, verification, or object emission still return failure without the LLVM message.

Only the existing `exit42.and` native object path and the one add-overflow fixture were exercised. The B branch/loop/call/recursion matrix, the C trap and in-range boundary matrix, and equal three-way behavior for all programs have not been established. The observed test does not establish anything beyond those executions.

## Comparison harness

`tools/llvm_pilot/compare.py` builds each file under `tools/llvm_pilot/tests/` three ways and compares status, stdout, and stderr. Its rule is byte-for-byte equality for all three results. It prints all three outcomes on a difference and exits nonzero on a build or comparison failure. It also compiles the add-overflow program with `--omit-add-check` and requires a mismatch against the interpreter.

Last command: `python3 tools/llvm_pilot/compare.py` (wrapped to print the script status; wrapper exit 0). Script exit status: 1.

```text
overflow-add.and: MISMATCH llvm[status=-6 stdout=b'' stderr=b''] c[status=101 stdout=b'' stderr=b'panic: attempt to add with overflow\n  at overflow-add.and:3:23\n'] interp[status=101 stdout=b'' stderr=b'panic: attempt to add with overflow\n  at overflow-add.and:3:23\n']
overflow-add.and: DAMAGE-MISMATCH-FOUND damaged[status=0 stdout=b'' stderr=b''] interp[status=101 stdout=b'' stderr=b'panic: attempt to add with overflow\n  at overflow-add.and:3:23\n']
compare_exit=1
```

The C backend and interpreter agree on the observed trap. The LLVM normal run does not. The damaged control now produces a distinct status, but that is evidence for detection on this one program only.

## D022 blockers

| Blocker | Source and section | Checked state |
|---|---|---|
| v0.3 build model | `docs/design/decisions.md` §D022; `docs/design/build-architecture.md` §10; `docs/roadmap/post-0.1.md` v0.3 | Not addressed. The pilot remains opt-in and does not alter the production C build. |
| Panic containment and ABI | `docs/design/decisions.md` §D022; `docs/design/build-architecture.md` §8; `docs/roadmap/post-0.1.md` v0.4 | Not addressed. LLVM currently uses process abort on add overflow, which differs from the C runtime panic contract. |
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

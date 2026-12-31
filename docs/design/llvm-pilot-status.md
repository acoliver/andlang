# LLVM object pilot status

## Results at this revision

The opt-in pilot declares the functions of a checked `CoreProgram` before lowering their bodies. Direct calls pass copied integers in parameter order. Each callee stores them in the slots named by Core and returns either an integer or unit. A host `main` returns 0 when the Core entry returns normally.

The pilot also lowers `Goto`, `Branch`, integer `Const`/`Load`/`Store`, checked i64 `Add`, `Sub`, `Mul`, signed `Div` and signed `Rem`, i64 `BitXor`, `BitOr`, `BitAnd` and unary `BitNot`, checked i64 `Shl` and `Shr`, wrapping conversion to i32 and `Exit`. The bitwise operations share one lowering path and use LLVM 21.1.8's `LLVMBuildXor`, `LLVMBuildOr`, `LLVMBuildAnd` and `LLVMBuildNot`. Shifts first branch to the panic emitter when the count, compared as unsigned, is 64 or more, which includes every negative count. The safe continuation uses `LLVMBuildShl` or the sign-preserving `LLVMBuildAShr`. Addition and subtraction use ordinary LLVM add/sub instructions and explicit signed-overflow checks. Multiplication sign-extends both operands to i128, multiplies at that width, then checks whether truncating and restoring the result changes it. Division and remainder branch to the shared panic emitter for a zero divisor and for `i64::MIN` with `-1` before emitting `LLVMBuildSDiv` or `LLVMBuildSRem` in the safe continuation. The Core site supplies the diagnostic file, line and column; the panic goes to standard error and exits with status 101.

The internal calling convention uses i64 slots. Indirect calls, closures, library functions, aggregate and ownership operations, non-integer literals and other arithmetic remain unsupported. The pilot refuses unsupported operations before object emission. Recursion and loops are untested. LLVM API failures in target selection, verification or object emission still return failure without the LLVM message.

## Comparison harness

From the repository root, set `OUT` to an external build directory containing `bootstrap/andlang2`. Set `LIBRARY_PATH` to the local LLVM library directory, `ANDLANG_STD_DIR` to the checkout's `std` and `ANDLANG_RUNTIME_DIR` to its `runtime`. Run `python3 tools/llvm_pilot/compare.py`. The harness builds the pilot, generates and links the LLVM objects, builds the C programs and compares status, stdout and stderr with the interpreter. It uses `OUT` for binaries, temporary files and the compiler cache.

On the local AArch64 host all three paths returned 42 without output for `safe-add.and`. For `overflow-add.and` they returned 101 with empty stdout and this stderr:

```text
panic: attempt to add with overflow
  at overflow-add.and:3:23
```

The subtraction callee returned 2 for its in-range input. Both signed overflow directions in a direct callee returned 101, with empty stdout and matching C/interpreter diagnostics at `call-sub-overflow-positive.and:2:5` and `call-sub-overflow-negative.and:2:5`. The nested calls returned 12, the argument-order fixture returned 23 and the unit call returned 0. Overflow in the addition callee reported `call-overflow.and:2:5` with status 101 on all three paths.

A direct callee dividing -7 by 3 returns status 254, confirming signed truncation toward zero. Direct-callee division by zero and `i64::MIN / -1` each return 101 with empty stdout and the matching diagnostic at `call-div-zero.and:2:5` and `call-div-overflow.and:2:5`.

C and the interpreter agreed on the four remainder cases before LLVM lowering. All three paths now return −1 for `-7 % 3` and 1 for `7 % -3` (process statuses 255 and 1), with both streams empty. `7 % 0` and `i64::MIN % -1` exit with status 101 and empty stdout. The first reports `panic: attempt to calculate the remainder with a divisor of zero` at `call-rem-zero.and:2:5`. The second reports `panic: attempt to calculate the remainder with overflow` at `call-rem-overflow.and:2:5`.

The direct-call bitwise fixtures return `xor=-1`, `or=-7`, `and=-8` and `not=-1` after signed division by 2^60; the expected process statuses are 255, 249, 248 and 255. Each compares LLVM, generated C and the interpreter, so the sign and high result bits affect the observed status. In direct callees, `3 << 63` keeps only the low 64 bits (status 248 after division by 2^60) and `-9 >> 63` returns -1 (status 255). Counts of -1 and 64 exit with status 101 in both directions, with empty stdout and `attempt to shift left with overflow` or `attempt to shift right with overflow` at `2:5` of each fixture. An oversized left shift in `main` reports `overflow-shl.and:3:23`.

The unsupported `callee-neg.and` control, a unary negation, is refused with status 4 and emits no object. The harness also requires the damaged `--omit-add-check` executable to return 0 without output; that option changes addition checks only. A safe negative multiplication returns status 214, while an overflowing entry multiplication and a callee computing `i64::MIN * -1` each return 101 with empty stdout and the matching multiplication diagnostic at their source sites. These fixtures do not establish general backend parity.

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

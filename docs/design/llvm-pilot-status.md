# LLVM object pilot status

## Checked facts

- `tools/llvm_pilot` is a separate Andlang package with a path dependency on `compiler`.
- The package links `LLVM` through `@link("LLVM")`. `LIBRARY_PATH=/opt/homebrew/opt/llvm@21/lib` is required in this environment.
- Its executable calls `LLVMGetVersion`, rejects versions other than 21.1.8, and prints `LLVM 21.1.8` on the installed LLVM 21.1.8.
- `compiler/src/check_main.and` exposes `program_sources` and `owned`; `compiler/src/core_lower.and` exposes `lower_program`; `compiler/src/core_check.and` exposes `validate`. A tool can construct checked Core in-process using these APIs. This defeats the earlier assumption that a distinct tool boundary cannot exist.
- No Core-to-LLVM lowering, module verification, target machine, native object, parity harness, or damage control is implemented. The version probe is the only running LLVM functionality.
- `[c]` is not a supported manifest table in this compiler revision. The working link configuration is `@link("LLVM")` on the extern block.

## D022 blockers

| Blocker | Source | Checked state | Remaining work |
|---|---|---|---|
| v0.3 build model | D022 in `docs/design/decisions.md` §D022; `docs/design/build-architecture.md` §10; `docs/roadmap/post-0.1.md` v0.3 | Not addressed by this opt-in tool. Existing C path remains unchanged. | Complete the v0.3 interface, action, cache, instance and link gates before changing default backend selection. |
| Panic containment and ABI | D022; build architecture §8; roadmap v0.4 | No experimental ABI or containment lowering exists. | Settle containment, cleanup and abort behavior before freezing any v0.4 ABI. |
| Debug information | Build architecture §8; roadmap v0.4 | No debug metadata or debugger tests. | Implement source mapping, line/local metadata, frame policy, debugger operations and packaging. |
| Drops and aggregates | Build architecture §8; roadmap v0.4 | Not lowered by the pilot. | Implement ownership-equivalent cleanup, aggregate layout and moved/partial-move tests. |
| Strings and runtime | `compiler/src/core.and` (`Prim`, `HostFn`); build architecture §§7-8 | Not lowered by the pilot. | Specify representation, declarations, ownership and links, then test admitted runtime calls. |
| Foreign functions | Build architecture §§7-8; D022 | No LLVM foreign-call ABI implementation. | Define and test target ABI handling. |
| Target coverage | Build architecture §§5, 7, 10 | Only the local LLVM 21.1.8 installation/version link was checked. | Native link/run evidence for supported targets and their sysroots. |
| LLVM pin/package | Build architecture §5; D022 | Version is checked at runtime in the probe; link search path is environment-supplied. No distribution packaging exists. | Package supported LLVM installations and document opt-in discovery per platform. |
| Bootstrap isolation | D022; build architecture §8 | Compiler package and seed were not changed. LLVM is a dependency of only `tools/llvm_pilot`. | Keep experimental selection excluded from default builds, seed and CI. |
| Performance | D022; build architecture §9 | No measurements. | Run matched workloads with the prescribed harness before reconsidering D022. |
| Core lowering and parity | User task scope; executable Core in `compiler/src/core.and` | Version probe works, but no `CoreProgram` is currently passed to LLVM lowering and no object is emitted. | Implement the supported subset, LLVM verification/object emission, C/interpreter parity and deliberate-damage control. |

The last row describes the unmet pilot task, not a D022 decision to change the production backend.

## Assessment

**Fact:** The separate-package boundary works and can import compiler APIs. The prior claim that only an in-process command in the compiler executable could see Core was incorrect. **Fact:** The current branch stops after linking LLVM and checking its version. **Assessment:** Keep LLVM opt-in and isolated while implementing lowering in the tool; do not alter production backend selection or bootstrap behavior.

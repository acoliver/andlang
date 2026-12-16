# Build a C-free runtime and verify the target dependency graph

**Proposed for review** · [#144](https://github.com/acoliver/andlang/issues/144) · [Application target #143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/c/quic_native.c)

Replacing the native shim still leaves Andlang’s own C runtime, startup objects and implicit backend helpers. LLVM emission alone cannot establish that the shipped target has no C layer.

## Change to the backend plan

Add an application target to D022 and D023. Keep the compiler's C seed and LLVM tooling usable on the host. For the deployed image, implement entry, argument conversion, error exits, memory operations, checked arithmetic helpers, panic termination, thread entry and storage in Andlang. Use explicit target operations with checked semantics for transitions into the OS. Inventory TLS initialization (thread-local storage), stack probes, division helpers, generated copies, cleanup, link stubs and late loads. Reject a renamed C object, libc, compiler runtime library or OpenSSL dependency even if statically linked.

## Milestones and evidence

- **0.3.** Give each target operation an ABI, register clobbers, memory footprint, error and blocking model. Record the implementation language and source digest of every provider in the locked graph. Keep unavailable operations unsupported.
- **0.4–0.5.** Lower a self-contained Linux x86-64 echo program through LLVM without the C emitter, startup objects or runtime header. Check the typed operation-to-IR relation, defined failure paths, stack alignment, pointer validity and ABI layouts. A raw assembly escape cannot discharge these obligations.
- **0.6–0.8.** Add thread creation, synchronization, per-worker storage and target variants. Repeat for Linux AArch64, macOS arm64 and Windows x64. Distinguish OS entry from a user-space system library. If a supported OS requires a C library, record a blocked target and ask for a scope decision.
- **0.9.** Rebuild the exact client and server from the lockfile. Match source manifests, selected IR, link inputs, relocation targets and loaded modules. Reject unresolved provenance even for stripped or inlined code. Demonstrate that a hidden allocation helper, a transitively linked C archive and a changed calling convention each break acceptance.

## Decision requested

Should the build driver own object provenance while the compiler emits a checked list of required target operations? That keeps image inspection out of ordinary checks. D023's proof ends at the exact LLVM input. Image provenance can establish the absence of C dependencies but cannot prove the optimizer correct.

Related work in Andlang includes [#13](https://github.com/acoliver/andlang/issues/13), [#96](https://github.com/acoliver/andlang/issues/96), [#108](https://github.com/acoliver/andlang/issues/108).

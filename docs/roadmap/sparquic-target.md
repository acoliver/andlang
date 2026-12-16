# Define the 0.9 proof target for a C-free Sparquic implementation

**Proposed for review** · [#143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/README.md)

Sparquic’s passing proof jobs cover selected properties, while OS, cryptography and shared state rely on trusted bodies. D023 currently targets a much smaller sequential artifact even at 1.0. Define exactly what must be implemented and independently replayed for the whole application at 0.9.

## What would count as complete

Adopt a separate 0.9 reference application alongside the lexer, second compiler component and bounded buffer. Keep the existing v0.2 ordering. This changes D028 sections 3 and 6 and advances part of D023 section 6.2 by a release. Even the current 1.0 profile is sequential. Require an explicit decision on the concurrent extension and staffing before treating this as a release commitment. Keep the reference and its requirements in our own corpus so that a moving downstream repository cannot change release criteria.

Freeze the cited revision. Map every public client, server and UDP entry point, feature switch, supported configuration, observable failure and native symbol to an independent requirement, an Andlang owner and a test. Record upstream differences and resolve them against the protocol requirements. Cover the CLI, IPv4 and IPv6, QUIC v1/v2, TLS and mutual authentication, hybrid mode, HTTP/3, QPACK, file and echo service, congestion control, restart, reload, metrics and shutdown. Keep a row for every supported target and optimized variant. A removed feature or platform leaves the full parity claim open.

## Decisions and sequencing

| Dependency | Required result | Review |
|---|---|---|
| runtime | Build a C-free runtime and verify the target dependency graph | [#144](https://github.com/acoliver/andlang/issues/144) |
| platform | Give OS services typed contracts and remove native wrapper bodies | [#145](https://github.com/acoliver/andlang/issues/145) |
| udp | Plan native UDP, batching and event readiness for verified transports | [#146](https://github.com/acoliver/andlang/issues/146) |
| frames | Prove exact byte ranges, codec results and unchanged memory | [#147](https://github.com/acoliver/andlang/issues/147) |
| allocation | Extend @no_alloc to verified cross-package call graphs | [#148](https://github.com/acoliver/andlang/issues/148) |
| bounds | Certify bounded work, memory and reusable connection pools | [#149](https://github.com/acoliver/andlang/issues/149) |
| crypto | Replace native crypto with verified Andlang primitives and intrinsics | [#150](https://github.com/acoliver/andlang/issues/150) |
| tls | Verify TLS 1.3, certificate policy and key handling in Andlang | [#151](https://github.com/acoliver/andlang/issues/151) |
| secrets | Bring secret handling and leakage proofs into the 0.9 target | [#152](https://github.com/acoliver/andlang/issues/152) |
| protocols | Verify QUIC, recovery, HTTP/3 and QPACK against independent requirements | [#153](https://github.com/acoliver/andlang/issues/153) |
| workers | Prove parallel worker ownership and shared-state refinement | [#154](https://github.com/acoliver/andlang/issues/154) |
| scheduling | Specify bounded worker scheduling, lock order and service progress | [#155](https://github.com/acoliver/andlang/issues/155) |

- **0.3–0.4.** Fix protected requirements, interface hashes and target manifests. Demonstrate one C-free Linux x86-64 datagram round trip and replay a source-to-IR codec example. Decide whether the application scope is feasible before widening the checker.
- **0.5–0.6.** Add bounded buffers, effects and cryptographic specifications. Demonstrate one scalar primitive, one faulting OS operation and two workers with disjoint storage. Publish missing semantics, person-time and machine cost.
- **0.7–0.8.** Compose client and server traces, full algorithm and certificate coverage, worker histories and service proofs. Repeat on Linux AArch64, macOS arm64 and Windows x64. List the system services each requires. A mandatory C library in the target process blocks a strict C-free claim for that platform. Report a separate, weaker platform result if needed.
- **0.9.** Replay the entire locked graph from clean inputs. Any incomplete component keeps this application target open. Changing the target requires a reviewed requirement diff. Do not let a reference project silently redefine the general language release.

## Evidence for the release decision

Bind source elaboration, ownership, verification and lowering (E, S, V, L) to the same application roots, dependency versions and exact pre-optimization IR. Check implementation, adequacy and requirements separately (I, A, R), plus protocol, foreign and concurrency rows. Extend the lowering theorem to effects, atomics, memory intrinsics, target layouts and scheduling used here. Prove every selected path, including generated glue. Replay in Rocq from the frozen requirements, with an independent enumeration of reachable sites. Require zero uncovered sites, unknown results, contradictory claims or unapproved premises. A successful subproof never clears a missing root.

Audit every object in the final image, including dynamically loaded code. Publish deployment (X) as conditional on the pinned LLVM continuation, linker, loader, platform ABI, hardware, kernel services and explicit environment premises. Separate mathematical hardness, entropy, scheduler fairness and hardware leakage assumptions. A placeholder lemma, imported cryptographic result or opaque in-process wrapper cannot enter that list. Keep the bootstrap compiler and build tools outside the target graph. This makes no claim to have proved the kernel or general machine-code generation.

Require negative controls for a stale summary, omitted reject branch, hidden helper, changed ABI, weak output relation and a reordered shared operation. Run independent interop, soak and fault tests alongside replay. Publish matched one- and four-worker throughput, tail latency, CPU and memory against the pinned upstream workload and a current quiche baseline with equivalent I/O. Use repeated, interleaved trials and publish raw data and host details.

Track cold proof production, clean replay and warm single-edit p50/p95, cache size and dependency counts under #104, #105 and #108. Compare matched obligations with SPARK. Test body-only, contract, target and configuration edits. Keep ordinary builds solver-free and preserve the existing compilation, artifact size and runtime goals. A proof cache hit never replaces clean acceptance replay.

Related work in Andlang includes [#11](https://github.com/acoliver/andlang/issues/11), [#12](https://github.com/acoliver/andlang/issues/12), [#105](https://github.com/acoliver/andlang/issues/105), [#108](https://github.com/acoliver/andlang/issues/108).

# Plan native UDP, batching and event readiness for verified transports

**Proposed for review** · [#146](https://github.com/acoliver/andlang/issues/146) · [Application target #143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/c/quic_native.c#L2297-L3148)

The current std surface lacks a datagram API. QUIC needs address metadata, partial batches and readiness without handing buffer ownership to an unchecked helper.

## API decision before implementation

Propose a small synchronous datagram API in std.net. Keep OS tuning in target modules. Model owned sockets and readiness registrations, IPv4 and IPv6 endpoints with scope, local and remote addresses, ECN, truncation, and initialized payload length. Distinguish an empty datagram, a short receive, would-block, interruption, deadline expiry and a closed socket. A successful send means acceptance by the host. Never infer delivery.

## Milestone changes

- **0.3–0.4.** Specify one-datagram receive and send as state transitions with explicit ownership of payload storage. Run an Andlang Linux loopback implementation through the proposed native runtime. Use a deterministic transport in the interpreter to test loss, reordering and timeouts.
- **0.5–0.6.** Check slice partitions and batch descriptors. On partial send, relinquish exactly the accepted prefix and preserve the remaining payloads. On receive, initialize exactly the reported ranges. Reject overlap, oversized results and stale readiness after descriptor reuse. Account for cancellation and buffer lifetimes until the completion event.
- **0.7–0.8.** Prove the batched trace projects to permitted scalar events with the same metadata, per-socket order and segmentation. Cover Linux epoll, reuseport and UDP segmentation, macOS kqueue and Windows completion semantics. Implement the lowering in Andlang and compare platform and scalar outcomes before enabling acceleration. Track each dependency on an OS user library as a separate C-free decision.
- **0.9.** Replay buffer preservation, no double-send after partial progress and per-worker routing under migration. Use dual-stack interop, timeout and packet-loss tests as corroboration. Report p99, CPU and memory with batching on and off at matched concurrency.

Keep the scalar API usable without an async runtime. Decide whether TCP belongs in a later independent proposal. Sparquic needs UDP for this target.

Related work in Andlang includes [#25](https://github.com/acoliver/andlang/issues/25), [#128](https://github.com/acoliver/andlang/issues/128), [#139](https://github.com/acoliver/andlang/issues/139).

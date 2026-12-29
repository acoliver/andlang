# Certify bounded work, memory and reusable connection pools

**Proposed for review** · [#149](https://github.com/acoliver/andlang/issues/149) · [Application target #143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/quic/sparquic-hs_pool.ads)

No heap use alone leaves stack growth, unbounded work and resource exhaustion open. A reusable slot can also be returned twice or accessed after reassignment.

## Add quantitative obligations to resource settlement

Model each handshake, connection, stream and packet pool by capacity, live identities, free set, reserved slots and outstanding transfers. Partition the slots exactly once among those states. Bind handles to a pool and generation. A generation that cannot advance safely must retire or wait for a proved quiescent point. A stale handle must never become valid through wraparound. Specify the minimum useful capacity so rejecting all work fails adequacy.

## Delivery

- **0.3–0.4.** Define mathematical costs per datagram, ACK range, timer tick, handshake and drain step. Fix maximum sizes and configuration relationships. Reject configurations whose products or page rounding overflow the target. Publish a symbolic sum of worker-local buffers, tables, stacks, shared storage and temporary peaks.
- **0.5–0.6.** Prove bounds for loops and recursion and account for every call and cleanup path. Check a decreasing measure for each finite operation. Separate a finite event handler from the intentionally unbounded service loop. Distinguish reserved address space, committed pages and resident memory.
- **0.7–0.8.** Prove slot conservation through cancellation, timeout, shutdown, migration and recovery. Bound queued transfers and admission when storage is full. Couple release and reclamation to the last borrow. Derive stack bounds from target frame sizes and the bounded call graph including compiler helpers. Reject an unknown indirect target or unbounded stack path.
- **0.9.** Compare predicted limits to high-water observations with cold and warm pools. Replay exhaustion followed by successful reuse, double return, a cross-pool handle, a near-wrap generation and one excessive call depth. A sampled high-water mark cannot discharge a bound.

Review whether #138 can provide this as a reusable library with #140 handling obligations. Keep abstract work, target stack bytes and elapsed-time guarantees distinct. Record the cost assumptions for each primitive and implementation variant.

Related work in Andlang includes [#38](https://github.com/acoliver/andlang/issues/38), [#104](https://github.com/acoliver/andlang/issues/104), [#138](https://github.com/acoliver/andlang/issues/138), [#140](https://github.com/acoliver/andlang/issues/140).

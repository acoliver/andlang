# Prove parallel worker ownership and shared-state refinement

**Proposed for review** · [#154](https://github.com/acoliver/andlang/issues/154) · [Application target #143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/quic/sparquic-worker_pool.ads)

The reference uses fixed worker shards plus shared configuration, metrics and a replay register in native code. Ownership alone cannot prove atomic replay decisions or consistent generation changes.

## Extend the sequential verification profile

Keep v0.2 focused on ownership. At v0.6 use scoped workers to move disjoint partitions into tasks with checked Send and Sync obligations. Start with one and four workers, then exercise other supported counts through the same implementation. Use distinct owned shards or checked split operations. Do not assume unrelated indices are disjoint or require generic code generation for every worker count.

Give each socket, packet buffer, connection and handshake slot one accountable owner. Specify enqueue, receive, cancellation and return as transfer events. A failed enqueue returns the original capability. No suspended operation may retain a borrowed view past the owner's lifetime. Prove that active state cannot be reclaimed until the last outstanding transfer is accounted for.

## Milestone changes

- **0.3–0.5.** Identify transfers, shared effects and resource identities in package summaries. Define the sequential history of the [native replay register](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/c/quic_native.c#L1791-L1838), metrics, configuration and lifecycle before introducing parallel implementations.
- **0.6–0.7.** Prove shard exclusivity and queue invariants. Require concurrent check-and-record to admit at most one eligible use of the same ticket during the specified window, with a conservative full-table policy. Specify whether metrics are snapshots or approximate counters. Require each configuration read to observe one complete generation.
- **0.8.** Bring concurrent refinement forward for these objects. Establish linearization points or a weaker, explicitly reviewed observation rule where appropriate. Connect acquire/release and relaxed accesses to actual LLVM atomics, layout and target memory semantics. Prove worker handoff, migration and shutdown compose with the sequential protocol.
- **0.9.** Replay the complete ownership and concurrency argument over all admitted schedules. Separate safety from service under fairness. Require controls for a duplicate transfer, concurrent ticket decisions, stale generation, torn publication and an incorrectly weakened memory ordering.

This widens D023's sequential scope and D028 rows 8 and 11. Review a lock-based first implementation before paying the proof cost of lock-free code. Preserve build and performance targets and report differences under equal socket distribution.

Related work in Andlang includes [#38](https://github.com/acoliver/andlang/issues/38), [#128](https://github.com/acoliver/andlang/issues/128), [#135](https://github.com/acoliver/andlang/issues/135), [#138](https://github.com/acoliver/andlang/issues/138), [#140](https://github.com/acoliver/andlang/issues/140).

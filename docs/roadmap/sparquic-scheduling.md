# Specify bounded worker scheduling, lock order and service progress

**Proposed for review** · [#155](https://github.com/acoliver/andlang/issues/155) · [Application target #143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/quic/sparquic-worker_pool.adb#L907-L952)

Sparquic relies on the Jorvik tasking profile. A race-free worker can still stall, miss a deadline or fail to drain. The existing plan defers general liveness.

## Restricted task profile for the reference server

The [reference tasking policy](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/spark.adc) uses Jorvik. Specify the guarantees the server needs without importing the entire Ada runtime. Fix the worker topology at startup, bound queues, enumerate locks and waits, and expose wake, shutdown, reload and timer events. A worker may not hold a protected region across an OS wait, a foreign callback or a blocking send. Define behavior when a mailbox is full.

## Proof obligations and timing

1. Prove a global order for nested locks and waits, including cleanup and cancellation edges. Detect cycles that involve queue capacity or a join as well as ordinary mutexes.
2. Tie each runnable worker to a service assumption. Where priority ceilings are required, specify the scheduler policy, ceiling rule, maximum protected work and OS support. Reject unsupported configurations. Document an alternative design if static ownership removes a priority dependency.
3. Bound the work between polls and the events needed to drain a finite admitted backlog after stopping admission. Prove eventual service or a specified timeout under explicit fairness, clock and OS-return assumptions. A busy server need not terminate.
4. Derive a wall-clock bound only with validated scheduling and target execution budgets. Report a logical progress result separately on general-purpose hosts. No benchmark percentile is a hard deadline.

## Proposed order

**0.4–0.5** build a deterministic event and clock model shared with transport tests. **0.6** add scoped task, wait-effect and cancellation summaries. **0.7–0.8** check lock ranks and protected regions, then replay restricted progress and shutdown proofs. **0.9** compose with the endpoint, including worker failure, full queues, idle expiry and simultaneous reload and drain. Controls must reject a lost wakeup, lock inversion and a loop that starves timers.

D028 currently places general liveness beyond 0.9. Decide whether this restricted proof is feasible and whether the application needs a real-time profile at all. If a platform cannot satisfy a required scheduling premise, keep that parity row open.

Related work in Andlang includes [#11](https://github.com/acoliver/andlang/issues/11), [#97](https://github.com/acoliver/andlang/issues/97), [#141](https://github.com/acoliver/andlang/issues/141).

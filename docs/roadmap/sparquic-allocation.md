# Extend @no_alloc to verified cross-package call graphs

**Proposed for review** · [#148](https://github.com/acoliver/andlang/issues/148) · [Application target #143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/quic/sparquic-server_state.ads)

The full spec already describes package-local @no_alloc. A helper in another package, formatting path or compiler-generated cleanup can still invalidate the packet path’s allocation guarantee.

## Extend an existing attribute

[The attribute table](../spec/full/15-attributes.md) scopes transitive checking to one package. Preserve that default until a compatibility decision. For designated verified roots require complete cross-package evidence that execution performs no heap allocation. Include pool replenishment, allocator-backed OS mappings, fallible attempts, formatting, trait calls, escaping closures, drops, defers, panic paths and any enabled contract checks. Distinguish borrowing a preallocated slot from requesting new backing memory.

Specify the measured interval. Report process setup, handshake, packet processing, reload and teardown separately. State whether the allocator-free guarantee includes all application phases. A packet-only result may never stand for the whole server. Keep reference counting, stack use, page faults and allocations performed inside the kernel as separate properties.

## Changes and acceptance

- **0.3.** Add an effect projection to the package interface and cache dependencies for summaries, instantiations, runtime revision and contract mode. Propagate recursive effects to a fixed point. An unknown callback or helper prevents certification. Establish the trusted leaves by inspection of checked operations.
- **0.4–0.5.** Relate effects to lowered calls and generated glue. Show a path from the root to the first allocating or unknown site. Catch a library update that allocates inside an error formatter without changing its signature.
- **0.6–0.7.** Handle worker startup, channel buffers and generic instances without generating a body per call. Recheck affected readers after an effect change. Preserve cached callers on an implementation-only edit with the same revalidated effect.
- **0.8–0.9.** Replay from clean inputs for each target configuration and audit linked helpers. Cross-check with allocation counters during handshake, packet load and exhausted-pool tests. Treat counters as observations only.

Decide whether to strengthen the attribute or select stricter enforcement through the driver's certification policy. Preserve the ordinary build and storage budgets in either case.

Related work in Andlang includes [#3](https://github.com/acoliver/andlang/issues/3), [#41](https://github.com/acoliver/andlang/issues/41), [#108](https://github.com/acoliver/andlang/issues/108), [#138](https://github.com/acoliver/andlang/issues/138).

# Give OS services typed contracts and remove native wrapper bodies

**Proposed for review** · [#145](https://github.com/acoliver/andlang/issues/145) · [Application target #143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/sparquic-os_ffi.ads)

Time, randomness, page reclamation, configuration and file serving change observable results. Removing quic_native.c requires checked Andlang adapters and an explicit host model.

## Replace each wrapper with an explicit operation

Inventory the OS interface and [native bodies](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/c/quic_native.c#L3149-L3880). For each, specify observable success, partial progress, error and cancellation outcomes at the OS boundary. Implement validation, retries, conversions and state changes in Andlang. Relate each target operation to its actual ABI, pointer lifetime, initialized byte count, ownership transfer, clobbers and blocking behavior. Give the interpreter a deterministic event source. Reject traces outside the model and publish host assumptions separately.

| Service | Required property | Adverse case |
|---|---|---|
| Entropy | Publish bytes only after a complete fill. State the source-quality premise separately | Short read followed by failure leaves no usable key |
| Clock and timeout | Distinguish monotonic deadlines from certificate wall time. Bound conversions | Regressing wall time cannot extend the idle budget |
| Files and directories | Bind lookup to a directory handle and preserve the file policy across the read | Replacement, non-regular file or short read fails without leaking a handle |
| Configuration and signals | Stage validation before publishing a generation and consume a signal exactly as specified | A failed reload keeps the previous generation usable |
| Virtual memory | Reclaim only whole pages outside all live borrows. Establish contents explicitly on reuse | A failed reclaim cannot discard live state or authorize a stale read |
| Startup and exit | Bound argument decoding, release owned resources on recoverable errors and define terminal exits | A bad option cannot appear as a successful startup |

## Delivery

**0.3–0.4** add operation identities to foreign records and a native Linux fixture. **0.5–0.6** replay short, interrupted and failed operations with exact frame and exit obligations. **0.7–0.8** compose reload, shutdown, file serving and per-target services with the worker proof. **0.9** reconcile every native symbol with an independently replayed implementation or an explicit kernel transition. Fail on a hidden C fallback or unknown ABI.

Keep the actual kernel outside the theorem. Compare live traces with the model on each platform and report divergences. Count an adapter as verified only when its own body and lowering are checked. Decide whether the capability types belong in std or an application support package before adding public API.

Related work in Andlang includes [#25](https://github.com/acoliver/andlang/issues/25), [#96](https://github.com/acoliver/andlang/issues/96), [#11](https://github.com/acoliver/andlang/issues/11).

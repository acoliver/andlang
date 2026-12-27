# Upstream delta: interrupted native file and stdin calls (2026-12-27)

Upstream `8ac3337022984ba10953e3772a49d6f3dd95e1e4`, from `aecd5a104b50e7de6fa2bf25705c49de8778e647` (two commits, [PR #319](https://github.com/acoliver/andlang/pull/319)). Both upstream paths, `runtime/andlang_rt.h` and `stage0/tests/runtime_fs.rs`, are retained byte-for-byte. No compiler source, Rocq or Lean proof/model source, pinned formal inputs, compiler-generated case source, solver input or release-gate change occurs in this delta. The runtime header is embedded in generated C, so this does not establish byte-identical generated native output or a fresh compiler fixed point.

## Focused native tests

On Linux, compiled the exact `INTERRUPTED` and `HARNESS` C strings from the upstream Rust test using `cc -std=c11 -DAND_COUNT_ALLOCS -I runtime ... -lm` against the fetched upstream header (Git blob `49b1e4709aee698add856a3f2b0842b054baaccb`); the Rust test blob is `8838fca4580369f832ab8e93e6914a7ee2551623`. The same interrupted C harness compiled against the previous conversion header (blob `02ace0850f57da07332a6e98dc0b59ecc47ede2a`) was the negative control.

All six signal-interrupted operations passed against the new header: read, write, copy-from, copy-to, stdin-rest, stdin-lines. All six failed with errno 4 (EINTR) against the old header. The existing native read-to-string harness also passed valid binary UTF-8, large, empty, missing and five malformed UTF-8 assertions (9/9). These are direct native executions with real pipes and signals, not interpreter executions, exhaustive tests of all retries or kernel proofs.

## Remaining new obligations

The retry/short-write loops must preserve the byte prefix without loss or duplication, distinguish EOF and non-EINTR errors from a retry, terminate conditionally on host progress, and maintain the original output/error and ownership contracts. The close-on-EINTR assumption and OS-specific effects need explicit provider agreement; native regression success is not that agreement. Metadata/path retries (including mkdir/stat, chmod, rename and directory enumeration) are not individually signal-injected by the six tests. No Lean or Rocq theorem or solver witness was introduced; no solver or provider proof credit. Existing historical proof backfill and earlier upstream replay obligations remain separate and unchanged.

Cargo, Lean, Rocq, Z3 and a staged compiler are unavailable in this environment. Full Rust `runtime_fs` tests (including compiler-generated native controls), bootstrap and release gates remain unrun locally. Re-run `cargo test --manifest-path stage0/Cargo.toml --test runtime_fs` and the normal upstream release gates in the equipped checkout. Keep all upstream gates intact.

This standalone entry records only the new upstream delta to avoid editing the shared historical `formal/CONVERSION.md` while compiler-3's PR #270 is outstanding.

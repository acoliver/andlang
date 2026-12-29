# Prove exact byte ranges, codec results and unchanged memory

**Proposed for review** · [#147](https://github.com/acoliver/andlang/issues/147) · [Application target #143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/quic/sparquic-varint.ads#L82-L155)

Exclusive access permits changing an entire borrowed buffer. A packet writer must also preserve bytes outside its output and leave the entire buffer unchanged on failure.

## Make the planned buffer example a packet codec

D028 section 6 relies on ownership to constrain what a call may access. Retain that rule. Use a stronger, value-level postcondition for the portion of a mutable borrow that must remain unchanged. Start with a pure byte-sequence model, bounded quantification and entry-state snapshots in proof code. Share summaries through the contract projection. Avoid copying entire buffers on the normal release path.

For an input value below 2^62 and an offset into a byte sequence, use an independent mathematical big-endian specification. Make the cases exhaustive and disjoint.

| Case | Required observable result |
|---|---|
| Enough output capacity | Write the minimum width of 1, 2, 4 or 8. The prefix, payload and reported length agree. Every other byte equals its entry value |
| Insufficient output capacity | Return a short-buffer result, write zero bytes and preserve all storage |
| Complete input | Decode the width indicated by the prefix, including legal wider encodings, and consume exactly that width |
| Truncated input | Consume nothing, read no unavailable byte and leave the caller's cursor unchanged |

Prove decode after encode for all admissible values. Do not demand the reverse byte equality on nonminimal encodings. Keep offset arithmetic defined at both boundaries, including empty buffers. Test an interior slice with live prefix and suffix values. A caller should inherit the frame after the callee implementation changes.

## Delivery and challenge cases

**0.3–0.4** translate the cases for #105, compare compiled and interpreted runs against independent vectors and fix the protected outcomes. **0.5** discharge indexing, width shifts and overflow. **0.6–0.7** replay frame, termination, round-trip and adequacy proofs across two packages. **0.8–0.9** reuse them for header, frame and QPACK components. Require a wrong consumed count, an extra byte changed on error and a contract omitting the suffix to be detected separately.

Review whether a library predicate over two sequences suffices before introducing any frame syntax. Ordinary indexed loans retain the existing conservative ownership rules.

Related work in Andlang includes [#102](https://github.com/acoliver/andlang/issues/102), [#105](https://github.com/acoliver/andlang/issues/105), [#128](https://github.com/acoliver/andlang/issues/128), [#139](https://github.com/acoliver/andlang/issues/139).

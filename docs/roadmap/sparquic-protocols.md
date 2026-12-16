# Verify QUIC, recovery, HTTP/3 and QPACK against independent requirements

**Proposed for review** · [#153](https://github.com/acoliver/andlang/issues/153) · [Application target #143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/quic/sparquic-connection.ads#L897-L935)

Preserving connection state and pool validity alone admits a processor that silently discards useful traffic. The existing first protocol example is one reusable slot.

## Extend the reference protocol beyond one slot

Keep the D028 slot exercise. Add requirements for the observable behavior of both endpoints, independent of implementation contracts. Track each supported protocol version, role and configuration against protected requirement identities. Valid internal tables are compatible with dropping every packet. Require useful successful traces, justified rejection and bounded progress under declared delivery and timer assumptions.

| Component | Required relation | Example control |
|---|---|---|
| IPv4/IPv6 and UDP | Lengths, checksums, addressing and ECN correspond to the emitted bytes | Wrong checksum or truncated payload |
| QUIC v1/v2 | Version negotiation, Retry, connection identifiers, packet numbers, transport parameters and key epochs refine a legal session | Wrong version-specific key selection |
| Recovery and paths | ACK ranges, loss timers, CUBIC, BBR, pacing, probing, path validation and migration preserve accounting and authenticated activity | Invalid input changes a deadline or acknowledgment frees unsent credit |
| Streams | Ordered byte delivery, flow limits, cancellation, final sizes and bounded reassembly | Reordered duplicate changes output |
| HTTP/3 and QPACK | Control and request streams, settings, priorities, field decoding, Huffman boundaries and message semantics agree with the declared profile | A rejected header still triggers a response |
| Application | Echo, file service, metrics, reload, draining and close have defined results and cleanup | A valid request disappears without a permitted disposition |

## Milestones and decision

**0.3–0.5** lock a clause map to the cited upstream behavior and applicable standards. Record divergences explicitly. **0.6–0.7** exercise event traces and prove parser safety, outcome coverage, feasibility, observation agreement where required and sequential transition refinement. **0.8** compose OS, TLS and worker histories across package boundaries with explicit loss, reorder, congestion and fairness assumptions. **0.9** replay implementation, adequacy, requirements and refinement independently for the complete graph. Reject a processor that preserves all invariants by ignoring every input.

Run interoperable clients and servers with independent Go and Rust peers, plus controlled clocks, loss, reordering and resource exhaustion. Include the [observed upstream CI run](https://github.com/naughtcrash/sparquic/actions/runs/47546834238) as motivation for cross-platform idle-timeout and handshake checks. Do not infer the cause of a failure from that run. Decide which nondeterministic outcomes are allowed before requiring uniqueness.

Related work in Andlang includes [#11](https://github.com/acoliver/andlang/issues/11), [#97](https://github.com/acoliver/andlang/issues/97), [#105](https://github.com/acoliver/andlang/issues/105), [#141](https://github.com/acoliver/andlang/issues/141).

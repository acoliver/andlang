# Verify TLS 1.3, certificate policy and key handling in Andlang

**Proposed for review** · [#151](https://github.com/acoliver/andlang/issues/151) · [Application target #143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/quic/sparquic-tls13.ads)

Correct primitives alone cannot establish peer authentication. Certificate parsing and policy, chain building, transcript handling, resumption and reload currently span multiple languages.

## Move policy into checked application packages

Map the [certificate and key provider](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/c/quic_native.c#L1077-L1929) and TLS state machine to independent, protected requirements. Separate parsing, path construction, policy, proof of key possession and connection state. Distinguish rejection from errors in the host service. Make a successful client or server decision explainable by the exact trust anchor, policy generation, signature and transcript.

## Proposed milestone changes

- **0.4–0.5.** Define bounded PEM and DER decoding and encode the accepted key and certificate profiles, lengths and chain limits. Prove total parsing, exact consumption, resource bounds and stable failure outcomes. Record unsupported profiles explicitly.
- **0.6–0.7.** Implement certificate path and identity checks, chain signature verification, validity time, basic constraints, key usage and extended key usage, mandatory extensions and stapled-status policy. Require a usable success witness for every advertised family and a reason for rejected inputs. Verify key matching before publishing new configuration.
- **0.7–0.8.** Compose the TLS 1.3 transcript, key schedule, negotiated algorithms and QUIC encryption levels for both roles. Link acceptance to the configured server or mutual-authentication policy. Cover fragmented messages, key updates, session resumption, ticket lifetime and early-data eligibility. Preserve the upstream hybrid mode's no-ticket and no-early-data rules. Relate any shared replay decision to the worker history.
- **0.9.** Prove authentication and key separation under stated cryptographic and trust-store premises. Carry the same policy generation through in-flight operations or specify an atomic transition. Verify rejection and cleanup on a failed reload. No OpenSSL or platform certificate engine may decide an application result.

Use independent peers and certificate corpora to check behavior. Include wrong role, expiration, mismatched key, transcript disagreement and replayed early data. A successful handshake alone cannot establish the authentication theorem. Review the exact accepted certificate subset before freezing requirements.

Related work in Andlang includes [#11](https://github.com/acoliver/andlang/issues/11), [#102](https://github.com/acoliver/andlang/issues/102), [#105](https://github.com/acoliver/andlang/issues/105).

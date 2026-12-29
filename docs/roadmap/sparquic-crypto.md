# Replace native crypto with verified Andlang primitives and intrinsics

**Proposed for review** · [#150](https://github.com/acoliver/andlang/issues/150) · [Application target #143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/quic/sparquic-hw_crypto.adb#L282-L341)

The AES specification calls the native primitive and the involution lemma is in an unchecked body. A direct port could inherit a trusted cryptographic result without proving it.

## Remove the cryptographic oracle

Use mathematical definitions independent of the implementation. In the reference, the ciphertext model calls the native sealing function and an inverse lemma has an unchecked empty body. Neither a call back into the implementation nor an imported theorem without replay can discharge the corresponding Andlang claim. Record each specification, provider, failure behavior and proof dependency separately.

## Delivery by algorithm family

- **0.3–0.4.** Inventory all native and vendored calls. Define fixed-size bytes, endian conversion, modular arithmetic, wide products, carry chains, shifts and field encodings with exact bounds. Lock external vectors and the specification source separately. Show a wrong endian conversion and an omitted final block fail independently.
- **0.5–0.6.** Implement scalar SHA-256/384/512, HMAC, HKDF, AES block operations and GCM, ChaCha20 and Poly1305, including QUIC header protection. Prove padding, length accounting and output equality to the independent definitions. On authentication failure prove no unauthenticated output becomes visible. Bind nonce uniqueness to the caller's packet-number and key-epoch proof.
- **0.6–0.7.** Prove multi-limb arithmetic and exact encodings for X25519, P-256 key agreement and ECDSA, Ed25519 and RSA-PSS. Cover invalid inputs, signature parsing, randomness and failure results. Include ML-KEM-768 and the hybrid key schedule in the inventory. Require proofs for each role used by the upstream profile.
- **0.8–0.9.** Relate each enabled SIMD or target intrinsic path to the scalar definition, including dispatch, feature detection, tails, alignment, aliasing and lowering. Compare independent test vectors on each CPU family. Reject unproved dispatch branches or fallback to a foreign provider. A scalar-only build records outstanding acceleration parity.

## Evidence and review

Require kernel replay for each implementation and the composition used in the endpoint. Check a bad carry, rejected tag with modified output, unsupported CPU choice and a circular lemma as negative controls. Keep key secrecy, leakage and security under algorithm-hardness assumptions as separate claims. Ask whether the providers should be ordinary audited Andlang packages with a small compiler intrinsic surface. No cryptographic implementation belongs in the compiler by default.

Related work in Andlang includes [#11](https://github.com/acoliver/andlang/issues/11), [#103](https://github.com/acoliver/andlang/issues/103), [#105](https://github.com/acoliver/andlang/issues/105).

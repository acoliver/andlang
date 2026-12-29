# Bring secret handling and leakage proofs into the 0.9 target

**Proposed for review** · [#152](https://github.com/acoliver/andlang/issues/152) · [Application target #143](https://github.com/acoliver/andlang/issues/143) · [Sparquic reference at 7780f86](https://github.com/naughtcrash/sparquic/blob/7780f8648aa6c2e8f001ef3429d6ac6ad9f245ff/src/quic/sparquic-hw_crypto.ads#L9-L24)

Sparquic explicitly excludes constant-time execution and physical erasure. Functional equivalence permits optimized code that leaks a secret. D028 defers relational claims.

## Define the observable security property

D028 leaves relational security claims beyond 0.9. Propose an explicit exception for the application’s secret-bearing operations. Specify secret inputs and derived material, public lengths and algorithms, permitted output releases, lifetime endpoints and the observable events at each target. Use the [E3 research entry](../design/contract-research.md) to separate functional correctness from leakage.

For two admissible runs with the same public inputs and environment choices, require matching observable traces up to the named releases. Include branch decisions, memory addresses, loop counts, variable-latency instructions in the target model and externally visible errors. Explain permitted differences after a release. Keep probabilistic guarantees and algorithm-hardness assumptions in separate statements. A functional proof cannot establish these properties.

## Proposed milestones

- **0.3–0.4.** Bind classifications and release points to protected interface projections. Enumerate secret storage, temporary copies, register spills, worker messages and outputs. Reject a debug formatter or metric that exposes key material.
- **0.5–0.6.** Replay a two-execution proof for one primitive and its cleanup paths. Verify overwriting the modeled secret locations on success, rejection, cancellation and reuse. State exactly what remains outside the model after abrupt process termination.
- **0.7–0.8.** Compose the proof for key derivation, signature, key exchange, packet protection, rotation and record disposal. Bind optimization and CPU choices. Check for compiler-introduced secret-dependent operations or a removed wipe on the actual artifact. This requires additional validation beyond D023's pre-optimization boundary.
- **0.9.** Require per-variant evidence with the exact artifact hash and leakage model. A changed optimizer or CPU feature invalidates relevant evidence. Require negative controls for a secret-indexed access, an extra hidden copy and an eliminated cleanup store. Timing tests are supplementary.

Review the hardware model and residual risk before accepting the scope. Mark unsupported targets open. Avoid claims of physical RAM erasure or resistance to every microarchitectural channel. General-purpose binary verification remains a separate decision.

Related work in Andlang includes [#11](https://github.com/acoliver/andlang/issues/11), [#102](https://github.com/acoliver/andlang/issues/102), [#104](https://github.com/acoliver/andlang/issues/104).
